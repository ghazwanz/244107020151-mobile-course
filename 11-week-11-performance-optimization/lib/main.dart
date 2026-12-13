import 'package:flutter/material.dart';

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

class FeedItem {
  const FeedItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
}

List<FeedItem> buildItems() {
  return List<FeedItem>.generate(30, (index) {
    return FeedItem(
      id: 'item-$index',
      title: 'Kegiatan kampus ${index + 1}',
      subtitle: 'Ringkasan kegiatan dan informasi akademik terbaru.',
      imageUrl: 'https://picsum.photos/seed/campus$index/900/500',
    );
  });
}

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _refreshCount = 0;

  @override
  Widget build(BuildContext context) {
    final items = buildItems();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _refreshCount++;
              });
            },
          ),
        ],
      ),
      body: ListView(
        children: items.map((item) {
          return Card(
            margin: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.network(
                  item.imageUrl,
                  height: 160,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(item.subtitle),
                      const SizedBox(height: 8),
                      Text('Refresh ke-$_refreshCount'),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
