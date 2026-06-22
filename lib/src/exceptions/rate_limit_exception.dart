import 'package:rodiumai/src/exceptions/rodiumai_exception.dart';

class RateLimitException extends RodiumAIException {
  const RateLimitException({
    required super.message,
    required super.statusCode,
    super.responseBody,
    super.hint,
  });

  @override
  String toString() {
    final base = 'RateLimitException($statusCode): $message';
    return hint != null ? '$base — $hint' : base;
  }
}
