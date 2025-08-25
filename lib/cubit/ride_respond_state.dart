abstract class RideRespondState {}

class RideRespondInitial extends RideRespondState {}

class RideRespondLoading extends RideRespondState {}

class RideRespondSuccess extends RideRespondState {}

class RideRespondError extends RideRespondState {
  final String error;
  RideRespondError(this.error);
}
