# Versioning — Week 13

## Format

Nilai `version` di `pubspec.yaml` memakai format:

```
1.2.0+15
```

- `1.2.0` — versi aplikasi (semantic versioning).
- `15` — build number, angka naik setiap unggahan/artifak baru, termasuk unggahan yang ditolak Play Console.

Project target workflow saat ini (`10-week-10-ai-feature-integration`) memakai `1.0.0+1`.

## Semantic versioning

| Bagian | Kapan dinaikkan | Contoh perubahan |
| --- | --- | --- |
| MAJOR (`1`.) | Perubahan tidak kompatibel: API berubah bentuk, data lama tidak terbaca | Mengganti format penyimpanan notes |
| MINOR (.`2`.) | Fitur baru yang kompatibel | Menambah chat AI (minggu 10) |
| PATCH (..`0`) | Perbaikan bug tanpa fitur baru | Memperbaiki filter case-insensitive (minggu 9) |

Aturan praktis portofolio: setiap minggu yang menambah kemampuan pengguna yang terlihat menaikkan MINOR; perbaikan internal saja menaikkan PATCH. Naikkan build number untuk **setiap** unggahan ke track pengujian, walaupun nomor versi sama.

## Tag Git

Tag menghubungkan source, log pipeline, dan artefak:

```
v1.0.0        -> rilis/artefak dari commit yang di-tag
v1.1.0-beta.1 -> kandidat beta pertama (minggu 14)
```

Tag hanya dibuat pada commit yang sudah lolos `dart format`, `flutter analyze`, dan `flutter test`. Artefak CI dari tag yang sama harus bisa dilacak balik ke commit itu lewat `git show v1.1.0-beta.1`.

## Rencana Versi Berikutnya

| Versi | Isi | Kaitan |
| --- | --- | --- |
| `1.0.0+1` | Chat AI Gemini dengan mock test (selesai, minggu 10) | Baseline workflow CI |
| `1.1.0+2` | Kandidat beta internal + Crashlytics/Analytics (prosedur minggu 14) | Tag `v1.1.0-beta.1` |
| `1.1.1+3` | Perbaikan dari temuan beta pertama | Patch setelah triage crash |

Build number (`+2`, `+3`) tidak pernah dipakai ulang, walaupun unggahan sebelumnya gagal. Alasannya: Play Console dan dashboard crash membedakan build lewat nomor ini.
