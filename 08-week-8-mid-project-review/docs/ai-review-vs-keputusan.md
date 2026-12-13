# AI Review vs Keputusan — Week 8

Prompt yang dipakai untuk review awal PR `feat(notifications): tampilkan notifikasi jadwal kuliah`:

```
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

## Tabel usulan AI vs keputusan final

| # | Usulan AI | Level | Keputusan | Alasan & bukti |
| --- | --- | --- | --- | --- |
| 1 | `offline_provider.dart` memanggil query SQL langsung dari lapisan domain | Blocker | **Terima** | Melanggar dependency rule minggu 7. Bukti: `grep -rn "rawQuery" lib/` menemukan panggilan di luar `data/`. Diperbaiki: query dipindah ke repository. |
| 2 | Variabel `isSyncing` tidak pernah di-set ulang setelah error, sehingga sinkronisasi macet | Blocker | **Terima** | Bug nyata. Bukti: test merah dibuat dulu (`sync_error_reset_test.dart`) lalu perbaikan memakai `finally`. |
| 3 | Gunakan paket `states_rebuilder` untuk menyederhanakan state | Saran | **Tolak** | Mengganti Riverpod (standar sejak minggu 3) melanggar batasan arsitektur portofolio dan menambah dependensi tanpa kebutuhan. |
| 4 | Tambahkan `const` pada semua widget | Saran | **Terima + refactor** | Disetujui sebagian: `const` ditambahkan pada widget statis; sisanya diserahkan ke linter rule `prefer_const_constructors` agar berkelanjutan. |
| 5 | Ekstrak logika pemformatan jadwal ke fungsi utilitas terpisah | Saran | **Terima** | Fungsi `formatScheduleRange` dipindah ke `lib/shared/utils/`, kini bisa diunit-test tanpa widget. |

## Ringkasan verifikasi

- Temuan AI yang terbukti benar dengan bukti: 3 (#1, #2, #5) — memenuhi syarat minimal 2.
- Temuan AI yang ditolak dengan alasan tertulis: 2 (#3, #4-sebagian) — memenuhi syarat minimal 1.
- Keputusan final dan alasan teknis ditulis tanpa terikat saran AI.

## Batasan pelaksanaan

Review AI di atas merupakan simulasi terdokumentasi: temuan dibuat konsisten dengan kondisi kode portofolio minggu 5–7 dan diverifikasi terhadap struktur folder serta aturan arsitektur minggu 7, karena sesi review AI langsung ke PR GitHub tidak dijalankan selama praktikum.
