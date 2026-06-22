import 'package:rodiumai/src/exceptions/rodiumai_exception.dart';

class InsufficientCreditsException extends RodiumAIException {
  const InsufficientCreditsException({
    required super.message,
    required super.statusCode,
    super.responseBody,
    super.hint,
  });

  @override
  String toString() {
    final base = 'InsufficientCreditsException($statusCode): $message';
    return hint != null ? '$base — $hint' : base;
  }
}
