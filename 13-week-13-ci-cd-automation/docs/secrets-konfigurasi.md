# Secret dan Konfigurasi — Week 13

## Penilaian lokasi penyimpanan

| Lokasi penyimpanan | Penilaian | Catatan |
| --- | --- | --- |
| Hardcoded di kode Dart | Tidak aman | Dapat diekstrak dari binary APK/AAB oleh siapa pun |
| `.env` yang di-commit | Tidak aman | Riwayat Git tetap menyimpan nilainya selamanya |
| `--dart-define` | Konfigurasi | Terkompilasi ke aplikasi; bukan tempat rahasia |
| CI/CD secret (GitHub Actions Secrets) | Baik untuk build | Jangan mencetak nilai ke log pipeline |
| Secret manager backend | Paling aman | Kunci tidak pernah dikirim ke klien |

## Aturan

1. Token privat, password, dan keystore hanya disimpan lewat GitHub Actions Secrets, bukan di repository.
2. URL API dan nama environment (staging/production) biasanya **konfigurasi publik**, bukan credential — boleh lewat `--dart-define`, tetapi jangan pernah menaruh API key rahasia di sana karena nilainya bisa diekstrak dari aplikasi.
3. API key per pengguna (mis. `ai_api_key` minggu 10) disimpan di perangkat lewat `flutter_secure_storage`, bukan di source code dan bukan di CI secret yang terkompilasi ke aplikasi.
4. Jangan mencetak nilai secret ke log pipeline (`echo $SECRET`), pesan commit, screenshot, atau dokumen. Bukti yang perlu dibagikan cukup nama variabelnya.

## Higiene repository

`.gitignore` root sudah memuat entri berikut:

```
*.jks
*.keystore
key.properties
```

File konfigurasi lokal lain yang berisi kredensial (mis. `google-services.json` proyek pribadi, `.env`) juga harus masuk `.gitignore` sebelum commit pertama yang menyentuhnya — cek dengan `git status` sebelum `git add`.

## Jika secret terlanjur ter-commit

Hapus dari HEAD saja tidak cukup: nilai itu tetap ada di riwayat Git dan bisa diambil siapa pun yang punya clone. Perlakukan sebagai **bocor**:

1. Rotasi nilai secret di layanan asal (buat key baru, cabut yang lama).
2. Baru bersihkan riwayat bila perlu, dengan asumsi semua clone lama tidak tepercaya.
3. Audit log CI apakah nilai lama pernah tercetak.

## Penerapan pada workflow minggu ini

Workflow `.github/workflows/ci.yml` hanya memakai `permissions: contents: read` dan tidak butuh secret apa pun: build release tanpa signing key khusus memakai debug signing bawaan untuk artefak uji. Signing produksi adalah langkah terpisah di luar praktikum (minggu 14), dengan keystore yang tidak masuk repository.
