class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromId,
    required this.fromName,
    required this.text,
    required this.sentAt,
    this.toId,
    this.toName,
  });

  /// Sender id used for messages from the current user.
  static const meId = 'me';

  final String id;
  final String fromId;
  final String fromName;

  /// Null when the message went to the whole group.
  final String? toId;
  final String? toName;
  final String text;
  final DateTime sentAt;

  bool get isMine => fromId == meId;
  bool get toEveryone => toId == null;
}

/// The one-tap messages offered in the app.
class QuickMessages {
  static const whereAreYou = 'Where are you?';
  static const onMyWay = 'On my way';
  static const meetAtPoint = 'Meet at the meeting point';
  static const stayPut = 'Stay where you are';
  static const foundYou = 'I found you!';

  static const all = [whereAreYou, onMyWay, meetAtPoint, stayPut, foundYou];
}
