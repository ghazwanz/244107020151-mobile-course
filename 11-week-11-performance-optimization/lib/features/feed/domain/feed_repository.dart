import 'feed_item.dart';

abstract interface class FeedRepository {
  Future<List<FeedItem>> loadPage(int page);
}
