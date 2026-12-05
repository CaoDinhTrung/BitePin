import 'package:equatable/equatable.dart';

import '../../domain/entities/profile_entity.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.isSaving = false,
    this.failureMessage,
    this.noticeMessage,
  });
  final Profile? profile;
  final bool isLoading;
  final bool isSaving;
  final String? failureMessage;
  final String? noticeMessage;

  ProfileState copyWith({
    Profile? profile,
    bool? isLoading,
    bool? isSaving,
    String? failureMessage,
    bool clearFailure = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) => ProfileState(
    profile: profile ?? this.profile,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    failureMessage: clearFailure ? null : failureMessage ?? this.failureMessage,
    noticeMessage: clearNotice ? null : noticeMessage ?? this.noticeMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    isLoading,
    isSaving,
    failureMessage,
    noticeMessage,
  ];
}
