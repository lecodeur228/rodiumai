import 'package:rodiumai/src/client/chat_request_config.dart';
import 'package:rodiumai/src/client/rodiumai_api.dart';
import 'package:rodiumai/src/l10n/rodiumai_messages.dart';
import 'package:rodiumai/src/models/chat_message.dart';

/// Construit le JSON pour [POST /v1/chat/completions].
///
/// @see https://www.rodiumai.io/docs/api/chat-completions
final class ChatPayloadBuilder {
  const ChatPayloadBuilder(this.config, this.messages);

  final ChatRequestConfig config;
  final RodiumAIMessages messages;

  Map<String, dynamic> build(
    Object? messages,
    Map<String, dynamic> options, {
    required bool stream,
  }) {
    final normalizedMessages = _normalizeMessages(messages);

    final payload = <String, dynamic>{
      'model': options['model'] as String? ??
          config.model ??
          RodiumAIApi.defaultModel,
      'messages': normalizedMessages,
      'stream': stream,
    };

    _applyOptional(
      payload,
      'temperature',
      options['temperature'] as double? ?? config.temperature,
    );
    _applyOptional(
      payload,
      'top_p',
      options['top_p'] as double? ?? config.topP,
    );
    _applyOptional(
      payload,
      'max_tokens',
      options['max_tokens'] as int? ?? config.maxTokens,
    );
    _applyOptional(payload, 'stop', options['stop'] ?? config.stop);

    return payload;
  }

  List<Map<String, dynamic>> _normalizeMessages(Object? messages) {
    late List<Map<String, dynamic>> normalized;

    if (messages is String) {
      normalized = [ChatMessage.user(messages).toJson()];
    } else if (messages is List<ChatMessage>) {
      normalized = messages.map((m) => m.toJson()).toList();
    } else if (messages is List<Map<String, dynamic>>) {
      normalized = messages;
    } else {
      throw ArgumentError(this.messages.invalidMessagesType);
    }

    if (config.systemPrompt != null) {
      normalized = [
        ChatMessage.system(config.systemPrompt!).toJson(),
        ...normalized,
      ];
    }

    return normalized;
  }

  void _applyOptional(
    Map<String, dynamic> payload,
    String key,
    Object? value,
  ) {
    if (value != null) payload[key] = value;
  }
}
