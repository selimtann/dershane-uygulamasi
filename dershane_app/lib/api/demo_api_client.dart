import 'dart:convert';

import 'package:http/http.dart' as http;

abstract final class DemoConfig {
  static const enabled = bool.fromEnvironment('DEMO_MODE');
  static const apiUrl = String.fromEnvironment('API_BASE_URL');
  static const usesSnapshot = enabled && apiUrl == '';
  static const password = 'Dershane-Demo!';

  static String email(String role) => '$role@demo.dershane.invalid';
}

class DemoApiClient extends http.BaseClient {
  DemoApiClient({Future<Map<String, dynamic>> Function()? load})
      : _load = load ?? _downloadSnapshot;

  final Future<Map<String, dynamic>> Function() _load;
  Future<Map<String, dynamic>>? _snapshot;

  static Future<Map<String, dynamic>> _downloadSnapshot() async {
    final response = await http.get(Uri.base.resolve('demo-data.json'));
    if (response.statusCode != 200) {
      throw http.ClientException('Demo verisi yüklenemedi.', response.request?.url);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _data() async {
    try {
      return await (_snapshot ??= _load());
    } catch (_) {
      _snapshot = null;
      rethrow;
    }
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = Uri.decodeComponent(request.url.path);
    if (request.method == 'POST' && path == '/api/login/' &&
        request is http.Request) {
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      final data = await _data();
      final account = payload['password'] == DemoConfig.password
          ? (data['accounts'] as Map)[payload['email']]
          : null;
      return _response(account ?? {'status': 'error'}, 200);
    }
    if (request.method != 'GET') {
      return _response({'status': 'error', 'message': 'Demo salt okunurdur.'}, 405);
    }
    final parameters = request.url.queryParameters.entries.toList()
      ..sort((left, right) => left.key.compareTo(right.key));
    final query = parameters.map((entry) => '${entry.key}=${entry.value}').join('&');
    final key = query.isEmpty ? path : '$path?$query';
    final data = await _data();
    final result = (data['responses'] as Map)[key];
    return result == null
        ? _response({'status': 'error'}, 404)
        : _response(result, 200);
  }

  http.StreamedResponse _response(Object body, int statusCode) {
    return http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(body))),
      statusCode,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }
}
