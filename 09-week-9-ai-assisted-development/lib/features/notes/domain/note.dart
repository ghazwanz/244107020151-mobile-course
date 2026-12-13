/// Entitas catatan (domain layer, bebas dari import Flutter/data).
class Note {
  const Note({required this.id, required this.title, required this.body});

  final String id;
  final String title;
  final String body;
}
