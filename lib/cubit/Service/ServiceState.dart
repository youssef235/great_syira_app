import 'package:equatable/equatable.dart';
import '../../models/ProviderModel.dart';

abstract class ServiceRequestState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ServiceRequestInitial extends ServiceRequestState {}

class ServiceRequestLoading extends ServiceRequestState {}

class ServiceRequestLoaded extends ServiceRequestState {
  final List<ProviderModel> providers;

  ServiceRequestLoaded({required this.providers});

  @override
  List<Object?> get props => [providers];
}

class ServiceRequestError extends ServiceRequestState {
  final String message;

  ServiceRequestError({required this.message});

  @override
  List<Object?> get props => [message];
}