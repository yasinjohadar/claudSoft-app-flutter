import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final ProfileRepository _profileRepository;

  EditProfileCubit(this._profileRepository) : super(EditProfileInitial());

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String bio,
  }) async {
    emit(EditProfileLoading());

    final result = await _profileRepository.updateProfile(
      name: name,
      phone: phone,
      bio: bio,
    );

    result.when(
      success: (user) => emit(EditProfileSuccess(user)),
      error: (message) => emit(EditProfileError(message)),
    );
  }
}
