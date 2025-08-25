import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import '../../Features/ride_history/cubit/ride_history_cubit.dart';
import '../../Features/ride_history/cubit/ride_history_state.dart';
import '../../Features/ride_history/models/ride_history_model.dart';
import '../../api_services/ApiClient.dart';
import '../../models/TaskModel.dart';
import '../../setup/setup.dart';
import 'TaskState.dart';

class TaskCubit extends Cubit<TaskState> {
  final ApiClient apiClient;
  final Logger _logger = Logger();

  TaskCubit({required this.apiClient}) : super(TaskInitial());

  Future<void> updateRideStatus({
    required int rideId,
    required String status,
    required String token,
  }) async {
    try {
      final response = await apiClient.request(
        path: 'authentication/update-ride/',
        method: 'POST',
        data: {'status': status, 'ride_id': rideId},
        customHeaders: {'Authorization': 'Token $token'},
      );

      _logger.i('🚗 تم تحديث حالة الرحلة $rideId إلى $status');

      if (status == 'finished') {
        double totalPrice = response['price']?.toDouble() ?? 0.0;
        final tasks = await _fetchTasks();
        emit(TaskRideFinished(rideId, totalPrice, tasks));
      } else {
        await fetchTasks();
      }
    } catch (e) {
      _logger.e('❌ فشل تحديث حالة الرحلة $rideId: $e');
      emit(TaskError('فشل تحديث الحالة: $e'));
    }
  }

  Future<List<TaskModel>> _fetchTasks() async {
    final response = await apiClient.request(
      path: 'authentication/provider/nearby-rides/',
      method: 'GET',
    );
    return (response['rides'] as List? ?? [])
        .map((item) => TaskModel.fromJson(item))
        .toList();
  }

  Future<TaskModel?> fetchLastInRideFromHistory() async {
    try {
      await getIt<RideHistoryCubit>().fetchRideHistory(status: 'all');
      final state = getIt<RideHistoryCubit>().state;

      if (state is RideHistoryLoaded) {
        final activeRide = state.rides.firstWhere(
              (r) => r.inRide,
          orElse: () => const Ride(
            id: 0,
            clientName: '',
            providerName: '',
            serviceName: '',
            status: '',
            createdAt: '',
            totalPrice: 0.0,
            rideType: '',
            inRide: false,
          ),
        );

        if (activeRide.inRide) {
          _logger.i('🚗 تم العثور على رحلة نشطة: ${activeRide.id}');
          return TaskModel(
            id: activeRide.id,
            clientId: 0,
            clientName: activeRide.clientName,
            pickupLat: 0.0,
            pickupLng: 0.0,
            dropLat: 0.0,
            dropLng: 0.0,
            serviceId: 0,
            distance: 0.0,
            status: activeRide.status,
          );
        }
      }
      _logger.w('⚠️ لم يتم العثور على رحلة نشطة في السجل');
      return null;
    } catch (e) {
      _logger.e('❌ خطأ أثناء جلب الرحلة النشطة: $e');
      return null;
    }
  }

