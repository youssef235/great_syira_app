import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/provider_api_service.dart';
import '../../models/service_request.dart';
import '../../setup/socket_manager.dart';
import 'TaskCubit.dart';
import 'provider_driver_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';


class ProviderDriverCubit extends Cubit<ProviderDriverState> {
  final ProviderApiService apiService;
  final SocketManager socketManager;
  final String userType;

  ProviderDriverCubit({
    required this.apiService,
    required this.socketManager,
    required this.userType,
  }) : super(ProviderDriverLoading());

  Future<void> fetchServiceRequests() async {
    emit(ProviderDriverLoading());
    try {
      final requests = await apiService.getIncomingRequests();
      emit(ProviderDriverLoaded(requests));
    } catch (e) {
      emit(ProviderDriverError('فشل في تحميل الطلبات'));
    }
  }

  Future<void> acceptRequest(int requestId) async {
    try {
      await apiService.respondToRequest(requestId, accept: true);
      fetchServiceRequests(); // refresh
    } catch (e) {
      emit(ProviderDriverError('فشل في قبول الطلب'));
    }
  }

  void connectToSocket() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    if (token.isNotEmpty) {
      socketManager.connect(token); // بدون onMessage

      // ✅ الاستماع للـ stream
      socketManager.stream?.listen((event) async {
        final type = event['type'] as SocketMessageType;
        final data = event['data'] as Map<String, dynamic>;

        print("📡 بيانات من السوكيت: $data");

        if (type == SocketMessageType.newTask) {
          print("🆕 تم استقبال طلب جديد عبر WebSocket");

          // ✅ حدّث شاشة الطلبات الخاصة بمقدم الخدمة
          await fetchServiceRequests();

          // ✅ اختياري: إذا عندك TaskCubit، حدّثه أيضًا لعرض المهمة
          final taskCubit = GetIt.I<TaskCubit>();
          await taskCubit.fetchTasks();

          // ✅ يمكن إضافة إشعار أو Alert هنا
        }
      });
    }
  }
}
