import 'dart:async';
import 'dart:convert';

import 'package:rodiumai/src/models/chat_stream_delta.dart';

/// Parse les événements SSE de [POST /v1/chat/completions] (stream=true).
///
/// @see https://www.rodiumai.io/docs/api/streaming
final class SseStreamReader {
  const SseStreamReader();

  Stream<ChatStreamDelta> parse(Stream<List<int>> byteStream) async* {
    final lines = byteStream.map(utf8.decode).transform(const LineSplitter());

    await for (final line in lines) {
      if (line.isEmpty || !line.startsWith('data: ')) continue;

      final data = line.substring(6).trim();
      if (data == '[DONE]') return;

      try {
        final json = jsonDecode(data) as Map<String, dynamic>;
        final delta = ChatStreamDelta.fromJson(json);
        if (delta.content.isNotEmpty || delta.finishReason != null) {
          yield delta;
        }
      } on FormatException {
        // Heartbeats ou commentaires SSE — ignorés.
        continue;
      }
    }
  }
}
