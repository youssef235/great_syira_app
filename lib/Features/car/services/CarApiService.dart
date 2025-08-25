import 'dart:io';

import '../../../api_services/ApiClient.dart';
import '../models/CarModel.dart';
import 'package:dio/dio.dart';

class CarApiService {
  final ApiClient apiClient;

  CarApiService(this.apiClient);

  Future<List<CarModel>> getCars() async {
    return await apiClient.request<List<CarModel>>(
      path: '/authentication/cars/',
      method: 'GET',
      responseMapper: (data) =>
          (data as List).map((json) => CarModel.fromJson(json)).toList(),
    );
  }

  Future<CarModel> createCar(CarModel car, {File? image}) async {
    // إعداد البيانات الأساسية
    final data = car.toJson();

    // إذا كان هناك صورة، نضيفها كـ MultipartFile
    if (image != null) {
      return await apiClient.request<CarModel>(
        path: '/authentication/cars/',
        method: 'POST',
        formData: data, // استخدام formData بدلاً من data
        files: [
          MapEntry(
            'image', // اسم الحقل الذي يتوقعه الخادم
            await MultipartFile.fromFile(
                image.path,
                filename: image.path.split('/').last
            ),
          ),
        ],
        responseMapper: (data) => CarModel.fromJson(data),
      );
    } else {
      // إذا لم تكن هناك صورة، نرسل البيانات بشكل عادي
      return await apiClient.request<CarModel>(
        path: '/authentication/cars/',
        method: 'POST',
        data: data,
        responseMapper: (data) => CarModel.fromJson(data),
      );
    }
  }

  Future<CarModel> updateCar(int id, CarModel car) async {
    return await apiClient.request<CarModel>(
      path: '/authentication/cars/$id/',
      method: 'PATCH',
      data: car.toJson(),
      responseMapper: (data) => CarModel.fromJson(data),
    );
  }

  Future<void> deleteCar(int id) async {
    await apiClient.request(
      path: '/authentication/cars/$id/',
      method: 'DELETE',
    );
  }

  Future<CarModel> getCarDetails(int carId) async {
    return await apiClient.request<CarModel>(
      path: '/authentication/cars/$carId/',
      method: 'GET',
      responseMapper: (data) => CarModel.fromJson(data),
    );
  }

  Future<void> uploadCarImage(int carId, File image) async {
    try {
      await apiClient.request(
        path: '/authentication/cars/$carId/upload-image/',
        method: 'POST',
        formData: {},
        files: [
          MapEntry(
            'image', // تأكد من أن هذا هو اسم الحقل المتوقع في API
            await MultipartFile.fromFile(image.path, filename: image.path.split('/').last),
          ),
        ],
        authenticated: true,
      );
    } catch (e) {
      throw Exception('فشل رفع الصورة: $e');
    }
  }
}