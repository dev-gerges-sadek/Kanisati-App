part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SendChatMessageEvent extends ChatEvent {
  final String text;
  final double? userLat;
  final double? userLng;
  SendChatMessageEvent(this.text, {this.userLat, this.userLng});
  @override
  List<Object?> get props => [text, userLat, userLng];
}
