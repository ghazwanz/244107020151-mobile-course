# Referensi Workflow CI — Week 8

Workflow asli berada di `.github/workflows/ci.yml` (root repository). Salinan ini sebagai bukti dokumentasi minggu 8.

```yaml
name: ci
on: [pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: 07-week-7-clean-architecture
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test
```

Root repository tidak punya `pubspec.yaml`; karena itu semua perintah Flutter diarahkan ke folder project dengan `working-directory`. Minggu 13 memperluas workflow yang sama (build + artefak), bukan membuat file workflow kedua.

Batasan pelaksanaan: workflow tidak dieksekusi selama praktikum (butuh push ke GitHub dan GitHub runner). Pemeriksaan yang setara dijalankan lokal di folder `07-week-7-clean-architecture`: `flutter analyze` dan `flutter test`.
