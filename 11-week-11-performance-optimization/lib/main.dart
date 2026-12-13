import 'package:flutter/material.dart';

import 'features/feed/domain/feed_item.dart';
import 'features/feed/presentation/feed_tile.dart';

void main() => runApp(const CampusFeedApp());

class CampusFeedApp extends StatelessWidget {
  const CampusFeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Campus Feed',
      home: FeedPage(),
    );
  }
}

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _refreshCount = 0;

  void _refresh() {
    setState(() {
      _refreshCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = demoFeedItems();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: ListView(
        children: [
          for (final item in items)
            FeedTile(
              key: ValueKey(item.id),
              item: item,
              refreshCount: _refreshCount,
            ),
        ],
      ),
    );
  }
}
