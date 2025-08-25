import 'package:equatable/equatable.dart';

class RideHistoryModel extends Equatable {
  final int count;
  final String? next;
  final String? previous;
  final List<Ride> results;
  final Statistics statistics;

  const RideHistoryModel({
    required this.count,
    this.next,
    this.previous,
    required this.results,
    required this.statistics,
  });

  factory RideHistoryModel.fromJson(Map<String, dynamic> json) {
    return RideHistoryModel(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>)
          .map((e) => Ride.fromJson(e as Map<String, dynamic>))
          .toList(),
      statistics: Statistics.fromJson(json['statistics'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [count, next, previous, results, statistics];
}

class Ride extends Equatable {
  final int id;
  final String clientName;
  final String providerName;
  final String serviceName;
  final String status;
  final String createdAt;
  final double totalPrice;
  final double? rating;
  final String rideType;
  final bool inRide;

  const Ride({
    required this.id,
    required this.clientName,
    required this.providerName,
    required this.serviceName,
    required this.status,
    required this.createdAt,
    required this.totalPrice,
    this.rating,
    required this.rideType,
    required this.inRide,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    final status = json['status'] ?? '';
    return Ride(
      id: json['id'] ?? 0,
      clientName: json['client_name'] ?? '',
      providerName: json['provider_name'] ?? '',
      serviceName: json['service_name'] ?? '',
      status: status,
      createdAt: json['created_at'] ?? '',
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      rideType: json['ride_type'] ?? '',
      inRide: ['accepted', 'starting', 'arriving'].contains(status), // ✅ تصحيح inRide
    );
  }

  @override
  List<Object?> get props => [
    id,
    clientName,
    providerName,
    serviceName,
    status,
    createdAt,
    totalPrice,
    rating,
    rideType,
    inRide,
  ];
}

class Statistics extends Equatable {
  final int totalRides;
  final int completedRides;
  final double totalAmount;
  final double completionRate;

  const Statistics({
    required this.totalRides,
    required this.completedRides,
    required this.totalAmount,
    required this.completionRate,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      totalRides: json['total_rides'] ?? 0,
      completedRides: json['completed_rides'] ?? 0,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      completionRate: (json['completion_rate'] ?? 0).toDouble(),
    );
  }

  @override
  List<Object> get props => [totalRides, completedRides, totalAmount, completionRate];
}