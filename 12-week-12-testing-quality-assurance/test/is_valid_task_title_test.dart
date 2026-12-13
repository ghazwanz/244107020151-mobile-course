import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/validate_task_title.dart';

void main() {
  group('isValidTaskTitle', () {
    test('menerima judul berisi teks', () {
      // Arrange
      const title = 'Baca materi testing';

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, isNull);
    });

    test('menolak teks kosong', () {
      // Arrange
      const title = '';

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, 'Judul tugas wajib diisi');
    });

    test('menolak teks yang hanya berisi spasi', () {
      // Arrange
      const title = '   ';

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, 'Judul tugas wajib diisi');
    });

    test('menerima judul tepat 80 karakter setelah trim', () {
      // Arrange
      final title = '  ${'a' * 80}  ';

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, isNull);
    });

    test('menolak judul 81 karakter', () {
      // Arrange
      final title = 'a' * 81;

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, 'Judul maksimal 80 karakter');
    });

    test('trim tidak mengubah judul valid menjadi tidak valid', () {
      // Arrange
      const title = '  Olahraga pagi  ';

      // Act
      final error = validateTaskTitle(title);

      // Assert
      expect(error, isNull);
    });
  });
}
