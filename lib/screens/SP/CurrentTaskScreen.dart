import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../cubit/SP/TaskCubit.dart';
import '../../cubit/SP/TaskState.dart';
import '../../cubit/service_request/service_ride_cubit.dart';
import '../../models/TaskModel.dart';
import '../../setup/LocationUtils.dart';
import '../../setup/socket_manager.dart';
import '../../widgets/CustomAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import '../../cubit/service_request/service_ride_cubit.dart';
import '../../models/TaskModel.dart';
import '../../setup/socket_manager.dart';
import 'package:geocoding/geocoding.dart';

import '../ServiceRequestScreen.dart';
class CurrentTaskScreen extends StatefulWidget {
  const CurrentTaskScreen({super.key});

  @override
  State<CurrentTaskScreen> createState() => _CurrentTaskScreenState();
}

class _CurrentTaskScreenState extends State<CurrentTaskScreen> {
  String? _token;
  final Logger _logger = Logger();
  bool _locationStarted = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    setState(() {
      _token = token;
    });

    if (token != null && mounted) {
      _logger.i('🚀 جلب المهام عند تحميل الشاشة');
      await context.read<TaskCubit>().fetchTasks();
    } else {
      _logger.w('⚠️ لم يتم العثور على رمز المصادقة');
    }
  }

  void showDriverRideFinishedDialog(BuildContext context, int rideId, double totalPrice) {
    final logger = Logger();
    logger.i('💡 Showing driver ride finished dialog: rideId=$rideId, totalPrice=$totalPrice');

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
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  'تم إنهاء الرحلة بنجاح!',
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
                SizedBox(height: 8.h),
                Text(
                  'السعر الكلي: ${totalPrice.toStringAsFixed(2)} ج',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: 24.h),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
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

  void _maybeStartLocation(List tasks) {
    final hasActiveRide = tasks.any((t) => t.status == 'accepted' || t.status == 'arriving');

    final hasFinishedRide = tasks.every((t) => t.status == 'finished' || t.status == 'cancelled');

    if (hasActiveRide && !_locationStarted) {
      context.read<ServiceRideCubit>().startLocationUpdates(_token!);
      _logger.i('📡 تم تشغيل startLocationUpdates من CurrentTaskScreen');
      _locationStarted = true;
    }

    if (hasFinishedRide && _locationStarted) {
      context.read<ServiceRideCubit>().stopLocationUpdates();
      _logger.i('🛑 تم إيقاف إرسال الموقع لأن كل الرحلات منتهية');
      _locationStarted = false;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'المهام الحالية'),
      body: _token == null
          ? const Center(child: CircularProgressIndicator())
          : BlocListener<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state is TaskRideFinished) {
            showDriverRideFinishedDialog(context, state.rideId, state.totalPrice);
          }
        },
        child: BlocBuilder<TaskCubit, TaskState>(
          builder: (context, state) {
            _logger.i('📋 حالة TaskCubit في CurrentTaskScreen: $state');
            if (state is TaskLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is TaskLoaded || state is TaskRideFinished) {
              final tasks = (state is TaskLoaded
                  ? state.tasks
                  : (state as TaskRideFinished).tasks)
                  .where((t) => t.status != 'finished' && t.status != 'cancelled')
                  .toList();

              _logger.i('📜 المهام بعد التصفية: ${tasks.length} مهمة: $tasks');

              _maybeStartLocation(tasks);

              if (tasks.isEmpty) {
                return const Center(child: Text('لا توجد مهام نشطة حاليًا'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return RideCard(
                    task: task,
                    token: _token!,
                    logger: _logger,
                    showDriverRideFinishedDialog: showDriverRideFinishedDialog,
                  );
                },
              );
            } else if (state is TaskError) {
              _logger.e('❌ خطأ في TaskCubit: ${state.message}');
              return Center(child: Text('خطأ: ${state.message}'));
            } else {
              _logger.w('⚠️ حالة غير متوقعة: $state');
              return const Center(child: Text('حالة غير متوقعة، حاول مرة أخرى'));
            }
          },
        ),
      ),
    );
  }}
