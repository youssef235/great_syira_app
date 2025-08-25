import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../Features/Splash/presentation/view/splash_view.dart';
import '../Features/ride_history/screens/ride_history_screen.dart';
import '../models/TaskModel.dart';
import '../screens/PendingApprovalScreen.dart';
import '../screens/ProfileScreen.dart';
import '../screens/HomeScreen.dart';
import '../screens/MainScreen.dart';
import '../screens/OrderHistoryScreen.dart';
import '../screens/RideTrackingScreen.dart';
import '../screens/SP/TaskDetailsScreen.dart';
import '../screens/SP/provider_driver_dashboard_screen.dart';
import '../screens/ServiceRequestScreen.dart';
import '../screens/Settings.dart';
import '../screens/WalletScreen.dart';
import '../screens/auth/AuthScreen.dart';
import '../screens/auth/ForgotPasswordScreen.dart';
import '../screens/auth/LoginScreen.dart';
import '../screens/auth/OtpScreen.dart';
import '../screens/auth/ResetPasswordScreen.dart';
import '../screens/chat/ChatsScreen.dart';

class AppRoutes {
  static const String initialRoute = '/splash';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    print('onGenerateRoute called for route: ${settings.name}');
    print('Arguments: ${settings.arguments}');
    switch (settings.name) {
      case '/splash':
        print('Navigating to SplashView');
        return MaterialPageRoute(builder: (_) => const SplashView());
      case '/settings':
        print('Navigating to SettingsScreen');
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/auth':
        print('Navigating to AuthScreen');
        return MaterialPageRoute(builder: (_) => AuthScreen());
      case '/ride_history':
        return MaterialPageRoute(builder: (_) => const RideHistoryScreen());
      case '/login':
        print('Navigating to LoginScreen');
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/task-details':
        print('Navigating to details');
        return MaterialPageRoute(
          builder: (_) => TaskDetailsScreen(task: settings.arguments as TaskModel),
        );
      case '/tracking':
        final args = settings.arguments as Map<String, dynamic>?;
        print('🔍 Tracking route arguments: $args');
        final rideId = args?['ride_id'];
        final token = args?['token'];

        if (rideId == null || token == null || token.toString().isEmpty) {
          print('❌ Invalid tracking arguments: ride_id=$rideId, token=$token');
          return _errorRoute('بيانات التتبع ناقصة');
        }

        print('🔍 Building RideTrackingScreen with ride_id: $rideId, token: $token');
        return MaterialPageRoute(
          builder: (_) {
            print('🔍 Creating RideTrackingScreen instance');
            return RideTrackingScreen(
              rideId: int.parse(rideId.toString()),
              token: token,
            );
          },
          settings: settings,
        );
      case '/provider_driver_main':
        final args = settings.arguments as Map<String, dynamic>?;
        final userType = args?['userType'] ?? 'PR';
        final serviceType = args?['serviceType'] ?? '';
        return MaterialPageRoute(
          builder: (_) => ProviderDriverMainScreen(
            userType: userType,
            serviceType: serviceType,
          ),
        );
      case '/verify-otp':
        final args = settings.arguments as Map<String, dynamic>?;
        print('Navigating to OTPScreen with phone: ${args?['phone']}, userType: ${args?['userType']}, flow: ${args?['flow']}');
        if (args == null || args['phone'] == null || args['userType'] == null || args['flow'] == null) {
          print('Invalid OTP arguments');
          return _errorRoute('بيانات التحقق من OTP ناقصة');
        }
        return MaterialPageRoute(
          builder: (_) => OTPScreen(
            phone: args['phone'] as String,
            userType: args['userType'] as String, // تمرير userType
            flow: args['flow'] as AuthFlow,
          ),
        );
      case '/pending_approval':
        print('Navigating to PendingApprovalScreen');
        return MaterialPageRoute(builder: (_) => const PendingApprovalScreen());
      case '/forgot_password':
        print('Navigating to ForgotPasswordScreen');
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case '/reset_password':
        final args = settings.arguments as Map<String, dynamic>?;
        print('Navigating to ResetPasswordScreen with phone: ${args?['phone']}, otp: ${args?['otp']}');
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            phone: args?['phone'] ?? '',
            otp: args?['otp'] ?? '',
          ),
        );
      case '/main':
        print('Navigating to MainScreen');
        return MaterialPageRoute(builder: (_) => MainScreen());
      case '/home':
        print('Navigating to HomeScreen');
        return MaterialPageRoute(builder: (_) => HomeScreen());
      case '/service_request':
        final args = settings.arguments as Map<String, dynamic>?;
        print('Service request args: $args');
        if (args == null || args['serviceId'] == null || args['serviceName'] == null) {
          print('Invalid service arguments');
          return _errorRoute('Invalid service arguments');
        }
        print('Navigating to ServiceRequestScreen with serviceId: ${args['serviceId']}, serviceName: ${args['serviceName']}');
        return MaterialPageRoute(
          builder: (_) => ServiceRequestScreen(
            serviceId: args['serviceId'] as int,
            serviceName: args['serviceName'] as String,
          ),
        );
      case '/order_history':
        print('Navigating to OrderHistoryScreen');
        return MaterialPageRoute(builder: (_) => OrderHistoryScreen());
      case '/chats':
        print('Navigating to ChatsScreen');
        return MaterialPageRoute(builder: (_) => ChatsScreen());
      case '/wallet':
        print('Navigating to WalletScreen');
        return MaterialPageRoute(builder: (_) => WalletScreen());
      case '/profile':
        print('Navigating to ProfileScreen');
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        print('Route not found: ${settings.name}');
        return _errorRoute('Route not found');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    print('Error route triggered: $message');
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(message)),
      ),
    );
  }
}