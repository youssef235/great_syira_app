import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

import '../../api_services/ApiService_request.dart';
import 'ServiceState.dart';

class ServiceRequestCubit extends Cubit<ServiceRequestState> {
  final ApiService apiService;
  final Logger _logger = Logger();

  ServiceRequestCubit(this.apiService) : super(ServiceRequestInitial());

  Future<void> fetchNearbyProviders({
    required double latitude,
    required double longitude,
    required int serviceId,
  }) async {
    try {
      emit(ServiceRequestLoading());
      _logger.i('Fetching nearby providers for service_id: $serviceId, lat: $latitude, lng: $longitude');
      final providers = await apiService.getNearbyProviders(
        latitude: latitude,
        longitude: longitude,
        serviceId: serviceId,
      );
      emit(ServiceRequestLoaded(providers: providers));
    } catch (e) {
      _logger.e('Error fetching nearby providers: $e');
      emit(ServiceRequestError(message: e.toString()));
    }
  }

  Future<void> fetchAllNearbyProviders(double latitude, double longitude) async {
    try {
      emit(ServiceRequestLoading());
      _logger.i('Fetching all nearby providers (all services) for lat: $latitude, lng: $longitude');

      final providers = await apiService.getNearbyProviders(
        latitude: latitude,
        longitude: longitude,
        serviceId: null, // هذا يدل على "كل الخدمات"
      );

      emit(ServiceRequestLoaded(providers: providers));
    } catch (e) {
      _logger.e('Error fetching all nearby providers: $e');
      emit(ServiceRequestError(message: e.toString()));
    }
  }


  Future<Position?> getCurrentLocation(int serviceId) async {
    try {
      emit(ServiceRequestLoading());
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(ServiceRequestError(message: 'Location services are disabled.'));
        return null;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(ServiceRequestError(message: 'Location permissions are denied.'));
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(ServiceRequestError(message: 'Location permissions are permanently denied.'));
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      // حفظ الموقع الحالي ثم إرجاعه
      return position;
    } catch (e) {
      emit(ServiceRequestError(message: 'Failed to get location: $e'));
      return null;
    }
  }
}