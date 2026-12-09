import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/auth_user.dart';
import 'secure_storage.dart';

class AuthService {
  static const String baseUrl =
      'https://192.168.100.11/pharmacy_api/';

  static final SecureStorageService _storage =
  SecureStorageService();

  static final Future<http.Client> _client =
  _createHttpClient();

  // Client HTTPS partagé par tous les services.
  static Future<http.Client> get secureClient => _client;

  static Future<http.Client> _createHttpClient() async {
    final certificate = await rootBundle.load(
      'assets/certs/ca.crt',
    );

    final certificateBytes = certificate.buffer.asUint8List(
      certificate.offsetInBytes,
      certificate.lengthInBytes,
    );

    final securityContext = SecurityContext(
      withTrustedRoots: true,
    );

    securityContext.setTrustedCertificatesBytes(
      certificateBytes,
    );

    final ioClient = HttpClient(
      context: securityContext,
    );

    return IOClient(ioClient);
  }

  static Future<AuthUser> login(
      String email,
      String password,
      ) async {
    final client = await secureClient;

    final response = await client.post(
      Uri.parse('${baseUrl}auth/login.php'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      final user = Map<String, dynamic>.from(
        data['user'],
      );

      await _storage.saveToken(
        data['token'].toString(),
      );

      user['token'] = data['token'];

      return AuthUser.fromJson(user);
    }

    throw Exception(
      data['message'] ?? 'Login failed',
    );
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final client = await secureClient;

    final response = await client.post(
      Uri.parse('${baseUrl}auth/register.php'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Registration failed',
      );
    }
  }

  static Future<void> logout(String token) async {
    try {
      final client = await secureClient;

      final response = await client.post(
        Uri.parse('${baseUrl}auth/logout.php'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Logout failed',
        );
      }
    } finally {
      await _storage.deleteToken();
    }
  }

  static Future<String> uploadProfileImage({
    required File imageFile,
    required String token,
  }) async {
    final client = await secureClient;

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${baseUrl}profile/upload_profile_image.php',
      ),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.files.add(
      await http.MultipartFile.fromPath(
        'profile_image',
        imageFile.path,
      ),
    );

    final streamedResponse = await client.send(
      request,
    ).timeout(const Duration(seconds: 30));

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return data['user']['profile_image'].toString();
    }

    throw Exception(
      data['message'] ?? 'Profile image upload failed',
    );
  }
}