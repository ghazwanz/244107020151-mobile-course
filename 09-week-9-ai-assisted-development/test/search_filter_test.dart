import 'package:flutter_test/flutter_test.dart';
import 'package:week9_ai_assisted_development/features/notes/domain/filter_notes.dart';
import 'package:week9_ai_assisted_development/features/notes/domain/note.dart';

void main() {
  final notes = [
    const Note(id: '1', title: 'Belanja mingguan', body: 'Beras, telur'),
    const Note(id: '2', title: 'Belajar Flutter Riverpod', body: 'Latihan async'),
    const Note(id: '3', title: 'Jadwal kuliah senin', body: 'Metpen'),
  ];

  group('filterNotes', () {
    test('mengembalikan seluruh catatan saat query kosong', () {
      expect(filterNotes(notes, ''), hasLength(3));
      expect(filterNotes(notes, '   '), hasLength(3));
    });

    test('mengabaikan huruf besar/kecil pada judul', () {
      expect(filterNotes(notes, 'BELAJAR'), hasLength(1));
      expect(filterNotes(notes, 'belajar').first.id, '2');
    });

    test('mencocokkan substring di tengah judul', () {
      expect(filterNotes(notes, 'minggu').first.id, '1');
      expect(filterNotes(notes, 'kuliah').first.id, '3');
    });

    test('mengembalikan daftar kosong saat tidak ada yang cocok', () {
      expect(filterNotes(notes, 'zzz-tak-ada'), isEmpty);
    });
  });
}
