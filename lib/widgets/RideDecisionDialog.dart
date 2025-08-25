import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../cubit/SP/TaskCubit.dart';
import '../../cubit/service_request/service_ride_cubit.dart';
import '../../setup/socket_manager.dart';

class RideDecisionDialog extends StatelessWidget {
  final Map<String, dynamic> clientData;
  final Logger logger = Logger();

   RideDecisionDialog({
    Key? key,
    required this.clientData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: 0.9.sw),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Text(
                'طلب رحلة جديدة',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Client Info
            Row(
              children: [
                CircleAvatar(
                  radius: 30.r,
                  backgroundImage: clientData['client_image'] != null
                      ? NetworkImage('https://yourdomain.com${clientData['client_image']}')
                      : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clientData['client_name'] ?? 'عميل',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      clientData['client_phone'] ?? 'لا يوجد رقم',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Ride Details
            _buildDetailRow(
              icon: Icons.location_on,
              title: 'موقع الالتقاط',
              value: '${clientData['lat']?.toStringAsFixed(6) ?? 'غير متوفر'}, ${clientData['lng']?.toStringAsFixed(6) ?? 'غير متوفر'}',
            ),
            SizedBox(height: 8.h),

            _buildDetailRow(
              icon: Icons.flag,
              title: 'موقع الوصول',
              value: '${clientData['drop_lat']?.toStringAsFixed(6) ?? 'غير متوفر'}, ${clientData['drop_lng']?.toStringAsFixed(6) ?? 'غير متوفر'}',
            ),
            SizedBox(height: 8.h),

            _buildDetailRow(
              icon: Icons.directions_car,
              title: 'نوع الرحلة',
              value: _translateRideType(clientData['ride_type']),
            ),
            SizedBox(height: 8.h),

            _buildDetailRow(
              icon: Icons.attach_money,
              title: 'السعر',
              value: '${clientData['total_price']?.toStringAsFixed(2) ?? '0.00'} ج',
            ),
            SizedBox(height: 8.h),

            _buildDetailRow(
              icon: Icons.directions,
              title: 'المسافة',
              value: '${clientData['distance_km']?.toStringAsFixed(2) ?? '0.00'} كم',
            ),
            SizedBox(height: 8.h),

            _buildDetailRow(
              icon: Icons.timer,
              title: 'المدة',
              value: '${clientData['duration_minutes']?.toStringAsFixed(2) ?? '0.00'} دقائق',
            ),
            SizedBox(height: 20.h),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleReject(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade100,
                      foregroundColor: Colors.red.shade900,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text('رفض', style: TextStyle(fontSize: 16.sp)),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleAccept(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade100,
                      foregroundColor: Colors.green.shade900,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text('قبول', style: TextStyle(fontSize: 16.sp)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20.sp, color: Colors.blueGrey),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleAccept(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        logger.e('❌ لم يتم العثور على رمز المصادقة');
        return;
      }

      logger.i('🚀 قبول الرحلة من العميل ${clientData['client_id']}');

      // إرسال قبول الرحلة عبر SocketManager
      SocketManager().sendMessage({
        "type": "accept_ride",
        "ride_id": clientData['client_id'],
        "status": "accepted",
      });

      // تحديث حالة الرحلة عبر TaskCubit
      await context.read<TaskCubit>().fetchTasks();

      // بدء تحديث الموقع إذا لزم الأمر
      context.read<ServiceRideCubit>().startLocationUpdates(token);

      Navigator.of(context).pop(true); // إغلاق الدايلوج مع إرجاع true للقبول

    } catch (e) {
      logger.e('❌ خطأ في قبول الرحلة: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء قبول الرحلة: $e')),
      );
    }
  }

  Future<void> _handleReject(BuildContext context) async {
    try {
      logger.i('🚫 رفض الرحلة من العميل ${clientData['client_id']}');

      // إرسال رفض الرحلة عبر SocketManager
      SocketManager().sendMessage({
        "type": "reject_ride",
        "ride_id": clientData['client_id'],
        "status": "rejected",
      });

      // تحديث قائمة المهام
      await context.read<TaskCubit>().fetchTasks();

      Navigator.of(context).pop(false); // إغلاق الدايلوج مع إرجاع false للرفض

    } catch (e) {
      logger.e('❌ خطأ في رفض الرحلة: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء رفض الرحلة: $e')),
      );
    }
  }

  String _translateRideType(String? type) {
    switch (type) {
      case 'one_way':
        return 'ذهاب فقط';
      case 'two_way':
        return 'ذهاب وعودة';
      case 'hourly':
        return 'ساعتين';
      default:
        return type ?? 'غير محدد';
    }
  }
}