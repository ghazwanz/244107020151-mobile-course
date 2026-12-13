import 'package:flutter/material.dart';

import 'session_controller.dart';

class SessionPage extends StatelessWidget {
  const SessionPage({
    super.key,
    required this.controller,
    this.onLoginDemo,
  });

  final SessionController controller;
  final VoidCallback? onLoginDemo;

  String get _statusText {
    switch (controller.status) {
      case SessionStatus.unknown:
        return 'Sesi belum diketahui';
      case SessionStatus.loggedIn:
        return 'Selamat datang, ${controller.userName}';
      case SessionStatus.loggedOut:
        return 'Anda belum masuk';
      case SessionStatus.expired:
        return 'Sesi kedaluwarsa. Silakan masuk lagi.';
      case SessionStatus.denied:
        return 'Akses ditolak (403).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sesi Pengguna')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _statusText,
                  key: const Key('session-status-text'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (controller.status == SessionStatus.loggedIn)
                  FilledButton(
                    key: const Key('logout-button'),
                    onPressed: controller.logout,
                    child: const Text('Keluar'),
                  )
                else if (onLoginDemo != null)
                  FilledButton(
                    key: const Key('login-button'),
                    onPressed: onLoginDemo,
                    child: const Text('Masuk (demo)'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
