import 'package:flutter/material.dart';

import '../data/cached_feed_repository.dart';
import '../data/in_memory_feed_repository.dart';
import '../domain/feed_item.dart';
import '../domain/feed_repository.dart';
import 'feed_tile.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key, this.repository});

  final FeedRepository? repository;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late final FeedRepository _repository;
  final ScrollController _scrollController = ScrollController();
  final List<FeedItem> _items = [];

  int _page = 0;
  int _refreshCount = 0;
  bool _loading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ?? CachedFeedRepository(InMemoryFeedRepository());
    _scrollController.addListener(_onScroll);
    _loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_loading || !_hasMore) {
      return;
    }
    setState(() => _loading = true);
    final pageItems = await _repository.loadPage(_page);
    if (!mounted) {
      return;
    }
    setState(() {
      _items.addAll(pageItems);
      _page++;
      _hasMore = pageItems.isNotEmpty;
      _loading = false;
    });
  }

  Future<void> _refresh() async {
    if (_loading) {
      return;
    }
    setState(() {
      _refreshCount++;
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    await _loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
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
      body: ListView.builder(
        controller: _scrollController,
        itemCount: _items.length + (_loading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = _items[index];
          return FeedTile(
            key: ValueKey(item.id),
            item: item,
            refreshCount: _refreshCount,
          );
        },
      ),
    );
  }
}
