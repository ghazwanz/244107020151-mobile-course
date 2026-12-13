import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notes_providers.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesProvider);
    final notifier = ref.read(notesProvider.notifier);
    final results = notifier.results();

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              key: const Key('notes-search-field'),
              onChanged: notifier.updateQuery,
              decoration: const InputDecoration(
                labelText: 'Cari judul catatan',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )
          else if (results.isEmpty)
            const _EmptyState()
          else
            Expanded(
              child: ListView.builder(
                key: const Key('notes-list'),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final note = results[index];
                  return ListTile(
                    key: Key('note-item-${note.id}'),
                    title: Text(note.title),
                    subtitle: Text(
                      note.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: Key('notes-empty-state'),
      padding: EdgeInsets.all(24),
      child: Center(
        child: Text(
          'Tidak ada catatan yang cocok dengan pencarian.',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
