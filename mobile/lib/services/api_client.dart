import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  final String baseUrl;
  final http.Client _client;

  /// Diisi AuthService setelah login; hanya untuk tampilan (bukan untuk autentikasi).
  static String currentUserId = '';
  static String currentUserRole = 'pasien';
  static String? currentUserEmail;

  /// Mengambil Firebase ID Token terbaru (otomatis diperbarui oleh Firebase SDK).
  /// Di-set sekali di main.dart.
  static Future<String?> Function()? tokenProvider;

  ApiClient({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _client = client ?? http.Client();

  Future<Map<String, String>> _buildHeaders({bool json = true}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (json) headers['Content-Type'] = 'application/json';
    final token = await tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String path) async {
    final response = await _client
        .get(Uri.parse('$baseUrl$path'), headers: await _buildHeaders())
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await _client
        .post(Uri.parse('$baseUrl$path'),
            headers: await _buildHeaders(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final response = await _client
        .put(Uri.parse('$baseUrl$path'),
            headers: await _buildHeaders(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final response = await _client
        .patch(Uri.parse('$baseUrl$path'),
            headers: await _buildHeaders(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<dynamic> delete(String path) async {
    final response = await _client
        .delete(Uri.parse('$baseUrl$path'), headers: await _buildHeaders())
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<dynamic> postMultipart(
      String path, Map<String, String> fields, File? imageFile) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll(await _buildHeaders(json: false));

    request.fields.addAll(fields);

    if (imageFile != null && await imageFile.exists()) {
      final fileStream = http.ByteStream(imageFile.openRead());
      final length = await imageFile.length();
      final multipartFile = http.MultipartFile(
        'proof',
        fileStream,
        length,
        filename: imageFile.path.split('/').last,
      );
      request.files.add(multipartFile);
    }

    final streamedResponse =
        await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamedResponse);
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
          'Respons server tidak dapat dibaca (HTTP ${response.statusCode}).',
          response.statusCode);
    }
    if (json['success'] == true) {
      return json['data'];
    }
    throw ApiException(
        json['message'] as String? ?? 'Permintaan gagal.', response.statusCode);
  }
}