  Future<void> fetchTasks() async {
    emit(TaskLoading());
    try {
      _logger.i('🚀 بدء جلب المهام القريبة من /authentication/provider/nearby-rides/');
      final response = await apiClient.request(
        path: 'authentication/provider/nearby-rides/',
        method: 'GET',
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw TimeoutException('طلب /authentication/provider/nearby-rides/ استغرق وقتًا طويلاً');
      });

      final tasks = (response['rides'] as List? ?? [])
          .map((item) => TaskModel.fromJson(item))
          .toList();
      _logger.i('📋 تم جلب ${tasks.length} مهمة من nearby-rides: $tasks');

      final rideHistoryCubit = getIt<RideHistoryCubit>();
      final currentState = rideHistoryCubit.state;
      _logger.i('📋 الحالة الحالية لـ RideHistoryCubit: $currentState');

      if (currentState is RideHistoryLoaded) {
        _logger.i('📜 تم العثور على حالة RideHistoryLoaded موجودة مسبقًا: ${currentState.rides.length} رحلة');
        final activeRides = currentState.rides
            .where((r) => r.status == 'accepted' || r.status == 'arriving')
            .toList();
        _logger.i('🚗 الرحلات النشطة: ${activeRides.length} رحلة: $activeRides');

        for (var activeRide in activeRides) {
          final taskFromHistory = TaskModel(
            id: activeRide.id,
            clientId: 0,
            clientName: activeRide.clientName,
            pickupLat: 0.0,
            pickupLng: 0.0,
            dropLat: 0.0,
            dropLng: 0.0,
            serviceId: 0,
            distance: 0.0,
            status: activeRide.status,
          );

          final exists = tasks.any((t) => t.id == taskFromHistory.id);
          if (!exists) {
            tasks.add(taskFromHistory);
            _logger.i('✅ تمت إضافة الرحلة ${activeRide.id} إلى قائمة المهام');
          } else {
            _logger.w('⚠️ الرحلة ${activeRide.id} موجودة بالفعل في قائمة المهام');
          }
        }

        _logger.i('📋 إجمالي المهام بعد الإضافة: ${tasks.length}');
        emit(TaskLoaded(tasks));
        return;
      } else if (currentState is RideHistoryError) {
        _logger.e('❌ خطأ في الحالة الحالية لـ RideHistoryCubit: ${currentState.message}');
        emit(TaskError('فشل جلب سجل الرحلات: ${currentState.message}'));
        return;
      }

      final completer = Completer<void>();
      final subscription = rideHistoryCubit.stream.listen((state) {
        if (state is RideHistoryLoaded) {
          _logger.i('📜 تم جلب سجل الرحلات: ${state.rides.length} رحلة');
          final activeRides = state.rides
              .where((r) => r.status == 'accepted' || r.status == 'arriving')
              .toList();
          _logger.i('🚗 الرحلات النشطة: ${activeRides.length} رحلة: $activeRides');

          for (var activeRide in activeRides) {
            final taskFromHistory = TaskModel(
              id: activeRide.id,
              clientId: 0,
              clientName: activeRide.clientName,
              pickupLat: 0.0,
              pickupLng: 0.0,
              dropLat: 0.0,
              dropLng: 0.0,
              serviceId: 0,
              distance: 0.0,
              status: activeRide.status,
            );

            final exists = tasks.any((t) => t.id == taskFromHistory.id);
            if (!exists) {
              tasks.add(taskFromHistory);
              _logger.i('✅ تمت إضافة الرحلة ${activeRide.id} إلى قائمة المهام');
            } else {
              _logger.w('⚠️ الرحلة ${activeRide.id} موجودة بالفعل في قائمة المهام');
            }
          }

          _logger.i('📋 إجمالي المهام بعد الإضافة: ${tasks.length}');
          emit(TaskLoaded(tasks));
          completer.complete();
        } else if (state is RideHistoryError) {
          _logger.e('❌ خطأ في جلب سجل الرحلات: ${state.message}');
          emit(TaskError('فشل جلب سجل الرحلات: ${state.message}'));
          completer.complete();
        }
      });

      _logger.i('🚀 بدء جلب سجل الرحلات');
      await rideHistoryCubit.fetchRideHistory(status: 'all');

      await completer.future.timeout(const Duration(seconds: 20), onTimeout: () {
        _logger.e('❌ انتهت مهلة انتظار حالة RideHistoryCubit');
        emit(TaskError('انتهت مهلة جلب سجل الرحلات'));
        throw TimeoutException('انتهت مهلة انتظار حالة RideHistoryCubit');
      });
      await subscription.cancel();
      _logger.i('✅ تم إلغاء الاشتراك في RideHistoryCubit');
    } catch (e) {
      _logger.e('❌ خطأ أثناء جلب المهام: $e');
      emit(TaskError(e.toString()));
    }
  }
}