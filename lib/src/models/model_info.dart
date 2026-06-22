import 'package:meta/meta.dart';

/// Informations sur un modèle retourné par [GET /v1/models].
///
/// Catalogue **dynamique** — toujours synchronisé avec l'API RodiumAI.
///
/// @see https://www.rodiumai.io/docs/api/models
@immutable
class ModelInfo {
  final String id;
  final int? contextWindow;
  final List<String> outputModalities;
  final Map<String, dynamic> raw;

  const ModelInfo({
    required this.id,
    this.contextWindow,
    this.outputModalities = const [],
    required this.raw,
  });

  factory ModelInfo.fromJson(Map<String, dynamic> json) {
    final capabilities = json['rodiumai_capabilities'] as Map<String, dynamic>?;
    final modalities = (capabilities?['output_modalities'] as List?)
            ?.whereType<String>()
            .toList() ??
        const <String>[];

    return ModelInfo(
      id: json['id'] as String,
      contextWindow: json['context_window'] as int?,
      outputModalities: modalities,
      raw: json,
    );
  }

  /// Préfixe provider extrait de [id] (ex: `openai` depuis `openai/gpt-4o`).
  String get providerPrefix {
    final slash = id.indexOf('/');
    return slash == -1 ? id : id.substring(0, slash);
  }

  /// Nom lisible du provider (ex: `Openai`, `Anthropic`).
  String get providerDisplayName => _titleCase(providerPrefix);

  /// Nom lisible du modèle (ex: `Gpt 4o`).
  String get displayName {
    final slash = id.indexOf('/');
    final name = slash == -1 ? id : id.substring(slash + 1);
    return name.split(RegExp(r'[-_.]+')).map(_titleCase).join(' ');
  }

  bool get supportsChatCompletion {
    if (outputModalities.isNotEmpty) {
      return outputModalities.contains('text');
    }
    return contextWindow != null && contextWindow! > 0;
  }

  bool get isLongContext => (contextWindow ?? 0) >= 200000;

  bool get isReasoningModel {
    final lower = id.toLowerCase();
    return RegExp(r'[/\-](o1|o3|r1|m1)([/\-]|$)').hasMatch(lower);
  }

  static String _titleCase(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  @override
  String toString() =>
      'ModelInfo(id: $id, context: $contextWindow, chat: $supportsChatCompletion)';
}
