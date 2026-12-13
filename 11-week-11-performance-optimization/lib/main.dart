import 'package:flutter/material.dart';

import 'features/feed/presentation/feed_page.dart';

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
