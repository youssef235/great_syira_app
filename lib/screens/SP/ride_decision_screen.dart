import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../cubit/ride_respond_cubit.dart' show ServiceRideCubit;
import '../../cubit/service_request/service_ride_state.dart';

class RideDecisionScreen extends StatefulWidget {
  final int rideId;
  final int clientId;

  const RideDecisionScreen({
    Key? key,
    required this.rideId,
    required this.clientId,
  }) : super(key: key);

  @override
  State<RideDecisionScreen> createState() => _RideDecisionScreenState();
}

class _RideDecisionScreenState extends State<RideDecisionScreen> {
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _token = prefs.getString('token'); // تأكد أنك تحفظه بهذا الاسم
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلب حجز جديد')),
      body: BlocConsumer<ServiceRideCubit, ServiceRideState>(
        listener: (context, state) {
          if (state is ServiceRideError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('خطأ: ${state.message}')),
            );
          } else if (state is ServiceRideInitial) {
            Navigator.pop(context); // الرجوع بعد إنهاء الطلب
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم إرسال الرد بنجاح')),
            );
          }
        },
        builder: (context, state) {
          if (_token == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ServiceRideLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('هل ترغب في قبول هذا الطلب؟ (ID: ${widget.rideId})'),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    context.read<ServiceRideCubit>().respondToRide(
                      token: _token!,
                      clientId: widget.clientId,
                      status: true,
                      rideId: widget.rideId,
                    );
                  },
                  child: const Text('قبول'),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () {
                    context.read<ServiceRideCubit>().respondToRide(
                      token: _token!,
                      clientId: widget.clientId,
                      status: false,
                      rideId: widget.rideId,
                    );
                  },
                  child: const Text('رفض'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
