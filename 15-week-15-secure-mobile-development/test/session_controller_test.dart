import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/features/session/demo_session_api.dart';
import 'package:week15_secure_mobile_development/features/session/session_controller.dart';
import 'package:week15_secure_mobile_development/security/in_memory_token_store.dart';

SessionController makeController(InMemoryTokenStore store) {
  return SessionController(
    tokenStore: store,
    api: const DemoSessionApi(),
  );
}

void main() {
  group('SessionController', () {
    test('restore tanpa token berstatus loggedOut', () async {
      final controller = makeController(InMemoryTokenStore());

      await controller.restore();

      expect(controller.status, SessionStatus.loggedOut);
      expect(controller.userName, isNull);
    });

    test('restore token valid berstatus loggedIn dengan nama pengguna',
        () async {
      final store = InMemoryTokenStore();
      await store.writeToken(DemoSessionApi.validToken);
      final controller = makeController(store);

      await controller.restore();

      expect(controller.status, SessionStatus.loggedIn);
      expect(controller.userName, 'Mahasiswa Demo');
    });

    test('token ditolak server (401) menghapus token dan berstatus expired',
        () async {
      final store = InMemoryTokenStore();
      final controller = makeController(store);

      await controller.login(DemoSessionApi.expiredToken);

      expect(controller.status, SessionStatus.expired);
      expect(await store.readToken(), isNull);
    });

    test('akses ditolak server (403) berstatus denied', () async {
      final store = InMemoryTokenStore();
      final controller = makeController(store);

      await controller.login(DemoSessionApi.deniedToken);

      expect(controller.status, SessionStatus.denied);
      expect(controller.userName, isNull);
    });

    test('token kosong tidak pernah dianggap sesi valid', () async {
      final store = InMemoryTokenStore();
      final controller = makeController(store);

      await controller.login('');

      expect(controller.status, SessionStatus.expired);
      expect(await store.readToken(), isNull);
    });
  });
}
