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

## Struktur

```text
lib/
├── ai/
│   ├── ai_client.dart            # kontrak AiClient + ApiKeyStore
│   ├── ai_service.dart           # Gemini generateContent
│   └── secure_api_key_store.dart # flutter_secure_storage
├── features/chat_screen.dart     # UI chat, loading, dialog fallback
└── main.dart
test/
├── ai_service_test.dart          # 5 test service (MockClient)
└── chat_screen_test.dart         # 3 widget test (fake client)
```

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

## Test yang Dijalankan

| Skenario | Jenis | Hasil |
| --- | --- | --- |
| Key kosong → `AiException` ramah | Unit | ✅ |
| Status non-200 → `AiException` | Unit | ✅ |
| Body tanpa `candidates` → `AiException` | Unit | ✅ |
| Respons valid → teks jawaban | Unit | ✅ |
| Simpan key ke store | Unit | ✅ |
| Kirim pesan → loading → jawaban tampil | Widget | ✅ |
| Error → dialog fallback + tombol coba lagi | Widget | ✅ |
| Tombol kirim nonaktif saat loading | Widget | ✅ |

Tidak ada jaringan nyata: `MockClient` mengembalikan body Gemini palsu, `FakeAiClient` dipakai di widget test.

## Mini Project Checklist

- [x] Satu fitur AI terintegrasi: chat asisten kampus.
- [x] API key tidak ada di source code dan tidak di-commit.
- [x] System prompt + batas privasi eksplisit.
- [x] Loading state, penanganan error, dan fallback dialog.
- [x] Tabel risiko & mitigasi di `docs/risk-matriks.md`.
- [x] 8 test hijau tanpa request nyata.
- [x] `flutter analyze` bersih.
- [x] README + screenshot + refleksi.
- [x] `docs/ai-log.md` memuat prompt, output awal, keputusan, dan verifikasi.

## Refleksi

- **Fitur & alasan:** chat asisten kampus — paling sederhana untuk mendemonstrasikan prompt design, loading, dan fallback sekaligus.
- **Privasi:** batas ditaruh di system prompt, key di secure storage, test memakai fake client.
- **Fallback:** dialog ramah + state error yang bisa dibersihkan dengan tombol "Coba lagi".
- **Pelajaran UX:** indikator loading dan nonaktifnya tombol kirim saat request berjalan mencegah double request dan membuat tunggu terasa lebih singkat.
