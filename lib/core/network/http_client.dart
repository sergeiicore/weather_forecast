import 'dart:convert';

import 'package:http/http.dart' as http;

class HttpClient {
  HttpClient(this.client);

  final http.Client client;
  void close() => client.close();
  static const _timeout = Duration(seconds: 15);

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final response = await client.get(uri).timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'HTTP request returned ${response.statusCode}',
        uri,
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
