abstract class ServiceRideState {}

class ServiceRideInitial extends ServiceRideState {}

class ServiceRideLoading extends ServiceRideState {}

class ServiceRideConflict extends ServiceRideState {}

class ServiceRideRequested extends ServiceRideState {
  final Map<String, dynamic> requestData;

  ServiceRideRequested(this.requestData);
}
class ServiceNearbyRidesLoaded extends ServiceRideState {
  final List<dynamic> rides;

  ServiceNearbyRidesLoaded(this.rides);
}
class ServiceRideMatched extends ServiceRideState {
  final dynamic response;

  ServiceRideMatched(this.response);
}

class ServiceRideResponded extends ServiceRideState {
  final bool accepted;

  ServiceRideResponded(this.accepted);
}

class ServiceRideError extends ServiceRideState {
  final String message;

  ServiceRideError(this.message);
}
