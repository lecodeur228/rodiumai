import 'package:rodiumai/src/exceptions/rodiumai_exception.dart';

class UnauthorizedException extends RodiumAIException {
  const UnauthorizedException({
    required super.message,
    required super.statusCode,
    super.responseBody,
    super.hint,
  });

  @override
  String toString() {
    final base = 'UnauthorizedException($statusCode): $message';
    return hint != null ? '$base — $hint' : base;
  }
}
