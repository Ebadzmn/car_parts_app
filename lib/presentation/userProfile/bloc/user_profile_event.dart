part of 'user_profile_bloc.dart';

abstract class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  @override
  List<Object> get props => [];
}

class GetUserProfileEvent extends UserProfileEvent {
  const GetUserProfileEvent();
}

class ResetUserProfileEvent extends UserProfileEvent {
  const ResetUserProfileEvent();
}

class DeleteAccountEvent extends UserProfileEvent {
  final String password;
  const DeleteAccountEvent(this.password);

  @override
  List<Object> get props => [password];
}
