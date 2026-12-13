import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/feed/domain/feed_item.dart';
import 'package:week11_performance_optimization/features/feed/domain/feed_repository.dart';
import 'package:week11_performance_optimization/features/feed/presentation/feed_page.dart';

class FakeFeedRepository implements FeedRepository {
  FakeFeedRepository(this.pages);

  final Map<int, List<FeedItem>> pages;
  int calls = 0;

  @override
  Future<List<FeedItem>> loadPage(int page) async {
    calls++;
    return pages[page] ?? const <FeedItem>[];
  }
}

FeedItem item(int index) {
  return FeedItem(
    id: 'item-$index',
    title: 'Kegiatan $index',
    subtitle: 'Ringkasan $index',
    imageUrl: '',
  );
}

void main() {
  testWidgets('feed menampilkan item halaman pertama', (tester) async {
    final repository = FakeFeedRepository({
      0: [item(1), item(2), item(3)],
    });

    await tester.pumpWidget(
      MaterialApp(home: FeedPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kegiatan 1'), findsOneWidget);
    expect(find.text('Kegiatan 2'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('refresh mengosongkan lalu memuat halaman pertama lagi',
      (tester) async {
    final repository = FakeFeedRepository({
      0: [item(1)],
      1: [item(2)],
    });

    await tester.pumpWidget(
      MaterialApp(home: FeedPage(repository: repository)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kegiatan 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(find.text('Kegiatan 1'), findsOneWidget);
    expect(find.text('Refresh ke-1'), findsOneWidget);
  });
}
