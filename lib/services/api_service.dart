import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  ApiService({
    http.Client? client,
    SharedPreferences? initialPreferences,
  })  : _client = client ?? http.Client(),
        _preferences = initialPreferences;

  final http.Client _client;
  SharedPreferences? _preferences;

  static const String baseUrl = 'https://athos-crypto-wallet-manager.vercel.app';
  static const String _sessionCookieKey = 'session_cookie';

  Future<SharedPreferences> get _prefs async {
    _preferences ??= await SharedPreferences.getInstance();
    return _preferences!;
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await _prefs;
    final cookie = prefs.getString(_sessionCookieKey);

    return {
      'Content-Type': 'application/json',
      if (cookie != null && cookie.isNotEmpty) 'Cookie': cookie,
    };
  }

  Future<void> _saveSessionCookie(http.Response response) async {
    final rawCookie = response.headers['set-cookie'];

    if (rawCookie == null || rawCookie.isEmpty) {
      return;
    }

    final sessionCookie = rawCookie.split(';').first;
    final prefs = await _prefs;

    await prefs.setString(_sessionCookieKey, sessionCookie);
  }

  Uri _uri(String path) {
    return Uri.parse('$baseUrl$path');
  }

  Future<dynamic> get(String path) async {
    final response = await _client.get(
      _uri(path),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      _uri(path),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    await _saveSessionCookie(response);

    return _handleResponse(response);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final response = await _client.patch(
      _uri(path),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<dynamic> delete(String path) async {
    final response = await _client.delete(
      _uri(path),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.remove(_sessionCookieKey);
  }

  dynamic _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map<String, dynamic>
        ? body['error'] ?? 'Erro na requisição.'
        : 'Erro na requisição.';

    throw ApiException(
      message: message.toString(),
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  ApiException({
    required this.message,
    required this.statusCode,
  });

  final String message;
  final int statusCode;

  @override
  String toString() {
    return message;
  }
}
