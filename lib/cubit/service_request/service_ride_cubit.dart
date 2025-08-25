import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/ServiceRequestApiService.dart';
import '../../cubit/SP/TaskCubit.dart';
import '../../models/TaskModel.dart';
import '../../setup/setup.dart';
import '../../setup/socket_manager.dart';
import '../SP/TaskState.dart';
import 'service_ride_state.dart';

class ServiceRideCubit extends Cubit<ServiceRideState> {
  final ServiceRequestApiService apiService;
  final SocketManager socketManager;
  final Logger _logger = Logger();
  Timer? _locationTimer;

  String _currentRideStatus = 'accepted';

  ServiceRideCubit(this.apiService, this.socketManager) : super(ServiceRideInitial());

  Future<void> requestRide({
    required double lat,
    required double lng,
    double? dropLat,
    double? dropLng,
    String rideType = 'two_way',
    required int serviceId,
    required String token,
    String? couponCode,
    int? nameOfCarId,
  }) async {
    try {
      emit(ServiceRideLoading());

      final result = await apiService.bookService(
        lat: lat,
        lng: lng,
        dropLat: dropLat,
        dropLng: dropLng,
        serviceId: serviceId,
        token: token,
        rideType: rideType,
        couponCode: couponCode,
        nameOfCarId: nameOfCarId,
      );

      _logger.i('🔁 جاري إرسال طلب لخدمة: $serviceId');
      emit(ServiceRideRequested(result));
    } catch (e) {
      _logger.e('❌ Unexpected error: $e');

      if (e is ApiException && (e.statusCode == 400 || e.statusCode == 404)) {
        final data = e.responseData;
        final message = data?['error']?.toString() ?? '';
        if (message.contains('already have an active')) {
          emit(ServiceRideConflict());
          return;
        } else if (message.contains('No nearby providers')) {
          emit(ServiceRideError('لا يوجد مقدمو خدمة بالقرب منك حاليًا'));
          return;
        } else {
          emit(ServiceRideError(message.isNotEmpty ? message : 'خطأ غير متوقع'));
          return;
        }
      }

      emit(ServiceRideError('حدث خطأ غير متوقع: $e'));
    }
  }

  void startLocationUpdates(String token) {
    _locationTimer?.cancel();

    _locationTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_currentRideStatus == 'finished' || _currentRideStatus == 'cancelled') {
        _logger.i('🛑 تم إيقاف إرسال اللوكيشن بسبب انتهاء الرحلة.');
        stopLocationUpdates();
        return;
      }

      try {
        final position = await Geolocator.getCurrentPosition();
        final latLng = "${position.latitude},${position.longitude}";
        final heading = position.heading;

        await apiService.apiClient.request(
          path: 'authentication/provider/update-location/',
          method: 'POST',
          customHeaders: {'Authorization': 'Token $token'},
          data: {"location": latLng, "heading": heading},
        );

        socketManager.sendMessage({
          "type": "location_update",
          "location": latLng,
          "heading": heading,
        });

        _logger.i('📡 Sending location update: $latLng');
      } catch (e) {
        _logger.e('❌ Failed to send location update: $e');
      }
    });
  }

  void stopLocationUpdates() {
    _locationTimer?.cancel();
    _logger.i('🛑 تم إيقاف تحديث الموقع');
  }

  void handleRideStatusUpdate(String newStatus) {
    _logger.i('🔄 تم تحديث حالة الرحلة إلى: $newStatus');
    _currentRideStatus = newStatus;

    if (newStatus == 'finished' || newStatus == 'cancelled') {
      stopLocationUpdates();
    }
  }

  Future<void> checkNearbyRides(String token) async {
    try {
      emit(ServiceRideLoading());

      final response = await apiService.apiClient.request(
        path: 'authentication/provider/nearby-rides/',
        method: 'GET',
        authenticated: false,
        customHeaders: {'Authorization': 'Token $token'},
      );

      if (response != null && response['rides'] != null) {
        final rides = response['rides'];
        _logger.i('✅ وجدت ${rides.length} رحلة قريبة');
        emit(ServiceNearbyRidesLoaded(rides));
      } else {
        emit(ServiceRideInitial());
      }
    } catch (e) {
      _logger.e('❌ فشل تحميل الرحلات القريبة: $e');
      emit(ServiceRideError('حدث خطأ أثناء التحقق من الرحلات.'));
    }
  }

  Future<void> respondToRide({
    required String token,
    required int clientId,
    required bool status,
    int? rideId,
  }) async {
    _logger.i('🚀 بدء عملية respondToRide للرحلة $rideId مع الحالة: $status');
    try {
      final response = await apiService.apiClient.request(
        path: 'authentication/ride/respond/',
        method: 'POST',
        authenticated: false,
        customHeaders: {'Authorization': 'Token $token'},
        data: {
          'client_id': clientId,
          'accepted': status,
          'ride_id': rideId,
        },
      );

      if (status) {
        final task = TaskModel(
          id: rideId!,
          clientId: clientId,
          clientName: response.data['client_name'] ?? '',
          pickupLat: response.data['pickup_lat']?.toDouble() ?? 0.0,
          pickupLng: response.data['pickup_lng']?.toDouble() ?? 0.0,
          dropLat: response.data['drop_lat']?.toDouble() ?? 0.0,
          dropLng: response.data['drop_lng']?.toDouble() ?? 0.0,
          serviceId: response.data['service_id'] ?? 0,
          distance: response.data['distance']?.toDouble() ?? 0.0,
          status: 'accepted',
        );

        final taskCubit = getIt<TaskCubit>();
        final currentState = taskCubit.state;
        if (currentState is TaskLoaded) {
          final updatedTasks = List<TaskModel>.from(currentState.tasks)..add(task);
          taskCubit.emit(TaskLoaded(updatedTasks));
        } else {
          taskCubit.emit(TaskLoaded([task]));
        }

        socketManager.sendMessage({
          'type': 'sendAcceptance',
          'data': {
            'ride_id': rideId,
            'accepted': status,
            'client_id': clientId,
          },
        });

        final position = await Geolocator.getCurrentPosition();
        final latLng = "${position.latitude},${position.longitude}";
        final heading = position.heading;

        socketManager.sendMessage({
          "type": "location_update",
          "location": latLng,
          "heading": heading,
        });

        await taskCubit.fetchTasks();
        startLocationUpdates(token);
      }
    } catch (e) {
      _logger.e('❌ فشل في إرسال ${status ? "الموافقة" : "الرفض"} للرحلة $rideId: $e');
      emit(ServiceRideError('حدث خطأ أثناء إرسال الرد: $e'));
    }
  }

  Future<Map<String, dynamic>> trackRide(String rideId, String token) async {
    try {
      final response = await apiService.apiClient.request(
        path: 'authentication/ride/track/?ride_id=$rideId',
        method: 'GET',
        authenticated: false,
        customHeaders: {'Authorization': 'Token $token'},
      );
      return response;
    } catch (e) {
      _logger.e('Track ride error: $e');
      rethrow;
    }
  }

  Future<void> cancelRide(String token) async {
    try {
      emit(ServiceRideLoading());
      await apiService.apiClient.request(
        path: '/authentication/cancel-ride/',
        method: 'POST',
        authenticated: false,
        customHeaders: {'Authorization': 'Token $token'},
      );
      stopLocationUpdates();
      emit(ServiceRideInitial());
    } catch (e) {
      _logger.e('Cancel ride error: $e');
      rethrow;
    }
  }
}