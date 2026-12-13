import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week10_ai_feature_integration/ai/ai_client.dart';
import 'package:week10_ai_feature_integration/ai/ai_service.dart';

class FakeKeyStore implements ApiKeyStore {
  FakeKeyStore(this.key);

  String? key;

  @override
  Future<String?> readKey() async => key;

  @override
  Future<void> writeKey(String value) async => key = value;
}

http.Response geminiSuccess(String text) => http.Response(
      jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': text}
              ]
            }
          }
        ]
      }),
      200,
      headers: {'Content-Type': 'application/json'},
    );

void main() {
  const apiUrl = 'https://example.test/generate';

  test('sukses: respons ter-parse jadi teks dan key dipakai di URL', () async {
    final store = FakeKeyStore('rahasia');
    Uri? capturedUri;
    Map<String, dynamic>? capturedBody;
    final service = AiService(
      apiUrl: apiUrl,
      store: store,
      client: MockClient((request) async {
        capturedUri = request.url;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return geminiSuccess('Jawaban AI.');
      }),
    );

    final result = await service.ask('Halo AI');

    expect(result, 'Jawaban AI.');
    expect(capturedUri.toString(), contains('key=rahasia'));
    expect(capturedBody!['contents'][0]['parts'][0]['text'], 'Halo AI');
  });

  test('gagal: status non-200 melempar AiException', () async {
    final service = AiService(
      apiUrl: apiUrl,
      store: FakeKeyStore('rahasia'),
      client: MockClient((_) async => http.Response('error', 503)),
    );

    expect(
      service.ask('Halo'),
      throwsA(
        isA<AiException>().having(
          (error) => error.message,
          'message',
          'Gagal memanggil AI API: 503',
        ),
      ),
    );
  });

  test('tepi: API key kosong melempar pesan ramah tanpa request', () async {
    var called = false;
    final service = AiService(
      apiUrl: apiUrl,
      store: FakeKeyStore(null),
      client: MockClient((_) async {
        called = true;
        return geminiSuccess('tidak dipakai');
      }),
    );

    expect(
      service.ask('Halo'),
      throwsA(
        isA<AiException>().having(
          (error) => error.message,
          'message',
          'API key tidak tersedia. Silakan atur di pengaturan.',
        ),
      ),
    );
    expect(called, isFalse);
  });

  test('tepi: respons tanpa candidates ditolak', () async {
    final service = AiService(
      apiUrl: apiUrl,
      store: FakeKeyStore('rahasia'),
      client: MockClient((_) async => http.Response('{"candidates": []}', 200)),
    );

    expect(
      service.ask('Halo'),
      throwsA(
        isA<AiException>().having(
          (error) => error.message,
          'message',
          'Respons AI kosong.',
        ),
      ),
    );
  });

  test('saveApiKey menulis ke secure storage abstraction', () async {
    final store = FakeKeyStore(null);
    final service = AiService(apiUrl: apiUrl, store: store);

    await service.saveApiKey('kunci-baru');

    expect(store.key, 'kunci-baru');
  });
}
