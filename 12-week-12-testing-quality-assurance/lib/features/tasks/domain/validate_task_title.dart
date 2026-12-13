String? validateTaskTitle(String title) {
  final trimmed = title.trim();
  if (trimmed.isEmpty) {
    return 'Judul tugas wajib diisi';
  }
  if (trimmed.length > 80) {
    return 'Judul maksimal 80 karakter';
  }
  return null;
}
