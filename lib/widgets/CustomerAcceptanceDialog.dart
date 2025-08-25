// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:logger/logger.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../models/TaskModel.dart';
// import '../screens/RideTrackingScreen.dart';
// import '../setup/app.dart';
// import '../setup/socket_manager.dart';
//
// class CustomerAcceptanceDialog extends StatelessWidget {
//   final Map<String, dynamic> providerData;
//   final Map<String, dynamic> priceInfo;
//
//   const CustomerAcceptanceDialog({
//     Key? key,
//     required this.providerData,
//     required this.priceInfo,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20.r),
//       ),
//       elevation: 0,
//       backgroundColor: Colors.transparent,
//       child: Container(
//         width: double.infinity,
//         constraints: BoxConstraints(maxWidth: 0.9.sw),
//         padding: EdgeInsets.all(20.w),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(20.r),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 10,
//               offset: const Offset(0, 5),
//             ),
//           ],
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 Icons.check_circle,
//                 color: Colors.green,
//                 size: 60.sp,
//               ),
//               SizedBox(height: 16.h),
//
//               ElevatedButton(
//                   onPressed: () async {
//                     try {
//                       Logger().i('🚀 Second "تتبع الرحلة" button pressed');
//                       Logger().i('💡 Full providerData: $providerData');
//                       Logger().i('💡 Full priceInfo: $priceInfo');
//
//                       // جلب التوكن
//                       final prefs = await SharedPreferences.getInstance();
//                       final token = prefs.getString('token') ?? SocketManager().token ?? '';
//                       Logger().i('💡 Token retrieved: $token');
//
//                       // التحقق من البيانات الأساسية
//                       if (providerData['ride_id'] == null || token.isEmpty) {
//                         Logger().e('❌ Failed to navigate: ride_id=${providerData['ride_id']}, token=$token');
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('بيانات غير كاملة لتتبع الرحلة')),
//                         );
//                         return;
//                       }
//
//                       // التحقق من الإحداثيات
//                       final pickupLat = providerData['pickup_lat'] is num ? providerData['pickup_lat'].toDouble() : null;
//                       final pickupLng = providerData['pickup_lng'] is num ? providerData['pickup_lng'].toDouble() : null;
//                       final dropLat = priceInfo['drop_lat'] is num ? priceInfo['drop_lat'].toDouble() : null;
//                       final dropLng = priceInfo['drop_lng'] is num ? priceInfo['drop_lng'].toDouble() : null;
//
//                       Logger().i('💡 Verifying coordinates: pickup_lat=$pickupLat, pickup_lng=$pickupLng, drop_lat=$dropLat, drop_lng=$dropLng');
//                       if (pickupLat == null || pickupLng == null || dropLat == null || dropLng == null) {
//                         Logger().e('❌ Invalid coordinates: pickup_lat=$pickupLat, pickup_lng=$pickupLng, drop_lat=$dropLat, drop_lng=$dropLng');
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('إحداثيات غير صالحة')),
//                         );
//                         return;
//                       }
//
//                       // تحويل ride_id إلى int
//                       final rideId = providerData['ride_id'] is int
//                           ? providerData['ride_id']
//                           : int.tryParse(providerData['ride_id'].toString()) ?? 0;
//                       if (rideId == 0) {
//                         Logger().e('❌ Invalid ride_id: ${providerData['ride_id']}');
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('معرف الرحلة غير صالح')),
//                         );
//                         return;
//                       }
//
//                       // إنشاء TaskModel
//                       final task = TaskModel(
//                         id: rideId,
//                         clientId: providerData['client_id'] ?? 0,
//                         clientName: providerData['client_name'] ?? '',
//                         pickupLat: pickupLat,
//                         pickupLng: pickupLng,
//                         dropLat: dropLat,
//                         dropLng: dropLng,
//                         serviceId: providerData['service_id'] ?? 0,
//                         distance: (providerData['distance_km'] ?? 0.0).toDouble(),
//                         status: providerData['status'] ?? 'pending',
//                       );
//                       Logger().i('💡 TaskModel created: $task');
//
//                       // إغلاق الدايلوج
//                       Logger().i('💡 Closing CustomerAcceptanceDialog');
//                       Navigator.of(context).pop();
//
//                       // التحقق من navigatorKey
//                       Logger().i('💡 Checking navigatorKey availability: ${navigatorKey.currentState != null}');
//                       if (navigatorKey.currentState == null) {
//                         Logger().e('❌ navigatorKey.currentState is null');
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('خطأ: لا يمكن التنقل بسبب عدم توفر Navigator')),
//                         );
//                         return;
//                       }
//
//                       // التنقل باستخدام navigatorKey
//                       WidgetsBinding.instance.addPostFrameCallback((_) async {
//                         await Future.delayed(Duration(milliseconds: 100));
//                         try {
//                           navigatorKey.currentState!.pushNamed(
//                             '/tracking',
//                             arguments: {
//                               'ride_id': rideId,
//                               'token': token,
//                               'task': task,
//                             },
//                           );
//                           Logger().i('💡 Successfully navigated to /tracking route with ride_id: $rideId, token: $token');
//                         } catch (e, stackTrace) {
//                           Logger().e('❌ Error during navigation to /tracking: $e\n$stackTrace');
//                           if (navigatorKey.currentContext != null) {
//                             ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
//                               SnackBar(content: Text('حدث خطأ أثناء التنقل: $e')),
//                             );
//                           }
//                         }
//                       });
//                     } catch (e, stackTrace) {
//                       Logger().e('❌ Error during navigation setup: $e\n$stackTrace');
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('حدث خطأ أثناء التنقل: $e')),
//                       );
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(vertical: 12.h),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                   ),
//                   child: Text('تتبع الرحلة'),
//                 ),
//
//               SizedBox(height: 8.h),
//               Text(
//                 'تم قبول طلبك!',
//                 style: TextStyle(
//                   fontSize: 22.sp,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'سائقك في الطريق إليك',
//                 style: TextStyle(
//                   fontSize: 16.sp,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//               SizedBox(height: 24.h),
//
//               // Driver Info
//               Row(
//                 children: [
//                   SizedBox(width: 12.w),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         providerData['provider_name'] ?? 'السائق',
//                         style: TextStyle(
//                           fontSize: 18.sp,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 4.h),
//                       Text(
//                         providerData['provider_phone'] ?? 'لا يوجد رقم',
//                         style: TextStyle(
//                           fontSize: 14.sp,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               SizedBox(height: 24.h),
//
//               // Ride Details
//               _buildDetailRow(
//                 icon: Icons.directions_car,
//                 title: 'مركبة',
//                 value: 'سيارة خاصة',
//               ),
//               SizedBox(height: 12.h),
//               _buildDetailRow(
//                 icon: Icons.star,
//                 title: 'التقييم',
//                 value: providerData['avarage_rating']?.toStringAsFixed(1) ?? 'جديد',
//               ),
//               SizedBox(height: 12.h),
//               _buildDetailRow(
//                 icon: Icons.credit_card,
//                 title: 'طريقة الدفع',
//                 value: 'نقدي',
//               ),
//               SizedBox(height: 24.h),
//
//               // Price Breakdown
//               Text(
//                 'تفاصيل السعر',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 12.h),
//               _buildPriceRow('السعر الأساسي', priceInfo['base_fare']),
//               _buildPriceRow('سعر الكيلومتر', priceInfo['price_per_km']),
//               _buildPriceRow('سعر الدقيقة', priceInfo['price_per_minute']),
//               _buildPriceRow('رسوم الخدمة', priceInfo['service_fee']),
//               Divider(height: 24.h),
//               _buildPriceRow(
//                 'المجموع',
//                 priceInfo['total_price'],
//                 isTotal: true,
//               ),
//               SizedBox(height: 24.h),
//
//               // Action Buttons
//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         // اتصل بالسائق
//                         // يمكنك استخدام package:url_launcher
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade50,
//                         foregroundColor: Colors.blue.shade800,
//                         padding: EdgeInsets.symmetric(vertical: 12.h),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12.r),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.phone, size: 20.sp),
//                           SizedBox(width: 8.w),
//                           Text('اتصال'),
//                         ],
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 12.w),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pop(context);
//                         // انتقل إلى شاشة تتبع الرحلة
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         foregroundColor: Colors.white,
//                         padding: EdgeInsets.symmetric(vertical: 12.h),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12.r),
//                         ),
//                       ),
//                       child: Text('تتبع الرحلة'),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow({
//     required IconData icon,
//     required String title,
//     required String value,
//   }) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4.h),
//       child: Row(
//         children: [
//           Icon(icon, size: 20.sp, color: Colors.blueGrey),
//           SizedBox(width: 12.w),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 15.sp,
//               color: Colors.grey.shade600,
//             ),
//           ),
//           Spacer(),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 15.sp,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPriceRow(String label, dynamic value, {bool isTotal = false}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4.h),
//       child: Row(
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 15.sp,
//               color: Colors.grey.shade600,
//             ),
//           ),
//           Spacer(),
//           Text(
//             '${value?.toStringAsFixed(2) ?? '0.00'} ج',
//             style: TextStyle(
//               fontSize: 15.sp,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//               color: isTotal ? Colors.green : Colors.black,
//             ),
//           ),
//
//
//         ],
//       ),
//     );
//   }
// }