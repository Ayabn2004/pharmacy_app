import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/auth_user.dart';
import 'auth_service.dart';

class ProfileService {
  // =========================
  // DECODER LA REPONSE PHP
  // =========================
  static Map<String, dynamic> _decodeResponse(
      http.Response response,
      ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Réponse serveur invalide');
    } catch (e) {
      throw Exception(
        'Réponse PHP invalide (${response.statusCode}) : '
            '${response.body}',
      );
    }
  }

  // =========================
  // RECUPERER L'UTILISATEUR ACTUALISE
  // =========================
  static AuthUser _getUpdatedUser(
      http.Response response,
      AuthUser user,
      ) {
    final data = _decodeResponse(response);

    if (response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ??
            'Échec de la modification du profil',
      );
    }

    if (data['user'] == null || data['user'] is! Map) {
      throw Exception(
        'Informations utilisateur absentes',
      );
    }

    final userData = Map<String, dynamic>.from(
      data['user'],
    );

    // Conserver les anciennes informations
    // si PHP ne renvoie pas certains champs.
    userData['id'] ??= user.id;
    userData['name'] ??= user.name;
    userData['email'] ??= user.email;
    userData['role'] ??= user.role;
    userData['address'] ??= user.address;
    userData['latitude'] ??= user.latitude;
    userData['longitude'] ??= user.longitude;

    // Conserver le token de la session.
    userData['token'] = user.token;

    // Conserver l'ancienne photo uniquement
    // si PHP ne renvoie pas de nouvelle valeur.
    userData['profile_image'] ??= user.profileImage;

    debugPrint(
      'PHOTO PROFIL RECUE : ${userData['profile_image']}',
    );

    return AuthUser.fromJson(userData);
  }

  // =========================
  // UPDATE PROFILE
  // =========================
  static Future<AuthUser> updateProfile({
    required AuthUser user,
    required String name,
    required String email,
    String? currentPassword,
    String? newPassword,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse(
      '${AuthService.baseUrl}profile/update_profile.php',
    );

    final client = await AuthService.secureClient;

    final response = await client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${user.token}',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'current_password': currentPassword ?? '',
        'new_password': newPassword ?? '',
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      }),
    ).timeout(
      const Duration(seconds: 30),
    );

    return _getUpdatedUser(response, user);
  }

  // =========================
  // UPLOAD PROFILE IMAGE
  // =========================
  static Future<AuthUser> uploadProfileImage({
    required AuthUser user,
    required File image,
  }) async {
    if (!await image.exists()) {
      throw Exception(
        'Le fichier image est introuvable',
      );
    }

    final uri = Uri.parse(
      '${AuthService.baseUrl}profile/upload_profile_image.php',
    );

    // Utiliser le client HTTPS sécurisé.
    final client = await AuthService.secureClient;

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.headers['Authorization'] =
    'Bearer ${user.token}';

    request.headers['Accept'] = 'application/json';

    request.files.add(
      await http.MultipartFile.fromPath(
        'profile_image',
        image.path,
      ),
    );

    // Envoyer la photo.
    final streamedResponse = await client.send(
      request,
    ).timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    debugPrint(
      'UPLOAD STATUS : ${response.statusCode}',
    );

    debugPrint(
      'UPLOAD RESPONSE : ${response.body}',
    );

    // Récupérer le nouvel utilisateur et sa photo.
    return _getUpdatedUser(response, user);
  }
}