// ═══════════════════════════════════════════════════════
//  Auth BLoC
// ═══════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:learning_guided/core/errors/failures.dart';
import 'package:learning_guided/core/network/api_client.dart';
import 'package:learning_guided/core/services/storage_service.dart';
import 'package:learning_guided/data/datasources/remote/remote_data_sources.dart';
import 'package:learning_guided/data/repositories/repository_impl.dart';
import 'package:learning_guided/domain/repositories/repositories.dart';
import '../../../domain/entities/entities.dart';

// ── Events ────────────────────────────────────────────
abstract class AuthEvent extends Equatable {
  @override List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  AuthLoginRequested({required this.email, required this.password});
  @override List<Object?> get props => [email];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  AuthRegisterRequested({required this.name, required this.email, required this.password});
  @override List<Object?> get props => [email];
}

class AuthLogoutRequested extends AuthEvent {}
class AuthCheckRequested extends AuthEvent {}

// ── States ────────────────────────────────────────────
abstract class AuthState extends Equatable {
  @override List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  AuthAuthenticated(this.user);
  @override List<Object?> get props => [user.id];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthRepository? _repo;
  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
  }

  // ── Lazy-init repository (needs async StorageService) ─
  Future<AuthRepository> _getRepo() async {
    if (_repo != null) return _repo!;
    final storage = await StorageService.init();
    final client  = ApiClient();
    _repo = AuthRepositoryImpl(
      remote:  AuthRemoteDataSource(client),
      storage: storage,
    );
    return _repo!;
  }

  Future<void> _onCheck(
      AuthCheckRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final repo = await _getRepo();
      final user = await repo.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }


  // ── Login ─────────────────────────────────────────────
  Future<void> _onLogin(
      AuthLoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final repo = await _getRepo();
      final user = await repo.login(
        email:    e.email,
        password: e.password,
      );
      emit(AuthAuthenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    } catch (_) {
      emit(AuthError('حدث خطأ غير متوقع، حاول مرة أخرى'));
    }
  }

  // ── Register ──────────────────────────────────────────
  Future<void> _onRegister(
      AuthRegisterRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final repo = await _getRepo();
      final user = await repo.register(
        name:     e.name,
        email:    e.email,
        password: e.password,
      );
      emit(AuthAuthenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    } catch (_) {
      emit(AuthError('حدث خطأ غير متوقع، حاول مرة أخرى'));
    }
  }

  // ── Logout ────────────────────────────────────────────
  Future<void> _onLogout(
      AuthLogoutRequested e, Emitter<AuthState> emit) async {
    try {
      final repo = await _getRepo();
      await repo.logout();
    } catch (_) {
      // Clear locally even if server call fails
    }
    emit(AuthUnauthenticated());
  }
}
