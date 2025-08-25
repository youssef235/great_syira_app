import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../cubit/auth/AuthCubit.dart';
import '../../../../cubit/auth/AuthState.dart';
import '../../../../setup/app.dart';
import '../../../../setup/socket_listener_service.dart';
import '../widgets/splash_animated_circle.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  AuthState? _authState;

  @override
  void initState() {
    super.initState();
    // Check authentication status immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().checkAuthStatus();
    });
  }

  void _navigateAfterAnimation() {
    // Navigate based on the stored auth state
    if (_authState is AuthAuthenticated) {
      final state = _authState as AuthAuthenticated;
      setupWebSocket(state.token);
      if (state.userType == 'PR' || state.userType == 'DR') {
        Navigator.pushReplacementNamed(
          context,
          '/provider_driver_main',
          arguments: {
            'userType': state.userType,
            'serviceType': state.serviceType,
          },
        );
      } else {
        Navigator.pushReplacementNamed(context, '/main');
        SocketListenerService.init();
      }
    } else {
      Navigator.pushReplacementNamed(context, '/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // Store the auth state for use in _navigateAfterAnimation
        setState(() {
          _authState = state;
        });
      },
      child: Scaffold(
        body: SplashAnimatedCircle(
          onAnimationComplete: _navigateAfterAnimation,
        ),
      ),
    );
  }
}