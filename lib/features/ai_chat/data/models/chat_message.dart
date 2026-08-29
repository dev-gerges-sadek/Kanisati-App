class ChatMessage {
  final String text;
  final bool isUser;
  final List<String> groundedChurchIds;
  final bool isUnverified;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.groundedChurchIds = const [],
    this.isUnverified = false,
  });
}
