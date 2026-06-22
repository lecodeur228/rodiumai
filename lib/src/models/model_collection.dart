import 'package:meta/meta.dart';
import 'package:rodiumai/src/client/rodiumai_api.dart';
import 'package:rodiumai/src/models/model_info.dart';

/// Wrapper pour la réponse [GET /v1/models].
///
/// @see https://www.rodiumai.io/docs/api/models
@immutable
class ModelCollection {
  final List<ModelInfo> models;

  const ModelCollection(this.models);

  factory ModelCollection.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List? ?? [];
    return ModelCollection(
      data.whereType<Map<String, dynamic>>().map(ModelInfo.fromJson).toList(),
    );
  }

  int get length => models.length;

  List<String> get ids => models.map((m) => m.id).toList();

  List<ModelInfo> get chatModels =>
      models.where((m) => m.supportsChatCompletion).toList();

  /// Modèle chat recommandé : [RodiumAIApi.defaultModel] si présent dans l'API,
  /// sinon premier modèle OpenAI, sinon premier modèle chat.
  ModelInfo? get preferredChatModel {
    final configured = findById(RodiumAIApi.defaultModel);
    if (configured != null && configured.supportsChatCompletion) {
      return configured;
    }
    final openai = chatModels.where((m) => m.providerPrefix == 'openai');
    if (openai.isNotEmpty) return openai.first;
    return chatModels.isNotEmpty ? chatModels.first : null;
  }

  ModelInfo? findById(String id) {
    try {
      return models.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Filtre par préfixe provider (ex: `openai`, `anthropic`).
  ModelCollection byProvider(String providerPrefix) => ModelCollection(
        models.where((m) => m.providerPrefix == providerPrefix).toList(),
      );

  ModelCollection withContextAtLeast(int minTokens) => ModelCollection(
        models.where((m) => (m.contextWindow ?? 0) >= minTokens).toList(),
      );

  ModelCollection get reasoningModels =>
      ModelCollection(models.where((m) => m.isReasoningModel).toList());

  /// Providers distincts présents dans la réponse API (dynamique).
  List<String> get providerPrefixes =>
      models.map((m) => m.providerPrefix).toSet().toList()..sort();

  @override
  String toString() => 'ModelCollection(${models.length} models)';
}
