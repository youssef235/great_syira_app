import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ciaosyria/setup/socket_manager.dart';
import 'package:ciaosyria/cubit/service_request/service_ride_cubit.dart';
import 'package:ciaosyria/screens/SP/ride_decision_screen.dart';

import 'app.dart';

class SocketListenerService {
  static StreamSubscription? _subscription;

  static void init() async {
    final prefs = await SharedPreferences.getInstance();
    final userType = prefs.getString('user_type') ?? '';
    Logger().i('💡 SocketListenerService initialized with userType: $userType');

    _subscription?.cancel();

    _subscription = SocketManager().stream?.listen((event) {
      final type = event['type'] as SocketMessageType?;
      final data = event['data'];
      Logger().i('💡 SocketListenerService received event: type=$type, data=$data');

      if (type == SocketMessageType.sendApply && (userType == 'SP' || userType == 'provider')) {
        Logger().i('💡 SocketListenerService handling sendApply');
        Future.microtask(() async {
          int attempts = 0;
          while (navigatorKey.currentContext == null && attempts < 5) {
            await Future.delayed(Duration(milliseconds: 100));
            attempts++;
            Logger().w('⚠️ Waiting for navigatorKey.currentContext, attempt: $attempts');
          }

          if (navigatorKey.currentContext != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              try {
                _showServiceRequestDialog(navigatorKey.currentContext!, data);
                Logger().i('💡 Service request dialog displayed successfully');
              } catch (e) {
                Logger().e('❌ Error showing service request dialog: $e');
              }
            });
          } else {
            Logger().e('❌ Failed to show service request dialog: navigatorKey.currentContext is null');
          }
        });
      }
    }, onError: (error) {
      Logger().e('❌ SocketListenerService stream error: $error');
    });
  }

  static void _showServiceRequestDialog(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: ClipRect(
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: 600.h,
            ),
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.directions_car,
                    color: Colors.blue,
                    size: 48.sp,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'طلب رحلة جديد',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'تفاصيل طلب الرحلة',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildInfoRow(
                    icon: Icons.person,
                    label: 'اسم العميل',
                    value: data['client_name'] ?? 'غير متوفر',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.phone,
                    label: 'رقم الهاتف',
                    value: data['client_phone'] ?? 'غير متوفر',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.directions,
                    label: 'المسافة',
                    value: '${(data['distance_km'] ?? 0).toStringAsFixed(2)} كم',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.timer,
                    label: 'المدة',
                    value: '${(data['duration_minutes'] ?? 0).toStringAsFixed(2)} دقيقة',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.monetization_on,
                    label: 'السعر الكلي',
                    value: '${(data['total_price'] ?? 0).toStringAsFixed(2)} ج',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.directions_car,
                    label: 'نوع الرحلة',
                    value: data['ride_type'] ?? 'غير متوفر',
                  ),
                  SizedBox(height: 8.h),
                  _buildInfoRow(
                    icon: Icons.message,
                    label: 'الرسالة',
                    value: data['message'] ?? 'غير متوفر',
                  ),
                  SizedBox(height: 20.h),
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 8.h,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Logger().i('💡 Accepting ride: rideId=${data['ride_id'] ?? 0}, clientId=${data['client_id'] ?? 0}');
                          Navigator.pop(ctx);
                          context.read<ServiceRideCubit>().respondToRide(
                            token: SocketManager().token ?? '',
                            clientId: data['client_id'] ?? 0,
                            status: true,
                            rideId: data['ride_id'] ?? 0,
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RideDecisionScreen(
                                rideId: data['ride_id'] ?? 0,
                                clientId: data['client_id'] ?? 0,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                          minimumSize: Size(100.w, 40.h),
                        ),
                        child: Text(
                          'قبول',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Logger().i('💡 Rejecting ride: rideId=${data['ride_id'] ?? 0}, clientId=${data['client_id'] ?? 0}');
                          Navigator.pop(ctx);
                          context.read<ServiceRideCubit>().respondToRide(
                            token: SocketManager().token ?? '',
                            clientId: data['client_id'] ?? 0,
                            status: false,
                            rideId: data['ride_id'] ?? 0,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                          minimumSize: Size(100.w, 40.h),
                        ),
                        child: Text(
                          'رفض',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Logger().i('💡 Closing dialog');
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                          minimumSize: Size(100.w, 40.h),
                        ),
                        child: Text(
                          'إغلاق',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void dispose() {
    Logger().i('💡 Disposing SocketListenerService');
    _subscription?.cancel();
    _subscription = null;
  }

  static Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: Colors.blueGrey),
        SizedBox(width: 8.w),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}