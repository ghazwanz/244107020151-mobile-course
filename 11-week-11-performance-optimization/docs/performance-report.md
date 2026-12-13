# Laporan Performa — Week 11

## Baseline

Baseline: `lib/main.dart` pada commit `feat(week11): baseline feed kampus dengan bottleneck`.

| Metrik statis | Baseline |
| --- | --- |
| Item dibangun saat halaman dibuka | 30 |
| `ListView` lazy | Tidak (`ListView(children:)`) |
| Gambar diminta | 30 (900x500 px, tanpa cache size) |
| Data dibuat ulang tiap build | Ya (`buildItems()` di `build()`) |
| Pagination | Tidak |
| `ScrollController` + `dispose()` | Tidak ada |

Frame time, jank, Dart heap, dan Flame Chart **belum diukur** karena aplikasi tidak dijalankan pada praktikum ini.

## Temuan

| # | Lokasi | Temuan | Dampak yang diprediksi |
| --- | --- | --- | --- |
| 1 | `lib/main.dart` baseline | `ListView(children:)` membangun semua kartu | Waktu build awal dan memori naik seiring jumlah item |
| 2 | `lib/main.dart` baseline | `Image.network` tanpa `cacheWidth`/`cacheHeight` | Bitmap 900x500 didekode penuh untuk area 160 px |
| 3 | `lib/main.dart` baseline | `buildItems()` dipanggil di `build()` | Alokasi list baru setiap rebuild |
| 4 | `lib/main.dart` baseline | Tidak ada pagination | Semua data dan gambar masuk memori sekaligus |
| 5 | `lib/main.dart` baseline | Tidak ada controller yang di-dispose | Risiko kebocoran saat halaman dibongkar |

## Optimasi yang diterapkan

| # | Optimasi | File | Alasan |
| --- | --- | --- | --- |
| 1 | `const` constructor, `FeedTile` diekstrak, method tear-off | `feed_tile.dart`, `main.dart` | Memperkecil luas rebuild dan membuat widget bisa diuji terpisah |
| 2 | `ListView.builder` + pagination 10 item + `dispose()` | `feed_page.dart`, `in_memory_feed_repository.dart` | Hanya item terlihat yang dibangun; controller dibersihkan |
| 3 | `CachedFeedRepository` stale-while-revalidate | `cached_feed_repository.dart` | Halaman yang sudah ada langsung tampil, refresh berjalan di belakang |
| 4 | `Image.network(cacheWidth: 600, cacheHeight: 320)` + `RepaintBoundary` | `feed_tile.dart` | Menurunkan memori bitmap dan membatasi repaint per kartu |

## Verifikasi struktural

| Pemeriksaan | Hasil |
| --- | --- |
| `FeedTile` punya `const` constructor | ✅ |
| `ListView.builder` dipakai | ✅ (`feed_page.dart`) |
| Pagination per 10 item | ✅ (`InMemoryFeedRepository.pageSize = 10`) |
| `ScrollController.dispose()` | ✅ |
| Cache stale-while-revalidate + test kegagalan refresh | ✅ |
| `Image` memakai `cacheWidth`/`cacheHeight` | ✅ |
| `flutter analyze` | ✅ `No issues found!` |
| `flutter test` | ✅ `00:00 +7: All tests passed!` |

## Perbandingan statis sesudah optimasi

| Metrik | Baseline | Sesudah |
| --- | --- | --- |
| Item dibangun saat halaman dibuka | 30 | 10 |
| Gambar diminta saat halaman dibuka | 30 | 10 |
| Decode gambar maksimum | 900x500 | 600x320 |
| List dibuat ulang tiap build | Ya | Tidak (repository) |
| Pagination | Tidak | Ya |
| Cache halaman | Tidak | Ya (stale-while-revalidate) |
| `dispose()` controller | Tidak | Ya |

Angka di atas adalah **metrik statis** dari kode, bukan hasil profiling runtime.

## Batasan

- Frame time, jank, Dart heap, dan Flame Chart memerlukan `flutter run --profile` + DevTools; tidak dieksekusi karena praktikum hanya memakai `flutter analyze` + `flutter test`.
- Diagram before–after adalah ilustrasi prosedur, bukan tangkapan dashboard.
- Tidak ada klaim persentase peningkatan tanpa pengukuran runtime.
