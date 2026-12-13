# Event Analytics dan Privasi Log — Week 14

## Event yang direncanakan

| Nama event | Parameter | Arti |
| --- | --- | --- |
| `beta_feedback_sent` | `screen_name` (nama layar saja) | Pengguna mengirim feedback beta dari layar tersebut |
| `app_opened` (rencana) | `build_number` | Sesi dibuka pada build tertentu (agregat crash-free per build) |

Prinsip: catat **aksi** yang berguna untuk evaluasi rilis, bukan **isi** pengguna. Dilarang sebagai parameter atau field log: isi formulir dan teks pesan, alamat email, nomor telepon, token/password, ID pengguna mentah, URL privat/bertanda tangan, dan payload API.

## Aturan log dan AI

Sebelum meminta AI menganalisis log apa pun:

1. Hapus token, password, email, ID pengguna, URL privat, dan payload sensitif. Ganti dengan placeholder seperti `[TOKEN_DIHAPUS]`.
2. Kirim hanya cuplikan yang relevan (stack trace + konteks kode), bukan seluruh log atau repositori.
3. Minta AI memberi **hipotesis beserta bukti dan langkah reproduksi**, bukan kesimpulan final. Tandai ketidakpastiannya.
4. Verifikasi saran AI dengan kode saat ini, `flutter test`, dan — saat tersedia — dashboard/perangkat. Saran yang tidak bisa direproduksi tetap hipotesis.
5. Data agregat Analytics/Crashlytics adalah sinyal untuk triage, bukan bukti tunggal akar masalah.

## Bukti laporan tester (yang boleh diminta)

- Versi aplikasi + build number.
- Jenis perangkat dan versi OS.
- Langkah reproduksi berurutan.
- Hasil yang diharapkan vs hasil aktual.
- Screenshot/stack trace **yang sudah disamarkan** (tidak ada token, email, atau data pribadi).

Tester tidak pernah diminta mengirim kredensial atau membuka data pribadi demi debugging.
