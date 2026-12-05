import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_profile_repository.dart';
import 'profile_state.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());
  final IProfileRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.getProfile();
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, failureMessage: failure.message),
      ),
      (profile) => emit(
        state.copyWith(profile: profile, isLoading: false, clearFailure: true),
      ),
    );
  }

  Future<void> updateProfile({String? fullName}) async {
    final current = state.profile;
    if (current == null) return;
    emit(state.copyWith(isSaving: true, clearFailure: true, clearNotice: true));
    final result = await _repository.updateProfile(fullName: fullName);
    result.fold(
      (failure) => emit(
        state.copyWith(isSaving: false, failureMessage: failure.message),
      ),
      (profile) => emit(
        state.copyWith(
          profile: profile,
          isSaving: false,
          noticeMessage: 'Đã cập nhật hồ sơ.',
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> updateProfileImage({
    required String filePath,
    required String purpose,
  }) async {
    if (purpose != 'avatar' && purpose != 'cover') return;
    emit(state.copyWith(isSaving: true, clearFailure: true, clearNotice: true));
    final upload = await _repository.uploadProfileImage(
      filePath: filePath,
      purpose: purpose,
    );
    final url = upload.fold((failure) {
      emit(state.copyWith(isSaving: false, failureMessage: failure.message));
      return null;
    }, (value) => value);
    if (url == null) return;
    final update = await _repository.updateProfile(
      avatarUrl: purpose == 'avatar' ? url : null,
      coverUrl: purpose == 'cover' ? url : null,
    );
    update.fold(
      (failure) => emit(
        state.copyWith(isSaving: false, failureMessage: failure.message),
      ),
      (profile) => emit(
        state.copyWith(
          profile: profile,
          isSaving: false,
          noticeMessage: 'Đã cập nhật ảnh hồ sơ.',
          clearFailure: true,
        ),
      ),
    );
  }
}
