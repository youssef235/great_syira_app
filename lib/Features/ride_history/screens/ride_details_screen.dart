import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../models/ride_history_model.dart';

class RideDetailsScreen extends StatelessWidget {
  final Ride ride;

  const RideDetailsScreen({Key? key, required this.ride}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateTime.parse(ride.createdAt);
    final formattedDate = DateFormat('yyyy-MM-dd – HH:mm').format(date.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل الطلب #${ride.id}'),
        backgroundColor: theme.primaryColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColor.withOpacity(0.1),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(Icons.person, 'العميل: ${ride.clientName}', theme),
                  SizedBox(height: 12.h),
                  _buildDetailRow(Icons.store, 'المزود: ${ride.providerName}', theme),
                  SizedBox(height: 12.h),
                  _buildDetailRow(Icons.work, 'الخدمة: ${ride.serviceName}', theme),
                  SizedBox(height: 12.h),
                  _buildDetailRow(Icons.calendar_today, 'التاريخ: $formattedDate', theme),
                  SizedBox(height: 12.h),
                  _buildDetailRow(Icons.monetization_on, 'السعر: ${ride.totalPrice.toStringAsFixed(2)} ج', theme),
                  if (ride.rating != null)
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: _buildDetailRow(Icons.star, 'التقييم: ${ride.rating!.toStringAsFixed(1)}', theme),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 22.sp, color: theme.primaryColor),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              color: theme.textTheme.bodyLarge!.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }



}