import 'package:ciaosyria/cubit/profile/profile_cubit.dart';
import 'package:ciaosyria/screens/SP/ride_decision_screen.dart';
import 'package:ciaosyria/setup/app.dart';
import 'package:ciaosyria/setup/setup.dart';
import 'package:ciaosyria/setup/socket_manager.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'Features/car/cubit/CarCubit.dart';
import 'Features/online_store/cubit/StoreCubit.dart';
import 'api_services/ApiClient.dart';
import 'api_services/ApiService_request.dart';
import 'api_services/ServiceRequestApiService.dart';
import 'cubit/SP/TaskCubit.dart';
import 'cubit/SP/provider_driver_cubit.dart';
import 'cubit/Service/ServiceCubit.dart';
import 'cubit/ServiceListCubit/Service_List_cubit.dart';
import 'cubit/auth/AuthCubit.dart';
import 'cubit/localiza/locall_cubit.dart';
import 'cubit/localiza/locall_state.dart';
import 'cubit/service_request/service_ride_cubit.dart';
import 'features/ride_history/cubit/ride_history_cubit.dart';
import 'firebase_options.dart';
import 'firebase_services/NotificationService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await PushNotificationService().init();

  setupDependencies();

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<AuthCubit>()),
          BlocProvider(create: (_) => LocaleCubit()..loadLocale()),
          BlocProvider(create: (_) => getIt<ProfileCubit>()),
          BlocProvider(create: (_) => getIt<ServiceRequestCubit>()),
          BlocProvider(
            create: (_) => ServiceRideCubit(
              getIt<ServiceRequestApiService>(),
              getIt<SocketManager>(),
            ),
          ),
          BlocProvider(create: (_) => ServiceListCubit(apiService: getIt<ApiService>())),
          BlocProvider(create: (_) => getIt<ProviderDriverCubit>()),
          BlocProvider(create: (_) => TaskCubit(apiClient: getIt<ApiClient>())),
          BlocProvider(create: (_) => getIt<CarCubit>()),
          BlocProvider(create: (_) => getIt<ProductCubit>()),
          BlocProvider(create: (_) => getIt<RideHistoryCubit>()),
        ],
        child: const MyApp(),
      ),
    ),
  );

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("📩 إشعار FCM وصل: ${message.data}");

    if (message.data.containsKey('ride_id') && message.data.containsKey('client_id')) {
      final rideId = int.tryParse(message.data['ride_id'] ?? '');
      final clientId = int.tryParse(message.data['client_id'] ?? '');

      if (rideId != null && clientId != null) {
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => RideDecisionScreen(
              rideId: rideId,
              clientId: clientId,
            ),
          ),
        );
      }
    }
  });
}