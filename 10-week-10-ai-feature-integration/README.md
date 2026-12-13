# Laporan Jobsheet Mingguan: Week 10 — AI Feature Integration

## Fitur yang diintegrasikan

**Chat asisten kampus** berbasis Gemini API (`generateContent`). Dipilih karena langsung melatih tiga komponen codelab sekaligus: prompt design, streaming/loading UX, dan penanganan error. Project Minggu 5–9 dipakai sebagai acuan arsitektur (repository pattern + Riverpod); praktikum ini dibuat sebagai mini project mandiri agar mudah diuji tanpa perangkat.

## Prompt design

| Komponen | Isi |
| --- | --- |
| System prompt | `Kamu asisten kampus ramah. Jawab dalam Bahasa Indonesia, maksimal 2 kalimat. Jangan minta atau mengulang NIK, nomor telepon, alamat, atau data pribadi lain.` |
| User prompt | `Jadwal hari Senin?` (contoh; bebas dari pengguna) |
| Konteks | Pertanyaan pengguna, tanpa profil / data sensitif |
| Batas | Privasi di system prompt; validasi `candidates[0].content.parts[0].text` sebelum ditampilkan |

Catatan: implementasi ini memakai response `generateContent` non-streaming. Indikator loading dipakai sebagai pengganti UI streaming agar perilaku tetap bisa diuji dengan `flutter test`.

## Stack

- Flutter / Dart 3
- `http` — request HTTPS ke Gemini
- `flutter_secure_storage` — menyimpan `ai_api_key` di keystore OS
- `flutter_riverpod` — `Provider` + `Notifier` untuk state chat

## Kunci API

Kunci **tidak pernah** ditulis di source code maupun di-commit. `AiService` membaca key dari `SecureApiKeyStore` saat request. Untuk memakai API asli, panggil `AiService.saveApiKey(key)` dari layar pengaturan (atau isi keystore lewat perangkat). Test tanpa kunci tetap hijau karena service di-mock.

## Cara verifikasi

```bash
cd 10-week-10-ai-feature-integration
flutter pub get
flutter analyze
flutter test
```

Tidak ada `flutter run` dan tidak ada panggilan jaringan nyata pada praktikum ini.

## Hasil verifikasi

```text
Analyzing 10-week-10-ai-feature-integration...
No issues found! (ran in 2.3s)

00:00 +8: All tests passed!
```

![Hasil flutter test](./screenshots/flutter-test-week10.png)

![Hasil flutter analyze](./screenshots/flutter-analyze-week10.png)

## Tampilan

![Chat dan loading](./screenshots/chat-ui-week10.png)

![Dialog fallback](./screenshots/fallback-dialog-week10.png)

## Tabel risiko & mitigasi

| Risiko | Mitigasi |
| --- | --- |
| Bocor data pengguna | Tidak kirim NIK/telepon/alamat; batas privasi di system prompt |
| Kunci API bocor | `flutter_secure_storage`, bukan hardcode / commit |
| Biaya melonjak | Rate limit per user/hari + cache lokal (rencana produksi) |
| API error / down | Dialog "Layanan AI Sibuk", coba lagi / mode offline |
| Respons tidak relevan | Validasi teks; kosong → `AiException` + fallback |

Detail di [`docs/risk-matriks.md`](./docs/risk-matriks.md). Catatan prompt dan keputusan verifikasi di [`docs/ai-log.md`](./docs/ai-log.md).

## Refleksi

- **Fitur & alasan:** chat asisten kampus — paling sederhana untuk mendemonstrasikan prompt design, loading, dan fallback sekaligus.
- **Privasi:** batas ditaruh di system prompt, key di secure storage, test memakai fake client.
- **Fallback:** dialog ramah + state error yang bisa dibersihkan dengan tombol "Coba lagi".
- **Pelajaran UX:** indikator loading dan nonaktifnya tombol kirim saat request berjalan mencegah double request dan membuat tunggu terasa lebih singkat.
