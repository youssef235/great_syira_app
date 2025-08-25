import 'package:logger/logger.dart';
import '../../../api_services/ApiClient.dart';
import '../models/ride_history_model.dart';

class RideHistoryService {
  final ApiClient _apiClient;
  final Logger _logger = Logger();

  RideHistoryService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<RideHistoryModel> fetchRideHistory({int page = 1, String status = 'all'}) async {
    try {
      final queryParameters = <String, String>{
        'page': page.toString(), // Convert page to String
      };
      if (status != 'all') {
        queryParameters['status'] = status;
      }

      final response = await _apiClient.request<Map<String, dynamic>>(
        path: 'authentication/rides/history/',
        method: 'GET',
        queryParameters: queryParameters,
        responseMapper: (data) => data,
        authenticated: true,
      );

      _logger.i('Ride history fetched successfully for page: $page, status: $status, response: $response');
      return RideHistoryModel.fromJson(response);
    } catch (e) {
      _logger.e('Failed to fetch ride history for status: $status', error: e);
      rethrow;
    }
  }
}