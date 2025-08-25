import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/DriverApiService.dart';
import '../../api_services/auth_api_services.dart';
import '../../firebase_services/NotificationService.dart';
import '../../screens/auth/OtpScreen.dart';
import '../../setup/app.dart';
import '../../setup/socket_manager.dart';
import '../profile/profile_cubit.dart';
import '../profile/profile_state.dart';
import 'AuthState.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthApiService _authService;
  final DriverApiService _driverService;
  final Logger _logger = Logger();
  final SocketManager _socketManager = SocketManager();

  String? _verificationPhone;
  String? _userType;
  Map<String, dynamic>? _carData;
  final PushNotificationService _notificationService;

  AuthCubit({
    required AuthApiService authService,
    required DriverApiService driverService,
    required PushNotificationService notificationService,
  })  : _authService = authService,
        _driverService = driverService,
        _notificationService = notificationService,
        super(AuthInitial());

  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
    required String userType,
    String? email,
    String? serviceId,
    String? imagePath,
    String? documentsPath,
    Map<String, dynamic>? additionalData,
    String? location,
  }) async {
    final logData = <String, dynamic>{
      'name': fullName.trim(),
      'phone': phone,
      'password': '[HIDDEN]',
      'role': userType,
      if (email != null && email.isNotEmpty) 'email': email.trim(),
      if (serviceId != null && serviceId.isNotEmpty) 'service_ids': '[${serviceId}]',
      if (imagePath != null && imagePath.isNotEmpty) 'image': imagePath,
      if (documentsPath != null && documentsPath.isNotEmpty) 'documents': documentsPath,
      if (additionalData != null) ...{
        if (additionalData['driver_profile'] != null) 'driver_profile': additionalData['driver_profile'],
        if (additionalData['car'] != null) 'car': additionalData['car'],
        if (additionalData['name_of_car_id'] != null) 'name_of_car_id': additionalData['name_of_car_id'],
      },
      if (location != null && location.isNotEmpty) 'location': location,
    };

    _logger.i('Registration Data Sent: $logData');

    emit(AuthLoading());
    try {
      final response = await _authService.register(
        fullName: fullName,
        phone: phone,
        password: password,
        userType: userType,
        email: email,
        serviceId: serviceId,
        imagePath: imagePath,
        documentsPath: documentsPath,
        additionalData: additionalData,
        location: location,
      );

      _logger.i('Registration successful. Response: $response');

      if (response['status'] == 'pending' ||
          (response['detail'] != null && response['detail'].toString().contains('pending'))) {
        emit(AuthError("تم إنشاء الحساب بنجاح، في انتظار الموافقة من الإدارة."));
        return;
      }

      await _authService.sendOTP(phone);
      emit(AuthOTPRequired(phone: phone));
    } catch (e) {
      _logger.e('Registration failed. Sent Data: $logData, Error: ${e is ApiException ? e.message : e.toString()}');
      emit(AuthError(
        e is ApiException ? e.message : 'Registration failed: ${e.toString()}',
      ));
    }
  }

  Future<void> verifyOTP(String phone, String otp, {String? userType, AuthFlow? flow}) async {
    emit(AuthLoading());
    try {
      _logger.d('verifyOTP called with phone: $phone, otp: $otp, userType: $userType, flow: $flow');
      final response = await _authService.verifyOTP(phone, otp, userType: userType);
      _logger.d('Response from verify-otp: $response');

      // دائمًا توجيه مقدمي الخدمات (PR) إلى شاشة الانتظار بعد التحقق من الـ OTP
      if (userType == 'PR') {
        _logger.i('Service provider (PR) detected, redirecting to pending approval for phone: $phone');
        emit(AuthPendingApproval('تم التحقق من الرمز، جاري مراجعة حسابك من الإدارة.'));
        return;
      }

      // التحقق مما إذا كان المستخدم سائقًا وحسابه في حالة pending
      if (response['status'] == 'pending' ||
          (userType == 'DR' && response.containsKey('detail') && response['detail'].toString().contains('pending'))) {
        _logger.i('Account is pending approval for phone: $phone, userType: $userType');
        emit(AuthPendingApproval('تم التحقق من الرمز، جاري مراجعة حسابك من الإدارة.'));
        return;
      }

      if (response['token'] != null) {
        await _saveAuthData(
          token: response['token'],
          userId: response['user_id'] ?? '',
          userType: response['user_type'] ?? '',
        );
      } else {
        _logger.w('OTP verification returned empty or missing token.');
        emit(AuthError('تم التحقق من الرمز، ولكن حسابك قد يكون قيد المراجعة من الإدارة أو OTP غير صالح.'));
        return;
      }

      if (flow == AuthFlow.resetPassword) {
        emit(AuthAuthenticated(
          userId: response['user_id'] ?? '',
          userType: response['user_type'] ?? '',
          token: response['token'] ?? '',
          serviceType: '',
          carAdded: false,
        ));
        return;
      }

      bool carAdded = true;
      if (userType == 'DR' && _carData != null) {
        try {
          _logger.d('Attempting to add car with data: $_carData');
          await _driverService.addCar(_carData!);
          _logger.i('Car added successfully');
        } catch (e) {
          _logger.w('Failed to add car, but authentication succeeded: $e');
          carAdded = false;
        }
      }

      emit(AuthAuthenticated(
        userId: response['user_id'] ?? '',
        userType: response['user_type'] ?? '',
        token: response['token'],
        serviceType: '',
        carAdded: carAdded,
      ));
    } catch (e) {
      _logger.e('OTP Verification Error: $e', stackTrace: StackTrace.current);
      emit(AuthError(
        e is ApiException ? e.message : 'OTP verification failed: ${e.toString()}',
      ));
    }
  }

  Future<void> login(BuildContext context, String phone, String password) async {
    emit(AuthLoading());
    try {
      _logger.d('📲 Logging in with phone: $phone');

      final fcmToken = _notificationService.fcmToken ?? '';
      final deviceType = _notificationService.getDeviceType();

      final response = await _authService.login(
        phone,
        password,
        registrationId: fcmToken,
        deviceType: deviceType,
      );

      if (response['token'] == null) {
        throw ApiException(message: '❌ Invalid response from server: missing token');
      }

      final token = response['token'];

      await _saveAuthData(
        token: token,
        userId: '',
        userType: '',
        serviceType: '',
      );

      final profile = await _authService.getProfile();
      final userTypeRaw = profile['user_type'] ?? 'customer';
      final userId = (profile['user']?['id'] ?? '').toString();

      String userType;
      if (userTypeRaw == 'provider') {
        userType = 'PR';
      } else if (userTypeRaw == 'driver') {
        userType = 'DR';
      } else {
        userType = 'CU';
      }

      String serviceType = '';
      if ((profile['services'] as List?)?.isNotEmpty ?? false) {
        serviceType = profile['services'][0]['name'] ?? '';
      }

      await _saveAuthData(
        token: token,
        userId: userId,
        userType: userType,
        serviceType: serviceType,
      );

      final int? userIdInt = int.tryParse(userId);
      context.read<ProfileCubit>().fetchProfile(userId: userIdInt);

      _logger.i('✅ Login successful');
      emit(AuthAuthenticated(
        userId: userId,
        userType: userType,
        token: token,
        serviceType: serviceType,
      ));
    } catch (e) {
      _logger.e('🚨 Login Error: $e');
      if (e is ApiException) {
        String errorMessage = e.message;
        if (errorMessage.contains("phone")) {
          emit(AuthError("رقم الهاتف غير صحيح"));
        } else if (errorMessage.contains("password")) {
          emit(AuthError("كلمة المرور خاطئة"));
        } else {
          emit(AuthError("رقم الهاتف أو كلمة المرور غير صحيحة"));
        }
      } else {
        emit(AuthError('Login failed: ${e.toString()}'));
      }
    }
  }

  Future<void> logout(BuildContext context) async {
    emit(AuthLoading());
    try {
      _socketManager.disconnect();
      await _clearAuthData();
      context.read<ProfileCubit>().emit(const ProfileInitial());
      emit(AuthInitial());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamedAndRemoveUntil('/auth', (route) => false);
      });
    } catch (e) {
      _logger.e('Logout Error: $e');
      emit(AuthError('فشل تسجيل الخروج: ${e.toString()}'));
    }
  }

  Future<void> resendOTP(String phone) async {
    emit(AuthLoading());
    try {
      _logger.d('Resending OTP for phone: $phone');
      await _authService.sendOTP(phone);
      emit(AuthOTPRequired(phone: phone));
    } catch (e) {
      _logger.e('Resend OTP Error: $e');
      emit(AuthError('Failed to resend OTP: ${e.toString()}'));
    }
  }

  Future<void> checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final userId = prefs.getString('user_id');
      final userType = prefs.getString('user_type');
      final serviceType = prefs.getString('service_type') ?? '';

      if (token != null && userId != null && userType != null) {
        final profile = await _authService.getProfile();
        if (profile['user']?['id']?.toString() == userId) {
          emit(AuthAuthenticated(
            userId: userId,
            userType: userType,
            token: token,
            serviceType: serviceType,
          ));
        } else {
          await _clearAuthData();
          emit(AuthInitial());
        }
      } else {
        await _clearAuthData();
        emit(AuthInitial());
      }
    } catch (e) {
      _logger.e('Check Auth Status Error: $e');
      await _clearAuthData();
      emit(AuthInitial());
    }
  }

  Future<void> sendOTP(String phone) async {
    emit(AuthLoading());
    try {
      await _authService.sendOTP(phone);
      emit(AuthOTPRequired(phone: phone));
    } catch (e) {
      _logger.e('Send OTP Error: $e');
      emit(AuthError('Failed to send OTP: ${e.toString()}'));
    }
  }

  Future<void> resetPassword(
      String phone,
      String password,
      String confirmPassword,
      String otp,
      ) async {
    emit(AuthLoading());
    try {
      await _authService.resetPassword(
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
        otp: otp,
      );
      emit(AuthPasswordResetSuccess());
    } catch (e) {
      _logger.e('Reset Password Error: $e');
      emit(AuthError(
        e is ApiException ? e.message : 'Reset password failed: ${e.toString()}',
      ));
    }
  }

  Future<void> _saveAuthData({
    required String token,
    required String userId,
    required String userType,
    String? serviceType,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_id', userId);
    await prefs.setString('user_type', userType);
    await prefs.setString('service_type', serviceType ?? '');
  }

  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _verificationPhone = null;
    _userType = null;
    _carData = null;
    _logger.d('Auth data cleared');
  }
}