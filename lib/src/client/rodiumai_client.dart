import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:rodiumai/src/client/chat_request_config.dart';
import 'package:rodiumai/src/client/rodiumai_api.dart';
import 'package:rodiumai/src/client/rodiumai_interceptor.dart';
import 'package:rodiumai/src/l10n/rodiumai_messages.dart';
import 'package:rodiumai/src/models/chat_response.dart';
import 'package:rodiumai/src/models/chat_stream_delta.dart';
import 'package:rodiumai/src/models/model_collection.dart';
import 'package:rodiumai/src/support/api_exception_mapper.dart';
import 'package:rodiumai/src/support/chat_payload_builder.dart';
import 'package:rodiumai/src/support/sse_stream_reader.dart';

/// Client HTTP officiel pour l'API RodiumAI.
///
/// ```dart
/// final client = RodiumAIClient(apiKey: 'rd_sk_...');
/// final res = await client.model('openai/gpt-4o').chat('Hello!');
///
/// // Optionnel — hints d'erreur localisés :
/// final clientFr = RodiumAIClient(apiKey: '...', locale: 'fr');
///
/// // Optionnel — réponses IA dans la langue de l'app :
/// await client.language('fr').model('openai/gpt-4o').chat('Bonjour !');
/// ```
///
/// @see https://www.rodiumai.io/docs
class RodiumAIClient {
  final String apiKey;
  final Duration timeout;
  final bool logRequests;
  final String? locale;
  final RodiumAIMessages messages;
  final ChatRequestConfig _config;

  @visibleForTesting
  final Dio? dioOverride;

  static const _sseReader = SseStreamReader();

  RodiumAIClient({
    required this.apiKey,
    this.timeout = RodiumAIApi.defaultTimeout,
    this.logRequests = false,
    this.locale,
    this.dioOverride,
    ChatRequestConfig config = const ChatRequestConfig(),
  })  : messages = RodiumAIMessages.resolve(locale ?? 'en'),
        _config = config;

  ApiExceptionMapper get _exceptionMapper => ApiExceptionMapper(messages);

  Dio get _dio {
    if (dioOverride != null) return dioOverride!;

    final dio = Dio(
      BaseOptions(
        baseUrl: RodiumAIApi.baseUrl,
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
      ),
    );

    dio.interceptors.add(
      RodiumAIInterceptor(apiKey: apiKey, logRequests: logRequests),
    );

    return dio;
  }

  ChatPayloadBuilder get _payloadBuilder =>
      ChatPayloadBuilder(_config, messages);

  // ─── Fluent builder ───────────────────────────────────────────────────────

  RodiumAIClient model(String modelId) =>
      _withConfig(_config.copyWith(model: modelId));

  RodiumAIClient temperature(double value) =>
      _withConfig(_config.copyWith(temperature: value));

  RodiumAIClient topP(double value) =>
      _withConfig(_config.copyWith(topP: value));

  RodiumAIClient maxTokens(int value) =>
      _withConfig(_config.copyWith(maxTokens: value));

  RodiumAIClient systemPrompt(String prompt) =>
      _withConfig(_config.copyWith(systemPrompt: prompt));

  RodiumAIClient stop(List<String> sequences) =>
      _withConfig(_config.copyWith(stop: sequences));

  /// **Optionnel** — injecte un message système pour que le modèle réponde
  /// dans la langue indiquée (`fr`, `en`, `es`…).
  ///
  /// Sans cet appel, l'IA répond librement (langue du message utilisateur).
  RodiumAIClient language(String languageCode) {
    final instruction =
        RodiumAIMessages.resolve(languageCode).aiResponseInstruction;
    return _withConfig(
      _config.copyWith(systemPrompt: _mergeSystemPrompt(instruction)),
    );
  }

  String _mergeSystemPrompt(String instruction) {
    final existing = _config.systemPrompt;
    if (existing == null || existing.isEmpty) return instruction;
    if (existing.contains(instruction)) return existing;
    return '$instruction\n$existing';
  }

  RodiumAIClient _withConfig(ChatRequestConfig config) => RodiumAIClient(
        apiKey: apiKey,
        timeout: timeout,
        logRequests: logRequests,
        locale: locale,
        dioOverride: dioOverride,
        config: config,
      );

  // ─── API publique ─────────────────────────────────────────────────────────

  Future<ChatResponse> chat(
    Object? messages, {
    Map<String, dynamic> options = const {},
  }) async {
    final payload = _payloadBuilder.build(messages, options, stream: false);

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        RodiumAIApi.chatCompletionsPath,
        data: payload,
      );
      return ChatResponse.fromJson(response.data!);
    } on DioException catch (e) {
      throw _exceptionMapper.map(e);
    }
  }

  Stream<ChatStreamDelta> stream(
    Object? messages, {
    Map<String, dynamic> options = const {},
  }) async* {
    final payload = _payloadBuilder.build(messages, options, stream: true);

    try {
      final response = await _dio.post<ResponseBody>(
        RodiumAIApi.chatCompletionsPath,
        data: payload,
        options: Options(responseType: ResponseType.stream),
      );

      yield* _sseReader.parse(response.data!.stream);
    } on DioException catch (e) {
      throw _exceptionMapper.map(e);
    }
  }

  Future<ModelCollection> models() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        RodiumAIApi.modelsPath,
      );
      return ModelCollection.fromJson(response.data!);
    } on DioException catch (e) {
      throw _exceptionMapper.map(e);
    }
  }
}
