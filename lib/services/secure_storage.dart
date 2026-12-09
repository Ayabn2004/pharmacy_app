import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage =
  FlutterSecureStorage();

  // ==============================
  // TOKEN MANAGEMENT
  // ==============================

  static const String _tokenKey = 'auth_token';

  // Save token
  Future<void> saveToken(String token) async {
    await _storage.write(
      key: _tokenKey,
      value: token,
    );
  }

  // Get token
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Delete token
  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // ==============================
  // SEARCH HISTORY MANAGEMENT
  // ==============================

  static const String _searchHistoryKey = 'search_history';

  // Get search history
  Future<List<String>> getSearchHistory() async {
    final data = await _storage.read(
      key: _searchHistoryKey,
    );

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.cast<String>();
    } catch (e) {
      return [];
    }
  }

  // Save a new search
  Future<void> saveSearch(String search) async {
    final value = search.trim();

    if (value.isEmpty) return;

    List<String> history = await getSearchHistory();

    // Remove duplicates
    history.removeWhere(
          (item) => item.toLowerCase() == value.toLowerCase(),
    );

    // Add newest search first
    history.insert(0, value);

    // Keep only the last 20 searches
    if (history.length > 20) {
      history = history.sublist(0, 20);
    }

    await _storage.write(
      key: _searchHistoryKey,
      value: jsonEncode(history),
    );
  }

  // Remove one search
  Future<void> removeSearch(String search) async {
    List<String> history = await getSearchHistory();

    history.removeWhere(
          (item) => item.toLowerCase() == search.toLowerCase(),
    );

    await _storage.write(
      key: _searchHistoryKey,
      value: jsonEncode(history),
    );
  }

  // Clear all search history
  Future<void> clearSearchHistory() async {
    await _storage.delete(
      key: _searchHistoryKey,
    );
  }
}
