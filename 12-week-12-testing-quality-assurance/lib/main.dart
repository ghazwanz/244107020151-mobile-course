import 'package:flutter/material.dart';

import 'features/tasks/presentation/task_page.dart';

void main() => runApp(const TestingLabApp());

class TestingLabApp extends StatelessWidget {
  const TestingLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Testing Lab',
      home: TaskPage(),
    );
  }
}
