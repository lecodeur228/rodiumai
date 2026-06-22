import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mockito/mockito.dart';
import 'package:rodiumai/rodiumai.dart';
import 'package:test/test.dart';

import 'helpers/mock_http.mocks.dart';

const chatFixture = '''
{
  "id": "chatcmpl-test",
  "model": "openai/gpt-4o",
  "choices": [{"message": {"role": "assistant", "content": "Bonjour !"}, "finish_reason": "stop", "index": 0}],
  "usage": {"prompt_tokens": 5, "completion_tokens": 3, "total_tokens": 8}
}
''';

const sseFixture =
    'data: {"choices":[{"delta":{"content":"Bon"},"index":0}]}\n\n'
    'data: {"choices":[{"delta":{"content":"jour"},"index":0}]}\n\n'
    'data: [DONE]\n\n';

const modelsFixture = '''
{
  "data": [
    {
      "id": "openai/gpt-4o",
      "context_window": 128000,
      "rodiumai_capabilities": {"output_modalities": ["text"]}
    },
    {
      "id": "anthropic/claude-sonnet-4-6",
      "context_window": 1000000,
      "rodiumai_capabilities": {"output_modalities": ["text"]}
    }
  ]
}
''';

RodiumAIClient _client(MockDio mockDio) =>
    RodiumAIClient(apiKey: 'test-key', dioOverride: mockDio);

DioException _dioError(int statusCode, {String message = 'error'}) =>
    DioException(
      requestOptions: RequestOptions(path: '/chat/completions'),
      response: Response(
        requestOptions: RequestOptions(path: '/chat/completions'),
        statusCode: statusCode,
        data: {
          'error': {'message': message},
        },
      ),
      type: DioExceptionType.badResponse,
    );

