import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ciaosyria/cubit/service_request/service_ride_cubit.dart';
import 'package:ciaosyria/cubit/service_request/service_ride_state.dart';
import '../api_services/ApiClient.dart';
import '../models/favorite_location_model.dart';
import '../setup/setup.dart';
import '../setup/socket_manager.dart';
import '../widgets/CustomAppBar.dart';
import '../widgets/GoogleMapSelector.dart';
import 'RideTrackingScreen.dart';
import 'WaitingApprovalScreen.dart';
import 'package:animate_do/animate_do.dart';
import 'package:geocoding/geocoding.dart';

class ServiceRequestScreen extends StatefulWidget {
  final int serviceId;
  final String serviceName;

  const ServiceRequestScreen({
    Key? key,
    required this.serviceId,
    required this.serviceName,
  }) : super(key: key);

  @override
  State<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  LatLng? fromLatLng;
  LatLng? toLatLng;
  bool _isButtonEnabled = false;
  bool _isLoading = false;
  Set<Marker> _locationPickerMarkers = {};
  List<FavoriteLocation> _favoriteLocations = [];
  LatLng? _lastSelectedLocation;
  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _favoriteNameController = TextEditingController();
  List<Map<String, dynamic>> _carTypes = [];
  int? _selectedCarTypeId;
  bool _isLoadingCarTypes = true;

  @override
  void initState() {
    super.initState();
    _setCurrentLocation();
    _loadFavoriteLocations();
    _loadCarTypes();
    getIt<SocketManager>().stream?.listen((data) {
      if (data['type'] == SocketMessageType.sendAcceptance && data['data']['accepted'] == true) {
        _showAcceptanceDialog(data);
      }
    });
  }

  Future<void> _loadCarTypes() async {
    try {
      final response = await ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/').request<List<dynamic>>(
        path: 'authentication/names-of-cars/',
        method: 'GET',
      );
      if (mounted) {
        setState(() {
          _carTypes = List<Map<String, dynamic>>.from(response);
          _isLoadingCarTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCarTypes = false);
        _showSnackBar('فشل في تحميل أنواع السيارات: $e');
      }
    }
  }

  Future<void> _loadFavoriteLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final String? favoritesJson = prefs.getString('favorite_locations');

    if (favoritesJson != null) {
      final List<dynamic> favoritesList = json.decode(favoritesJson);
      setState(() {
        _favoriteLocations = favoritesList
            .map((item) => FavoriteLocation.fromMap(item))
            .toList();
      });
    }
  }

// دالة لحفظ المواقع المفضلة
  Future<void> _saveFavoriteLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final String favoritesJson = json.encode(
      _favoriteLocations.map((loc) => loc.toMap()).toList(),
    );
    await prefs.setString('favorite_locations', favoritesJson);
  }

