# Risk Matrix — Integrasi Fitur AI

| Risiko | Mitigasi | Bukti di kode |
| --- | --- | --- |
| Bocor data pengguna | Tidak mengirim NIK, nomor telepon, alamat, atau data pribadi lain. System prompt berisi batas privasi. | `ChatController.systemPrompt` |
| Kunci API bocor | Disimpan di keystore OS via `flutter_secure_storage`, tidak di-hardcode / tidak di-commit. | `SecureApiKeyStore` |
| Biaya melonjak | Batasi request per user per hari dan cache jawaban lokal sebelum produksi. | Catatan produksi di bawah |
| API error / down | `try-catch` di controller, dialog "Layanan AI Sibuk", opsi coba lagi / mode offline. | `ChatScreen._showFallback` |
| Respons tidak relevan / kosong | Validasi `candidates[0].content.parts[0].text`; kosong → `AiException`, UI fallback. | `AiService.ask` |
| Jaringan lambat | Indikator `CircularProgressIndicator` saat status `loading`, kirim dinonaktifkan saat request berjalan. | `ChatController.send` |

## Privasi

- `ai_api_key` hanya dibaca dari secure storage saat request.
- Prompt pengguna dikirim apa adanya, tetapi system prompt melarang model meminta data pribadi.
- Test memakai `FakeAiClient` + `MockClient`; tidak ada panggilan jaringan nyata.

## Biaya (sebelum produksi)

1. Terapkan rate limit per pengguna per hari di backend.
2. Cache jawaban identik di lokal (Hive/SQLite) untuk mengurangi request berulang.
3. Log jumlah token/request, bukan isi percakapan pengguna.

## Fallback

Jika `ask()` melempar `AiException` atau error jaringan, state berubah ke `ChatStatus.error` dan UI menampilkan dialog ramah. Tombol **Coba lagi** menutup dialog dan menghapus status error; pesan pengguna tetap tersimpan. Mode offline dapat diisi dari data lokal tanpa memanggil API.

## Catatan implementasi

Cache lokal belum diimplementasikan pada praktikum ini. Codelab hanya meminta mitigasi dicatat dan dijelaskan; implementasi cache ditunda sampai ada backend & kuota nyata.
