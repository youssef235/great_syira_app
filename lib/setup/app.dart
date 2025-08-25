import 'package:ciaosyria/setup/setup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Features/car/cubit/CarCubit.dart';
import '../Features/online_store/cubit/StoreCubit.dart';
import '../Features/ride_history/cubit/ride_history_cubit.dart';
import '../api_services/ApiClient.dart';
import '../api_services/ApiService_request.dart';
import '../api_services/ServiceRequestApiService.dart';
import '../cubit/SP/TaskCubit.dart';
import '../cubit/SP/provider_driver_cubit.dart';
import '../cubit/Service/ServiceCubit.dart' show ServiceRequestCubit;
import '../cubit/ServiceListCubit/Service_List_cubit.dart';
import '../cubit/auth/AuthCubit.dart';
import '../cubit/auth/AuthState.dart';
import '../cubit/chat/chat_cubit.dart';
import '../cubit/localiza/locall_cubit.dart';
import '../cubit/localiza/locall_state.dart';
import '../cubit/profile/profile_cubit.dart';
import '../cubit/ride_respond_cubit.dart';
import '../firebase_services/FirebaseChatServices.dart';
import '../locallization/AppLocalizations.dart';
import '../locallization/KurdishMaterialLocalizations.dart';
import '../models/TaskModel.dart';
import '../screens/chat/ChatDetailScreen.dart';
import '../screens/SP/ride_decision_screen.dart';
import 'app_theme.dart';
import 'app_routes.dart';
import 'socket_manager.dart';
import 'package:device_preview/device_preview.dart';

final GlobalKey<_MyAppState> myAppKey = GlobalKey();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final SocketManager socketManager = SocketManager();

Future<void> _submitRating(int rideId, int rating, BuildContext context) async {
  final logger = Logger();
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    if (token.isEmpty) {
      logger.e('❌ No auth token found for rating submission');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('لم يتم العثور على رمز المصادقة')),
      );
      return;
    }

    final apiClient = getIt<ApiClient>();
    await apiClient.request(
      path: '/authentication/rides/$rideId/rate/',
      method: 'POST',
      data: {'rating': rating},
      authenticated: true,
    );
    logger.i('💡 Rating submitted successfully: rideId=$rideId, rating=$rating');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إرسال التقييم بنجاح')),
    );
  } catch (e) {
    logger.e('❌ Error submitting rating: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('فشل إرسال التقييم: $e')),
    );
  }
}

