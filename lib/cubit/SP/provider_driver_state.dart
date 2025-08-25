import '../../models/service_request.dart';

abstract class ProviderDriverState {}

class ProviderDriverInitial extends ProviderDriverState {}

class ProviderDriverLoading extends ProviderDriverState {}

class ProviderDriverLoaded extends ProviderDriverState {
  final List<ServiceRequestModel> requests;
  ProviderDriverLoaded(this.requests);
}

class ProviderDriverError extends ProviderDriverState {
  final String message;
  ProviderDriverError(this.message);
}
