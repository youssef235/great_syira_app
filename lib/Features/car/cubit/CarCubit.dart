import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/CarModel.dart';
import '../services/CarApiService.dart';
import 'CarState.dart';
import 'dart:developer' as developer;
import 'dart:io';

class CarCubit extends Cubit<CarState> {
  final CarApiService carService;

  CarCubit(this.carService) : super(CarInitial());

  Future<void> loadCars() async {
    developer.log('Starting loadCars', name: 'CarCubit');
    emit(CarLoading());
    try {
      final cars = await carService.getCars();
      developer.log('Loaded ${cars.length} cars', name: 'CarCubit');
      emit(CarLoaded(cars));
    } catch (e, stackTrace) {
      developer.log('Error loading cars: $e', name: 'CarCubit', error: e, stackTrace: stackTrace);
      emit(CarError(e.toString()));
    }
  }

  Future<void> addCar(CarModel car, {File? image}) async {
    developer.log('Adding car', name: 'CarCubit');
    emit(CarLoading());
    try {
      // إرسال السيارة والصورة معاً في request واحد
      final createdCar = await carService.createCar(car, image: image);
      developer.log('Car added successfully with ID: ${createdCar.id}', name: 'CarCubit');

      // تحديث قائمة السيارات
      await loadCars();
    } catch (e, stackTrace) {
      developer.log('Error adding car: $e', name: 'CarCubit', error: e, stackTrace: stackTrace);
      emit(CarError('فشل في إضافة السيارة: $e'));
    }
  }
  Future<void> updateCar(int id, CarModel car) async {
    developer.log('Updating car ID: $id', name: 'CarCubit');
    emit(CarLoading());
    try {
      await carService.updateCar(id, car);
      await loadCars(); // Refresh list
      developer.log('Car updated successfully', name: 'CarCubit');
    } catch (e, stackTrace) {
      developer.log('Error updating car: $e', name: 'CarCubit', error: e, stackTrace: stackTrace);
      emit(CarError(e.toString()));
    }
  }

  Future<void> deleteCar(int id) async {
    developer.log('Deleting car ID: $id', name: 'CarCubit');
    emit(CarLoading());
    try {
      await carService.deleteCar(id);
      await loadCars(); // Refresh list
      developer.log('Car deleted successfully', name: 'CarCubit');
    } catch (e, stackTrace) {
      developer.log('Error deleting car: $e', name: 'CarCubit', error: e, stackTrace: stackTrace);
      emit(CarError(e.toString()));
    }
  }

  Future<void> fetchCarDetails(int carId) async {
    developer.log('Fetching car details for ID: $carId', name: 'CarCubit');
    emit(CarLoading());
    try {
      final carDetails = await carService.getCarDetails(carId);
      developer.log('Car details loaded successfully', name: 'CarCubit');
      emit(CarDetailsLoaded(carDetails));
    } catch (e, stackTrace) {
      developer.log('Error fetching car details: $e', name: 'CarCubit', error: e, stackTrace: stackTrace);
      emit(CarError(e.toString()));
    }
  }
}