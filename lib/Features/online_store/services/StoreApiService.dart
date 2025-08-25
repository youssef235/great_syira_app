import 'dart:io';

import 'package:dio/dio.dart';

import '../../../api_services/ApiClient.dart';
import '../models/StoreProductModel.dart';

class ProductApiService {
  final ApiClient apiClient;

  ProductApiService(this.apiClient);

  Future<List<ProductModel>> getProducts() async {
    return await apiClient.request<List<ProductModel>>(
      path: '/authentication/products/',
      method: 'GET',
      responseMapper: (data) =>
          (data as List).map((json) => ProductModel.fromJson(json)).toList(),
    );
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    return await apiClient.request<ProductModel>(
      path: '/authentication/products/',
      method: 'POST',
      data: product.toJson(),
      responseMapper: (data) => ProductModel.fromJson(data),
    );
  }

  Future<ProductModel> updateProduct(int id, ProductModel product) async {
    return await apiClient.request<ProductModel>(
      path: '/authentication/products/$id/',
      method: 'PATCH',
      data: product.toJson(),
      responseMapper: (data) => ProductModel.fromJson(data),
    );
  }

  Future<void> deleteProduct(int id) async {
    await apiClient.request(
      path: '/authentication/products/$id/',
      method: 'DELETE',
    );
  }

  Future<ProductModel> getProductDetails(int productId) async {
    return await apiClient.request<ProductModel>(
      path: '/authentication/products/$productId/',
      method: 'GET',
      responseMapper: (data) => ProductModel.fromJson(data),
    );
  }

  Future<void> uploadProductImage(int productId, File image) async {
    try {
      await apiClient.request(
        path: '/authentication/products/$productId/upload-image/',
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