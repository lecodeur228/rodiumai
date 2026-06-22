import 'package:rodiumai/rodiumai.dart';
import 'package:test/test.dart';

void main() {
  const fixture = ModelInfo(
    id: 'openai/gpt-4o',
    contextWindow: 128000,
    outputModalities: ['text'],
    raw: {'id': 'openai/gpt-4o'},
  );

  group('ModelInfo.fromJson', () {
    test('parse id, context_window et capabilities', () {
      final model = ModelInfo.fromJson({
        'id': 'anthropic/claude-sonnet-4-6',
        'context_window': 1000000,
        'rodiumai_capabilities': {
          'output_modalities': ['text'],
        },
      });

      expect(model.id, 'anthropic/claude-sonnet-4-6');
      expect(model.contextWindow, 1000000);
      expect(model.supportsChatCompletion, isTrue);
    });
  });

  group('ModelInfo helpers', () {
    test('providerPrefix et providerDisplayName', () {
      expect(fixture.providerPrefix, 'openai');
      expect(fixture.providerDisplayName, 'Openai');
    });

    test('isReasoningModel pour deepseek-r1', () {
      const r1 = ModelInfo(
        id: 'deepseek/deepseek-r1',
        contextWindow: 65536,
        raw: {},
      );
      expect(r1.isReasoningModel, isTrue);
    });
  });

  group('RodiumAIMessages', () {
    test('resolve fr retourne les hints en français', () {
      final fr = RodiumAIMessages.resolve('fr-FR');
      expect(fr.unauthorizedHint, contains('Vérifier'));
      expect(fr.aiResponseInstruction, contains('français'));
    });

    test('resolve unknown retourne english', () {
      expect(
        RodiumAIMessages.resolve('xx').unknownError,
        RodiumAIMessages.english.unknownError,
      );
    });
  });

  group('ModelCollection', () {
    const collection = ModelCollection([
      fixture,
      ModelInfo(
        id: 'anthropic/claude-sonnet-4-6',
        contextWindow: 1000000,
        outputModalities: ['text'],
        raw: {},
      ),
      ModelInfo(
        id: 'openai/gpt-image-1',
        contextWindow: 0,
        outputModalities: ['image'],
        raw: {},
      ),
    ]);

    test('fromJson parse la réponse API', () {
      final parsed = ModelCollection.fromJson({
        'data': [
          {'id': 'openai/gpt-4o', 'context_window': 128000},
        ],
      });
      expect(parsed.length, 1);
    });

    test('byProvider filtre dynamiquement par prefix API', () {
      final anthropic = collection.byProvider('anthropic');
      expect(anthropic.length, 1);
      expect(anthropic.models.first.providerPrefix, 'anthropic');
    });

    test('providerPrefixes liste les providers de l API', () {
      expect(collection.providerPrefixes, ['anthropic', 'openai']);
    });

    test('preferredChatModel préfère openai/gpt-4o', () {
      final preferred = collection.preferredChatModel;
      expect(preferred?.id, 'openai/gpt-4o');
    });

    test('chatModels exclut les modèles non-text', () {
      expect(collection.chatModels.length, 2);
    });
  });
}
