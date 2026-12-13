# Referensi Workflow CI — Week 8

Workflow asli berada di `.github/workflows/ci.yml` (root repository). Salinan ini sebagai bukti dokumentasi minggu 8.

```yaml
name: ci
on: [pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter analyze
      - run: flutter test
```

Batasan pelaksanaan: workflow tidak dieksekusi selama praktikum (butuh push ke GitHub dan GitHub runner). Pemeriksaan yang setara dijalankan lokal: `flutter analyze` dan `flutter test`.
