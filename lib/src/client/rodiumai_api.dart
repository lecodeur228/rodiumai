/// Constantes de l'API RodiumAI officielle.
///
/// Ce SDK est dédié à RodiumAI — l'URL et les chemins ne sont pas configurables.
///
/// @see https://www.rodiumai.io/docs/api/overview
abstract final class RodiumAIApi {
  /// Base URL officielle (OpenAI-compatible).
  static const baseUrl = 'https://api.rodiumai.io/v1';

  /// Modèle par défaut si aucun `.model()` n'est défini.
  static const defaultModel = 'openai/gpt-4o';

  /// Timeout HTTP par défaut.
  static const defaultTimeout = Duration(seconds: 30);

  static const chatCompletionsPath = '/chat/completions';
  static const modelsPath = '/models';
}
