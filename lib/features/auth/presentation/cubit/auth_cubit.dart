import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../domain/user.dart';

enum AuthStatus { unknown, unauthenticated, authenticating, authenticated, error }

final class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user, this.errorMessage});

  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get isBusy => status == AuthStatus.authenticating;

  AuthState copyWith({AuthStatus? status, User? user, String? errorMessage}) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, user, errorMessage];
}

/// Mock auth — persists across restarts via [HydratedCubit].
///
/// Login/signup accept any non-empty credentials. Replace with a real
/// repository when a backend exists.
class AuthCubit extends HydratedCubit<AuthState> {
  AuthCubit() : super(const AuthState(status: AuthStatus.unauthenticated));

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(status: AuthStatus.authenticating));
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (email.trim().isEmpty || password.isEmpty) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Email and password are required',
      ));
      return;
    }
    if (!email.contains('@')) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Please enter a valid email address',
      ));
      return;
    }
    if (password.length < 4) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Password must be at least 4 characters',
      ));
      return;
    }

    final user = User(
      id: 'u_${email.hashCode.toUnsigned(20)}',
      name: _nameFromEmail(email),
      email: email.trim(),
    );
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.authenticating));
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Please fill in all required fields',
      ));
      return;
    }
    if (!email.contains('@')) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Please enter a valid email address',
      ));
      return;
    }
    if (password.length < 6) {
      emit(const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Password must be at least 6 characters',
      ));
      return;
    }

    final user = User(
      id: 'u_${email.hashCode.toUnsigned(20)}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim().isEmpty ? null : phone.trim(),
    );
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  Future<void> loginWithProvider(String provider) async {
    emit(state.copyWith(status: AuthStatus.authenticating));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final user = User(
      id: 'u_$provider',
      name: '$provider User',
      email: '$provider@verdore.local',
    );
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  void logout() {
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void clearError() {
    if (state.status == AuthStatus.error) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final cleaned = local.replaceAll(RegExp(r'[^a-zA-Z ]'), ' ').trim();
    if (cleaned.isEmpty) return 'Verdore Member';
    return cleaned
        .split(RegExp(r'\s+'))
        .map((s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1))
        .join(' ');
  }

  @override
  AuthState fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    if (userJson == null) {
      return const AuthState(status: AuthStatus.unauthenticated);
    }
    return AuthState(
      status: AuthStatus.authenticated,
      user: User.fromJson(userJson),
    );
  }

  @override
  Map<String, dynamic>? toJson(AuthState state) {
    // Only persist successful sessions; errors and busy states are transient.
    if (state.status != AuthStatus.authenticated || state.user == null) {
      return {'user': null};
    }
    return {'user': state.user!.toJson()};
  }
}