// دالة لإضافة موقع مفضل
  Future<void> _addFavoriteLocation(LatLng location, bool isPickup) async {
    final placeName = await getPlaceNameFromLatLng(location) ?? 'موقع بدون اسم';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حفظ الموقع المفضل'),
        content: TextField(
          controller: _favoriteNameController,
          decoration: InputDecoration(
            labelText: 'اسم الموقع',
            hintText: placeName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result == true) {
      final name = _favoriteNameController.text.isNotEmpty
          ? _favoriteNameController.text
          : placeName;

      final newLocation = FavoriteLocation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        latitude: location.latitude,
        longitude: location.longitude,
        savedAt: DateTime.now(),
      );

      setState(() {
        _favoriteLocations.add(newLocation);
      });
      await _saveFavoriteLocations();
      _favoriteNameController.clear();
    }
  }

  Future<void> _removeFavoriteLocation(String id) async {
    setState(() {
      _favoriteLocations.removeWhere((loc) => loc.id == id);
    });
    await _saveFavoriteLocations();
  }

  double _calculateEstimatedPrice(LatLng from, LatLng to) {
    if (from == null || to == null) return 0.0;

    double distanceInMeters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );

    double distanceInKm = distanceInMeters / 1000;

    // حساب السعر (3.00 لكل كم)
    return distanceInKm * 3.00;
  }

  String _getPriceText() {
    if (fromLatLng == null || toLatLng == null) return '';

    final price = _calculateEstimatedPrice(fromLatLng!, toLatLng!);
    return 'السعر التقريبي: ${price.toStringAsFixed(2)} ل.س';
  }
  Future<void> _setCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('يرجى تفعيل خدمة الموقع في الجهاز');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
          _showSnackBar('تم رفض إذن الوصول للموقع');
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final currentLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        fromLatLng = currentLatLng;
        _isButtonEnabled = fromLatLng != null && toLatLng != null;
        _isLoading = false;
      });
    } catch (e) {
      _showSnackBar('فشل في جلب الموقع: $e');
      setState(() => _isLoading = false);
    }
  }

  void _onLocationsSelected(LatLng from, LatLng? to) {
    setState(() {
      fromLatLng = from;
      toLatLng = to;
      _isButtonEnabled = fromLatLng != null && toLatLng != null;
    });
  }

  Future<void> _handleRequest({String? couponCode}) async {
    if (!_isButtonEnabled) {
      _showSnackBar('يرجى اختيار موقع الانطلاق وموقع الوصول');
      return;
    }

    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    await prefs.setDouble('pickup_lat', fromLatLng!.latitude);
    await prefs.setDouble('pickup_lng', fromLatLng!.longitude);
    await prefs.setDouble('drop_lat', toLatLng!.latitude);
    await prefs.setDouble('drop_lng', toLatLng!.longitude);

    await context.read<ServiceRideCubit>().requestRide(
      serviceId: widget.serviceId,
      lat: fromLatLng!.latitude,
      lng: fromLatLng!.longitude,
      dropLat: toLatLng!.latitude,
      dropLng: toLatLng!.longitude,
      rideType: 'two_way',
      token: token,
      couponCode: couponCode,
      nameOfCarId: _selectedCarTypeId,
    );
    setState(() => _isLoading = false);
  }

  void _showCouponDialog() {
    bool noCouponSelected = false;
    bool showError = false;

    final estimatedPrice = (fromLatLng != null && toLatLng != null)
        ? _calculateEstimatedPrice(fromLatLng!, toLatLng!)
        : 0.0;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              insetPadding: const EdgeInsets.all(20),
              elevation: 10,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Estimated Price Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary.withOpacity(0.1),
                              Theme.of(context).colorScheme.primary.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.attach_money_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'التكلفة المتوقعة',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${estimatedPrice.toStringAsFixed(2)} ليرة سورية',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '(3.00 ليرة سورية لكل كيلومتر)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Coupon Illustration
                      Image.asset(
                        'assets/imgs/copon.png',
                        height: 100,
                        width: 100,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        'هل لديك كوبون خصم؟',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Coupon Text Field
                      TextField(
                        controller: _couponController,
                        enabled: !noCouponSelected,
                        decoration: InputDecoration(
                          hintText: 'أدخل رمز الكوبون هنا',
                          hintStyle: const TextStyle(
                            fontFamily: 'Tajawal',
                            color: Colors.grey,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          errorText: showError
                              ? 'يجب إدخال كوبون أو اختيار "ليس لدي كوبون"'
                              : null,
                          errorStyle: const TextStyle(fontFamily: 'Tajawal'),
                          prefixIcon: Icon(
                            Icons.confirmation_num_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        style: const TextStyle(fontFamily: 'Tajawal'),
                        textAlign: TextAlign.start,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 16),

                      // No Coupon Checkbox
                      InkWell(
                        onTap: () {
                          setState(() {
                            noCouponSelected = !noCouponSelected;
                            showError = false;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: noCouponSelected
                                ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                                : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: noCouponSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: noCouponSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.grey.shade400,
                                    width: 2,
                                  ),
                                ),
                                child: noCouponSelected
                                    ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'ليس لدي كوبون خصم',
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Car Type Dropdown
                      if (_isLoadingCarTypes)
                        const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF322C4E),
                            strokeWidth: 2,
                          ),
                        ),
                      if (!_isLoadingCarTypes && _carTypes.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton2<int>(
                              hint: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  'اختر نوع السيارة (اختياري)',
                                  style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              value: _selectedCarTypeId,
                              onChanged: (value) {
                                setState(() {
                                  _selectedCarTypeId = value;
                                });
                              },
                              items: [
                                DropdownMenuItem<int>(
                                  value: null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Text(
                                      'أي نوع سيارة',
                                      style: TextStyle(
                                        fontFamily: 'Tajawal',
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                                ..._carTypes.map((car) {
                                  return DropdownMenuItem<int>(
                                    value: car['id'],
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(
                                        car['name'],
                                        style: const TextStyle(
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                              isExpanded: true,
                              buttonStyleData: ButtonStyleData(
                                height: 50,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                              iconStyleData: IconStyleData(
                                icon: const Icon(Icons.arrow_drop_down_rounded),
                                iconSize: 24,
                                iconEnabledColor: Theme.of(context).colorScheme.primary,
                              ),
                              dropdownStyleData: DropdownStyleData(
                                maxHeight: 200,
                                padding: null,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              menuItemStyleData: const MenuItemStyleData(
                                height: 40,
                                padding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Confirm Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!noCouponSelected && _couponController.text.trim().isEmpty) {
                              setState(() {
                                showError = true;
                              });
                              return;
                            }
                            Navigator.pop(ctx);
                            if (noCouponSelected) {
                              _handleRequest();
                            } else {
                              _handleRequest(couponCode: _couponController.text.trim());
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text(
                            'تأكيد الطلب - ${estimatedPrice.toStringAsFixed(2)} ل.س',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  Future<void> _cancelRide(String token) async {
    setState(() => _isLoading = true);
    try {
      await context.read<ServiceRideCubit>().cancelRide(token);
      _showSnackBar('تم إلغاء الطلب الحالي بنجاح ✅');
    } catch (e) {
      _showSnackBar('فشل إلغاء الطلب: $e');
    }
    setState(() => _isLoading = false);
  }

  void _resetLocations() {
    setState(() {
      fromLatLng = null;
      toLatLng = null;
      _isButtonEnabled = false;
    });
    _setCurrentLocation();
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

  Future<String?> getPlaceNameFromLatLng(LatLng latLng) async {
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: 'طلب الخدمة',
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: BlocListener<ServiceRideCubit, ServiceRideState>(
          listener: (context, state) async {
            if (state is ServiceRideConflict) {
              final prefs = await SharedPreferences.getInstance();
              final token = prefs.getString('auth_token') ?? '';
              _showConflictDialog(token);
            } else if (state is ServiceRideError) {
              _showErrorDialog(state.message);
            } else if (state is ServiceRideRequested) {
              final prefs = await SharedPreferences.getInstance();
              final token = prefs.getString('auth_token') ?? '';
              _showSnackBar('✅ تم إرسال الطلب بنجاح');
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => WaitingApprovalScreen(
                    rideId: state.requestData['ride_id'] ?? 0,
                    token: token,
                  ),
                ),
              );
            }
          },
          child: Stack(
            children: [
              GoogleMapSelector(
                onLocationsSelected: _onLocationsSelected,
                enableDrop: true,
                initialFromLocation: fromLatLng,
                cardHeight: -150,
              ),
// في الجزء الخاص بواجهة المستخدم (داخل الـ Stack)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: ZoomIn(
                  duration: const Duration(milliseconds: 500),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 12, left: 12, right: 12),
                            child: Text(
                              'حدد موقعيك',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildLocationInput(
                            icon: Icons.location_on,
                            label: 'موقع الانطلاق',
                            latLng: fromLatLng,
                            onClear: () => setState(() {
                              fromLatLng = null;
                              _isButtonEnabled = false;
                            }),
                            onTap: () => _showLocationPicker(true),
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          ),
                          _buildLocationInput(
                            icon: Icons.flag,
                            label: 'موقع الوصول',
                            latLng: toLatLng,
                            onClear: () => setState(() {
                              toLatLng = null;
                              _isButtonEnabled = false;
                            }),
                            onTap: () => _showLocationPicker(false),
                          ),
                          // عرض السعر التقريبي هنا
                          if (_isButtonEnabled)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                _getPriceText(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isButtonEnabled && !_isLoading
                                    ? _showCouponDialog
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isButtonEnabled
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.grey.shade400,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : Text(
                                  'طلب الخدمة',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'جاري تحميل الموقع...',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Tajawal',
                            fontSize: 16,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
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

  Widget _buildLocationInput({
    required IconData icon,
    required String label,
    LatLng? latLng,
    required VoidCallback onClear,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: latLng != null
              ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.normal,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  latLng != null
                      ? FutureBuilder<String?>(
                    future: getPlaceNameFromLatLng(latLng),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Text(
                          "جاري تحديد الموقع...",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      } else if (snapshot.hasError || !snapshot.hasData) {
                        return Text(
                          '(${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)})',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      } else {
                        return Text(
                          snapshot.data ?? label,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        );
                      }
                    },
                  )
                      : Text(
                    'اضغط لتحديد $label',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Tajawal',
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (latLng != null)
              IconButton(
                icon: Icon(Icons.clear,
                    color: Colors.grey.shade500,
                    size: 20),
                onPressed: onClear,
                tooltip: 'مسح الموقع',
              ),
          ],
        ),
      ),
    );
  }

  void _showConflictDialog(String token) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('طلب جاري بالفعل', style: TextStyle(fontFamily: 'Tajawal')),
        content: const Text('لديك طلب حالي لم يكتمل. هل تريد إلغاءه؟', style: TextStyle(fontFamily: 'Tajawal')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('لا', style: TextStyle(fontFamily: 'Tajawal')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _cancelRide(token);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('نعم، إلغاء الطلب', style: TextStyle(fontFamily: 'Tajawal', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('عذرًا', style: TextStyle(fontFamily: 'Tajawal')),
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal')),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('حسنًا', style: TextStyle(fontFamily: 'Tajawal', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAcceptanceDialog(Map<String, dynamic> data) async {
    try {
      final rideId = data['data']['ride_id'];
      final bool isAccepted = data['data']['accepted'] == true;

      if (!isAccepted) return;

      Future.delayed(const Duration(milliseconds: 500), () async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token') ?? '';

        if (token.isEmpty) {
          _showSnackBar('خطأ: التوكن غير متوفر');
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RideTrackingScreen(
              rideId: int.parse(rideId.toString()),
              token: token,
            ),
          ),
        );
      });
    } catch (e) {
      _showSnackBar('خطأ في الانتقال التلقائي: $e');
    }
  }
  Future<void> _showLocationPicker(bool isPickup) async {
    _lastSelectedLocation = isPickup ? fromLatLng : toLatLng;

    if (_lastSelectedLocation != null) {
      _locationPickerMarkers = {
        Marker(
          markerId: const MarkerId('selected_location'),
          position: _lastSelectedLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isPickup ? BitmapDescriptor.hueBlue : BitmapDescriptor.hueRed,
          ),
        ),
      };
    } else {
      _locationPickerMarkers = {};
    }

    final LatLng? selectedLocation = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final TextEditingController _searchController = TextEditingController();
            GoogleMapController? _mapController;

            Future<void> _performSearch(String query) async {
              if (query.isEmpty) return;
              try {
                List<Location> locations = await locationFromAddress(query);
                if (locations.isNotEmpty) {
                  final selectedLatLng = LatLng(locations.first.latitude, locations.first.longitude);
                  _lastSelectedLocation = selectedLatLng;
                  _locationPickerMarkers = {
                    Marker(
                      markerId: const MarkerId('selected_location'),
                      position: selectedLatLng,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        isPickup ? BitmapDescriptor.hueBlue : BitmapDescriptor.hueRed,
                      ),
                    ),
                  };
                  _mapController?.animateCamera(CameraUpdate.newLatLngZoom(selectedLatLng, 16));
                  setState(() {});
                } else {
                  _showSnackBar('لم يتم العثور على الموقع');
                }
              } catch (e) {
                _showSnackBar('خطأ في البحث: $e');
              }
            }

            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.75, // تعديل: تقليل ارتفاع الخريطة
              child: DefaultTabController(
                length: 2,
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(isPickup ? 'اختر موقع الانطلاق' : 'اختر موقع الوصول'),
                    actions: [
                      if (_lastSelectedLocation != null)
                        IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () async {
                            await _addFavoriteLocation(_lastSelectedLocation!, isPickup);
                            setState(() {});
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.check),
                        onPressed: () {
                          Navigator.pop(context, _lastSelectedLocation);
                        },
                      ),
                    ],
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(48), // تعديل: تقليل الارتفاع المفضل للتبويبات
                      child: const TabBar(
                        tabs: [
                          Tab(icon: Icon(Icons.map), text: 'الخريطة'),
                          Tab(icon: Icon(Icons.star), text: 'المفضلة'),
                        ],
                      ),
                    ),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'ضع وجهتك هنا',
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: () => _performSearch(_searchController.text),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onSubmitted: _performSearch,
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // تبويب الخريطة
                            GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: _lastSelectedLocation ??
                                    fromLatLng ??
                                    toLatLng ??
                                    const LatLng(33.513805, 36.276527),
                                zoom: 15,
                              ),
                              onTap: (latLng) {
                                setState(() {
                                  _lastSelectedLocation = latLng;
                                  _locationPickerMarkers = {
                                    Marker(
                                      markerId: const MarkerId('selected_location'),
                                      position: latLng,
                                      icon: BitmapDescriptor.defaultMarkerWithHue(
                                        isPickup ? BitmapDescriptor.hueBlue : BitmapDescriptor.hueRed,
                                      ),
                                    ),
                                  };
                                });
                              },
                              markers: _locationPickerMarkers,
                              onMapCreated: (controller) {
                                _mapController = controller;
                                if (_lastSelectedLocation != null) {
                                  controller.animateCamera(
                                    CameraUpdate.newLatLngZoom(_lastSelectedLocation!, 16),
                                  );
                                }
                              },
                            ),
                            // تبويب المواقع المفضلة
                            _buildFavoritesTab(isPickup),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (selectedLocation != null) {
      setState(() {
        if (isPickup) {
          fromLatLng = selectedLocation;
        } else {
          toLatLng = selectedLocation;
        }
        _isButtonEnabled = fromLatLng != null && toLatLng != null;
      });
    }
  }
// واجهة تبويب المواقع المفضلة
  Widget _buildFavoritesTab(bool isPickup) {
    return ListView.builder(
      itemCount: _favoriteLocations.length,
      itemBuilder: (context, index) {
        final location = _favoriteLocations[index];
        return ListTile(
          leading: Icon(
            isPickup ? Icons.location_on : Icons.flag,
            color: isPickup ? Colors.blue : Colors.red,
          ),
          title: Text(location.name),
          subtitle: Text('${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _removeFavoriteLocation(location.id),
          ),
          onTap: () {
            Navigator.pop(
              context,
              LatLng(location.latitude, location.longitude),
            );
          },
        );
      },
    );
  }


  @override
  void dispose() {
    _couponController.dispose();
    _favoriteNameController.dispose();
    super.dispose();
  }
}