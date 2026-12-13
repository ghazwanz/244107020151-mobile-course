import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/features/session/demo_session_api.dart';
import 'package:week15_secure_mobile_development/features/session/session_controller.dart';
import 'package:week15_secure_mobile_development/security/in_memory_token_store.dart';

void main() {
  group('InMemoryTokenStore (fake untuk test)', () {
    test('simpan lalu baca mengembalikan token yang sama', () async {
      final store = InMemoryTokenStore();

      await store.writeToken('token-rahasia-uji');
      final token = await store.readToken();

      expect(token, 'token-rahasia-uji');
    });

    test('hapus mengosongkan token', () async {
      final store = InMemoryTokenStore();
      await store.writeToken('token-rahasia-uji');

      await store.deleteToken();

      expect(await store.readToken(), isNull);
    });

    test('logout melalui controller menghapus token', () async {
      final store = InMemoryTokenStore();
      final controller = SessionController(
        tokenStore: store,
        api: const DemoSessionApi(),
      );
      await controller.login(DemoSessionApi.validToken);
      expect(await store.readToken(), DemoSessionApi.validToken);

      await controller.logout();

      expect(await store.readToken(), isNull);
      expect(controller.status, SessionStatus.loggedOut);
    });
  });
}