class RideCard extends StatefulWidget {
  final TaskModel task;
  final String token;
  final Logger logger;
  final void Function(BuildContext, int, double) showDriverRideFinishedDialog;

  const RideCard({
    super.key,
    required this.task,
    required this.token,
    required this.logger,
    required this.showDriverRideFinishedDialog,
  });

  @override
  State<RideCard> createState() => _RideCardState();
}

class _RideCardState extends State<RideCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _mapButtonEnabled = true;
  String _pickupPlaceName = 'جاري جلب اسم المكان...';
  String _dropPlaceName = 'جاري جلب اسم المكان...';

  @override
  void initState() {
    super.initState();
    _fetchPlaceNames();
  }

  Future<void> _fetchPlaceNames() async {
    try {
      final pickup = await LocationUtils.getPlaceNameFromLatLng(
          LatLng(widget.task.pickupLat, widget.task.pickupLng));
      final drop = await LocationUtils.getPlaceNameFromLatLng(
          LatLng(widget.task.dropLat, widget.task.dropLng));
      setState(() {
        _pickupPlaceName = pickup ?? 'موقع غير معروف';
        _dropPlaceName = drop ?? 'موقع غير معروف';
      });
    } catch (e) {
      widget.logger.e('❌ خطأ أثناء جلب أسماء الأماكن: $e');
      setState(() {
        _pickupPlaceName = 'خطأ في جلب الموقع';
        _dropPlaceName = 'خطأ في جلب الموقع';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final status = task.status;
    final logger = widget.logger;

    String? nextStatus;
    String? buttonLabel;

    if (status == "accepted") {
      nextStatus = "arriving";
      buttonLabel = "وصلت للموقع";
    } else if (status == "arriving") {
      nextStatus = "finished";
      buttonLabel = "إنهاء الرحلة";
    }

    final isWaitingForAcceptance = status == 'pending';

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "طلب #${task.id}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "العميل: ${task.clientName}",
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    icon: Icons.location_on,
                    label: "نقطة الانطلاق",
                    value: _pickupPlaceName,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    icon: Icons.flag,
                    label: "نقطة الوصول",
                    value: _dropPlaceName,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    icon: Icons.directions,
                    label: "المسافة",
                    value: "${task.distance.toStringAsFixed(2)} كم",
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    icon: Icons.miscellaneous_services,
                    label: "رقم الخدمة",
                    value: "${task.serviceId}",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionButton(
                  label: "عرض على الخريطة",
                  color: Colors.blueGrey,
                  onPressed: _mapButtonEnabled
                      ? () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MapViewScreen(
                          task: task,
                          token: widget.token,
                          onRideAccepted: () {
                            setState(() {
                              _mapButtonEnabled = false;
                            });
                          },
                        ),
                      ),
                    );
                    if (result == true && mounted) {
                      await context.read<ServiceRideCubit>().respondToRide(
                        token: widget.token,
                        clientId: task.clientId,
                        status: true,
                        rideId: task.id,
                      );
                      await context.read<TaskCubit>().fetchTasks();
                    }
                  }
                      : null,
                ),
                if (isWaitingForAcceptance)
                  _buildActionButton(
                    label: "قبول الرحلة",
                    color: Colors.green,
                    onPressed: () async {
                      logger.i('🚀 قبول الرحلة ${task.id}');
                      await context.read<ServiceRideCubit>().respondToRide(
                        token: widget.token,
                        clientId: task.clientId,
                        status: true,
                        rideId: task.id,
                      );
                      await context.read<TaskCubit>().fetchTasks();
                      setState(() {
                        _mapButtonEnabled = false;
                      });
                    },
                  ),
                if (nextStatus != null)
                  _buildActionButton(
                    label: buttonLabel!,
                    color: Colors.blue,
                    onPressed: () async {
                      logger.i('🚀 تحديث حالة الرحلة ${task.id} إلى $nextStatus');
                      await context.read<TaskCubit>().updateRideStatus(
                        rideId: task.id,
                        status: nextStatus!,
                        token: widget.token,
                      );
                      if (nextStatus == "finished" && mounted) {
                        context.read<ServiceRideCubit>().handleRideStatusUpdate("finished");
                        context.read<ServiceRideCubit>().stopLocationUpdates();
                        logger.i('🛑 تم إيقاف إرسال الموقع بعد إنهاء الرحلة');
                        SocketManager().sendMessage({
                          "type": "update-ride",
                          "status": nextStatus,
                        });
                      }
                    },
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
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'arriving':
        return Colors.purple;
      case 'finished':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'في انتظار القبول';
      case 'accepted':
        return 'تم القبول';
      case 'arriving':
        return 'وصل للموقع';
      case 'finished':
        return 'منتهية';
      default:
        return 'غير معروف';
    }
  }
}

