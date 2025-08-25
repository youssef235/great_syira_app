import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'ApiClient.dart';

class DriverApiService {
  final ApiClient _apiClient;
  final Logger _logger = Logger();

  DriverApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<void> addCar(Map<String, dynamic> carData) async {
    try {
      // Validate car data
      if (carData['make'] == null ||
          carData['model'] == null ||
          carData['year'] == null ||
          carData['license_plate'] == null) {
        throw ApiException(message: 'Missing required car fields');
      }
      if (carData['make'].toString().trim().isEmpty ||
          carData['model'].toString().trim().isEmpty ||
          carData['license_plate'].toString().trim().isEmpty) {
        throw ApiException(message: 'Car fields cannot be empty');
      }
      final year = int.tryParse(carData['year'].toString());
      if (year == null || year < 1900 || year > DateTime.now().year) {
        throw ApiException(message: 'Invalid car year');
      }

      final formData = {
        'make': carData['make'].toString().trim(),
        'model': carData['model'].toString().trim(),
        'year': year.toString(),
        'license_plate': carData['license_plate'].toString().trim(),
      };

      List<MapEntry<String, MultipartFile>> files = [];
      if (carData['car_document_path'] != null && carData['car_document_path'].toString().isNotEmpty) {
        final filePath = carData['car_document_path'] as String;
        files.add(MapEntry(
          'car_document',
          await MultipartFile.fromFile(
            filePath,
            filename: filePath.split('/').last,
          ),
        ));
      }

      _logger.d('Adding car with data: $formData');

      final response = await _apiClient.request(
        path: 'driver/driver-cars/',
        method: 'POST',
        formData: formData,
        files: files.isNotEmpty ? files : null,
        responseMapper: (data) => data,
      );

      _logger.i('Car added successfully: $response');
    } catch (e) {
      _logger.e('Failed to add car', error: e);
      throw ApiException(
        message: e is DioException
            ? e.response?.data['detail'] ?? e.message ?? 'Failed to add car'
            : e.toString(),
        statusCode: e is DioException ? e.response?.statusCode : null,
      );
    }
  }
}