import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final String userId;
  final String userType;
  final String token;
  final String serviceType;
  final bool carAdded;

  const AuthAuthenticated({
    required this.userId,
    required this.userType,
    required this.token,
    required this.serviceType,
    this.carAdded = true,
  });

  @override
  List<Object?> get props => [userId, userType, token, serviceType, carAdded];
}

class AuthPendingApproval extends AuthState {
  final String message;

  AuthPendingApproval(this.message);

  @override
  List<Object> get props => [message];
}

class AuthOTPRequired extends AuthState {
  final String phone;

  const AuthOTPRequired({required this.phone});

  @override
  List<Object?> get props => [phone];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
class AuthPasswordResetSuccess extends AuthState {
  @override
  List<Object?> get props => [];
}