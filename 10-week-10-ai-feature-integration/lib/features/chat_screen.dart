import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_client.dart';
import '../ai/ai_service.dart';

final aiClientProvider = Provider<AiClient>((ref) => AiService());

final chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);

enum MessageRole { user, ai }

enum ChatStatus { idle, loading, error }

class ChatMessage {
  const ChatMessage({required this.role, required this.text});

  final MessageRole role;
  final String text;
}

class ChatState {
  const ChatState({this.messages = const [], this.status = ChatStatus.idle});

  final List<ChatMessage> messages;
  final ChatStatus status;
}

class ChatController extends Notifier<ChatState> {
  static const systemPrompt =
      'Kamu asisten kampus ramah. Jawab dalam Bahasa Indonesia, maksimal '
      '2 kalimat. Jangan minta atau mengulang NIK, nomor telepon, alamat, '
      'atau data pribadi lain.';

  @override
  ChatState build() => const ChatState();

  Future<void> send(String input) async {
    final question = input.trim();
    if (question.isEmpty || state.status == ChatStatus.loading) return;

    state = ChatState(
      messages: [
        ...state.messages,
        ChatMessage(role: MessageRole.user, text: question),
      ],
      status: ChatStatus.loading,
    );

    try {
      final reply = await ref
          .read(aiClientProvider)
          .ask('$systemPrompt\n\nPertanyaan pengguna: $question');
      state = ChatState(
        messages: [
          ...state.messages,
          ChatMessage(role: MessageRole.ai, text: reply),
        ],
      );
    } catch (_) {
      state = ChatState(messages: state.messages, status: ChatStatus.error);
    }
  }

  void clearError() {
    if (state.status == ChatStatus.error) {
      state = ChatState(messages: state.messages);
    }
  }
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    ref.read(chatControllerProvider.notifier).send(text);
  }

  void _showFallback() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        key: const Key('fallbackDialog'),
        title: const Text('Layanan AI Sibuk'),
        content: const Text('Coba lagi nanti atau gunakan mode offline.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(chatControllerProvider.notifier).clearError();
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatControllerProvider);

    ref.listen(chatControllerProvider, (previous, next) {
      if (next.status == ChatStatus.error &&
          previous?.status != ChatStatus.error) {
        _showFallback();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Asisten Kampus')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.messages.length +
                  (state.status == ChatStatus.loading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.messages.length) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Center(
                      key: Key('loadingIndicator'),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final message = state.messages[index];
                return ListTile(
                  title: Text(
                    message.role == MessageRole.user ? 'Anda' : 'AI',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(message.text),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('chatInputField'),
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Tanyakan sesuatu...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const Key('sendButton'),
                    icon: const Icon(Icons.send),
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
