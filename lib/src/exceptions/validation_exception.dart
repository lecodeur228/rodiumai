import 'package:rodiumai/src/exceptions/rodiumai_exception.dart';

class ValidationException extends RodiumAIException {
  const ValidationException({
    required super.message,
    required super.statusCode,
    super.responseBody,
    super.hint,
  });

  @override
  String toString() {
    final base = 'ValidationException($statusCode): $message';
    return hint != null ? '$base — $hint' : base;
  }
}
