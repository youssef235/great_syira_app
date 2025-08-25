import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/TaskModel.dart';
import '../../widgets/CustomAppBar.dart';

class TaskDetailsScreen extends StatelessWidget {
  final TaskModel task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  @override
  Widget build(BuildContext context) {
    final pickup = LatLng(task.pickupLat, task.pickupLng);
    final drop = LatLng(task.dropLat, task.dropLng);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: 'تفاصيل الطلب'),
      body: Column(
        children: [
          // خريطة ثابتة بالأعلى
          SizedBox(
            height: 300,
            child: Card(
              elevation: 4,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: pickup,
                    zoom: 12,
                  ),
                  markers: {
                    Marker(
                      markerId: const MarkerId('pickup'),
                      position: pickup,
                      infoWindow: const InfoWindow(title: "مكان الاستلام"),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                    ),
                    Marker(
                      markerId: const MarkerId('drop'),
                      position: drop,
                      infoWindow: const InfoWindow(title: "مكان التوصيل"),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                    ),
                  },
                  mapType: MapType.normal,
                  compassEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  liteModeEnabled: true, // لتقليل الحمل عند التمرير
                ),
              ),
            ),
          ),
          // معلومات قابلة للتمرير
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تفاصيل الطلب',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailTile(
                          context,
                          icon: Icons.person,
                          title: 'اسم العميل',
                          subtitle: task.clientName,
                        ),
                        const Divider(),
                        _buildDetailTile(
                          context,
                          icon: Icons.location_on,
                          title: 'مكان الاستلام',
                          subtitle: '${task.pickupLat}, ${task.pickupLng}',
                        ),
                        const Divider(),
                        _buildDetailTile(
                          context,
                          icon: Icons.location_pin,
                          title: 'مكان التوصيل',
                          subtitle: '${task.dropLat}, ${task.dropLng}',
                        ),
                        const Divider(),
                        _buildDetailTile(
                          context,
                          icon: Icons.directions_car,
                          title: 'المسافة التقريبية',
                          subtitle: '${task.distance.toStringAsFixed(1)} كم',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTile(BuildContext context, {required IconData icon, required String title, required String subtitle}) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}