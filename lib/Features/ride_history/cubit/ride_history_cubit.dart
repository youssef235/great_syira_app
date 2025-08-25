import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import '../models/ride_history_model.dart';
import '../services/ride_history_service.dart';
import 'ride_history_state.dart';

class RideHistoryCubit extends Cubit<RideHistoryState> {
  final RideHistoryService _rideHistoryService;
  final Logger _logger = Logger();
  int _currentPage = 1;
  bool _hasMore = true;
  List<Ride> _allRides = [];
  String _currentStatus = 'all';

  RideHistoryCubit({required RideHistoryService rideHistoryService})
      : _rideHistoryService = rideHistoryService,
        super(RideHistoryInitial());

  Future<void> fetchRideHistory({bool loadMore = false, String status = 'all'}) async {
    if (state is RideHistoryLoading && !loadMore) {
      _logger.w('⚠️ جلب سجل الرحلات قيد التنفيذ بالفعل، يتم تجاهل الطلب');
      return;
    }
    if (!_hasMore && loadMore) {
      _logger.w('⚠️ لا توجد المزيد من الرحلات للجلب');
      return;
    }

    try {
      if (!loadMore || status != _currentStatus) {
        _logger.i('🚀 إعادة تعيين سجل الرحلات للجلب الأولي، الحالة: $status');
        emit(RideHistoryLoading());
        _currentPage = 1;
        _allRides.clear();
        _currentStatus = status;
      }

      _logger.i('🐛 جلب سجل الرحلات للصفحة: $_currentPage، الحالة: $status');
      final rideHistory = await _rideHistoryService.fetchRideHistory(page: _currentPage, status: status);

      _logger.i('💡 تم جلب سجل الرحلات بنجاح: ${rideHistory.results.length} رحلة، next: ${rideHistory.next}');
      _allRides.addAll(rideHistory.results);
      _hasMore = rideHistory.next != null;

      emit(RideHistoryLoaded(
        rides: _allRides,
        statistics: rideHistory.statistics,
        hasMore: _hasMore,
      ));

      _logger.i('✅ تم إصدار RideHistoryLoaded مع ${_allRides.length} رحلة');

      if (loadMore) {
        _currentPage++;
      }
    } catch (e) {
      _logger.e('❌ خطأ أثناء جلب سجل الرحلات للحالة: $status', error: e);
      emit(RideHistoryError(message: e.toString()));
    }
  }
}