# Konfigurasi Android, Pinning, dan Obfuscation — Week 15

Folder praktikum minggu ini tidak punya folder `android/` (hanya `lib/` + test), jadi konfigurasi platform ditulis sebagai snippet untuk diterapkan di project Android yang nyata (mis. hasil minggu 13 pada project minggu 10). Langkah yang tidak dieksekusi ditandai **prosedur**.

## Cuplikan AndroidManifest.xml (target)

```xml
<application
    android:label="Secure Demo"
    android:allowBackup="false"
    android:usesCleartextTraffic="false"
    android:networkSecurityConfig="@xml/network_security_config">
    ...
</application>
```

- `android:debuggable` tidak ditulis: pada build release Flutter/Android selalu nonaktif; jangan pernah menyalakan debuggable di release.
- `android:allowBackup="false"`: cegah ekstraksi data aplikasi (termasuk penyimpanan sesi) lewat backup. Bila backup diperlukan, aturan backup per domain harus dikonfigurasi eksplisit — di luar cakupan praktikum.
- `usesCleartextTraffic="false"` + network security config: hanya HTTPS yang diizinkan.

`res/xml/network_security_config.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
  <base-config cleartextTrafficPermitted="false" />
</network-security-config>
```

## Certificate pinning — keputusan: TIDAK dipakai (risiko diterima)

Pinning tidak diterapkan pada fase ini. Alasan operasional: backend kampus belum dikendalikan tim dan rotasi sertifikat belum punya prosedur; pinning yang salah satu byte saja akan memutus **semua** pengguna saat sertifikat berganti, dan perbaikan pin butuh rilis baru. Risiko ini diterima secara sadar (lihat `threat-model.md`) dengan mitigasi HTTPS + verifikasi standar sistem. Pinning wajib dievaluasi ulang sebelum produksi dengan endpoint yang tim kendalikan, lengkap dengan pin cadangan dan rencana rotasi — pengujiannya hanya bisa di perangkat nyata (**prosedur**, tidak dijalankan).

## Obfuscation artefak rilis — prosedur

```bash
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
```

- `--obfuscate` membuat nama simbol pada artefak release tidak terbaca langsung.
- `--split-debug-info` menyimpan file mapping terpisah agar stack trace release tetap bisa dibaca **oleh tim**. File itu rahasia internal: jangan upload ke publik; tanpa file itu crash release nyaris tidak bisa ditriage.
- Perintah ini **tidak dijalankan** pada praktikum (tanpa build). Obfuscation memperlambat reverse engineering, bukan menggantikan "jangan taruh secret di aplikasi".

## Demo penyimpanan build debug — prosedur

Untuk memeriksa perbedaan SharedPreferences vs Keystore pada build debug di perangkat sendiri: pasang build debug, masuk, lalu periksa dengan `adb shell run-as <applicationId> ls shared_prefs` (hanya build debug yang bisa di-`run-as`) dan bandingkan dengan daftar key yang ditulis `TokenStore`. Prosedur ini **tidak dieksekusi** (tidak ada perangkat pada praktikum); dicatat Batasan: unit test dengan fake store tidak membuktikan isi Keystore perangkat nyata.
