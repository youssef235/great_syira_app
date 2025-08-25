import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/ride_history_model.dart';

class RideHistoryStatistics extends StatelessWidget {
  final Statistics statistics;

  const RideHistoryStatistics({Key? key, required this.statistics}) : super(key: key);

  @override
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      color: Colors.grey.shade50,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, size: 24.sp, color: Colors.orange.shade700),
                SizedBox(width: 8.w),
                Text(
                  'إحصائيات الطلبات',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('إجمالي الطلبات', statistics.totalRides.toString(), theme, Colors.orange.shade700),
                _buildStatCard('الطلبات المكتملة', statistics.completedRides.toString(), theme, Colors.orange.shade600),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('الإجمالي', '${statistics.totalAmount.toStringAsFixed(2)} ج', theme, Colors.brown.shade400),
                _buildStatCard('نسبة الإكمال', '${statistics.completionRate.toStringAsFixed(2)}%', theme, Colors.brown.shade300),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildStatCard(String title, String value, ThemeData theme, Color accentColor) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accentColor.withOpacity(0.1),
              accentColor.withOpacity(0.3),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.2),
              blurRadius: 6.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                color: theme.textTheme.bodyMedium!.color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }}
