import 'dart:math' as math;

import '../domain/feed_item.dart';
import '../domain/feed_repository.dart';

class InMemoryFeedRepository implements FeedRepository {
  InMemoryFeedRepository({
    this.pageSize = 10,
    int totalItems = 60,
  }) : _items = demoFeedItems(count: totalItems);

  final int pageSize;
  final List<FeedItem> _items;

  @override
  Future<List<FeedItem>> loadPage(int page) async {
    final start = page * pageSize;
    if (start >= _items.length) {
      return const <FeedItem>[];
    }
    final end = math.min(start + pageSize, _items.length);
    return List<FeedItem>.unmodifiable(_items.sublist(start, end));
  }
}
