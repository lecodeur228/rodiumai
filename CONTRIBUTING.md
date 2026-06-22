# Contributing to rodiumai

Thank you for improving the official Dart/Flutter SDK for [Rodium AI](https://www.rodiumai.io).

## Before you start

- Read the [official API docs](https://www.rodiumai.io/docs) — the SDK must stay aligned with them.
- Open an issue before large changes (new endpoints, breaking API changes).
- Keep PRs focused: one feature or fix per pull request.

## Project structure

```
lib/
├── rodiumai.dart                 # Public barrel export
└── src/
    ├── client/
    │   ├── rodiumai_client.dart  # Public HTTP client + fluent builder
    │   ├── rodiumai_api.dart     # Official API constants (URL, paths)
    │   ├── rodiumai_interceptor.dart
    │   └── chat_request_config.dart
    ├── support/                  # Internal helpers (not exported)
    │   ├── chat_payload_builder.dart
    │   ├── api_exception_mapper.dart
    │   └── sse_stream_reader.dart
    ├── models/                   # DTOs (ChatMessage, ModelInfo, …)
    ├── l10n/                     # RodiumAIMessages (en, fr, es)
    └── exceptions/
test/
├── client_test.dart
├── models_test.dart
└── support/
```

### Design principles

1. **Dedicated SDK** — targets only `https://api.rodiumai.io/v1`. No configurable base URL.
2. **Pure Dart** — no `package:flutter` imports in `lib/`.
3. **Immutable fluent builder** — each `.model()`, `.temperature()`, etc. returns a new `RodiumAIClient`.
4. **Dynamic models** — catalogue via `GET /v1/models`, not a static enum.
5. **Testable** — inject `dioOverride` in tests; no real HTTP in unit tests.

## Local setup

```bash
cd rodiumai
dart pub get
dart run build_runner build
dart analyze --fatal-infos
dart test
dart pub publish --dry-run
```

## Live API smoke test (optional)

```bash
export RODIUMAI_API_KEY="rd_sk_..."
dart run example/main.dart
```

Never commit API keys or `.env` files.

## Code style

- Follow `analysis_options.yaml` (single quotes, trailing commas, package imports).
- Run `dart format .` before committing.
- Document public APIs with `///` dartdoc.
- Match existing naming and file layout — see the Laravel SDK for parity: [rodiumai-laravel-sdk](https://github.com/lecodeur228/rodiumai-laravel-sdk).

## Adding a feature

| Change | Where to edit |
|--------|---------------|
| New chat parameter | `ChatRequestConfig`, `RodiumAIClient` fluent method, `ChatPayloadBuilder` |
| New endpoint | `RodiumAIApi` paths, `RodiumAIClient` method, tests |
| New error type | `lib/src/exceptions/`, `ApiExceptionMapper` |
| Model field from API | `ModelInfo.fromJson`, `models_test.dart` |

## Pull request checklist

- [ ] `dart analyze --fatal-infos` passes
- [ ] `dart test` passes
- [ ] Public API changes documented in README and CHANGELOG
- [ ] No secrets in diff

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
