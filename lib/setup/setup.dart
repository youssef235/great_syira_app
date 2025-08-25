import 'package:get_it/get_it.dart';
import '../Features/car/cubit/CarCubit.dart';
import '../Features/car/services/CarApiService.dart';
import '../Features/online_store/cubit/StoreCubit.dart';
import '../Features/online_store/services/StoreApiService.dart';
import '../Features/ride_history/cubit/ride_history_cubit.dart';
import '../Features/ride_history/services/ride_history_service.dart';
import '../api_services/ApiClient.dart';
import '../api_services/ApiService_request.dart';
import '../api_services/DriverApiService.dart';
import '../api_services/auth_api_services.dart';
import '../api_services/ServiceRequestApiService.dart';
import '../api_services/provider_api_service.dart';
import '../cubit/SP/TaskCubit.dart';
import '../cubit/SP/provider_driver_cubit.dart';
import '../cubit/Service/ServiceCubit.dart';
import '../cubit/ServiceListCubit/Service_List_cubit.dart';
import '../cubit/auth/AuthCubit.dart';
import '../cubit/profile/profile_cubit.dart';
import '../firebase_services/NotificationService.dart';
import '../setup/socket_manager.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // تسجيل ApiClient
  getIt.registerSingleton<ApiClient>(
    ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/'),
  );

  // تسجيل ApiService
  getIt.registerSingleton<ApiService>(
    ApiService(getIt<ApiClient>()),
  );

  // تسجيل CarApiService
  getIt.registerSingleton<CarApiService>(
    CarApiService(getIt<ApiClient>()),
  );

  // تسجيل ProductApiService
  getIt.registerSingleton<ProductApiService>(
    ProductApiService(getIt<ApiClient>()),
  );

  // تسجيل AuthApiService
  getIt.registerSingleton<AuthApiService>(
    AuthApiService(apiClient: getIt<ApiClient>()),
  );

  // تسجيل DriverApiService
  getIt.registerSingleton<DriverApiService>(
    DriverApiService(apiClient: getIt<ApiClient>()),
  );

  // تسجيل ServiceRequestApiService
  getIt.registerSingleton<ServiceRequestApiService>(
    ServiceRequestApiService(apiClient: getIt<ApiClient>()),
  );

  // تسجيل SocketManager
  getIt.registerSingleton<SocketManager>(SocketManager());

  // تسجيل PushNotificationService
  getIt.registerSingleton<PushNotificationService>(PushNotificationService());

  // تسجيل AuthCubit مع تمرير PushNotificationService
  getIt.registerFactory<AuthCubit>(() => AuthCubit(
    authService: getIt<AuthApiService>(),
    driverService: getIt<DriverApiService>(),
    notificationService: getIt<PushNotificationService>(),
  ));

  // تسجيل ServiceListCubit
  getIt.registerFactory<ServiceListCubit>(
        () => ServiceListCubit(apiService: getIt<ApiService>()),
  );

  // تسجيل RideHistoryService
  getIt.registerSingleton<RideHistoryService>(
    RideHistoryService(apiClient: getIt<ApiClient>()),
  );

  // تسجيل RideHistoryCubit
  getIt.registerFactory<RideHistoryCubit>(
        () => RideHistoryCubit(rideHistoryService: getIt<RideHistoryService>()),
  );

  // تسجيل ProfileCubit
  getIt.registerFactory<ProfileCubit>(
        () => ProfileCubit(apiClient: getIt<ApiClient>()),
  );

  // تسجيل CarCubit
  getIt.registerFactory<CarCubit>(
        () => CarCubit(getIt<CarApiService>()),
  );

  // تسجيل ProductCubit
  getIt.registerFactory<ProductCubit>(
        () => ProductCubit(getIt<ProductApiService>()),
  );

  // تسجيل ProviderApiService
  getIt.registerSingleton<ProviderApiService>(
    ProviderApiService(apiClient: getIt<ApiClient>()),
  );

  // تسجيل ProviderDriverCubit
  getIt.registerLazySingleton<ProviderDriverCubit>(() {
    final cubit = ProviderDriverCubit(
      apiService: getIt<ProviderApiService>(),
      socketManager: getIt<SocketManager>(),
      userType: 'PR',
    );
    cubit.connectToSocket();
    return cubit;
  });

  // تسجيل ServiceRequestCubit
  getIt.registerFactory<ServiceRequestCubit>(
        () => ServiceRequestCubit(getIt<ApiService>()),
  );

  // تسجيل TaskCubit
  getIt.registerFactory<TaskCubit>(
        () => TaskCubit(apiClient: getIt<ApiClient>()),
  );
}