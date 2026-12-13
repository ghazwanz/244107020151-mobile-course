import '../domain/note_repository.dart';
import '../domain/note.dart';

/// Implementasi data layer: sumber catatan in-memory.
class InMemoryNoteRepository implements NoteRepository {
  InMemoryNoteRepository({List<Note>? seed})
      : _seed = seed ??
            const [
              Note(id: '1', title: 'Belanja mingguan', body: 'Beras, telur, sayur'),
              Note(id: '2', title: 'Belajar Flutter Riverpod', body: 'Selesaikan latihan AsyncNotifier'),
              Note(id: '3', title: 'Jadwal kuliah senin', body: 'Metpen 08.00, PcVK 13.00'),
              Note(id: '4', title: 'Ide tugas PBL', body: 'Rancang wireframe aplikasi kampus'),
            ];

  final List<Note> _seed;

  @override
  Future<List<Note>> getNotes() async => List<Note>.unmodifiable(_seed);
}
