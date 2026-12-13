import 'dart:async';

import '../domain/feed_item.dart';
import '../domain/feed_repository.dart';

/// Stale-while-revalidate: halaman yang sudah pernah dimuat langsung
/// dikembalikan dari cache, lalu diperbarui di belakang layar.
class CachedFeedRepository implements FeedRepository {
  CachedFeedRepository(this._source);

  final FeedRepository _source;
  final Map<int, List<FeedItem>> _cache = {};
  final Map<int, Future<List<FeedItem>>> _inflight = {};

  int revalidations = 0;

  @override
  Future<List<FeedItem>> loadPage(int page) async {
    final cached = _cache[page];
    if (cached != null) {
      unawaited(_refresh(page));
      return cached;
    }
    return _fetch(page);
  }

  Future<List<FeedItem>> _fetch(int page) async {
    final running = _inflight[page];
    if (running != null) {
      return running;
    }
    final future = _source.loadPage(page).then((items) {
      _cache[page] = List<FeedItem>.unmodifiable(items);
      return _cache[page]!;
    });
    _inflight[page] = future;
    try {
      return await future;
    } finally {
      _inflight.remove(page);
    }
  }

  Future<void> _refresh(int page) async {
    revalidations++;
    try {
      final items = await _source.loadPage(page);
      _cache[page] = List<FeedItem>.unmodifiable(items);
    } on Object {
      // Gagal refresh bukan alasan membuang data lama.
    }
  }
}
