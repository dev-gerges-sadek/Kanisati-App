import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/chat_message.dart';
import '../../data/repositories/ai_chat_repository.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final AiChatRepository _repo;

  ChatBloc(this._repo) : super(const ChatState(messages: [])) {
    on<SendChatMessageEvent>(_onSend);
  }

  Future<void> _onSend(SendChatMessageEvent e, Emitter<ChatState> emit) async {
    final userMsg = ChatMessage(text: e.text, isUser: true);
    emit(state.copyWith(messages: [...state.messages, userMsg], isLoading: true, error: null));

    try {
      final reply = await _repo.ask(e.text, userLat: e.userLat, userLng: e.userLng);
      emit(state.copyWith(messages: [...state.messages, reply], isLoading: false));
    } catch (err) {
      emit(state.copyWith(isLoading: false, error: err.toString()));
    }
  }
}
