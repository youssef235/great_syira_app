import 'package:ciaosyria/cubit/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import '../../api_services/ApiClient.dart';
import '../../models/Profile.dart';
import 'dart:io';
import 'package:dio/dio.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ApiClient _apiClient;
  final Logger _logger;

  ProfileCubit({required ApiClient apiClient})
      : _apiClient = apiClient,
        _logger = Logger(),
        super(const ProfileInitial());

  Future<void> fetchProfile({int? userId}) async {
    emit(const ProfileLoading());

    try {
      final response = await _apiClient.request<Map<String, dynamic>>(
        path: userId != null
            ? 'authentication/profile/$userId/'
            : 'authentication/profile/',
        method: 'GET',
      );

      final profile = ProfileModel.fromJson(response);
      _logger.i('Profile fetched: ${profile.toString()}');
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      _logger.e('Error fetching profile', error: e);
      emit(ProfileError(message: 'فشل في تحميل الملف الشخصي: ${e.toString()}'));
    }
  }

  Future<void> updateProfile({
    required Map<String, dynamic> data,
    File? imageFile,
  }) async {
    emit(ProfileUpdating());
    _logger.i('Starting profile update...');

    try {
      FormData formData;

      // إذا كانت هناك صورة مرفقة
      if (imageFile != null) {
        // التحقق من وجود الملف
        if (!await imageFile.exists()) {
          throw Exception('ملف الصورة غير موجود');
        }

        _logger.i('Preparing to upload image: ${imageFile.path}');

        // إنشاء FormData مع الصورة
        formData = FormData.fromMap({
          ...data,
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        });
      } else {
        _logger.i('No image provided, sending data only');
        formData = FormData.fromMap(data);
      }

      final response = await _apiClient.request<Map<String, dynamic>>(
        path: '/authentication/profile/update/',
        method: 'PATCH',
        data: formData,
        responseMapper: (json) => json,
      );

      final updatedProfile = ProfileModel.fromJson(response);
      _logger.i('Profile updated successfully: ${updatedProfile.toString()}');

      emit(ProfileUpdated(profile: updatedProfile));

      // إعادة تحميل البيانات للتأكد من التحديث
      await fetchProfile();
    } catch (e) {
      _logger.e('Error updating profile', error: e, stackTrace: StackTrace.current);
      emit(ProfileError(message: 'فشل في تحديث الملف الشخصي: ${e.toString()}'));
    }
  }

  Future<void> updateOnlineStatus(bool onLine) async {
    try {
      final response = await _apiClient.request<Map<String, dynamic>>(
        path: 'authentication/provider/online-status/',
        method: 'PATCH',
        data: {'onLine': onLine},
      );

      final updatedProfile = ProfileModel.fromJson(response);
      _logger.i('Online status updated to: ${onLine ? 'Online' : 'Offline'}');
      await fetchProfile();
    } catch (e) {
      _logger.e('Error updating online status', error: e);
      emit(ProfileError(message: 'فشل في تحديث حالة الاتصال: ${e.toString()}'));
    }
  }
}