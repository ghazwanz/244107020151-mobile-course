import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/filter_notes.dart';
import '../../domain/note.dart';
import '../../domain/note_repository.dart';
import '../../data/in_memory_note_repository.dart';

/// State UI halaman notes: query pencarian + data + status loading.
class NotesState {
  const NotesState({this.query = '', this.notes = const [], this.loading = false});

  final String query;
  final List<Note> notes;
  final bool loading;

  NotesState copyWith({String? query, List<Note>? notes, bool? loading}) {
    return NotesState(
      query: query ?? this.query,
      notes: notes ?? this.notes,
      loading: loading ?? this.loading,
    );
  }
}

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return InMemoryNoteRepository();
});

final notesProvider =
    NotifierProvider<NotesNotifier, NotesState>(NotesNotifier.new);

class NotesNotifier extends Notifier<NotesState> {
  @override
  NotesState build() {
    _load();
    return const NotesState(loading: true);
  }

  Future<void> _load() async {
    final notes = await ref.read(noteRepositoryProvider).getNotes();
    state = state.copyWith(notes: notes, loading: false);
  }

  /// Memperbarui query pencarian; hasil filter dihitung UI via use case murni.
  void updateQuery(String value) {
    state = state.copyWith(query: value);
  }

  /// Hasil pencarian judul notes (mendelegasikan ke use case murni).
  List<Note> results() {
    return filterNotes(state.notes, state.query);
  }
}
