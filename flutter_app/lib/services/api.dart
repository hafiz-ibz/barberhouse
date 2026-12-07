
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class Api {
  static String? token;

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Uri _uri(String path) =>
      Uri.parse('${AppConfig.baseUrl}$path');

  static dynamic _handle(http.Response r) {
    dynamic body;

    try {
      body = jsonDecode(r.body);
    } catch (_) {
      throw ApiException(
        'Respon server tidak valid (${r.statusCode})',
      );
    }

    if (r.statusCode >= 200 && r.statusCode < 300) {
      return body['data'];
    }

    throw ApiException(
      body['message'] ?? 'Terjadi kesalahan',
    );
  }

  static Future<dynamic> _run(
    Future<http.Response> Function() call,
  ) async {
    try {
      return _handle(
        await call().timeout(const Duration(seconds: 30)),
      );
    } on http.ClientException {
      throw ApiException('Tidak dapat terhubung ke server');
    } on Exception catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Permintaan gagal / timeout');
    }
  }

  static Future<dynamic> get(String path) =>
      _run(() => http.get(_uri(path), headers: _headers));

  static Future<dynamic> postJson(String path, Map body) =>
      _run(() => http.post(
            _uri(path),
            headers: {
              ..._headers,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          ));

  static Future<dynamic> putJson(String path, Map body) =>
      _run(() => http.put(
            _uri(path),
            headers: {
              ..._headers,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          ));

  static Future<dynamic> patchJson(String path, Map body) =>
      _run(() => http.patch(
            _uri(path),
            headers: {
              ..._headers,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          ));

  static Future<dynamic> delete(String path) =>
      _run(() => http.delete(_uri(path), headers: _headers));

  // Multipart upload yang kompatibel dengan Chrome dan Android.
  static Future<dynamic> multipart(
    String method,
    String path,
    Map<String, String> fields, {
    Uint8List? imageBytes,
    String? imageFilename,
  }) =>
      _run(() async {
        final req = http.MultipartRequest(method, _uri(path));

        req.headers.addAll(_headers);
        req.fields.addAll(fields);

        if (imageBytes != null) {
          req.files.add(
            http.MultipartFile.fromBytes(
              'image',
              imageBytes,
              filename: imageFilename ?? 'image.jpg',
            ),
          );
        }

        return http.Response.fromStream(await req.send());
      });
}
