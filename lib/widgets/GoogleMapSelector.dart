import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geocoding/geocoding.dart';

class GoogleMapSelector extends StatefulWidget {
  final Function(LatLng from, LatLng? to) onLocationsSelected;
  final bool enableDrop;
  final LatLng? initialFromLocation;
  final double cardHeight;

  const GoogleMapSelector({
    Key? key,
    required this.onLocationsSelected,
    this.enableDrop = false,
    this.initialFromLocation,
    required this.cardHeight,
  }) : super(key: key);

  @override
  State<GoogleMapSelector> createState() => _GoogleMapSelectorState();
}

class _GoogleMapSelectorState extends State<GoogleMapSelector> {
  late GoogleMapController _mapController;
  LatLng? _fromPosition;
  LatLng? _toPosition;
  String? _mapStyle;

  final TextEditingController _searchController = TextEditingController();
  final String _apiKey = 'AIzaSyDXSvQvWo_ay-Tgq7qIlXIgdn-vNNxOAFA';

  @override
  void initState() {
    super.initState();
    _fromPosition = widget.initialFromLocation;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMapStyle();
  }

  Future<void> _loadMapStyle() async {
    String style = Theme.of(context).brightness == Brightness.dark
        ? await DefaultAssetBundle.of(context).loadString('assets/map_styles/dark.json')
        : await DefaultAssetBundle.of(context).loadString('assets/map_styles/light.json');
    setState(() => _mapStyle = style);
    _mapController.setMapStyle(_mapStyle);
  }

  Future<void> _searchPlace(String query) async {
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم المكان')),
      );
      return;
    }

    final encodedQuery = Uri.encodeQueryComponent(query);
    final String url =
        'https://maps.googleapis.com/maps/api/place/findplacefromtext/json'
        '?input=$encodedQuery'
        '&inputtype=textquery'
        '&fields=formatted_address,name,geometry,place_id'
        '&language=ar'
        '&key=$_apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['candidates'].isNotEmpty) {
          final place = data['candidates'][0];
          final lat = place['geometry']['location']['lat'];
          final lng = place['geometry']['location']['lng'];
          final location = LatLng(lat, lng);
          final placeId = place['place_id'];

          final details = await _getPlaceDetails(placeId);
          final placeName = details['name'] ?? place['name'] ?? 'مكان غير معروف';
          final address = details['formatted_address'] ?? 'عنوان غير معروف';

          setState(() {
            if (_fromPosition == null) {
              _fromPosition = location;
            } else if (widget.enableDrop && _toPosition == null) {
              _toPosition = location;
            } else {
              _fromPosition = location;
              _toPosition = null;
            }
          });

          _mapController.animateCamera(CameraUpdate.newLatLngZoom(location, 16));
          widget.onLocationsSelected(_fromPosition!, _toPosition);
          _searchController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تم العثور على: $placeName - $address')),
          );
        } else {
          final status = data['status'] ?? 'غير معروف';
          final errorMessage = data['error_message'] ?? 'لم يتم العثور على المكان';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل البحث: $status - $errorMessage')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الاتصال بالخادم: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('خطأ أثناء طلب API: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e')),
      );
    }
  }

  Future<Map<String, dynamic>> _getPlaceDetails(String placeId) async {
    final String detailsUrl =
        'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId'
        '&fields=name,formatted_address'
        '&language=ar'
        '&key=$_apiKey';

    final response = await http.get(Uri.parse(detailsUrl));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK') {
        return data['result'];
      }
    }
    return {};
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
  }  @override
  void didUpdateWidget(covariant GoogleMapSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFromLocation != null &&
        widget.initialFromLocation != oldWidget.initialFromLocation) {
      setState(() {
        _fromPosition = widget.initialFromLocation;
      });
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(_fromPosition!, 16),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onLocationsSelected(_fromPosition!, _toPosition);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appBarHeight = MediaQuery.of(context).padding.top;

    return Stack(
      children: [
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: (MediaQuery.of(context).size.height - widget.cardHeight - appBarHeight) /
                MediaQuery.of(context).size.height,
            child: GoogleMap(
              liteModeEnabled: false,
              initialCameraPosition: CameraPosition(
                target: _fromPosition ?? const LatLng(33.513805, 36.276527),
                zoom: _fromPosition != null ? 16 : 12,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_mapStyle != null) {
                    _mapController.setMapStyle(_mapStyle);
                  }

                  if (_fromPosition != null) {
                    setState(() {});
                    _mapController.animateCamera(CameraUpdate.newLatLngZoom(_fromPosition!, 16));
                  }
                });
              },
              onTap: (position) async {
                setState(() {
                  if (_fromPosition == null) {
                    _fromPosition = position;
                  } else if (widget.enableDrop && _toPosition == null) {
                    _toPosition = position;
                  } else {
                    _fromPosition = position;
                    _toPosition = null;
                  }
                });

                _mapController.animateCamera(CameraUpdate.newLatLngZoom(position, 16));
                widget.onLocationsSelected(_fromPosition!, _toPosition);

                final placeName = await getPlaceNameFromLatLng(position);
                if (placeName != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('الموقع: $placeName')),
                  );
                }
              },
              markers: {
                if (_fromPosition != null)
                  Marker(
                    markerId: const MarkerId('from'),
                    position: _fromPosition!,
                    infoWindow: const InfoWindow(title: 'موقع الانطلاق'),
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                  ),
                if (_toPosition != null)
                  Marker(
                    markerId: const MarkerId('to'),
                    position: _toPosition!,
                    infoWindow: const InfoWindow(title: 'موقع الوصول'),
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                  ),
              },
              gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
              },
            ),
          ),
        ),
        Positioned(
          top: appBarHeight + 8,
          right: 16,
          left: 16,
          child: ZoomIn(
            duration: const Duration(milliseconds: 500),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مكان...',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => _searchPlace(_searchController.text),
                  ),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: _searchPlace,
                style: const TextStyle(fontFamily: 'Tajawal'),
              ),
            ),
          ),
        ),
        Positioned(
          top: appBarHeight + 64,
          left: 16,
          child: ZoomIn(
            duration: const Duration(milliseconds: 500),
            child: FloatingActionButton(
              onPressed: () {
                if (_fromPosition != null) {
                  _mapController.animateCamera(CameraUpdate.newLatLngZoom(_fromPosition!, 16));
                }
              },
              mini: true,
              backgroundColor: Theme.of(context).colorScheme.primary,
              elevation: 4,
              child: const Icon(Icons.my_location, color: Colors.white, size: 24),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}