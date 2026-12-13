# Week 11 — Performance Optimization

Optimasi feed kampus mini: baseline sengaja memakai pola boros, lalu diperbaiki bertahap dengan bukti struktural dan test.

Sumber: [Codelab Minggu 11](https://jti-polinema.github.io/flutter-codelab/11-minggu-11-performance-optimization/index.html)

## Ringkasan Optimasi

| # | Teknik | Sebelum | Sesudah |
| --- | --- | --- | --- |
| 1 | `ListView.builder` + pagination | 30 kartu dibangun sekaligus | 10 item per halaman |
| 2 | `const`, ekstrak `FeedTile`, method tear-off | closure besar di `build()` | widget terpisah dan bisa diuji |
| 3 | Cache stale-while-revalidate | data dibuat ulang tiap build | halaman cache tampil dulu, refresh di belakang |
| 4 | `cacheWidth`/`cacheHeight` + `RepaintBoundary` | gambar 900x500 didekode penuh | decode 600x320, repaint dibatasi per kartu |
| 5 | `ScrollController.dispose()` | controller tidak dibersihkan | tidak ada kebocoran controller |

## Struktur

```text
lib/features/feed/
├── domain/
│   ├── feed_item.dart
│   └── feed_repository.dart
├── data/
│   ├── in_memory_feed_repository.dart
│   └── cached_feed_repository.dart
└── presentation/
    ├── feed_page.dart
    └── feed_tile.dart
```

## Cara Menjalankan

```bash
cd 11-week-11-performance-optimization
flutter pub get
flutter analyze
flutter test
```

Praktikum tidak menjalankan aplikasi. Profiling runtime (DevTools CPU/memory) didokumentasikan sebagai prosedur di [`docs/performance-baseline.md`](./docs/performance-baseline.md).

## Hasil Verifikasi

```text
flutter analyze → No issues found!
flutter test    → 00:00 +7: All tests passed!
```

![Hasil flutter analyze](screenshots/flutter-analyze-week11.png)

![Hasil flutter test](screenshots/flutter-test-week11.png)

### Ilustrasi before–after

![Ilustrasi optimasi](screenshots/optimasi-before-after.png)

Ilustrasi prosedur, bukan tangkapan Flame Chart. Angka runtime belum diukur.

### Ilustrasi UI

![Ilustrasi UI feed](screenshots/feed-ui-week11.png)

Render widget test tanpa gambar jaringan. Label: ilustrasi UI.

## Pembahasan

**Optimasi paling berdampak:** `ListView.builder` + pagination. Baseline membangun 30 kartu dan meminta 30 gambar saat halaman dibuka; versi akhir hanya membangun 10 item per halaman. Dampak berikutnya adalah pembatasan decode gambar, karena gambar 900x500 untuk area 160 px membuang memori.

**Verifikasi bukan placebo:** hasil dicek lewat struktur kode (`ListView.builder`, `pageSize`, `dispose`, `cacheWidth`) dan test cache/pagination. Klaim persentase FPS atau heap tidak dibuat karena tidak ada pengukuran runtime.

**Trade-off:** cache menambah kompleksitas (stale data, kegagalan refresh, duplikasi request) dan pagination menambah state (`page`, `hasMore`, `loading`). Keduanya layak ketika daftar panjang; untuk 5 item statis, `ListView(children:)` masih wajar.

**Kapan optimasi prematur dihindari:** jangan tambah cache/pagination sebelum ada daftar panjang atau keluhan nyata. Ukur dulu dengan DevTools; optimasi tanpa baseline hanya menambah kode dan risiko bug.

## Batasan

- Frame time, jank, heap, dan Flame Chart belum diukur karena `flutter run --profile` tidak dijalankan.
- Diagram before–after adalah ilustrasi prosedur.
- Test memakai repository fake tanpa jaringan; `Image.network` tidak diuji dengan gambar asli.

## Refleksi

- **Optimasi paling berdampak:** pagination + `ListView.builder`, karena memotong jumlah widget dan gambar yang dibangun dari 30 menjadi 10.
- **Cara memastikan bukan placebo:** membandingkan metrik statis baseline vs akhir dan mengunci perilaku lewat test repository, cache, dan refresh.
- **Trade-off kompleksitas vs performa:** cache dan pagination menambah state serta jalur error; nilainya baru terasa saat data banyak.
- **Kapan optimasi prematur dihindari:** saat daftar masih pendek, belum ada pengukuran, atau biaya perawatan melebihi dampak ke pengguna.
