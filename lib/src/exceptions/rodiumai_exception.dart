/// Exception de base pour toutes les erreurs RodiumAI.
class RodiumAIException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? responseBody;
  final String? hint;

  const RodiumAIException({
    required this.message,
    required this.statusCode,
    this.responseBody,
    this.hint,
  });

  @override
  String toString() {
    final base = 'RodiumAIException($statusCode): $message';
    return hint != null ? '$base — $hint' : base;
  }
}
