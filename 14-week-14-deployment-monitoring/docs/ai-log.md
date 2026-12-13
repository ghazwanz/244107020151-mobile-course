# AI Log — Week 14

Penggunaan AI untuk triage log crash. Semua log yang dikirim ke AI sudah disamarkan; saran AI diperlakukan sebagai hipotesis sampai diverifikasi dengan kode dan test.

## Prompt yang digunakan

```
Peran: reviewer crash triage aplikasi Flutter.
Konteks: cuplikan stack trace di bawah sudah disamarkan
(token, email, ID, URL privat dihapus).
Tugas: beri maksimal 3 hipotesis penyebab, masing-masing
dengan bukti pada stack trace, langkah reproduksi di
perangkat uji, dan cara memverifikasinya di kode.
Tandai ketidakpastian. Jangan menyarankan logging data pribadi.
```

## Konteks yang dikirim (sudah disamarkan)

Cuplikan contoh bertanda `[TOKEN_DIHAPUS]`, `[EMAIL_DIHAPUS]`, `[URL_PRIVAT_DIHAPUS]` — bentuknya stack trace generik:

```text
Exception caught by widgets library
The following _TypeError was thrown building ...:
Null check operator used on a null value
#0  ... (build)
user=[ID_DIHAPUS] token=[TOKEN_DIHAPUS] url=[URL_PRIVAT_DIHAPUS]
```

Tidak ada token, email, ID, atau URL asli di cuplikan ini maupun dokumen ini.

## Saran AI dan verifikasi

| # | Hipotesis AI | Verifikasi yang dilakukan | Keputusan |
| --- | --- | --- | --- |
| 1 | Crash dari akses data yang belum termuat saat widget pertama build | Periksa kode alur yang bersangkutan dan tulis skenario test untuk keadaan "data belum ada" sebelum menyimpulkan | Hipotesis masuk akal sebagai **daftar periksa**, bukan kesimpulan — penyebab pasti hanya bisa dibuktikan dengan reproduksi di perangkat uji |
| 2 | "Tambahkan semua query dan payload ke log agar lebih mudah debug" | Bertentangan dengan aturan privasi log minggu ini dan minggu 15 | **Ditolak**: log dibatasi pada aksi non-sensitif; reproduksi memakai data uji, bukan data pengguna |
| 3 | Penyebab pasti adalah versi plugin tertentu | Versi plugin pada `pubspec.lock` diperiksa dulu; tanpa reproduksi tidak ada dasar memilih versi | **Belum diterima**: butuh reproduksi + perbandingan stack trace antar build di dashboard |

## Pembelajaran

Nilai AI pada triage ada pada kelengkapan daftar hipotesis dan langkah verifikasinya. Keputusan akhir tetap milik pengembang: reproduksi lokal, test regresi, dan bukti dashboard — bukan ringkasan AI.
