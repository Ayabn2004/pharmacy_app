import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_user.dart';
import '../services/profile_service.dart';
import 'auth_provider.dart';

class ProfileNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  // =========================
  // UPDATE PROFILE
  // =========================
  Future<void> updateProfile({
    required AuthUser user,
    required String name,
    required String email,
    String? currentPassword,
    String? newPassword,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    state = true;

    try {
      final updatedUser = await ProfileService.updateProfile(
        user: user,
        name: name,
        email: email,
        currentPassword: currentPassword,
        newPassword: newPassword,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

      // Actualiser l'utilisateur connecté
      ref.read(authProvider.notifier).updateUser(updatedUser);
    } finally {
      state = false;
    }
  }

  // =========================
  // UPLOAD PROFILE IMAGE
  // =========================
  Future<void> uploadProfileImage({
    required AuthUser user,
    required File image,
  }) async {
    state = true;

    try {
      final updatedUser =
      await ProfileService.uploadProfileImage(
        user: user,
        image: image,
      );

      // Actualiser l'utilisateur connecté
      ref.read(authProvider.notifier).updateUser(updatedUser);
    } finally {
      state = false;
    }
  }
}

// =========================
// PROFILE PROVIDER
// =========================
final profileProvider =
NotifierProvider<ProfileNotifier, bool>(
  ProfileNotifier.new,
);