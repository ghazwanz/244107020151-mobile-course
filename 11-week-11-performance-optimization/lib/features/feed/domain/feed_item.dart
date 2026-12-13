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

List<FeedItem> demoFeedItems({int count = 30}) {
  return List<FeedItem>.generate(count, (index) {
    return FeedItem(
      id: 'item-$index',
      title: 'Kegiatan kampus ${index + 1}',
      subtitle: 'Ringkasan kegiatan dan informasi akademik terbaru.',
      imageUrl: 'https://picsum.photos/seed/campus$index/900/500',
    );
  });
}
