import 'note.dart';

/// Use case murni: filter judul catatan, tidak case-sensitive.
/// Query kosong atau hanya spasi mengembalikan seluruh daftar.
List<Note> filterNotes(List<Note> notes, String query) {
  final keyword = query.trim().toLowerCase();
  if (keyword.isEmpty) {
    return List<Note>.unmodifiable(notes);
  }
  return List<Note>.unmodifiable(
    notes.where((note) => note.title.toLowerCase().contains(keyword)),
  );
}
