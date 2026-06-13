import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../services/gemini_service.dart';
import '../../../../services/supabase_service.dart';
import '../../domain/chat_message.dart';

final geminiForChatProvider = Provider<GeminiService>((ref) => GeminiService());

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier(this._gemini) : super([]) {
    _loadHistory();
  }

  final GeminiService _gemini;
  bool _isLoading = false;
  int _sessionEpoch = 0;
  bool get isLoading => _isLoading;

  ChatMessage _welcomeMessage(String message) => ChatMessage(
        id: 'welcome',
        sender: 'ai',
        message: message,
        createdAt: DateTime.now(),
      );

  void setWelcomeMessage(String message) {
    final hasOnlyWelcome = state.isEmpty ||
        (state.length == 1 && state.first.id == 'welcome');
    if (hasOnlyWelcome) {
      state = [_welcomeMessage(message)];
    }
  }

  Future<void> _loadHistory() async {
    final epoch = _sessionEpoch;
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;
    try {
      final data = await SupabaseService.chatbotMessagesTable
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      if (epoch != _sessionEpoch) return;

      final messages = (data as List)
          .reversed
          .map((m) => ChatMessage.fromJson(m))
          .toList();

      if (messages.isNotEmpty) {
        state = [...state, ...messages];
      }
    } catch (_) {}
  }

  Future<void> sendMessage(String message, {String language = 'en'}) async {
    if (message.trim().isEmpty || _isLoading) return;

    final epoch = _sessionEpoch;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: 'user',
      message: message.trim(),
      createdAt: DateTime.now(),
    );

    state = [...state, userMsg];
    _isLoading = true;

    // Add typing indicator
    final typingMsg = ChatMessage(
      id: 'typing',
      sender: 'ai',
      message: '...',
      createdAt: DateTime.now(),
      isTyping: true,
    );
    state = [...state, typingMsg];

    try {
      final history = state
          .where((m) => !m.isTyping)
          .take(10)
          .map((m) => {'role': m.sender, 'content': m.message})
          .toList();

      final response = await _gemini.chatWithAI(
        userMessage: message,
        conversationHistory: List<Map<String, String>>.from(history),
        language: language,
      );

      if (epoch != _sessionEpoch) return;

      // Remove typing indicator
      state = state.where((m) => !m.isTyping).toList();

      final aiMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: 'ai',
        message: response,
        createdAt: DateTime.now(),
      );

      state = [...state, aiMsg];

      // Save to Supabase
      final userId = SupabaseService.currentUserId;
      if (userId != null) {
        await SupabaseService.chatbotMessagesTable.insert([
          {
            'user_id': userId,
            'sender': 'user',
            'message': message,
          },
          {
            'user_id': userId,
            'sender': 'ai',
            'message': response,
          },
        ]);
      }
    } catch (e) {
      if (epoch != _sessionEpoch) return;

      state = state.where((m) => !m.isTyping).toList();
      final errorMsg = ChatMessage(
        id: 'error_${DateTime.now().millisecondsSinceEpoch}',
        sender: 'ai',
        message: language == 'ar'
            ? 'أعتذر، واجهت خطأً. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'
            : 'I apologize, I encountered an error. Please check your connection and try again.',
        createdAt: DateTime.now(),
        isError: true,
      );
      state = [...state, errorMsg];
    } finally {
      _isLoading = false;
    }
  }

  Future<void> clearChat({required String welcomeMessage}) async {
    _sessionEpoch++;
    _isLoading = false;
    state = [_welcomeMessage(welcomeMessage)];

    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    try {
      await SupabaseService.chatbotMessagesTable
          .delete()
          .eq('user_id', userId);
    } catch (_) {}
  }
}

final chatNotifierProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>(
  (ref) => ChatNotifier(ref.read(geminiForChatProvider)),
);

final chatLoadingProvider = Provider<bool>((ref) {
  return ref.watch(chatNotifierProvider.notifier).isLoading;
});