void _showRatingDialog(BuildContext context, int rideId) {
  int selectedRating = 0; // القيمة الافتراضية للتقييم
  Logger().i('💡 Showing rating dialog for rideId: $rideId');

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: StatefulBuilder(
        builder: (context, setState) => Container(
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 60.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  'قيّم الرحلة',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'معرف الرحلة: $rideId',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'كيف كانت تجربتك؟',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.black54,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final rating = index + 1;
                    return IconButton(
                      onPressed: () {
                        setState(() {
                          selectedRating = rating;
                        });
                      },
                      icon: Icon(
                        selectedRating >= rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 36.sp,
                      ),
                      padding: EdgeInsets.zero, // إزالة الحشو الزائد
                      constraints: BoxConstraints(), // إزالة القيود الزائدة
                    );
                  }),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: selectedRating == 0
                            ? null
                            : () async {
                          await _submitRating(rideId, selectedRating, ctx);
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          minimumSize: Size(double.infinity, 50.h),
                        ),
                        child: Text(
                          'إرسال التقييم',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.black87,
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          minimumSize: Size(double.infinity, 50.h),
                        ),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(fontSize: 16.sp),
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
void _showStatusChangeDialog(BuildContext context, String status, int rideId, {String? message, double? totalPrice}) {
  Logger().i('💡 Showing status change dialog: status=$status, rideId=$rideId, message=$message, totalPrice=$totalPrice');

  String displayMessage;
  IconData icon;
  Color iconColor;

  switch (status) {
    case 'starting':
      displayMessage = 'بدأت الرحلة الآن! يرجى الاستعداد.';
      icon = Icons.directions_car;
      iconColor = Colors.blue;
      break;
    case 'arriving':
      displayMessage = 'السائق على وشك الوصول إليك!';
      icon = Icons.location_on;
      iconColor = Colors.blue;
      break;
    case 'finished':
      displayMessage = 'انتهت الرحلة بنجاح! شكرًا لاستخدامك خدمتنا.';
      icon = Icons.check_circle;
      iconColor = Colors.green;
      break;
    case 'cancelled':
      displayMessage = 'تم إلغاء الرحلة. يرجى التواصل معنا إذا كنت بحاجة إلى مساعدة.';
      icon = Icons.cancel;
      iconColor = Colors.red;
      Logger().w('⚠️ Ride cancelled: rideId=$rideId');
      break;
    default:
      displayMessage = 'حدث تغيير غير متوقع في حالة الرحلة.';
      icon = Icons.error;
      iconColor = Colors.red;
  }

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 60.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                displayMessage,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                'معرف الرحلة: $rideId',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              if (status == 'finished' && totalPrice != null) ...[
                SizedBox(height: 8.h),
                Text(
                  'السعر الكلي: ${totalPrice.toStringAsFixed(2)} ج',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  if (status == 'finished') {
                    _showRatingDialog(context, rideId);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black87,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  minimumSize: Size(double.infinity, 50.h),
                ),
                child: Text(
                  'حسنًا',
                  style: TextStyle(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
void setupWebSocket(String token) async {
  Future<String?> getPlaceNameFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String street = place.street?.trim() ?? '';
        String locality = place.locality?.trim() ?? place.subAdministrativeArea?.trim() ?? '';
        String country = place.country?.trim() ?? '';

        street = street.replaceAll(RegExp(r'[0-9]'), '').trim();
        street = street.replaceAll(RegExp(r'[^\u0600-\u06FF\s]'), '').trim();

        List<String> addressParts = [];
        if (street.isNotEmpty) addressParts.add(street);
        if (locality.isNotEmpty) addressParts.add(locality);
        if (country.isNotEmpty) addressParts.add(country);

        return addressParts.isEmpty ? 'موقع غير معروف' : addressParts.join('، ');
      }
    } catch (e) {
      print("خطأ أثناء جلب اسم المكان: $e");
    }
    return 'موقع غير معروف';
  }

  socketManager.connect(token);
  Logger().i('🧩 WebSocket setup complete for token: $token');

  final prefs = await SharedPreferences.getInstance();
  final userType = prefs.getString('user_type') ?? '';
  Logger().i('💡 User type from SharedPreferences: $userType');

  socketManager.stream?.listen((event) async {
    final type = event['type'] as SocketMessageType;
    final data = event['data'] as Map<String, dynamic>;
    Logger().i('💡 Processing WebSocket event: type=$type, data=$data');

    if (type == SocketMessageType.rideStatusUpdate) {
      final innerData = data['data'] as Map<String, dynamic>;
      final rideStatus = innerData['status'] as String?;
      final rideId = innerData['ride_id'];
      final message = innerData['message'] as String?;
      final totalPrice = innerData['service_price_info'] != null
          ? (innerData['service_price_info']['total_price'] as num?)?.toDouble()
          : null;

      if (rideStatus != null && rideId != null) {
        Logger().i('💡 Showing status change dialog: status=$rideStatus, rideId=$rideId, totalPrice=$totalPrice');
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
                _showStatusChangeDialog(
                  navigatorKey.currentContext!,
                  rideStatus,
                  rideId is int ? rideId : int.tryParse(rideId.toString()) ?? 0,
                  message: message,
                  totalPrice: totalPrice, // تمرير السعر الكلي
                );
                Logger().i('💡 Status change dialog displayed successfully');
              } catch (e) {
                Logger().e('❌ Error showing status change dialog: $e');
              }
            });
          } else {
            Logger().e('❌ Failed to show status change dialog: navigatorKey.currentContext is null');
          }
        });
      } else {
        Logger().w('⚠️ Invalid ride_status or ride_id: status=$rideStatus, rideId=$rideId');
      }
      return;
    }
    if (type == SocketMessageType.sendAcceptance) {
      Logger().i('💡 Received send_acceptance event: $event');
      final innerData = data['data'] as Map<dynamic, dynamic>;
      final Map<String, dynamic> correctedData = innerData.cast<String, dynamic>();

      final rideId = correctedData['ride_id'];
      final carDetails = correctedData['car_details'] as Map<String, dynamic>? ?? {};
      final providerData = {
        'ride_id': rideId,
        'provider_id': correctedData['provider_id'],
        'provider_name': correctedData['provider_name'],
        'provider_image': correctedData['provider_image'],
        'provider_phone': correctedData['provider_phone'],
        'avarage_rating': correctedData['avarage_rating'],
        'accepted': correctedData['accepted'],
        'pickup_lat': correctedData['pickup_lat'],
        'pickup_lng': correctedData['pickup_lng'],
        'client_id': correctedData['client_id'],
        'client_name': correctedData['client_name'],
        'service_id': correctedData['service_id'],
        'distance_km': correctedData['distance_km'],
        'status': correctedData['status'],
      };
      final priceInfo = correctedData['service_price_info'] as Map<String, dynamic>? ?? {};

      Logger().i('💡 providerData for dialog: $providerData');
      Logger().i('💡 priceInfo for dialog: $priceInfo');
      Logger().i('💡 carDetails for dialog: $carDetails');

      Future.microtask(() async {
        int attempts = 0;
        while (navigatorKey.currentContext == null && attempts < 5) {
          await Future.delayed(Duration(milliseconds: 100));
          attempts++;
          Logger().w('⚠️ Waiting for navigatorKey.currentContext, attempt: $attempts');
        }

        if (navigatorKey.currentContext != null) {
          Logger().i('💡 Showing CustomerAcceptanceDialog for rideId: $rideId');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            try {
              showDialog(
                context: navigatorKey.currentContext!,
                barrierDismissible: false,
                builder: (ctx) => Dialog(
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
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 60.sp,
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () async {
                              try {
                                Logger().i('🚀 Button "تتبع الرحلة" pressed');
                                Logger().i('💡 Full providerData: $providerData');
                                Logger().i('💡 Full priceInfo: $priceInfo');

                                final prefs = await SharedPreferences.getInstance();
                                final token = prefs.getString('token') ?? SocketManager().token ?? '';
                                Logger().i('💡 Token retrieved: $token');

                                if (providerData['ride_id'] == null || token.isEmpty) {
                                  Logger().e('❌ Failed to navigate: ride_id=${providerData['ride_id']}, token=$token');
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('بيانات غير كاملة لتتبع الرحلة')),
                                  );
                                  return;
                                }

                                final pickupLat = prefs.getDouble('pickup_lat');
                                final pickupLng = prefs.getDouble('pickup_lng');
                                final dropLat = prefs.getDouble('drop_lat');
                                final dropLng = prefs.getDouble('drop_lng');

                                Logger().i('💡 Retrieved coordinates: pickup_lat=$pickupLat, pickup_lng=$pickupLng, drop_lat=$dropLat, drop_lng=$dropLng');

                                if (pickupLat == null || pickupLng == null || dropLat == null || dropLng == null) {
                                  Logger().e('❌ Invalid coordinates from SharedPreferences: pickup_lat=$pickupLat, pickup_lng=$pickupLng, drop_lat=$dropLat, drop_lng=$dropLng');
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('إحداثيات غير صالحة')),
                                  );
                                  return;
                                }

                                final rideId = providerData['ride_id'] is int
                                    ? providerData['ride_id']
                                    : int.tryParse(providerData['ride_id'].toString()) ?? 0;
                                if (rideId == 0) {
                                  Logger().e('❌ Invalid ride_id: ${providerData['ride_id']}');
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('معرف الرحلة غير صالح')),
                                  );
                                  return;
                                }

                                final task = TaskModel(
                                  id: rideId,
                                  clientId: providerData['client_id'] ?? 0,
                                  clientName: providerData['client_name'] ?? '',
                                  pickupLat: pickupLat,
                                  pickupLng: pickupLng,
                                  dropLat: dropLat,
                                  dropLng: dropLng,
                                  serviceId: providerData['service_id'] ?? 0,
                                  distance: (providerData['distance_km'] ?? 0.0).toDouble(),
                                  status: providerData['status'] ?? 'pending',
                                );
                                Logger().i('💡 TaskModel created: $task');

                                Logger().i('💡 Closing CustomerAcceptanceDialog');
                                Navigator.of(ctx).pop();

                                Logger().i('💡 Checking navigatorKey availability: ${navigatorKey.currentState != null}');
                                if (navigatorKey.currentState == null) {
                                  Logger().e('❌ navigatorKey.currentState is null');
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('خطأ: لا يمكن التنقل بسبب عدم توفر Navigator')),
                                  );
                                  return;
                                }

                                WidgetsBinding.instance.addPostFrameCallback((_) async {
                                  await Future.delayed(Duration(milliseconds: 100));
                                  try {
                                    navigatorKey.currentState!.pushNamed(
                                      '/tracking',
                                      arguments: {
                                        'ride_id': rideId,
                                        'token': token,
                                        'task': task,
                                      },
                                    );
                                    Logger().i('💡 Successfully navigated to /tracking route with ride_id: $rideId, token: $token');
                                  } catch (e, stackTrace) {
                                    Logger().e('❌ Error during navigation to /tracking: $e\n$stackTrace');
                                    if (navigatorKey.currentContext != null) {
                                      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
                                        SnackBar(content: Text('حدث خطأ أثناء التنقل: $e')),
                                      );
                                    }
                                  }
                                });
                              } catch (e, stackTrace) {
                                Logger().e('❌ Error during navigation setup: $e\n$stackTrace');
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text('حدث خطأ أثناء التنقل: $e')),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              minimumSize: Size(double.infinity, 50.h),
                            ),
                            child: Text(
                              'تتبع الرحلة',
                              style: TextStyle(fontSize: 16.sp),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'تم قبول طلبك!',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'سائقك في الطريق إليك',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24.sp,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: providerData['provider_image'] != null &&
                                    providerData['provider_image'].isNotEmpty
                                    ? NetworkImage(providerData['provider_image'])
                                    : null,
                                child: providerData['provider_image'] == null ||
                                    providerData['provider_image'].isEmpty
                                    ? Icon(
                                  Icons.person,
                                  size: 24.sp,
                                  color: Colors.grey.shade600,
                                )
                                    : null,
                                onBackgroundImageError: (_, __) => Icon(
                                  Icons.person,
                                  size: 24.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    providerData['provider_name'] ?? 'السائق',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    providerData['provider_phone'] ?? 'لا يوجد رقم',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),
                          _buildDetailRow(
                            icon: Icons.directions_car,
                            title: 'نوع المركبة',
                            value: carDetails['type']?.toString() ?? 'غير متوفر',
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.confirmation_number,
                            title: 'رقم اللوحة',
                            value: carDetails['number']?.toString() ?? 'غير متوفر',
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.star,
                            title: 'التقييم',
                            value: providerData['avarage_rating']?.toStringAsFixed(1) ?? 'جديد',
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.credit_card,
                            title: 'طريقة الدفع',
                            value: 'نقدي',
                          ),
                          SizedBox(height: 24.h),
                          _buildPriceRow(
                            'سعر الرحلة',
                            priceInfo['total_price'],
                            isTotal: true,
                          ),
                          SizedBox(height: 24.h),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final phone = providerData['provider_phone']?.toString() ?? '';
                                    if (phone.isNotEmpty) {
                                      final url = 'tel:$phone';
                                      if (await canLaunch(url)) {
                                        await launch(url);
                                      } else {
                                        Logger().e('❌ Could not launch phone call: $url');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('لا يمكن إجراء المكالمة')),
                                        );
                                      }
                                    } else {
                                      Logger().e('❌ No phone number provided');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('رقم الهاتف غير متوفر')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade50,
                                    foregroundColor: Colors.blue.shade800,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.phone, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('اتصال'),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      Logger().i('🚀 Chat button pressed');
                                      Logger().i('💡 Full providerData: $providerData');

                                      final authState = ctx.read<AuthCubit>().state;
                                      final currentUserId = authState is AuthAuthenticated ? authState.userId : '';
                                      if (currentUserId.isEmpty) {
                                        Logger().e('❌ No user ID available');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('خطأ: يجب تسجيل الدخول أولاً')),
                                        );
                                        return;
                                      }

                                      final providerId = providerData['provider_id']?.toString();
                                      if (providerId == null || providerId.isEmpty) {
                                        Logger().e('❌ No provider_id available');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('معرف السائق غير متوفر')),
                                        );
                                        return;
                                      }

                                      final chatId = await FirebaseChatServices().startChat(
                                        currentUserId: currentUserId,
                                        otherUserId: providerId,
                                        otherUserName: providerData['provider_name'] ?? '',
                                        otherUserImageUrl: providerData['provider_image'] ?? '',
                                      );

                                      Logger().i('💡 Chat started with chatId: $chatId');

                                      Logger().i('💡 Closing CustomerAcceptanceDialog');
                                      Navigator.of(ctx).pop();

                                      Logger().i('💡 Checking navigatorKey availability: ${navigatorKey.currentState != null}');
                                      if (navigatorKey.currentState == null) {
                                        Logger().e('❌ navigatorKey.currentState is null');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('خطأ: لا يمكن التنقل بسبب عدم توفر Navigator')),
                                        );
                                        return;
                                      }

                                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                                        await Future.delayed(Duration(milliseconds: 100));
                                        try {
                                          navigatorKey.currentState!.push(
                                            MaterialPageRoute(
                                              builder: (_) => BlocProvider(
                                                create: (_) => ChatCubit(FirebaseChatServices(), currentUserId),
                                                child: ChatDetailScreen(
                                                  chatId: chatId,
                                                  apiUserId: currentUserId,
                                                ),
                                              ),
                                            ),
                                          );
                                          Logger().i('💡 Successfully navigated to ChatDetailScreen with chatId: $chatId');
                                        } catch (e, stackTrace) {
                                          Logger().e('❌ Error during navigation to ChatDetailScreen: $e\n$stackTrace');
                                          if (navigatorKey.currentContext != null) {
                                            ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
                                              SnackBar(content: Text('حدث خطأ أثناء التنقل: $e')),
                                            );
                                          }
                                        }
                                      });
                                    } catch (e, stackTrace) {
                                      Logger().e('❌ Error during chat setup: $e\n$stackTrace');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('خطأ في بدء المحادثة: $e')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(ctx).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.chat, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('شات'),
                                    ],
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
              );
              Logger().i('💡 CustomerAcceptanceDialog displayed successfully');
            } catch (e) {
              Logger().e('❌ Error showing CustomerAcceptanceDialog: $e');
            }
          });
        } else {
          Logger().e('❌ Failed to show CustomerAcceptanceDialog: navigatorKey.currentContext is null');
        }
      });
    }
    if (type == SocketMessageType.sendApply) {
      final rideData = data['data'] as Map<String, dynamic>;
      Logger().i('💡 Ride data for RideDecisionDialog: $rideData');

      Future.microtask(() async {
        int attempts = 0;
        while (navigatorKey.currentContext == null && attempts < 5) {
          await Future.delayed(Duration(milliseconds: 100));
          attempts++;
          Logger().w('⚠️ Waiting for navigatorKey.currentContext, attempt: $attempts');
        }

        if (navigatorKey.currentContext != null) {
          Logger().i('💡 Showing RideDecisionDialog for rideId: ${rideData['ride_id']}');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            try {
              showDialog(
                context: navigatorKey.currentContext!,
                barrierDismissible: false,
                builder: (ctx) => Dialog(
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
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Icon(
                              Icons.directions_car,
                              color: Colors.blue,
                              size: 60.sp,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Center(
                            child: Text(
                              'طلب رحلة جديدة',
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Center(
                            child: Text(
                              'لديك طلب رحلة جديد من عميل',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),
                          Row(
                            children: [
                              SizedBox(width: 12.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rideData['client_name'] ?? 'عميل',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    rideData['client_phone'] ?? 'لا يوجد رقم',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            'تفاصيل الرحلة',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          FutureBuilder<String?>(
                            future: getPlaceNameFromLatLng(LatLng(
                              rideData['lat'] ?? 0.0,
                              rideData['lng'] ?? 0.0,
                            )),
                            builder: (context, snapshot) {
                              return _buildDetailRow(
                                icon: Icons.location_on,
                                title: 'موقع الالتقاط',
                                value: snapshot.data ?? 'جارٍ جلب اسم المكان...',
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                          FutureBuilder<String?>(
                            future: getPlaceNameFromLatLng(LatLng(
                              rideData['drop_lat'] ?? 0.0,
                              rideData['drop_lng'] ?? 0.0,
                            )),
                            builder: (context, snapshot) {
                              return _buildDetailRow(
                                icon: Icons.flag,
                                title: 'موقع الوصول',
                                value: snapshot.data ?? 'جارٍ جلب اسم المكان...',
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.directions_car,
                            title: 'نوع الرحلة',
                            value: _translateRideType(rideData['ride_type']),
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.attach_money,
                            title: 'السعر',
                            value: '${rideData['total_price']?.toStringAsFixed(2) ?? '0.00'} ج',
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.directions,
                            title: 'المسافة',
                            value: '${rideData['distance_km']?.toStringAsFixed(2) ?? '0.00'} كم',
                          ),
                          SizedBox(height: 12.h),
                          _buildDetailRow(
                            icon: Icons.timer,
                            title: 'المدة',
                            value: '${rideData['duration_minutes']?.toStringAsFixed(2) ?? '0.00'} دقائق',
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            'السعر',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Divider(height: 24.h),
                          _buildPriceRow(
                            'سعر الرحلة',
                            rideData['total_price'] ?? '0.00',
                            isTotal: true,
                          ),
                          SizedBox(height: 24.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      Logger().i('🚫 Reject button pressed for rideId: ${rideData['ride_id']}');
                                      final prefs = await SharedPreferences.getInstance();
                                      final token = prefs.getString('auth_token') ?? '';
                                      if (token.isEmpty) {
                                        Logger().e('❌ No auth token found');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('لم يتم العثور على رمز المصادقة')),
                                        );
                                        return;
                                      }
                                      SocketManager().sendMessage({
                                        "type": "reject_ride",
                                        "ride_id": rideData['ride_id'],
                                        "status": "rejected",
                                      });
                                      await ctx.read<TaskCubit>().fetchTasks();
                                      Navigator.of(ctx).pop(false);
                                      Logger().i('💡 Ride rejected successfully');
                                    } catch (e) {
                                      Logger().e('❌ Error rejecting ride: $e');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('حدث خطأ أثناء رفض الرحلة: $e')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade100,
                                    foregroundColor: Colors.red.shade900,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Text(
                                    'رفض',
                                    style: TextStyle(fontSize: 16.sp),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      Logger().i('🚀 Accept button pressed for clientId: ${rideData['client_id']}');
                                      final prefs = await SharedPreferences.getInstance();
                                      final token = prefs.getString('auth_token') ?? '';
                                      if (token.isEmpty) {
                                        Logger().e('❌ No auth token found');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('لم يتم العثور على رمز المصادقة')),
                                        );
                                        return;
                                      }

                                      final clientId = int.tryParse(rideData['client_id']?.toString() ?? '') ?? 0;
                                      if (clientId == 0) {
                                        Logger().e('❌ Invalid client_id: ${rideData['client_id']}');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('معرف العميل غير صالح')),
                                        );
                                        return;
                                      }

                                      await ctx.read<ServiceRideCubit>().respondToRide(
                                        token: token,
                                        clientId: clientId,
                                        status: true,
                                        rideId: null,
                                      );

                                      SocketManager().sendMessage({
                                        "client_id": clientId,
                                        "accepted": true,
                                      });

                                      await ctx.read<TaskCubit>().fetchTasks();

                                      Navigator.of(ctx).pop(true);
                                      Logger().i('💡 Ride accepted successfully');
                                    } catch (e) {
                                      Logger().e('❌ Error accepting ride: $e');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('حدث خطأ أثناء قبول الرحلة: $e')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade100,
                                    foregroundColor: Colors.green.shade900,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Text(
                                    'قبول',
                                    style: TextStyle(fontSize: 16.sp),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final phone = rideData['client_phone']?.toString() ?? '';
                                    if (phone.isNotEmpty) {
                                      final url = 'tel:$phone';
                                      if (await canLaunch(url)) {
                                        await launch(url);
                                        Logger().i('💡 Phone call initiated: $url');
                                      } else {
                                        Logger().e('❌ Could not launch phone call: $url');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('لا يمكن إجراء المكالمة')),
                                        );
                                      }
                                    } else {
                                      Logger().e('❌ No phone number provided');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('رقم الهاتف غير متوفر')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade50,
                                    foregroundColor: Colors.blue.shade800,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.phone, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('اتصال'),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      Logger().i('🚀 Chat button pressed for clientId: ${rideData['client_id']}');
                                      final authState = ctx.read<AuthCubit>().state;
                                      final currentUserId = authState is AuthAuthenticated ? authState.userId : '';
                                      if (currentUserId.isEmpty) {
                                        Logger().e('❌ No user ID available');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('خطأ: يجب تسجيل الدخول أولاً')),
                                        );
                                        return;
                                      }
                                      final clientId = rideData['client_id']?.toString();
                                      if (clientId == null || clientId.isEmpty) {
                                        Logger().e('❌ No client_id available');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('معرف العميل غير متوفر')),
                                        );
                                        return;
                                      }
                                      final chatId = await FirebaseChatServices().startChat(
                                        currentUserId: currentUserId,
                                        otherUserId: clientId,
                                        otherUserName: rideData['client_name'] ?? '',
                                        otherUserImageUrl: rideData['client_image'] ?? '',
                                      );
                                      Logger().i('💡 Chat started with chatId: $chatId');
                                      Navigator.of(ctx).pop();
                                      if (navigatorKey.currentState != null) {
                                        navigatorKey.currentState!.push(
                                          MaterialPageRoute(
                                            builder: (_) => BlocProvider(
                                              create: (_) => ChatCubit(FirebaseChatServices(), currentUserId),
                                              child: ChatDetailScreen(
                                                chatId: chatId,
                                                apiUserId: currentUserId,
                                              ),
                                            ),
                                          ),
                                        );
                                        Logger().i('💡 Navigated to ChatDetailScreen with chatId: $chatId');
                                      } else {
                                        Logger().e('❌ navigatorKey.currentState is null');
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(content: Text('خطأ: لا يمكن التنقل بسبب عدم توفر Navigator')),
                                        );
                                      }
                                    } catch (e, stackTrace) {
                                      Logger().e('❌ Error during chat setup: $e\n$stackTrace');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('خطأ في بدء المحادثة: $e')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(ctx).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.chat, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('شات'),
                                    ],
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
              );
              Logger().i('💡 RideDecisionDialog displayed successfully');
            } catch (e) {
              Logger().e('❌ Error showing RideDecisionDialog: $e');
            }
          });
        } else {
          Logger().e('❌ Failed to show RideDecisionDialog: navigatorKey.currentContext is null');
        }
      });
    }

    if ((type == SocketMessageType.newTask || type == SocketMessageType.notification) &&
        data.containsKey('ride_id') &&
        data.containsKey('client_id')) {
      Logger().i('💡 Handling newTask/notification, navigating to RideDecisionScreen');
      final rideId = data['ride_id'];
      final clientId = data['client_id'];

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigatorKey.currentState != null) {
          try {
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (_) => RideDecisionScreen(
                  rideId: rideId,
                  clientId: clientId,
                ),
              ),
            );
            Logger().i('💡 Navigated to RideDecisionScreen for rideId: $rideId');
          } catch (e) {
            Logger().e('❌ Error navigating to RideDecisionScreen: $e');
          }
        } else {
          Logger().w('⚠️ navigatorKey.currentState is null for newTask/notification');
        }
      });
    }

    if (type == SocketMessageType.notification && !data.containsKey('ride_id')) {
      Logger().i('💡 Handling notification without ride_id');
      final msg = data['message'] ?? '📨 تم استلام إشعار';
      if (navigatorKey.currentContext != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
              SnackBar(content: Text(msg)),
            );
            Logger().i('💡 SnackBar displayed: $msg');
          } catch (e) {
            Logger().e('❌ Error showing SnackBar: $e');
          }
        });
      } else {
        Logger().w('⚠️ navigatorKey.currentContext is null for notification');
      }
    }
  }, onError: (error) {
    Logger().e('❌ WebSocket stream error: $error');
  });
}
Widget _buildDetailRow({
  required IconData icon,
  required String title,
  required String value,
}) {
  final displayValue = value.isNotEmpty ? value : 'غير متوفر';

  return Padding(
    padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {},
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 24.sp,
                    color: Colors.blueGrey.shade700,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        displayValue,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                          fontFamily: 'Tajawal',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _buildPriceRow(String label, dynamic value, {bool isTotal = false}) {
  String formattedValue;

  if (value is String) {
    try {
      final parsedValue = double.parse(value);
      formattedValue = parsedValue.toStringAsFixed(2);
    } catch (e) {
      formattedValue = value.isNotEmpty ? value : '0.00';
    }
  } else if (value is num) {
    formattedValue = value.toStringAsFixed(2);
  } else {
    formattedValue = '0.00';
  }

  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.grey.shade600,
          ),
        ),
        Spacer(),
        Text(
          '$formattedValue ج',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.green : Colors.black,
          ),
        ),
      ],
    ),
  );
}

