import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/service_request/service_ride_cubit.dart';
import '../cubit/service_request/service_ride_state.dart';
import '../locallization/AppLocalizations.dart';
import '../setup/setup.dart';
import '../setup/socket_manager.dart';
import '../widgets/CustomAppBar.dart';
import 'RideTrackingScreen.dart';
import 'package:animate_do/animate_do.dart';

class WaitingApprovalScreen extends StatefulWidget {
  final int rideId;
  final String token;

  const WaitingApprovalScreen({
    Key? key,
    required this.rideId,
    required this.token,
  }) : super(key: key);

  @override
  _WaitingApprovalScreenState createState() => _WaitingApprovalScreenState();
}

class _WaitingApprovalScreenState extends State<WaitingApprovalScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _listenToSocketEvents();
  }

  void _listenToSocketEvents() {
    getIt<SocketManager>().stream?.listen((data) {
      if (data['type'] == SocketMessageType.sendAcceptance &&
          data['data']['ride_id'] == widget.rideId &&
          data['data']['accepted'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RideTrackingScreen(
              rideId: widget.rideId,
              token: widget.token,
            ),
          ),
        );
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal')),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _cancelRide() async {
    setState(() => _isLoading = true);
    try {
      await context.read<ServiceRideCubit>().cancelRide(widget.token);
      _showSnackBar('تم إلغاء الطلب بنجاح ✅');
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('فشل إلغاء الطلب: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: CustomAppBar(
        title: 'انتظار الموافقة',
        actions: [],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: BlocListener<ServiceRideCubit, ServiceRideState>(
          listener: (context, state) {
            if (state is ServiceRideError) {
              _showSnackBar(state.message);
            }
          },
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZoomIn(
                      child:  Image.asset(
                   "assets/imgs/loading.gif"
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeIn(
                      child: Text(
                        'جاري انتظار الموافقة',
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeIn(
                      delay: const Duration(milliseconds: 300),
                      child: Text(
                        'يرجى الانتظار بينما يتم البحث عن سائق لرحلتك',
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ZoomIn(
                      delay: const Duration(milliseconds: 600),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _cancelRide,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        )
                            : const Text(
                          'إلغاء الطلب',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
