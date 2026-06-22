import 'package:meta/meta.dart';

/// Un delta de texte reçu pendant le streaming SSE.
@immutable
class ChatStreamDelta {
  /// Texte du delta (peut être vide sur le premier et dernier chunk).
  final String content;

  /// Index du choix (généralement 0).
  final int index;

  /// Non null uniquement sur le dernier chunk du stream.
  final String? finishReason;

  const ChatStreamDelta({
    required this.content,
    required this.index,
    this.finishReason,
  });

  factory ChatStreamDelta.fromJson(Map<String, dynamic> json) {
    final choice =
        (json['choices'] as List?)?.firstOrNull as Map<String, dynamic>? ?? {};
    final delta = choice['delta'] as Map<String, dynamic>? ?? {};

    return ChatStreamDelta(
      content: delta['content'] as String? ?? '',
      index: choice['index'] as int? ?? 0,
      finishReason: choice['finish_reason'] as String?,
    );
  }
}
