import '../../models/Profile.dart';

abstract class ProfileState {
  const ProfileState();
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileUpdating extends ProfileState {
  const ProfileUpdating();
}

class ProfileLoaded extends ProfileState {
  final ProfileModel profile;
  const ProfileLoaded({required this.profile});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ProfileLoaded &&
              runtimeType == other.runtimeType &&
              profile == other.profile;

  @override
  int get hashCode => profile.hashCode;
}

class ProfileUpdated extends ProfileState {
  final ProfileModel profile;
  const ProfileUpdated({required this.profile});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ProfileUpdated &&
              runtimeType == other.runtimeType &&
              profile == other.profile;

  @override
  int get hashCode => profile.hashCode;
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError({required this.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ProfileError &&
              runtimeType == other.runtimeType &&
              message == other.message;

  @override
  int get hashCode => message.hashCode;
}