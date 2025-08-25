import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'ApiClient.dart';

class UserApiService {
  final ApiClient _apiClient;
  final Logger _logger = Logger();

  UserApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<Map<String, dynamic>> getUserDetails(String userId) async {
    try {
      final response = await _apiClient.request(
        path: 'users/$userId/',
        method: 'GET',
        responseMapper: (data) => data,
      );
      return {
        'name': response['full_name'] ?? 'Unknown',
        'imageUrl': response['image_url'] ?? '',
        'profession': response['service_type'] ?? '',
      };
    } catch (e) {
      _logger.e('Failed to fetch user details for userId: $userId', error: e);
      rethrow;
    }
  }
}