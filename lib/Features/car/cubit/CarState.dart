import '../models/CarModel.dart';

abstract class CarState {}

class CarInitial extends CarState {}

class CarLoading extends CarState {}

class CarLoaded extends CarState {
  final List<CarModel> cars;

  CarLoaded(this.cars);
}

class CarDetailsLoaded extends CarState {
  final CarModel carDetails;

  CarDetailsLoaded(this.carDetails);
}

class CarError extends CarState {
  final String message;

  CarError(this.message);
}