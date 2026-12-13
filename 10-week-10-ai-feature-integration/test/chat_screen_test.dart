import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week10_ai_feature_integration/ai/ai_client.dart';
import 'package:week10_ai_feature_integration/ai/ai_service.dart';
import 'package:week10_ai_feature_integration/features/chat_screen.dart';

class FakeAiClient implements AiClient {
  FakeAiClient(this.reply);

  final String? reply;
  String? lastPrompt;
  bool block = false;
  final Completer<String> gate = Completer<String>();

  @override
  Future<String> ask(String question) async {
    lastPrompt = question;
    if (reply == null) throw const AiException('API sedang down');
    if (block) return gate.future;
    return reply!;
  }
}

Widget buildApp(AiClient client) {
  return ProviderScope(
    overrides: [aiClientProvider.overrideWithValue(client)],
    child: const MaterialApp(home: ChatScreen()),
  );
}

Future<void> submit(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('chatInputField')), text);
  await tester.tap(find.byKey(const Key('sendButton')));
  await tester.pump();
}

void main() {
  testWidgets('loading muncul lalu jawaban AI tampil', (tester) async {
    final client = FakeAiClient('Halo, saya asisten kampus.')..block = true;
    await tester.pumpWidget(buildApp(client));

    await submit(tester, 'Jadwal hari Senin?');
    expect(find.byKey(const Key('loadingIndicator')), findsOneWidget);
    client.gate.complete('Halo, saya asisten kampus.');
    await tester.pumpAndSettle();

    expect(find.text('Jadwal hari Senin?'), findsOneWidget);
    expect(find.text('Halo, saya asisten kampus.'), findsOneWidget);
    expect(client.lastPrompt, contains(ChatController.systemPrompt));
    expect(client.lastPrompt, contains('Jadwal hari Senin?'));
  });

  testWidgets('error menampilkan dialog fallback', (tester) async {
    await tester.pumpWidget(buildApp(FakeAiClient(null)));

    await submit(tester, 'Apa kabar?');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('fallbackDialog')), findsOneWidget);
    expect(find.text('Layanan AI Sibuk'), findsOneWidget);
  });

  testWidgets('input kosong tidak memanggil AI', (tester) async {
    final client = FakeAiClient('jawaban');
    await tester.pumpWidget(buildApp(client));

    await tester.tap(find.byKey(const Key('sendButton')));
    await tester.pumpAndSettle();

    expect(client.lastPrompt, isNull);
    expect(find.byKey(const Key('loadingIndicator')), findsNothing);
  });
}
