import 'dart:async';
import 'package:ciaosyria/cubit/service_request/service_ride_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/ServiceRequestApiService.dart';
import '../../setup/socket_manager.dart';

class ServiceRideCubit extends Cubit<ServiceRideState> {
  final ServiceRequestApiService apiService;
  final SocketManager socketManager;
  final Logger _logger = Logger();
  Timer? _locationTimer;

  String _currentRideStatus = 'accepted'; // 👈 ضروري لتتبع الحالة

  ServiceRideCubit(this.apiService, this.socketManager) : super(ServiceRideInitial());

  void startLocationUpdates(String token) {
    // منع التكرار
    if (_locationTimer != null && _locationTimer!.isActive) return;

    _locationTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      // ✅ تحقق من حالة الرحلة قبل الإرسال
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

        _logger.i("📡 Location sent: $latLng");
      } catch (e) {
        _logger.e("❌ فشل تحديث الموقع: $e");
      }
    });
  }

  /// ✅ دالة تحديث حالة الرحلة وإيقاف التحديث إن لزم الأمر
  void handleRideStatusUpdate(String newStatus) {
    _logger.i('🔄 تم تحديث حالة الرحلة إلى: $newStatus');
    _currentRideStatus = newStatus;

    if (newStatus == 'finished' || newStatus == 'cancelled') {
      stopLocationUpdates();
    }
  }

  Future<void> respondToRide({
    required String token,
    required int clientId,
    required bool status,
    int? rideId,
  }) async {
    try {
      final response = await apiService.apiClient.request(
        path: 'authentication/ride/respond/',
        method: 'POST',
        customHeaders: {'Authorization': 'Token $token'},
        data: {
          'client_id': clientId,
          'accepted': status,
          'ride_id': rideId,
        },
      );

      _logger.i('🚗 تمت ${status ? "الموافقة" : "الرفض"} للرحلة $rideId: ${response.data}');

      if (status) {
        socketManager.sendMessage({
          'type': 'sendAcceptance',
          'data': {
            'ride_id': rideId,
            'accepted': status,
            'client_id': clientId,
          },
        });

        _logger.i('📤 أرسلت رسالة WebSocket: sendAcceptance للرحلة $rideId');
        startLocationUpdates(token);
      }
    } catch (e) {
      _logger.e('❌ فشل في إرسال ${status ? "الموافقة" : "الرفض"} للرحلة $rideId: $e');
      emit(ServiceRideError('حدث خطأ أثناء إرسال الرد.'));
    }
  }

  void stopLocationUpdates() {
    _locationTimer?.cancel();
    _logger.i("🛑 تم إيقاف بث الموقع");
  }
}
