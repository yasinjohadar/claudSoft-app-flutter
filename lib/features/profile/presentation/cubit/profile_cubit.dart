import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileCubit(this._profileRepository) : super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());

    final result = await _profileRepository.getProfile();

    result.when(
      success: (user) => emit(ProfileLoaded(user)),
      error: (message) => emit(ProfileError(message)),
    );
  }
}
