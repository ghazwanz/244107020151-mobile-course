import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week9_ai_assisted_development/features/notes/presentation/pages/notes_page.dart';
import 'package:week9_ai_assisted_development/features/notes/domain/note_repository.dart';
import 'package:week9_ai_assisted_development/features/notes/domain/note.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository(this.notes);
  final List<Note> notes;

  @override
  Future<List<Note>> getNotes() async => notes;
}

void main() {
  testWidgets('menampilkan judul catatan setelah dimuat', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NotesPage())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belanja mingguan'), findsOneWidget);
    expect(find.text('Belajar Flutter Riverpod'), findsOneWidget);
  });

  testWidgets('menampilkan empty state saat query tidak cocok', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NotesPage())),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('notes-search-field')),
      'zzz-tak-ada',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notes-empty-state')), findsOneWidget);
    expect(find.byKey(const Key('notes-list')), findsNothing);
  });
}
