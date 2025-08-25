

import '../../models/TaskModel.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  TaskLoaded(this.tasks);
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}
class TaskRideFinished extends TaskState {
  final int rideId;
  final double totalPrice;
  final List<TaskModel> tasks;

  TaskRideFinished(this.rideId, this.totalPrice, this.tasks);

  @override
  List<Object?> get props => [rideId, totalPrice, tasks];
}
