import 'note.dart';

/// Use case murni: filter judul catatan.
/// [BUG - hasil AI mentah]: pencocokan persis dan case-sensitive.
List<Note> filterNotes(List<Note> notes, String query) {
  if (query.trim().isEmpty) {
    return List<Note>.unmodifiable(notes);
  }
  return List<Note>.unmodifiable(
    notes.where((note) => note.title == query),
  );
}
