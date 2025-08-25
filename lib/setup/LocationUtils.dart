import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

class LocationUtils {
  static Future<String?> getPlaceNameFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        // استخراج المعلومات الأساسية
        String street = place.street?.trim() ?? '';
        String locality = place.locality?.trim() ?? place.subAdministrativeArea?.trim() ?? '';
        String country = place.country?.trim() ?? '';

        // تنظيف النص
        street = street.replaceAll(RegExp(r'[0-9]'), '').trim(); // إزالة الأرقام
        street = street.replaceAll(RegExp(r'[^\u0600-\u06FF\s]'), '').trim(); // إزالة الحروف الإنجليزية

        // إنشاء النص النهائي
        List<String> addressParts = [];
        if (street.isNotEmpty) addressParts.add(street);
        if (locality.isNotEmpty) addressParts.add(locality);
        if (country.isNotEmpty) addressParts.add(country);

        // إذا لم يكن هناك أي بيانات صالحة، إرجاع نص افتراضي
        if (addressParts.isEmpty) {
          return 'موقع غير معروف';
        }

        return addressParts.join('، ');
      }
    } catch (e) {
      print("خطأ أثناء جلب اسم المكان: $e");
    }
    return 'موقع غير معروف';
  }
}