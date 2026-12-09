import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';

class AuthNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() {
    return null;
  }

  // =========================
  // LOGIN
  // =========================
  Future<void> login(
      String email,
      String password,
      ) async {
    state = await AuthService.login(email, password);
  }

  // =========================
  // REGISTER
  // =========================
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    await AuthService.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    if (state == null) return;

    try {
      await AuthService.logout(state!.token);
    } finally {
      state = null;
    }
  }

  // =========================
  // UPDATE USER
  // =========================
  void updateUser(AuthUser updatedUser) {
    state = updatedUser;
  }
}

// =========================
// AUTH PROVIDER
// =========================
final authProvider =
NotifierProvider<AuthNotifier, AuthUser?>(
  AuthNotifier.new,
);
