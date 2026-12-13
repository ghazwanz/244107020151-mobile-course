# Konfigurasi Crashlytics dan Analytics — Week 14

> **Batas eksekusi.** Firebase tidak diinisialisasi dan perintah di bawah **tidak dijalankan** pada praktikum ini. Snippet disimpan sebagai dokumen (bukan `lib/` proyek minggu 14, karena folder ini tidak punya `pubspec.yaml`) dan siap ditempel ke `10-week-10-ai-feature-integration` saat eksekusi diizinkan. Langkah Gradle mengikuti dokumentasi Firebase terbaru pada saat eksekusi; periksa kembali versi pluginnya.

## 1. Tambah dependensi dan hubungkan proyek

Jalankan di folder `10-week-10-ai-feature-integration`:

```bash
flutter pub add firebase_crashlytics firebase_analytics
flutterfire configure
```

`flutterfire configure` membuat `firebase_options.dart` dan konfigurasi platform. File konfigurasi proyek pribadi tidak boleh berisi secret; aturan penyimpanan mengikuti `docs/secrets-konfigurasi.md` minggu 13.

## 2. Penanganan error setelah inisialisasi

Sesudah `Firebase.initializeApp()` di awal `main()`:

```dart
import 'dart:ui';

FlutterError.onError =
    FirebaseCrashlytics.instance.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  return true;
};
```

Artinya: error fatal framework dan error async yang tak tertangani dari `PlatformDispatcher` dilaporkan ke Crashlytics. Handler ini hanya aktif setelah Firebase terhubung; tanpa `flutterfire configure` snippet tidak akan compile — itulah sebabnya snippet hidup di dokumen, bukan di kode minggu 10.

## 3. Event Analytics non-sensitif

```dart
await FirebaseAnalytics.instance.logEvent(
  name: 'beta_feedback_sent',
  parameters: {'screen_name': 'home'},
);
```

Hanya nama layar. Tidak ada isi formulir, email, token, atau teks pesan pengguna (aturan lengkap di `event-privasi.md`).

## 4. Verifikasi telemetry (prosedur)

1. Jalankan build uji di perangkat/emulator yang sah.
2. Picu `beta_feedback_sent` dari layar yang benar; buka Analytics → DebugView/events dan pastikan event muncul dengan `screen_name` saja.
3. Kirim error non-fatal buatan (`recordError` dengan stack saat ini) dan pastikan masuk Crashlytics sebagai issue non-fatal dengan versi dan perangkat benar.
4. Uji crash fatal **hanya** pada build/perangkat uji, tidak pernah pada build pengguna.
5. Catat hasil: versi, perangkat, jenis event, waktu muncul di dashboard. Tanpa catatan ini, klaim "monitoring aktif" tidak punya bukti.

## Batasan

- Tidak ada data pribadi ke Analytics atau Crashlytics, termasuk di custom keys dan breadcrumbs.
- Konfigurasi Gradle (plugin Crashlytics untuk mapping/obfuscation) mengikuti dokumentasi Firebase terbaru saat eksekusi; tidak disalin mentah ke dokumen ini agar tidak kedaluwarsa.
