import 'package:bloc/bloc.dart';
import 'package:car_parts_app/domain/entities/user/userProfile.dart';
import 'package:car_parts_app/domain/usecase/auth/auth_usecase.dart';
import 'package:equatable/equatable.dart';

part 'user_profile_event.dart';
part 'user_profile_state.dart';

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final GetUserProfileUsecase getUserProfileUsecase;
  final DeleteAccountUsecase deleteAccountUsecase;
  UserProfileBloc(this.getUserProfileUsecase, this.deleteAccountUsecase) : super(UserProfileInitial()) {
    on<GetUserProfileEvent>(_onProfileRequested);
    on<ResetUserProfileEvent>(_onProfileReset);
    on<DeleteAccountEvent>(_onDeleteAccount);
  }
  Future<void> _onProfileRequested(
    GetUserProfileEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(UserLoading());
    final result = await getUserProfileUsecase.getUserProfile();
    result.fold((l) => emit(UserError(l.message)), (r) => emit(UserLoaded(r)));
  }

  void _onProfileReset(
    ResetUserProfileEvent event,
    Emitter<UserProfileState> emit,
  ) {
    emit(UserProfileInitial());
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(DeleteAccountLoading());
    final result = await deleteAccountUsecase.deleteAccount(event.password);
    result.fold(
      (l) => emit(DeleteAccountError(l.message)),
      (r) => emit(DeleteAccountSuccess()),
    );
  }
}
