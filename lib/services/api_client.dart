import 'dart:convert';
import 'package:http/http.dart' as http;

const _kBaseUrl = 'http://10.31.19.70/localconnect';

class ApiException implements Exception {
  final String message;
  final int statusCode;

  const ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _http;

  ApiClient({http.Client? client}) : _http = client ?? http.Client();

  Future<dynamic> get(String path, {Map<String, String>? params}) async {
    final uri =
        Uri.parse('$_kBaseUrl$path').replace(queryParameters: params);
    final response = await _http.get(uri);
    return _parse(response);
  }

  Future<dynamic> post(String path,
      {Map<String, String>? body}) async {
    final uri = Uri.parse('$_kBaseUrl$path');
    final response = await _http.post(uri, body: body);
    return _parse(response);
  }

  Future<dynamic> put(String path,
      {required Map<String, dynamic> json}) async {
    final uri = Uri.parse('$_kBaseUrl$path');
    final response = await _http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(json),
    );
    return _parse(response);
  }

  dynamic _parse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map<String, dynamic> && body.containsKey('data')) {
        return body['data'];
      }
      return body;
    }
    final message = (body is Map<String, dynamic>)
        ? (body['error'] as String? ?? 'Request failed')
        : 'Request failed (${response.statusCode})';
    throw ApiException(message, response.statusCode);
  }
}
