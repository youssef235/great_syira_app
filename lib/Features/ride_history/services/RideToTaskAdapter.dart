// import 'package:firebase_storage/firebase_storage.dart';
//
// import '../../../models/TaskModel.dart';
// ;
// import '../models/ride_history_model.dart';
//
// class RideToTaskAdapter {
//   static TaskModel fromNearby(Task task) {
//     return TaskModel(
//       id: task.id,
//       clientName: task.clientName,
//       clientId: task.clientId,
//       status: task.status,
//     );
//   }
//
//   static TaskModel fromRide(Ride ride) {
//     return TaskModel(
//       id: ride.id,
//       clientName: ride.clientName,
//       clientId: null, // Not available in Ride model
//       status: ride.status,
//     );
//   }
// }
//
// extension on TaskModel {
//   static TaskModel fromNearby(Task task) => RideToTaskAdapter.fromNearby(task);
//   static TaskModel fromRide(Ride ride) => RideToTaskAdapter.fromRide(ride);
// }
