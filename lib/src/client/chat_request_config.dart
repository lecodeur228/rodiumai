import 'package:meta/meta.dart';

/// Paramètres optionnels du fluent builder (immuable).
///
/// Chaque méthode fluent sur [RodiumAIClient] retourne un client avec
/// une nouvelle instance de cette configuration.
@immutable
class ChatRequestConfig {
  final String? model;
  final double? temperature;
  final double? topP;
  final int? maxTokens;
  final String? systemPrompt;
  final List<String>? stop;

  const ChatRequestConfig({
    this.model,
    this.temperature,
    this.topP,
    this.maxTokens,
    this.systemPrompt,
    this.stop,
  });

  ChatRequestConfig copyWith({
    String? model,
    double? temperature,
    double? topP,
    int? maxTokens,
    String? systemPrompt,
    List<String>? stop,
  }) =>
      ChatRequestConfig(
        model: model ?? this.model,
        temperature: temperature ?? this.temperature,
        topP: topP ?? this.topP,
        maxTokens: maxTokens ?? this.maxTokens,
        systemPrompt: systemPrompt ?? this.systemPrompt,
        stop: stop ?? this.stop,
      );
}
