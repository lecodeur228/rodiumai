import 'package:dio/dio.dart';
import 'package:rodiumai/src/exceptions/insufficient_credits_exception.dart';
import 'package:rodiumai/src/exceptions/rate_limit_exception.dart';
import 'package:rodiumai/src/exceptions/rodiumai_exception.dart';
import 'package:rodiumai/src/exceptions/unauthorized_exception.dart';
import 'package:rodiumai/src/exceptions/validation_exception.dart';
import 'package:rodiumai/src/l10n/rodiumai_messages.dart';

/// Convertit les erreurs HTTP Dio en exceptions typées du SDK.
///
/// @see https://www.rodiumai.io/docs/api/errors
final class ApiExceptionMapper {
  const ApiExceptionMapper(this.messages);

  final RodiumAIMessages messages;

  RodiumAIException map(DioException exception) {
    final statusCode = exception.response?.statusCode ?? 0;
    final body = _responseBody(exception);
    final message = _errorMessage(body, exception);

    return switch (statusCode) {
      401 => UnauthorizedException(
          message: message,
          statusCode: statusCode,
          responseBody: body,
          hint: messages.unauthorizedHint,
        ),
      402 => InsufficientCreditsException(
          message: message,
          statusCode: statusCode,
          responseBody: body,
          hint: messages.insufficientCreditsHint,
        ),
      429 => RateLimitException(
          message: message,
          statusCode: statusCode,
          responseBody: body,
          hint: messages.rateLimitHint,
        ),
      422 => ValidationException(
          message: message,
          statusCode: statusCode,
          responseBody: body,
          hint: messages.validationHint,
        ),
      _ => RodiumAIException(
          message: message,
          statusCode: statusCode,
          responseBody: body,
        ),
    };
  }

  Map<String, dynamic> _responseBody(DioException exception) {
    final data = exception.response?.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  String _errorMessage(Map<String, dynamic> body, DioException exception) {
    return (body['error'] as Map<String, dynamic>?)?['message'] as String? ??
        exception.message ??
        messages.unknownError;
  }
}
