import 'package:rodiumai/src/client/chat_request_config.dart';
import 'package:rodiumai/src/l10n/rodiumai_messages.dart';
import 'package:rodiumai/src/models/chat_message.dart';
import 'package:rodiumai/src/support/chat_payload_builder.dart';
import 'package:test/test.dart';

void main() {
  const builder = ChatPayloadBuilder(
    ChatRequestConfig(),
    RodiumAIMessages.english,
  );

  group('ChatPayloadBuilder', () {
    test('convertit un String en message user', () {
      final payload = builder.build('Hello', {}, stream: false);
      final messages = payload['messages'] as List;
      expect(messages.single['role'], 'user');
      expect(messages.single['content'], 'Hello');
    });

    test('injecte le systemPrompt en premier message', () {
      const configured = ChatPayloadBuilder(
        ChatRequestConfig(systemPrompt: 'You are an assistant.'),
        RodiumAIMessages.english,
      );
      final payload = configured.build('Hi', {}, stream: false);
      final messages = payload['messages'] as List;
      expect(messages.first['role'], 'system');
      expect(messages.last['role'], 'user');
    });

    test('applique temperature et stream', () {
      const configured = ChatPayloadBuilder(
        ChatRequestConfig(temperature: 0.5, model: 'openai/gpt-4o-mini'),
        RodiumAIMessages.english,
      );
      final payload = configured.build(
        [const ChatMessage.user('test')],
        {},
        stream: true,
      );
      expect(payload['temperature'], 0.5);
      expect(payload['model'], 'openai/gpt-4o-mini');
      expect(payload['stream'], isTrue);
    });

    test('lance ArgumentError localisé pour un type messages invalide', () {
      expect(
        () => builder.build(42, {}, stream: false),
        throwsA(
          predicate<ArgumentError>(
            (e) => e.message == RodiumAIMessages.english.invalidMessagesType,
          ),
        ),
      );
    });
  });
}
