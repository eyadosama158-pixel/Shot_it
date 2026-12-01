import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({AuthService? authService})
    : _authService = authService ?? AuthService();

  // Current User
  User? get currentUser => _authService.currentUser;

  // Auth State Changes
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  // Register
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _authService.register(name: name, email: email, password: password);
  }

  // Login
  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _authService.login(email: email, password: password);
  }

  // Forgot Password
  Future<void> forgotPassword(String email) {
    return _authService.forgotPassword(email);
  }

  // Logout
  Future<void> logout() {
    return _authService.logout();
  }
}
