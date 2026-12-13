import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/features/session/demo_session_api.dart';
import 'package:week15_secure_mobile_development/features/session/session_controller.dart';
import 'package:week15_secure_mobile_development/features/session/session_page.dart';
import 'package:week15_secure_mobile_development/security/in_memory_token_store.dart';

SessionController makeController() {
  return SessionController(
    tokenStore: InMemoryTokenStore(),
    api: const DemoSessionApi(),
  );
}

Future<void> pumpPage(WidgetTester tester, SessionController controller) async {
  await tester.pumpWidget(
    MaterialApp(home: SessionPage(controller: controller)),
  );
  await tester.pump();
}

void main() {
  testWidgets('status masuk menampilkan nama pengguna dan tombol keluar',
      (tester) async {
    final controller = makeController();
    await controller.login(DemoSessionApi.validToken);

    await pumpPage(tester, controller);

    expect(find.text('Selamat datang, Mahasiswa Demo'), findsOneWidget);
    expect(find.byKey(const Key('logout-button')), findsOneWidget);
  });

  testWidgets('sesi kedaluwarsa menampilkan pesan masuk lagi', (tester) async {
    final controller = makeController();
    await controller.login(DemoSessionApi.expiredToken);

    await pumpPage(tester, controller);

    expect(find.text('Sesi kedaluwarsa. Silakan masuk lagi.'), findsOneWidget);
    expect(find.byKey(const Key('session-status-text')), findsOneWidget);
  });

  testWidgets('akses ditolak menampilkan pesan 403', (tester) async {
    final controller = makeController();
    await controller.login(DemoSessionApi.deniedToken);

    await pumpPage(tester, controller);

    expect(find.text('Akses ditolak (403).'), findsOneWidget);
  });

  testWidgets('belum masuk menampilkan status loggedOut', (tester) async {
    final controller = makeController();
    await controller.restore();

    await pumpPage(tester, controller);

    expect(find.text('Anda belum masuk'), findsOneWidget);
  });
}
