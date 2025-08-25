// // widgets/google_map_picker.dart
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class GoogleMapPicker extends StatefulWidget {
//   final TextEditingController fromLatController;
//   final TextEditingController fromLngController;
//   final TextEditingController toLatController;
//   final TextEditingController toLngController;
//   final bool showDrop;
//
//   const GoogleMapPicker({
//     Key? key,
//     required this.fromLatController,
//     required this.fromLngController,
//     required this.toLatController,
//     required this.toLngController,
//     required this.showDrop,
//   }) : super(key: key);
//
//   @override
//   State<GoogleMapPicker> createState() => _GoogleMapPickerState();
// }
//
// class _GoogleMapPickerState extends State<GoogleMapPicker> {
//   late GoogleMapController mapController;
//   bool isSelectingDrop = false;
//   LatLng? fromPosition;
//   LatLng? toPosition;
//
//   @override
//   void initState() {
//     super.initState();
//     // default: Cairo
//     fromPosition = const LatLng(30.033333, 31.233334);
//     toPosition = const LatLng(30.033333, 31.233334);
//   }
//
//   void _onTap(LatLng position) {
//     setState(() {
//       if (!widget.showDrop || !isSelectingDrop) {
//         fromPosition = position;
//         widget.fromLatController.text = position.latitude.toString();
//         widget.fromLngController.text = position.longitude.toString();
//       } else {
//         toPosition = position;
//         widget.toLatController.text = position.latitude.toString();
//         widget.toLngController.text = position.longitude.toString();
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     Set<Marker> markers = {};
//     if (fromPosition != null) {
//       markers.add(Marker(markerId: const MarkerId('from'), position: fromPosition!, infoWindow: const InfoWindow(title: 'From')));
//     }
//     if (widget.showDrop && toPosition != null) {
//       markers.add(Marker(markerId: const MarkerId('to'), position: toPosition!, infoWindow: const InfoWindow(title: 'To')));
//     }
//
//     return Column(
//       children: [
//         if (widget.showDrop)
//           Row(
//             children: [
//               const Text("📍 الموقع الحالي أو الوجهة"),
//               const SizedBox(width: 12),
//               Switch(
//                 value: isSelectingDrop,
//                 onChanged: (value) {
//                   setState(() {
//                     isSelectingDrop = value;
//                   });
//                 },
//               ),
//               Text(isSelectingDrop ? "To" : "From"),
//             ],
//           ),
//         const SizedBox(height: 8),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: SizedBox(
//             height: 300,
//             child: GoogleMap(
//               initialCameraPosition: CameraPosition(target: fromPosition!, zoom: 12),
//               onMapCreated: (controller) => mapController = controller,
//               markers: markers,
//               onTap: _onTap,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
