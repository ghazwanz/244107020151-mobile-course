import 'note.dart';

/// Kontrak sumber data catatan (domain layer).
abstract interface class NoteRepository {
  Future<List<Note>> getNotes();
}
