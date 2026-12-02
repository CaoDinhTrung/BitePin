import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/core/failures.dart';
import '../../domain/entities/certificate_moderation.dart';
import '../use_cases/admin_moderation_use_cases.dart';

sealed class AdminModerationState {
  const AdminModerationState();
}

class AdminModerationInitial extends AdminModerationState {
  const AdminModerationInitial();
}

class AdminModerationLoading extends AdminModerationState {
  const AdminModerationLoading();
}

class AdminModerationLoaded extends AdminModerationState {
  const AdminModerationLoaded(this.items);

  final List<CertificateModeration> items;
}

class AdminModerationActionLoading extends AdminModerationState {
  const AdminModerationActionLoading({required this.items, required this.id});

  final List<CertificateModeration> items;
  final String id;
}

class AdminModerationFailure extends AdminModerationState {
  const AdminModerationFailure({required this.failure, required this.items});

  final Failure failure;
  final List<CertificateModeration> items;
}

@injectable
class AdminModerationCubit extends Cubit<AdminModerationState> {
  AdminModerationCubit(this._listPending, this._approve, this._reject)
    : super(const AdminModerationInitial());

  final ListPendingCertificatesUseCase _listPending;
  final ApproveCertificateUseCase _approve;
  final RejectCertificateUseCase _reject;

  List<CertificateModeration> _items = const [];

  List<CertificateModeration> get items => _items;

  Future<void> loadPending({int limit = 50, int offset = 0}) async {
    emit(const AdminModerationLoading());
    final result = await _listPending(limit: limit, offset: offset);
    result.fold(
      (failure) =>
          emit(AdminModerationFailure(failure: failure, items: _items)),
      (items) {
        _items = items;
        emit(AdminModerationLoaded(_items));
      },
    );
  }

  Future<void> approve(String certificateId) async {
    emit(AdminModerationActionLoading(items: _items, id: certificateId));
    final result = await _approve(certificateId);
    result.fold(
      (failure) =>
          emit(AdminModerationFailure(failure: failure, items: _items)),
      (_) => loadPending(),
    );
  }

  Future<void> reject({
    required String certificateId,
    required String reviewNote,
  }) async {
    emit(AdminModerationActionLoading(items: _items, id: certificateId));
    final result = await _reject(
      certificateId: certificateId,
      reviewNote: reviewNote,
    );
    result.fold(
      (failure) =>
          emit(AdminModerationFailure(failure: failure, items: _items)),
      (_) => loadPending(),
    );
  }
}
