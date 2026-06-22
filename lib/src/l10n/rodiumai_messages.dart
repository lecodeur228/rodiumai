/// Localized SDK messages and AI response language instructions.
///
/// Pass an optional app [locale] for localized SDK error hints.
/// AI response language is configured separately via [RodiumAIClient.language].
final class RodiumAIMessages {
  const RodiumAIMessages._({
    required this.unknownError,
    required this.unauthorizedHint,
    required this.insufficientCreditsHint,
    required this.rateLimitHint,
    required this.validationHint,
    required this.invalidMessagesType,
    required this.aiResponseInstruction,
  });

  final String unknownError;
  final String unauthorizedHint;
  final String insufficientCreditsHint;
  final String rateLimitHint;
  final String validationHint;
  final String invalidMessagesType;
  final String aiResponseInstruction;

  static const english = RodiumAIMessages._(
    unknownError: 'Unknown error',
    unauthorizedHint: 'Check RODIUMAI_API_KEY',
    insufficientCreditsHint: 'Top up RODI credits at rodiumai.io',
    rateLimitHint: 'Implement exponential backoff',
    validationHint: 'Check model and messages payload',
    invalidMessagesType:
        'messages must be String, List<ChatMessage>, or List<Map<String, dynamic>>',
    aiResponseInstruction: 'Always respond in English.',
  );

  static const french = RodiumAIMessages._(
    unknownError: 'Erreur inconnue',
    unauthorizedHint: 'Vérifier RODIUMAI_API_KEY',
    insufficientCreditsHint: 'Recharger les crédits RODI sur rodiumai.io',
    rateLimitHint: 'Implémenter un backoff exponentiel',
    validationHint: 'Vérifier le modèle et les messages',
    invalidMessagesType:
        'messages doit être String, List<ChatMessage> ou List<Map<String, dynamic>>',
    aiResponseInstruction: 'Réponds toujours en français.',
  );

  static const spanish = RodiumAIMessages._(
    unknownError: 'Error desconocido',
    unauthorizedHint: 'Verificar RODIUMAI_API_KEY',
    insufficientCreditsHint: 'Recargar créditos RODI en rodiumai.io',
    rateLimitHint: 'Implementar backoff exponencial',
    validationHint: 'Verificar el modelo y los mensajes',
    invalidMessagesType:
        'messages debe ser String, List<ChatMessage> o List<Map<String, dynamic>>',
    aiResponseInstruction: 'Responde siempre en español.',
  );

  static const _catalog = <String, RodiumAIMessages>{
    'en': english,
    'fr': french,
    'es': spanish,
  };

  /// Resolves messages from a BCP-47 or ISO code (`fr`, `fr-FR`, `en_US`).
  static RodiumAIMessages resolve(String languageCode) {
    final normalized = languageCode.replaceAll('_', '-').toLowerCase();
    final primary = normalized.split('-').first;
    return _catalog[primary] ?? english;
  }
}
