import 'package:meta/meta.dart';

/// Un message dans une conversation.
/// Utiliser les constructeurs nommés pour la clarté.
@immutable
class ChatMessage {
  final String role;
  final String content;

  const ChatMessage({required this.role, required this.content});

  /// Message de l'utilisateur.
  const ChatMessage.user(String content) : this(role: 'user', content: content);

  /// Message de l'assistant (historique).
  const ChatMessage.assistant(String content)
      : this(role: 'assistant', content: content);

  /// Message système (instructions globales).
  const ChatMessage.system(String content)
      : this(role: 'system', content: content);

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        role: json['role'] as String,
        content: json['content'] as String,
      );

  Map<String, dynamic> toJson() => {'role': role, 'content': content};

  @override
  String toString() =>
      'ChatMessage(role: $role, content: ${content.length > 50 ? '${content.substring(0, 50)}…' : content})';
}
