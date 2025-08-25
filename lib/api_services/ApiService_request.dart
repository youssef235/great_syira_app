import 'package:dio/dio.dart';
import '../models/ProviderModel.dart';
import '../models/TaskModel.dart';
import 'ApiClient.dart';

class ApiService {
  final ApiClient _apiClient;

  ApiService(this._apiClient);

  Future<List<ProviderModel>> getNearbyProviders({
    required double latitude,
    required double longitude,
    int? serviceId,
  }) async {
    final query = {
      'lat': latitude.toString(),
      'lng': longitude.toString(),
    };

    if (serviceId != null) {
      query['service_id'] = serviceId.toString();
    }

    final response = await _apiClient.request(
      path: 'authentication/providers/',
      method: 'GET',
      queryParameters: query,
      responseMapper: (data) {
        if (data is List) {
          return data
              .map((item) => ProviderModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return <ProviderModel>[];
      },
    );

    return response;
  }

  Future<List<Map<String, dynamic>>> getServices() async {
    final response = await _apiClient.request<List<dynamic>>(
      path: 'authentication/services/',
      method: 'GET',
    );
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<TaskModel>> getRideRequests() async {
    return await _apiClient.request(
      path: 'authentication/ride/requests/',
      method: 'GET',
      responseMapper: (data) {
        if (data is List) {
          return data.map((e) => TaskModel.fromJson(e)).toList();
        }
        return [];
      },
    );
  }

  Future<List<Map<String, dynamic>>> getCarTypes() async {
    final response = await _apiClient.request<List<dynamic>>(
      path: 'authentication/names-of-cars/',
      method: 'GET',
    );
    return List<Map<String, dynamic>>.from(response);
  }
}