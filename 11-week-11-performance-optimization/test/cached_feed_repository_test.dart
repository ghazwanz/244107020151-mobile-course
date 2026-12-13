import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/feed/data/cached_feed_repository.dart';
import 'package:week11_performance_optimization/features/feed/domain/feed_item.dart';
import 'package:week11_performance_optimization/features/feed/domain/feed_repository.dart';

class FakeSourceRepository implements FeedRepository {
  FakeSourceRepository(this.items);

  List<FeedItem> items;
  int calls = 0;
  bool failNext = false;

  @override
  Future<List<FeedItem>> loadPage(int page) async {
    calls++;
    if (failNext) {
      failNext = false;
      throw StateError('jaringan gagal');
    }
    return items;
  }
}

FeedItem item(String id, String title) {
  return FeedItem(id: id, title: title, subtitle: '', imageUrl: '');
}

void main() {
  test('halaman kedua dilayani dari cache saat revalidasi berjalan', () async {
    final source = FakeSourceRepository([item('1', 'Lama')]);
    final repository = CachedFeedRepository(source);

    final first = await repository.loadPage(0);
    final second = await repository.loadPage(0);

    expect(first.single.title, 'Lama');
    expect(second.single.title, 'Lama');
    expect(source.calls, 2);
    expect(repository.revalidations, 1);
  });

  test('refresh memperbarui cache di belakang layar', () async {
    final source = FakeSourceRepository([item('1', 'Lama')]);
    final repository = CachedFeedRepository(source);

    await repository.loadPage(0);
    source.items = [item('1', 'Baru')];
    await repository.loadPage(0);
    await Future<void>.delayed(Duration.zero);

    final updated = await repository.loadPage(0);
    expect(updated.single.title, 'Baru');
  });

  test('refresh gagal tetap mempertahankan cache lama', () async {
    final source = FakeSourceRepository([item('1', 'Lama')]);
    final repository = CachedFeedRepository(source);

    await repository.loadPage(0);
    source.failNext = true;
    await repository.loadPage(0);
    await Future<void>.delayed(Duration.zero);

    final stale = await repository.loadPage(0);
    expect(stale.single.title, 'Lama');
  });
}
