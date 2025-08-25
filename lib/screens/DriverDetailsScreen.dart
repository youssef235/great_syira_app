import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/CustomAppBar.dart';

class DriverDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> driverData;

  const DriverDetailsScreen({Key? key, required this.driverData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'تفاصيل السائق',
        actions: [],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة السائق
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(60.r),
                  child: driverData['image'] != null && driverData['image'].isNotEmpty
                      ? Image.network(
                    driverData['image'],
                    width: 120.w,
                    height: 120.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(Icons.person, size: 120.sp, color: Colors.grey),
                  )
                      : Icon(Icons.person, size: 120.sp, color: Colors.grey),
                ),
              ),
              SizedBox(height: 16.h),
              // تفاصيل السائق
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'معلومات السائق',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _buildInfoRow(
                        icon: Icons.person_outline,
                        label: 'الاسم',
                        value: driverData['name'] ?? 'غير متوفر',
                      ),
                      SizedBox(height: 8.h),
                      _buildInfoRow(
                        icon: Icons.badge,
                        label: 'معرف السائق',
                        value: driverData['id']?.toString() ?? 'غير متوفر',
                      ),
                      SizedBox(height: 8.h),
                      _buildInfoRow(
                        icon: Icons.phone,
                        label: 'رقم الهاتف',
                        value: driverData['phone'] ?? 'غير متوفر',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              // تفاصيل السيارة
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'معلومات السيارة',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _buildInfoRow(
                        icon: Icons.directions_car,
                        label: 'نوع السيارة',
                        value: driverData['car_type'] ?? 'غير متوفر',
                      ),
                      SizedBox(height: 8.h),
                      _buildInfoRow(
                        icon: Icons.confirmation_number,
                        label: 'رقم اللوحة',
                        value: driverData['car_plate'] ?? 'غير متوفر',
                      ),
                      SizedBox(height: 8.h),
                      _buildInfoRow(
                        icon: Icons.color_lens,
                        label: 'لون السيارة',
                        value: driverData['car_color'] ?? 'غير متوفر',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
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