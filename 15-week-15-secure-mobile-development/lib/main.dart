import 'package:flutter/material.dart';

import 'features/session/demo_session_api.dart';
import 'features/session/session_controller.dart';
import 'features/session/session_page.dart';
import 'security/secure_token_store.dart';

void main() => runApp(const SecureDemoApp());

class SecureDemoApp extends StatefulWidget {
  const SecureDemoApp({super.key});

  @override
  State<SecureDemoApp> createState() => _SecureDemoAppState();
}

class _SecureDemoAppState extends State<SecureDemoApp> {
  late final SessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SessionController(
      tokenStore: const SecureTokenStore(),
      api: const DemoSessionApi(),
    );
    _controller.restore();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Demo',
      home: SessionPage(
        controller: _controller,
        onLoginDemo: () => _controller.login(DemoSessionApi.validToken),
      ),
    );
  }
}
