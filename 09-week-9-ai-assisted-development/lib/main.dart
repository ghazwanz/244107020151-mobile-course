import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/notes/presentation/pages/notes_page.dart';

void main() {
  runApp(const ProviderScope(child: NotesApp()));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week 9 - Notes Search',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const NotesPage(),
    );
  }
}
