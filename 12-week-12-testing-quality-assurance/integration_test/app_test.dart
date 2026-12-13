import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week12_testing_quality_assurance/main.dart' as app;

/// Integration test alur utama tambah tugas.
///
/// File ini ditulis dan dianalisis, tetapi TIDAK dijalankan pada praktikum
/// karena butuh emulator/perangkat. Perintah menjalankan (id perangkat
/// dipilih lewat `flutter devices`):
///
///   flutter test integration_test/app_test.dart -d ID_PERANGKAT
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menambahkan tugas', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Baca materi',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Baca materi'), findsOneWidget);
    expect(find.text('1 tugas aktif'), findsOneWidget);
  });

  testWidgets('judul kosong ditolak dengan pesan validasi', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      '   ',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pump();

    expect(find.text('Judul tugas wajib diisi'), findsOneWidget);
  });
}
