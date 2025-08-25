class TaskModel {
  final int id;
  final int clientId;
  final String clientName;
  final double pickupLat;
  final double pickupLng;
  final double dropLat;
  final double dropLng;
  final int serviceId;
  final double distance;
  final String status;

  TaskModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLat,
    required this.dropLng,
    required this.serviceId,
    required this.distance,
    required this.status,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['ride_id'] ?? 0,
      clientId: json['client_id'] ?? 0,
      clientName: json['client_name'] ?? '',
      pickupLat: (json['pickup_lat'] as num?)?.toDouble() ?? 0.0,
      pickupLng: (json['pickup_lng'] as num?)?.toDouble() ?? 0.0,
      dropLat: (json['drop_lat'] as num?)?.toDouble() ?? 0.0,
      dropLng: (json['drop_lng'] as num?)?.toDouble() ?? 0.0,
      serviceId: json['service_id'] ?? 0,
      distance: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'pending',
    );
  }
}
