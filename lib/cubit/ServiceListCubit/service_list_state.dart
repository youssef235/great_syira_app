
abstract class ServiceListState {}

class ServiceListInitial extends ServiceListState {}

class ServiceListLoading extends ServiceListState {}

class ServiceListLoaded extends ServiceListState {
  final List<Map<String, dynamic>> services;
  ServiceListLoaded({required this.services});
}

class ServiceListError extends ServiceListState {
  final String message;
  ServiceListError({required this.message});
}
