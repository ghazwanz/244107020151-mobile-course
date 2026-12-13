import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_client.dart';
import 'secure_api_key_store.dart';

/// Integrasi Gemini `generateContent` sesuai codelab Minggu 10.
class AiService implements AiClient {
  AiService({
    http.Client? client,
    ApiKeyStore? store,
    this.apiUrl = defaultApiUrl,
  })  : _client = client ?? http.Client(),
        _store = store ?? SecureApiKeyStore();

  static const defaultApiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  final http.Client _client;
  final ApiKeyStore _store;
  final String apiUrl;

  @override
  Future<String> ask(String question) async {
    final apiKey = await _store.readKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const AiException(
          'API key tidak tersedia. Silakan atur di pengaturan.');
    }

    final response = await _client.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': question}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw AiException('Gagal memanggil AI API: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    final parts = candidates?.isNotEmpty ?? false
        ? (candidates!.first as Map<String, dynamic>)['content']['parts']
            as List<dynamic>?
        : null;
    final text = parts?.isNotEmpty ?? false
        ? (parts!.first as Map<String, dynamic>)['text'] as String?
        : null;
    if (text == null || text.isEmpty) {
      throw const AiException('Respons AI kosong.');
    }
    return text;
  }

  Future<void> saveApiKey(String key) => _store.writeKey(key);
}

class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}
