import 'package:equatable/equatable.dart';
import '../models/ride_history_model.dart';

abstract class RideHistoryState extends Equatable {
  const RideHistoryState();

  @override
  List<Object?> get props => [];
}

class RideHistoryInitial extends RideHistoryState {}

class RideHistoryLoading extends RideHistoryState {}

class RideHistoryLoaded extends RideHistoryState {
  final List<Ride> rides;
  final Statistics statistics;
  final bool hasMore;

  const RideHistoryLoaded({
    required this.rides,
    required this.statistics,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [rides, statistics, hasMore];
}

class RideHistoryError extends RideHistoryState {
  final String message;

  const RideHistoryError({required this.message});

  @override
  List<Object?> get props => [message];
}