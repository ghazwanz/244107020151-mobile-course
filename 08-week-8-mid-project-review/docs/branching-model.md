# Branching Model Portofolio

Mengikuti GitFlow dari codelab minggu 8:

| Branch | Peran | Aturan |
| --- | --- | --- |
| `main` | Selalu bisa dirilis | Tidak ada commit langsung; hanya via merge dari branch kerja |
| `develop` | Integrasi fitur mingguan | Target default Pull Request |
| `feature/*` | Kerja harian satu fitur | Pendek (< 3 hari), dibuat dari `develop` |
| `fix/*` | Perbaikan cepat + test | Sertakan langkah reproduksi di issue |

## Penerapan pada repository ini

Branch kerja mingguan (`feature/week-8` sampai `feature/week-15`) dibuat dari `main` dan di-merge kembali ke `main` setelah verifikasi (`flutter analyze` + `flutter test` hijau). Perbedaan dengan GitFlow penuh (belum ada branch `develop` permanen) dicatat sebagai keputusan pelaksanaan: portofolio ini dikerjakan solo, sehingga branch `develop` memberi overhead tanpa pengulas tambahan. Bila pekerjaan tim dimulai, aturan beralih ke `develop` sebagai target default PR.

## Aturan commit

Satu commit = satu perubahan logis yang bisa di-review dan di-revert. Format `tipe(scope): deskripsi singkat` dengan tipe `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.

```
baik: feat(notes): validasi judul kosong + test
baik: fix(auth): refresh token sebelum retry 1x
jelek: fix bug / update / final fix beneran
```
