import 'package:meta/meta.dart';

/// Réponse complète de l'API chat completion (non-streaming).
@immutable
class ChatResponse {
  final String id;
  final String model;

  /// Texte généré par le modèle.
  final String content;

  /// Raison de fin de génération: "stop", "length", "content_filter"…
  final String finishReason;

  final int promptTokens;
  final int completionTokens;
  final int totalTokens;

  /// Réponse JSON brute complète telle que reçue de l'API.
  final Map<String, dynamic> raw;

  const ChatResponse({
    required this.id,
    required this.model,
    required this.content,
    required this.finishReason,
    required this.promptTokens,
    required this.completionTokens,
    required this.totalTokens,
    required this.raw,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final choice =
        (json['choices'] as List?)?.firstOrNull as Map<String, dynamic>? ?? {};
    final message = choice['message'] as Map<String, dynamic>? ?? {};
    final usage = json['usage'] as Map<String, dynamic>? ?? {};

    return ChatResponse(
      id: json['id'] as String? ?? '',
      model: json['model'] as String? ?? '',
      content: message['content'] as String? ?? '',
      finishReason: choice['finish_reason'] as String? ?? '',
      promptTokens: usage['prompt_tokens'] as int? ?? 0,
      completionTokens: usage['completion_tokens'] as int? ?? 0,
      totalTokens: usage['total_tokens'] as int? ?? 0,
      raw: json,
    );
  }

  @override
  String toString() =>
      'ChatResponse(model: $model, tokens: $totalTokens, content: ${content.length > 60 ? '${content.substring(0, 60)}…' : content})';
}