class MapViewScreen extends StatefulWidget {
  final TaskModel task;
  final String token;
  final VoidCallback onRideAccepted;

  const MapViewScreen({
    Key? key,
    required this.task,
    required this.token,
    required this.onRideAccepted,
  }) : super(key: key);

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  String? _mapStyle;

  @override
  void initState() {
    super.initState();
    _setMarkers();
    _loadMapStyle();
  }

  Future<void> _loadMapStyle() async {
    String style = Theme.of(context).brightness == Brightness.dark
        ? await DefaultAssetBundle.of(context).loadString('assets/map_styles/dark.json')
        : await DefaultAssetBundle.of(context).loadString('assets/map_styles/light.json');
    setState(() => _mapStyle = style);
    if (_mapController != null) {
      _mapController!.setMapStyle(_mapStyle);
    }
  }

  void _setMarkers() {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(widget.task.pickupLat, widget.task.pickupLng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'نقطة الانطلاق',
          ),
          onTap: () {
            _mapController?.showMarkerInfoWindow(const MarkerId('pickup'));
          },
        ),
        Marker(
          markerId: const MarkerId('dropoff'),
          position: LatLng(widget.task.dropLat, widget.task.dropLng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(
            title: 'نقطة الوصول',
          ),
          onTap: () {
            _mapController?.showMarkerInfoWindow(const MarkerId('dropoff'));
          },
        ),
      };
    });

    // لجعل العلامات تظهر تلقائياً عند فتح الخريطة
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_mapController != null) {
        _mapController!.showMarkerInfoWindow(const MarkerId('pickup'));
        _mapController!.showMarkerInfoWindow(const MarkerId('dropoff'));
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    final initialPosition = LatLng(widget.task.pickupLat, widget.task.pickupLng);

    return Scaffold(
      appBar: AppBar(
        title: const Text('عرض الموقع على الخريطة'),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialPosition,
              zoom: 14,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
              if (_mapStyle != null) {
                _mapController!.setMapStyle(_mapStyle);
              }
              _setMarkers();
              _mapController!.animateCamera(
                CameraUpdate.newLatLngBounds(
                  LatLngBounds(
                    southwest: LatLng(
                      widget.task.pickupLat < widget.task.dropLat
                          ? widget.task.pickupLat
                          : widget.task.dropLat,
                      widget.task.pickupLng < widget.task.dropLng
                          ? widget.task.pickupLng
                          : widget.task.dropLng,
                    ),
                    northeast: LatLng(
                      widget.task.pickupLat > widget.task.dropLat
                          ? widget.task.pickupLat
                          : widget.task.dropLat,
                      widget.task.pickupLng > widget.task.dropLng
                          ? widget.task.pickupLng
                          : widget.task.dropLng,
                    ),
                  ),
                  100.0,
                ),
              );
            },
            markers: _markers,
            mapType: MapType.normal,
            buildingsEnabled: true,
            trafficEnabled: true,
          ),
          if (widget.task.status == 'pending')
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: ElevatedButton(
                onPressed: () {
                  widget.onRideAccepted();
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: const Text(
                  'قبول الرحلة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}