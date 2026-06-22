import 'package:dio/dio.dart';

/// Intercepteur Dio qui injecte l'auth header et gère les logs.
class RodiumAIInterceptor extends Interceptor {
  final String apiKey;
  final bool logRequests;

  const RodiumAIInterceptor({required this.apiKey, this.logRequests = false});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Injection automatique du header auth sur chaque requête
    options.headers['Authorization'] = 'Bearer $apiKey';
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    if (logRequests) {
      // ignore: avoid_print
      print('[RodiumAI] ${options.method} ${options.path}');
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (logRequests) {
      // ignore: avoid_print
      print('[RodiumAI] ERROR ${err.response?.statusCode}: ${err.message}');
    }
    handler.next(err);
  }
}
