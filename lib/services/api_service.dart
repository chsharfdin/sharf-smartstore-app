import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

/// Thrown when an API call fails, carrying the parsed error body when possible
/// so screens can show a meaningful message instead of a generic one.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  ApiException(this.statusCode, this.message, {this.errors});

  @override
  String toString() => message;
}

/// Thin wrapper around http that:
///  - attaches the JWT bearer token to authenticated requests
///  - automatically refreshes an expired access token once and retries
///  - turns non-2xx responses into ApiException with a readable message
class ApiService {
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await TokenStorage.getAccessToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static String _extractErrorMessage(Map<String, dynamic> body) {
    if (body.containsKey('detail')) return body['detail'].toString();
    // DRF field errors: {"field": ["error message"]}
    final firstKey = body.keys.isNotEmpty ? body.keys.first : null;
    if (firstKey != null) {
      final value = body[firstKey];
      if (value is List && value.isNotEmpty) return '$firstKey: ${value.first}';
      return '$firstKey: $value';
    }
    return 'Something went wrong. Please try again.';
  }

  static Future<bool> _tryRefreshToken() async {
    final refresh = await TokenStorage.getRefreshToken();
    if (refresh == null) return false;

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.tokenRefresh),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refresh}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await TokenStorage.saveAccessToken(data['access']);
        return true;
      }
    } catch (_) {}
    return false;
  }

  static dynamic _decode(http.Response response) {
    if (response.body.isEmpty) return {};
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {};
    }
  }

  static Future<dynamic> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _decode(response);
    }
    final body = _decode(response);
    final message = body is Map<String, dynamic> ? _extractErrorMessage(body) : 'Something went wrong.';
    throw ApiException(response.statusCode, message, errors: body is Map<String, dynamic> ? body : null);
  }

  /// GET request. Set [auth] to true for endpoints requiring login.
  static Future<dynamic> get(String url, {bool auth = false}) async {
    var headers = await _headers(auth: auth);
    var response = await http.get(Uri.parse(url), headers: headers);

    if (response.statusCode == 401 && auth) {
      if (await _tryRefreshToken()) {
        headers = await _headers(auth: auth);
        response = await http.get(Uri.parse(url), headers: headers);
      }
    }
    return _handleResponse(response);
  }

  static Future<dynamic> post(String url, {Map<String, dynamic>? body, bool auth = false}) async {
    var headers = await _headers(auth: auth);
    var response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));

    if (response.statusCode == 401 && auth) {
      if (await _tryRefreshToken()) {
        headers = await _headers(auth: auth);
        response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));
      }
    }
    return _handleResponse(response);
  }

  static Future<dynamic> put(String url, {Map<String, dynamic>? body, bool auth = true}) async {
    var headers = await _headers(auth: auth);
    var response = await http.put(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));

    if (response.statusCode == 401 && auth) {
      if (await _tryRefreshToken()) {
        headers = await _headers(auth: auth);
        response = await http.put(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));
      }
    }
    return _handleResponse(response);
  }

  static Future<dynamic> patch(String url, {Map<String, dynamic>? body, bool auth = true}) async {
    var headers = await _headers(auth: auth);
    var response = await http.patch(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));

    if (response.statusCode == 401 && auth) {
      if (await _tryRefreshToken()) {
        headers = await _headers(auth: auth);
        response = await http.patch(Uri.parse(url), headers: headers, body: jsonEncode(body ?? {}));
      }
    }
    return _handleResponse(response);
  }

  static Future<dynamic> delete(String url, {bool auth = true}) async {
    var headers = await _headers(auth: auth);
    var response = await http.delete(Uri.parse(url), headers: headers);

    if (response.statusCode == 401 && auth) {
      if (await _tryRefreshToken()) {
        headers = await _headers(auth: auth);
        response = await http.delete(Uri.parse(url), headers: headers);
      }
    }
    return _handleResponse(response);
  }
}