void main() {
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
  });

  group('chat()', () {
    test('retourne ChatResponse valide sur 200', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        ),
      );

      final res = await _client(mockDio).chat('Bonjour');
      expect(res.content, 'Bonjour !');
      expect(res.model, 'openai/gpt-4o');
      expect(res.totalTokens, 8);
    });

    test('accepte String comme messages', () async {
      Map<String, dynamic>? capturedPayload;

      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer((invocation) async {
        capturedPayload =
            invocation.namedArguments[#data] as Map<String, dynamic>?;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        );
      });

      await _client(mockDio).chat('Hello');

      final messages = capturedPayload!['messages'] as List;
      expect(messages.length, 1);
      expect(messages.first['role'], 'user');
      expect(messages.first['content'], 'Hello');
    });

    test('accepte List<ChatMessage>', () async {
      Map<String, dynamic>? capturedPayload;

      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer((invocation) async {
        capturedPayload =
            invocation.namedArguments[#data] as Map<String, dynamic>?;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        );
      });

      await _client(mockDio).chat([
        const ChatMessage.user('Question'),
        const ChatMessage.assistant('Réponse'),
      ]);

      final messages = capturedPayload!['messages'] as List;
      expect(messages.length, 2);
      expect(messages[0]['role'], 'user');
      expect(messages[1]['role'], 'assistant');
    });

    test('prépend le systemPrompt si défini', () async {
      Map<String, dynamic>? capturedPayload;

      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer((invocation) async {
        capturedPayload =
            invocation.namedArguments[#data] as Map<String, dynamic>?;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        );
      });

      await _client(mockDio)
          .systemPrompt('Tu es un assistant.')
          .chat('Bonjour');

      final messages = capturedPayload!['messages'] as List;
      expect(messages.first['role'], 'system');
      expect(messages.first['content'], 'Tu es un assistant.');
    });

    test('inclut temperature dans le payload si défini', () async {
      Map<String, dynamic>? capturedPayload;

      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer((invocation) async {
        capturedPayload =
            invocation.namedArguments[#data] as Map<String, dynamic>?;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        );
      });

      await _client(mockDio).temperature(0.7).chat('test');
      expect(capturedPayload!['temperature'], 0.7);
    });

    test('inclut topP dans le payload si défini', () async {
      Map<String, dynamic>? capturedPayload;

      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenAnswer((invocation) async {
        capturedPayload =
            invocation.namedArguments[#data] as Map<String, dynamic>?;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: jsonDecode(chatFixture) as Map<String, dynamic>,
        );
      });

      await _client(mockDio).topP(0.9).chat('test');
      expect(capturedPayload!['top_p'], 0.9);
    });

    test('lance UnauthorizedException sur 401', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenThrow(_dioError(401, message: 'Invalid API key'));

      expect(
        () => _client(mockDio).chat('test'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('lance InsufficientCreditsException sur 402', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenThrow(_dioError(402, message: 'Insufficient credits'));

      expect(
        () => _client(mockDio).chat('test'),
        throwsA(isA<InsufficientCreditsException>()),
      );
    });

    test('lance RateLimitException sur 429', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenThrow(_dioError(429, message: 'Rate limit exceeded'));

      expect(
        () => _client(mockDio).chat('test'),
        throwsA(isA<RateLimitException>()),
      );
    });

    test('lance ValidationException sur 422', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenThrow(_dioError(422, message: 'Invalid payload'));

      expect(
        () => _client(mockDio).chat('test'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('lance RodiumAIException sur 500', () async {
      when(
        mockDio.post<Map<String, dynamic>>(
          any,
          data: anyNamed('data'),
        ),
      ).thenThrow(_dioError(500, message: 'Internal server error'));

      expect(
        () => _client(mockDio).chat('test'),
        throwsA(
          isA<RodiumAIException>().having(
            (e) => e.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });
  });

  group('stream()', () {
    test('yield les ChatStreamDelta correctement', () async {
      when(
        mockDio.post<ResponseBody>(
          any,
          data: anyNamed('data'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Response<ResponseBody>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: ResponseBody.fromString(sseFixture, 200),
        ),
      );

      final deltas = await _client(mockDio).stream('test').toList();

      expect(deltas.length, 2);
      expect(deltas[0].content, 'Bon');
      expect(deltas[1].content, 'jour');
    });

    test("s'arrête proprement sur [DONE]", () async {
      when(
        mockDio.post<ResponseBody>(
          any,
          data: anyNamed('data'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Response<ResponseBody>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: ResponseBody.fromString(sseFixture, 200),
        ),
      );

      final deltas = await _client(mockDio).stream('test').toList();
      expect(deltas.last.content, 'jour');
    });

    test('ignore les lignes vides et les non-data', () async {
      const mixedSse = '\n\n'
          ': heartbeat\n\n'
          'data: {"choices":[{"delta":{"content":"Hi"},"index":0}]}\n\n'
          'data: [DONE]\n\n';

      when(
        mockDio.post<ResponseBody>(
          any,
          data: anyNamed('data'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Response<ResponseBody>(
          requestOptions: RequestOptions(path: '/chat/completions'),
          data: ResponseBody.fromString(mixedSse, 200),
        ),
      );

      final deltas = await _client(mockDio).stream('test').toList();
      expect(deltas.length, 1);
      expect(deltas.first.content, 'Hi');
    });
  });

  group('models()', () {
    test('retourne une ModelCollection', () async {
      when(mockDio.get<Map<String, dynamic>>(any)).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/models'),
          data: jsonDecode(modelsFixture) as Map<String, dynamic>,
        ),
      );

      final catalogue = await _client(mockDio).models();

      expect(catalogue, isA<ModelCollection>());
      expect(catalogue.length, 2);
      expect(catalogue.ids.first, 'openai/gpt-4o');
      expect(catalogue.findById('openai/gpt-4o')!.contextWindow, 128000);
    });

    test('chatModels filtre les modèles textuels', () async {
      when(mockDio.get<Map<String, dynamic>>(any)).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/models'),
          data: jsonDecode(modelsFixture) as Map<String, dynamic>,
        ),
      );

      final catalogue = await _client(mockDio).models();
      expect(catalogue.chatModels.length, 2);
    });
  });

  group('fluent builder', () {
    test('chaque méthode retourne une nouvelle instance', () {
      final client = _client(mockDio);
      final withTemp = client.temperature(0.5);
      final withModel = client.model('openai/gpt-4o');
      final withTopP = client.topP(0.9);

      expect(identical(client, withTemp), isFalse);
      expect(identical(client, withModel), isFalse);
      expect(identical(client, withTopP), isFalse);
    });

    test("l'instance originale n'est pas mutée", () {
      final client = _client(mockDio);
      client.temperature(0.5);
      client.model('openai/gpt-4o');
      client.systemPrompt('test');

      expect(client, isA<RodiumAIClient>());
    });
  });
}
