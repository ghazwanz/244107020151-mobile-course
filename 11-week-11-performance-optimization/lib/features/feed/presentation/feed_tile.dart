import 'package:flutter/material.dart';

import '../domain/feed_item.dart';

class FeedTile extends StatelessWidget {
  const FeedTile({
    super.key,
    required this.item,
    required this.refreshCount,
  });

  final FeedItem item;
  final int refreshCount;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.imageUrl.isEmpty)
              const SizedBox(
                height: 160,
                child: Icon(Icons.image_not_supported, size: 40),
              )
            else
              Image.network(
                item.imageUrl,
                height: 160,
                fit: BoxFit.cover,
                cacheWidth: 600,
                cacheHeight: 320,
                filterQuality: FilterQuality.low,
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
                  Text('Refresh ke-$refreshCount'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
