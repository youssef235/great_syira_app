import 'ApiClient.dart';

class ServiceRequestApiService {
  final ApiClient apiClient;

  ServiceRequestApiService({required this.apiClient});

  Future<Map<String, dynamic>> bookService({
    required double lat,
    required double lng,
    double? dropLat,
    double? dropLng,
    required int serviceId,
    required String token,
    String rideType = 'two_way',
    String? couponCode,
    int? nameOfCarId, // Optional car type ID
  }) async {
    try {
      return await apiClient.request(
        path: 'authentication/book-ride/',
        method: 'POST',
        authenticated: false,
        customHeaders: {'Authorization': 'Token $token'},
        data: {
          'lat': lat,
          'lng': lng,
          'service_id': serviceId,
          'ride_type': rideType,
          if (dropLat != null && dropLng != null) ...{
            'drop_lat': dropLat,
            'drop_lng': dropLng,
          },
          if (couponCode != null && couponCode.isNotEmpty) 'coupon_code': couponCode,
          if (nameOfCarId != null) 'name_of_car_id': nameOfCarId,
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}