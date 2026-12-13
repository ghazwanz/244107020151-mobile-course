# AI Log — Minggu 10

Kebijakan codelab: AI boleh membantu, tetapi setiap baris dibaca, API diverifikasi, diuji, di-refactor, dan keputusan dijelaskan sendiri.

## Prompt 1 — Implementasi service

**Prompt:** "Buat `AiService` Dart untuk Gemini `generateContent` pakai package `http`; API key dibaca dari `flutter_secure_storage` dengan key `ai_api_key`; parse `candidates[0].content.parts[0].text`; lempar exception ramah kalau key kosong atau status bukan 200."

**Output AI (ringkasan):** class `AiService` dengan `ask()` dan `saveApiKey()` seperti contoh codelab.

**Potongan output awal yang diverifikasi:**

```dart
Future<String> ask(String question) async {
  final storage = const FlutterSecureStorage();
  final key = await storage.read(key: 'ai_api_key');
  final res = await http.post(
    Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$key'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'contents': [
        {'parts': [{'text': question}]}
      ]
    }),
  );
  return jsonDecode(res.body)['candidates'][0]['content']['parts'][0]['text'];
}
```

**Keputusan:**
- ✅ Diterima: struktur request/response sesuai dokumentasi codelab.
- ♻️ Di-refactor: storage dan client diinjeksi lewat `ApiKeyStore` / `http.Client`. Tanpa itu test harus menyentuh keystore & jaringan nyata.
- ❌ Ditolak: `FlutterSecureStorage()` langsung di dalam method — tidak bisa di-mock.

## Prompt 2 — Chat screen

**Prompt:** "Buat chat screen Flutter dengan Riverpod: daftar pesan, input, loading indicator, dan dialog fallback saat error."

**Output AI (ringkasan):** widget dengan `StateProvider.family` untuk daftar pesan plus pemanggilan service langsung dari `build()`.

**Keputusan:**
- ✅ Diterima: layout chat, `CircularProgressIndicator`, dialog "Layanan AI Sibuk".
- ❌ Ditolak: `StateProvider.family` — tidak punya `.notifier` di Riverpod 2; state family tidak cocok untuk satu sesi chat.
- ♻️ Di-refactor: `NotifierProvider<ChatController, ChatState>`, kirim lewat method `send()`, `ref.listen` untuk dialog.

## Prompt 3 — Prompt design

**Prompt:** "Rancang system prompt untuk asisten kampus yang jawab Bahasa Indonesia, maksimal dua kalimat, dan tidak meminta data pribadi."

**Output AI (ringkasan):** persona + batas privasi.

**Keputusan:** ✅ Diterima, lalu ditambahkan larangan eksplisit NIK/telepon/alamat sesuai catatan keamanan codelab.

## Prompt 4 — Uji prompt pengguna

**System prompt final:** lihat `README.md` bagian prompt design.

**User prompt contoh:** `Jadwal hari Senin?`

**Output yang diharapkan:** jawaban maksimal dua kalimat, Bahasa Indonesia, tanpa meminta data pribadi. Contoh bentuk respons: `Kelas Senin dimulai pukul 08.00 dengan Metpen, lalu PcVK pukul 13.00. Cek grup kelas untuk perubahan jadwal.`

**Keputusan:** ✅ Format jawaban dan batas privasi sesuai. Response asli tidak dijalankan karena tidak ada API key; test memakai `MockClient` dengan body Gemini yang valid.

## Verifikasi mandiri

| Hal | Hasil |
| --- | --- |
| Endpoint API | `generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent` — sesuai codelab |
| Dependensi | `flutter_riverpod: ^2.5.0` (bukan hanya `riverpod`) agar `ConsumerWidget`/`ProviderScope` tersedia |
| Bug 1 | `data['candidates'][0]` melempar `RangeError` saat list kosong → diganti pengecekan `isNotEmpty` |
| Bug 2 | Widget test gagal: `enterText` menerima `Finder`, bukan `Key` → `find.byKey(...)` |
| Bug 3 | Loading tak terlihat di test karena fake langsung selesai → `Completer` untuk menahan response |
| Test | 8 test hijau: 5 service + 3 widget, tanpa jaringan nyata |
| Analyze | `No issues found!` |

## Refleksi

Nilai praktikum ada pada verifikasi: output AI yang terlihat benar tetap punya tiga cacat (API salah import, akses list kosong, state provider salah). Semua ketemu hanya setelah `flutter analyze` + `flutter test`, bukan dengan membaca kode sekilas.