String _translateRideType(String? type) {
  switch (type) {
    case 'one_way':
      return 'مكان واحد';
    case 'two_way':
      return 'من مكان إلى اخر';
    case 'hourly':
      return 'بالساعة';
    default:
      return type ?? 'غير محدد';
  }
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => getIt<AuthCubit>()),
            BlocProvider(create: (_) => LocaleCubit()..loadLocale()),
            BlocProvider(create: (_) => getIt<ProfileCubit>()),
            BlocProvider(create: (_) => getIt<ServiceRequestCubit>()),
            BlocProvider(
              create: (_) => ServiceRideCubit(
                getIt<ServiceRequestApiService>(),
                getIt<SocketManager>(),
              ),
            ),
            BlocProvider(create: (_) => ServiceListCubit(apiService: getIt<ApiService>())),
            BlocProvider(create: (_) => getIt<ProviderDriverCubit>()),
            BlocProvider(create: (_) => TaskCubit(apiClient: getIt<ApiClient>())),
            BlocProvider(create: (_) => getIt<CarCubit>()),
            BlocProvider(create: (_) => getIt<ProductCubit>()),
            BlocProvider(create: (_) => getIt<RideHistoryCubit>()),
          ],
          child: BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, state) {
              Locale locale = const Locale('ar');
              if (state is LocaleChanged) {
                locale = state.locale;
              }

              return MaterialApp(
                navigatorKey: navigatorKey,
                debugShowCheckedModeBanner: false,
                key: myAppKey,
                locale: locale,
                localeResolutionCallback: AppConfig.localeResolutionCallback,
                localizationsDelegates: AppConfig.localizationsDelegates,
                supportedLocales: AppConfig.supportedLocales,
                theme: AppTheme.themeByLanguage(locale.languageCode),
                initialRoute: AppRoutes.initialRoute,
                onGenerateRoute: AppRoutes.onGenerateRoute,
                builder: DevicePreview.appBuilder,
              );
            },
          ),
        );
      },
    );
  }
}

class AppConfig {
  static const List<Locale> supportedLocales = [
    Locale('ar', ''),
    Locale('en', ''),
    Locale('ku', ''),
  ];

  static const List<LocalizationsDelegate> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    KurdishMaterialLocalizationsDelegate(),
    KurdishCupertinoLocalizationsDelegate(),
  ];

  static Locale localeResolutionCallback(
      Locale? locale, Iterable<Locale> supportedLocales) {
    return supportedLocales.contains(locale) ? locale! : const Locale('en');
  }
}

