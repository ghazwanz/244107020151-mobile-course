import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/feed/data/in_memory_feed_repository.dart';

void main() {
  test('loadPage mengembalikan halaman sesuai pageSize', () async {
    final repository = InMemoryFeedRepository(pageSize: 10, totalItems: 25);

    final page0 = await repository.loadPage(0);
    final page1 = await repository.loadPage(1);
    final page2 = await repository.loadPage(2);
    final page3 = await repository.loadPage(3);

    expect(page0, hasLength(10));
    expect(page1, hasLength(10));
    expect(page2, hasLength(5));
    expect(page3, isEmpty);
  });

  test('loadPage memakai id unik dan urutan stabil', () async {
    final repository = InMemoryFeedRepository(pageSize: 5, totalItems: 12);

    final page0 = await repository.loadPage(0);
    final page1 = await repository.loadPage(1);

    expect(page0.first.id, 'item-0');
    expect(page1.first.id, 'item-5');
    expect(
      {...page0.map((item) => item.id), ...page1.map((item) => item.id)},
      hasLength(10),
    );
  });
}
