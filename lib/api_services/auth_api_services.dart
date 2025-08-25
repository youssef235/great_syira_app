import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'ApiClient.dart';

class AuthApiService {
  final ApiClient _apiClient;
  final Logger _logger = Logger();

  Future<String> fileToBase64(String filePath) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  AuthApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<Map<String, dynamic>> register({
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
    try {
      if (fullName.trim().isEmpty || phone.trim().isEmpty || password.trim().isEmpty) {
        throw ApiException(message: 'Required fields cannot be empty');
      }
      if (userType == 'PR' && (serviceId == null || serviceId.trim().isEmpty)) {
        throw ApiException(message: 'Service ID is required for Provider');
      }

      final formattedPhone = _formatPhoneNumber(phone);
      if (formattedPhone.length < 12) {
        throw ApiException(message: 'Phone number is too short');
      }

      final requestData = {
        'name': fullName.trim(),
        'phone': formattedPhone,
        'password': '[HIDDEN]',
        'role': userType,
        'email': email?.trim(),
        'service_ids': serviceId != null ? '[${serviceId}]' : null,
        'image': imagePath,
        'documents': documentsPath,
        'additional_data': additionalData,
        'location': location,
      };
      _logger.i('Registration Request Data: $requestData');

      final formFields = <String, dynamic>{
        'name': fullName.trim(),
        'phone': formattedPhone,
        'password': password.trim(),
        'role': userType,
        if (email != null && email.isNotEmpty) 'email': email.trim(),
        if (location != null && location.isNotEmpty) 'location': location,
        if (userType == 'PR') 'service_ids': '[${serviceId ?? '5'}]',
      };

      final files = <MapEntry<String, MultipartFile>>[];

      if (imagePath != null && imagePath.isNotEmpty) {
        files.add(MapEntry(
          'image',
          await MultipartFile.fromFile(imagePath, filename: imagePath.split('/').last),
        ));
      }

      if (userType == 'PR' && additionalData != null) {
        final driverProfile = additionalData['driver_profile'] as Map<String, dynamic>?;
        final car = additionalData['car'] as Map<String, dynamic>?;

        // Only process driverProfile and car for serviceId == '5' (drivers)
        if (serviceId == '5') {
          if (driverProfile == null || driverProfile['license'] == null) {
            throw ApiException(message: 'Driver license is required');
          }
          if (car == null) {
            throw ApiException(message: 'Car data is required');
          }

          final requiredCarFields = ['type', 'model', 'number', 'color', 'uploaded_images'];
          for (final field in requiredCarFields) {
            if (car[field] == null || (car[field] is String && (car[field] as String).isEmpty)) {
              throw ApiException(message: 'Car $field is required');
            }
          }

          if (driverProfile['license'] != null) {
            formFields['driver_profile.license'] = driverProfile['license'].toString().trim();
          }

          if (car['type'] != null) formFields['car.type'] = car['type'].toString().trim();
          if (car['model'] != null) formFields['car.model'] = car['model'].toString().trim();
          if (car['number'] != null) formFields['car.number'] = car['number'].toString().trim();
          if (car['color'] != null) formFields['car.color'] = car['color'].toString().trim();

          if (car['uploaded_images'] != null) {
            final uploadedImages = car['uploaded_images'] as List;
            for (var i = 0; i < uploadedImages.length; i++) {
              final imagePath = uploadedImages[i];
              if (imagePath != null && imagePath.toString().isNotEmpty) {
                files.add(MapEntry(
                  'car.uploaded_images',
                  await MultipartFile.fromFile(imagePath, filename: imagePath.split('/').last),
                ));
              }
            }
          }

          if (additionalData['name_of_car_id'] != null) {
            formFields['name_of_car_id'] = additionalData['name_of_car_id'].toString();
          }
        } else {

          if (driverProfile != null && driverProfile['documents'] != null) {
            final documents = driverProfile['documents'] as List;
            for (var i = 0; i < documents.length; i++) {
              final docPath = documents[i];
              if (docPath != null && docPath.toString().isNotEmpty) {
                files.add(MapEntry(
                  'documents', // Use a generic field name for documents
                  await MultipartFile.fromFile(docPath, filename: docPath.split('/').last),
                ));
              }
            }
          }
        }
      }
      _logger.i('Final Form Data: $formFields');
      if (files.isNotEmpty) {
        _logger.i('Files to upload: ${files.map((e) => e.key).toList()}');
      }

      final response = await _apiClient.request(
        path: 'authentication/register/',
        method: 'POST',
        formData: formFields,
        files: files.isNotEmpty ? files : null,
        responseMapper: (data) => data,
        authenticated: false,
      );

      _logger.i('Registration response: $response');
      return response;
    } catch (e) {
      _logger.e('Registration failed', error: e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOTP(String phone, String otp, {String? userType}) async {
    try {
      if (otp.trim().length != 6 || !RegExp(r'^\d{6}$').hasMatch(otp)) {
        throw ApiException(message: 'Invalid OTP format');
      }

      final formattedPhone = _formatPhoneNumber(phone);

      final response = await _apiClient.request<Map<String, dynamic>>(
        path: 'authentication/verify-otp/',
        method: 'POST',
        data: {
          'phone': formattedPhone,
          'otp': otp.trim(),
        },
        responseMapper: (data) => data,
        authenticated: false,
      );

      if ((response.isEmpty || response['token'] == null) && (userType == 'DR' || userType == 'PR')) {
        _logger.i('OTP verified, but account is pending approval for phone: $formattedPhone');
        return {'status': 'pending'};
      }

      if (response.isEmpty || response['token'] == null) {
        throw ApiException(message: 'Invalid or expired OTP. Please request a new one.');
      }

      _logger.i('OTP verification successful for phone: $formattedPhone');
      return {
        'token': response['token'],
        'user_id': response['user_id'],
        'user_type': response['user_type'],
      };
    } catch (e) {
      _logger.e('OTP verification failed for phone: $phone', error: e);
      rethrow;
    }
  }

  Future<void> sendOTP(String phone) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);

      await _apiClient.request(
        path: 'authentication/send-otp/',
        method: 'POST',
        data: {'phone': formattedPhone},
        authenticated: false,
      );

      _logger.i('OTP sent successfully to phone: $formattedPhone');
    } catch (e) {
      _logger.e('Failed to send OTP to phone: $phone', error: e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(
      String phone,
      String password, {
        String? registrationId,
        String? deviceType,
      }) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);

      final response = await _apiClient.request<Map<String, dynamic>>(
        path: 'authentication/login/',
        method: 'POST',
        data: {
          'phone': formattedPhone,
          'password': password.trim(),
          'registration_id': registrationId ?? '',
          'device_type': deviceType ?? '',
        },
        responseMapper: (data) => data,
        authenticated: false,
      );

      if (response.isEmpty || response['token'] == null) {
        throw ApiException(message: 'Invalid response from server: missing token');
      }

      _logger.i('Login successful for phone: $formattedPhone');
      return {'token': response['token']};
    } catch (e) {
      _logger.e('Login failed for phone: $phone', error: e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.request<Map<String, dynamic>>(
        path: 'authentication/profile/',
        method: 'GET',
        responseMapper: (data) => data,
      );
      _logger.i('User profile loaded: $response');
      return response;
    } catch (e) {
      _logger.e('Failed to load profile', error: e);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.request(
        path: 'authentication/logout/',
        method: 'POST',
      );
      _logger.i('Logout successful');
    } catch (e) {
      _logger.e('Logout failed', error: e);
      rethrow;
    }
  }

  String _formatPhoneNumber(String phone) {
    String formatted = phone.trim();
    if (!formatted.startsWith('+')) {
      formatted = '+20${formatted.replaceAll(RegExp(r'^0'), '')}';
    }
    return formatted;
  }

  Future<void> resetPassword({
    required String phone,
    required String password,
    required String confirmPassword,
    required String otp,
  }) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);

      await _apiClient.request(
        path: 'authentication/reset-password/',
        method: 'POST',
        data: {
          'phone': formattedPhone,
          'password': password.trim(),
          'confirm_password': confirmPassword.trim(),
          'otp': otp.trim(),
        },
        responseMapper: (data) => data,
        authenticated: true,
      );

      _logger.i('Password reset successful for phone: $formattedPhone');
    } catch (e) {
      _logger.e('Password reset failed for phone: $phone', error: e);
      rethrow;
    }
  }

  ApiClient get api => _apiClient;
}