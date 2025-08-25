import 'package:ciaosyria/models/service_request.dart';
import 'dart:developer' as developer;

import 'ApiClient.dart';

class ProviderApiService {
  final ApiClient apiClient;

  ProviderApiService({required this.apiClient});

  Future<List<ServiceRequestModel>> getIncomingRequests() async {
    final response = await apiClient.request<List>(
      path: 'authentication/ride/requests/',
      method: 'GET',
      responseMapper: (data) => data as List,
    );

    return response.map((json) => ServiceRequestModel.fromJson(json)).toList();
  }

  Future<void> respondToRequest(int requestId, {required bool accept}) async {
    await apiClient.request(
      path: 'authentication/ride/respond/',
      method: 'POST',
      data: {
        'request_id': requestId,
        'status': accept ? 'accepted' : 'rejected',
      },
    );
  }

  Future<Map<String, dynamic>> fetchProviderDetails(int serviceId, {required String providerName}) async {
    // URL-encode the providerName to handle special characters
    final encodedProviderName = Uri.encodeQueryComponent(providerName);
    final query = providerName.isNotEmpty ? '?provider_name=$encodedProviderName&service_id=$serviceId' : '?service_id=$serviceId';
    try {
      final response = await apiClient.request<List<dynamic>>(
        path: '/authentication/providers/$query',
        method: 'GET',
        responseMapper: (data) => data as List<dynamic>,
      );
      developer.log('Provider API response: $response', name: 'ProviderApiService');
      if (response.isNotEmpty && response[0].containsKey('user')) {
        return response[0]['user'] as Map<String, dynamic>;
      }
      return {};
    } catch (e, stackTrace) {
      developer.log('Error fetching provider details: $e', name: 'ProviderApiService', error: e, stackTrace: stackTrace);
      return {};
    }
  }
}