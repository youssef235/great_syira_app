import 'package:ciaosyria/cubit/ServiceListCubit/service_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import '../../api_services/ApiService_request.dart';


class ServiceListCubit extends Cubit<ServiceListState> {
  final ApiService apiService;
  final Logger _logger = Logger();

  ServiceListCubit({required this.apiService}) : super(ServiceListInitial());

  Future<void> fetchServices() async {
    emit(ServiceListLoading());
    try {
      final services = await apiService.getServices();
      emit(ServiceListLoaded(services: services));
    } catch (e) {
      _logger.e('Failed to fetch services: $e');
      emit(ServiceListError(message: e.toString()));
    }
  }
}
