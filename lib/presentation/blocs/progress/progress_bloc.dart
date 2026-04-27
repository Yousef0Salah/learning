// ═══════════════════════════════════════════════════════
//  Progress BLoC — Wired to /api/analytics
// ═══════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/network/api_client.dart';
import '../../../data/datasources/remote/remote_data_sources.dart';
import '../../../data/repositories/repository_impl.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/repositories.dart';

// ── Events ────────────────────────────────────────────
abstract class ProgressEvent extends Equatable {
  @override List<Object?> get props => [];
}

class ProgressLoadRequested extends ProgressEvent {
  final String userId;
  ProgressLoadRequested(this.userId);
  @override List<Object?> get props => [userId];
}

class ProgressRefreshRequested extends ProgressEvent {
  final String userId;
  ProgressRefreshRequested(this.userId);
  @override List<Object?> get props => [userId];
}

// ── States ────────────────────────────────────────────
abstract class ProgressState extends Equatable {
  @override List<Object?> get props => [];
}

class ProgressInitial extends ProgressState {}
class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final ProgressEntity progress;
  final bool isRefreshing;

  ProgressLoaded({required this.progress, this.isRefreshing = false});

  ProgressLoaded copyWith({
    ProgressEntity? progress,
    bool? isRefreshing,
  }) => ProgressLoaded(
    progress:     progress     ?? this.progress,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );

  @override List<Object?> get props => [progress, isRefreshing];
}

class ProgressError extends ProgressState {
  final String message;
  ProgressError(this.message);
  @override List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────
class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  ProgressRepository? _repo;

  ProgressBloc() : super(ProgressInitial()) {
    on<ProgressLoadRequested>(_onLoad);
    on<ProgressRefreshRequested>(_onRefresh);
  }

  ProgressRepository _getRepo() {
    _repo ??= ProgressRepositoryImpl(ProgressRemoteDataSource(ApiClient()));
    return _repo!;
  }

  Future<void> _onLoad(
      ProgressLoadRequested e, Emitter<ProgressState> emit) async {
    emit(ProgressLoading());
    try {
      final progress = await _getRepo().getUserProgress(e.userId);
      emit(ProgressLoaded(progress: progress));
    } catch (_) {
      emit(ProgressError('فشل تحميل بيانات التقدم'));
    }
  }

  Future<void> _onRefresh(
      ProgressRefreshRequested e, Emitter<ProgressState> emit) async {
    if (state is! ProgressLoaded) return;
    final cur = state as ProgressLoaded;
    emit(cur.copyWith(isRefreshing: true));
    try {
      final progress = await _getRepo().getUserProgress(e.userId);
      emit(ProgressLoaded(progress: progress));
    } catch (_) {
      emit(cur.copyWith(isRefreshing: false));
    }
  }
}
