import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ciaosyria/setup/setup.dart';
import 'package:ciaosyria/setup/socket_manager.dart';
import 'dart:async';
import 'dart:math';
import '../widgets/CustomAppBar.dart';
import '../models/TaskModel.dart';

class RideTrackingScreen extends StatefulWidget {
  final int rideId;
  final String token;
  final TaskModel? task;

  const RideTrackingScreen({
    Key? key,
    required this.rideId,
    required this.token,
    this.task,
  }) : super(key: key);

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentDriverLocation;
  Set<Marker> _markers = {};
  late StreamSubscription<dynamic> _socketSubscription;
  String _rideStatus = 'جاري البحث عن السائق';
  double _distance = 0.0;
  String _estimatedTime = 'جاري الحساب...';

  @override
  void initState() {
    super.initState();
    getIt<SocketManager>().connect(widget.token);
    _socketSubscription = getIt<SocketManager>().stream!.listen((event) {
      if (event['type'] == SocketMessageType.locationUpdate) {
        final data = event['data'];
        final locationStr = data['data']?['location'] ?? "";
        final parts = locationStr.split(',');

        if (parts.length == 2) {
          final lat = double.tryParse(parts[0]);
          final lng = double.tryParse(parts[1]);

          if (lat != null && lng != null) {
            final newLocation = LatLng(lat, lng);
            setState(() {
              _currentDriverLocation = newLocation;
              _markers = {
                Marker(
                  markerId: const MarkerId('driver'),
                  position: newLocation,
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                  infoWindow: const InfoWindow(title: 'موقع السائق'),
                ),
                if (widget.task != null)
                  Marker(
                    markerId: const MarkerId('destination'),
                    position: LatLng(widget.task!.dropLat, widget.task!.dropLng),
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                    infoWindow: const InfoWindow(title: 'نقطة الوصول'),
                  ),
              };
              _rideStatus = 'السائق في الطريق';
              _distance = _calculateDistance(newLocation);
              _estimatedTime = _calculateETA(_distance);
            });
            if (_mapController != null) {
              _mapController!.animateCamera(
                CameraUpdate.newLatLngZoom(newLocation, 16),
              );
            }
          }
        }
      }
    });
  }

  double _calculateDistance(LatLng driverLocation) {
    if (widget.task == null) return 0.0;
    const double earthRadius = 6371;
    final double lat1 = driverLocation.latitude * pi / 180;
    final double lat2 = widget.task!.dropLat * pi / 180;
    final double lon1 = driverLocation.longitude * pi / 180;
    final double lon2 = widget.task!.dropLng * pi / 180;

    final double dLat = lat2 - lat1;
    final double dLon = lon2 - lon1;

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;
    return double.parse(distance.toStringAsFixed(2));
  }

  String _calculateETA(double distance) {
    const double averageSpeedKmh = 30;
    final int minutes = ((distance / averageSpeedKmh) * 60).round();
    return minutes > 0 ? '$minutes دقيقة' : 'أقل من دقيقة';
  }

  @override
  void dispose() {
    _socketSubscription.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialPosition = _currentDriverLocation ?? const LatLng(29.9611, 30.9296);

    return PopScope(
        canPop: false, // منع الرجوع الافتراضي
        onPopInvoked: (didPop) {
      if (!didPop) {
        // الانتقال إلى الصفحة الرئيسية عند الضغط على زر الرجوع في الهاتف
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/main',
              (route) => false, // إزالة جميع المسارات السابقة
        );
      }
    },
      child: Scaffold(
        appBar: CustomAppBar(
          title: "تتبع الرحلة",
        ),
        body: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialPosition,
                zoom: 15,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                _mapController!.setMapStyle(_mapStyle);
                if (_currentDriverLocation != null) {
                  _mapController!.animateCamera(
                    CameraUpdate.newLatLngZoom(_currentDriverLocation!, 16),
                  );
                }
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              markers: _markers,
              mapType: MapType.normal,
              buildingsEnabled: true,
              trafficEnabled: true,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.directions_car,
                          color: Colors.blue.shade700,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _rideStatus,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoCard('المسافة', '$_distance كم', Icons.map),
                        _buildInfoCard('الوقت المتبقي', _estimatedTime, Icons.timer),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.45,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  final String _mapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#f5f5f5"
        }
      ]
    },
    {
      "elementType": "labels.icon",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#616161"
        }
      ]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#f5f5f5"
        }
      ]
    },
    {
      "featureType": "administrative.land_parcel",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#bdbdbd"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#eeeeee"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#757575"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    },
    {
      "featureType": "road.arterial",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#757575"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#dadada"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#616161"
        }
      ]
    },
    {
      "featureType": "road.local",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#9e9e9e"
        }
      ]
    },
    {
      "featureType": "transit.line",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#e5e5e5"
        }
      ]
    },
    {
      "featureType": "transit.station",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#eeeeee"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#c9e8fd"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#9e9e9e"
        }
      ]
    }
  ]
  ''';
}