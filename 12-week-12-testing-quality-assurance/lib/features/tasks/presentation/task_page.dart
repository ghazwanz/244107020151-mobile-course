import 'package:flutter/material.dart';

import '../data/in_memory_task_repository.dart';
import '../domain/task.dart';
import '../domain/task_service.dart';
import '../domain/validate_task_title.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key, this.service});

  final TaskService? service;

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  late final TaskService _service;
  final TextEditingController _controller = TextEditingController();
  final List<Task> _tasks = [];

  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _service =
        widget.service ?? TaskService(repository: InMemoryTaskRepository());
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final tasks = await _service.loadTasks();
      if (!mounted) {
        return;
      }
      setState(() {
        _tasks
          ..clear()
          ..addAll(tasks);
        _loading = false;
        _error = null;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = 'Gagal memuat tugas. Coba lagi.';
      });
    }
  }

  Future<void> _save() async {
    final error = validateTaskTitle(_controller.text);
    setState(() => _validationError = error);
    if (error != null) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final task = await _service.addTask(_controller.text);
      if (!mounted) {
        return;
      }
      setState(() {
        _tasks.add(task);
        _controller.clear();
        _saving = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan tugas. Coba lagi.';
      });
    }
  }

  Future<void> _toggle(Task task) async {
    try {
      final updated = await _service.toggleTask(task);
      if (!mounted) {
        return;
      }
      setState(() {
        final index = _tasks.indexWhere((item) => item.id == task.id);
        if (index != -1) {
          _tasks[index] = updated;
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _error = 'Gagal memperbarui tugas.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar tugas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('task-title-field'),
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: 'Judul tugas',
                    hintText: 'Contoh: Baca materi testing',
                    errorText: _validationError,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('save-task-button'),
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Menyimpan...' : 'Tambah tugas'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    key: const Key('task-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '${_tasks.where((task) => !task.done).length} tugas aktif',
                  key: const Key('task-count'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(key: Key('task-loading')),
      );
    }
    if (_tasks.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada tugas. Tambahkan satu.',
          key: Key('task-empty-state'),
        ),
      );
    }
    return ListView.builder(
      itemCount: _tasks.length,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return CheckboxListTile(
          key: Key('task-item-${task.id}'),
          value: task.done,
          onChanged: (_) => _toggle(task),
          title: Text(
            task.title,
            style: task.done
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
        );
      },
    );
  }
}
