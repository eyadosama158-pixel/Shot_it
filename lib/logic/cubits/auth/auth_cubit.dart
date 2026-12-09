import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit({AuthRepository? authRepository})
    : _authRepository = authRepository ?? AuthRepository(),
      super(AuthInitial()) {
    final user = _authRepository.currentUser;
    if (user != null && user.emailVerified) {
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  // Register
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    try {
      await _authRepository.register(
        name: name,
        email: email,
        password: password,
      );

      emit(AuthEmailVerificationRequired());
    } on FirebaseAuthException catch (e) {
      emit(AuthError(e.message ?? 'Registration failed'));
    } catch (e) {
      emit(AuthError('Something went wrong'));
    }
  }

  // Login
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    try {
      final credential = await _authRepository.login(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null || !user.emailVerified) {
        emit(AuthUnauthenticated());
        return;
      }

      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(e.message ?? 'Login failed'));
    } catch (e) {
      emit(AuthError('Something went wrong'));
    }
  }

  // Forgot Password
  Future<void> forgotPassword(String email) async {
    emit(AuthLoading());

    try {
      await _authRepository.forgotPassword(email);

      emit(AuthPasswordResetSent());
    } on FirebaseAuthException catch (e) {
      emit(AuthError(e.message ?? 'Password reset failed'));
    } catch (e) {
      emit(AuthError('Something went wrong'));
    }
  }

  // Logout
  Future<void> logout() async {
    emit(AuthLoading());

    try {
      await _authRepository.logout();

      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('Logout failed'));
    }
  }
}
