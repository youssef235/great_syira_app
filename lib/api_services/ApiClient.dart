import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ApiClient {
  final Dio _dio;
  final String baseUrl;
  final Logger _logger = Logger();

  ApiClient({required this.baseUrl})
      : _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final token = await _getToken();
          final requiresAuth = options.extra['authenticated'] ?? true;

          if (requiresAuth && token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Token $token';
            // تسجيل التوكن فقط عند الحاجة
            if (options.path.contains('authentication/profile/')) {
              _logger.d('Token added to profile request: $token');
            }
          } else {
            _logger.i('No auth token added for request: ${options.uri}');
          }

          options.headers['Content-Type'] ??= 'application/json';
          options.headers['Accept'] = 'application/json';

          // تسجيل تفاصيل الطلب فقط للملف الشخصي
          if (options.path.contains('authentication/profile/')) {
            _logger.i('Request: ${options.method} ${options.uri}\nHeaders: ${options.headers}\nData: ${options.data}');
          }
          return handler.next(options);
        } catch (e) {
          _logger.e('Error in request interceptor', error: e);
          return handler.reject(DioException(requestOptions: options, error: e));
        }
      },
      onResponse: (response, handler) {
        // تسجيل الاستجابة فقط للملف الشخصي
        if (response.requestOptions.path.contains('authentication/profile/')) {
          _logger.i('Profile Response: ${response.statusCode} ${response.statusMessage}');
        }
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        _logger.e('API Error: ${e.response?.statusCode} - ${e.message}\n${jsonEncode(e.response?.data ?? {})}');
        return handler.next(e);
      },
    ));
  }

  Future<String?> _getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      // تسجيل التوكن فقط عند الحاجة
      if (token != null) {
        _logger.d('Token retrieved: $token');
      }
      return token;
    } catch (e) {
      _logger.e('Error getting token: $e');
      return null;
    }
  }

  Future<T> request<T>({
    required String path,
    required String method,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Map<String, dynamic>? formData,
    List<MapEntry<String, MultipartFile>>? files,
    T Function(dynamic)? responseMapper,
    bool authenticated = true,
    Map<String, String>? customHeaders,
  }) async {
    try {
      final options = Options(
        method: method,
        extra: {'authenticated': authenticated},
        headers: customHeaders,
      );

      dynamic requestData;

      if (formData != null && files != null) {
        final form = FormData.fromMap(formData);
        form.files.addAll(files);
        requestData = form;
        options.headers = {
          ...?options.headers,
          'Content-Type': 'multipart/form-data',
        };
      } else if (data != null) {
        requestData = data is Map ? jsonEncode(data) : data;
        options.headers = {
          ...?options.headers,
          'Content-Type': 'application/json',
        };
      }

      final response = await _dio.request(
        path,
        options: options,
        queryParameters: queryParameters,
        data: requestData,
      );

      // تسجيل الاستجابة الكاملة فقط للملف الشخصي
      if (path.contains('authentication/profile/')) {
        _logger.i('Full Profile API Response: ${response.statusCode} - ${response.data}');
      }
      return responseMapper != null ? responseMapper(response.data) : response.data as T;
    } on DioException catch (e) {
      _logger.e('Request Failed: $path', error: e, stackTrace: e.stackTrace);
      throw ApiException.fromDioError(e);
    } catch (e) {
      _logger.e('Unexpected Error: $path', error: e);
      throw ApiException(message: 'Unexpected error occurred', statusCode: 500);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic responseData;

  ApiException({required this.message, this.statusCode, this.responseData});

  factory ApiException.fromDioError(DioException e) {
    try {
      if (e.response != null) {
        final data = e.response?.data;
        String message = 'API Error';

        if (data is Map<String, dynamic> && data['phone'] != null) {
          if (data['phone'].toString().contains('already exists')) {
            return ApiException(
              message: 'رقم الهاتف مسجل مسبقاً، قم بتجربة رقم آخر',
              statusCode: e.response?.statusCode,
              responseData: data,
            );
          }
        }

        if (data is Map<String, dynamic>) {
          message = data['phone'] ??
              data['detail'] ??
              data['message'] ??
              e.message ??
              'API Error';
        } else if (e.response?.statusCode == 502) {
          message = 'Server error: Unable to process request. Please try again later.';
        }

        return ApiException(
          message: message,
          statusCode: e.response?.statusCode,
          responseData: data,
        );
      }

      return ApiException(
        message: e.message ?? 'Network Error',
        statusCode: e.response?.statusCode,
      );
    } catch (ex) {
      return ApiException(message: 'Unknown error occurred');
    }
  }

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}