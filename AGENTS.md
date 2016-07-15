# Agent guide

This repository publishes the Dart package `esl`, a TCP client for the FreeSWITCH Event Socket protocol. The SDK constraint in `pubspec.yaml` is Dart 3.

## Source layout

- `lib/esl.dart` is the main public entry point and owns the `part` files for the connection and protocol models under `lib/src/`.
- `lib/src/connection.dart` dispatches parsed packets to streams and matches command replies and API responses to pending futures in FIFO order.
- `lib/packet_transformer.dart` frames incoming bytes as ESL packets. Headers and bodies can span socket chunks. `Content-Length` counts bytes.
- `lib/constants.dart` exposes protocol constants. `lib/util.dart` exposes helpers, including the challenge-response authentication flow.
- `example/main.dart` demonstrates integration. `test/test_data/` contains captured and malformed packet fixtures. `test/src/dummy_esl.dart` implements the loopback authentication server.

## Working in this repo

- Preserve the existing public entry points and nullable behavior for absent protocol fields and unsuccessful lookups. Update the README and example when changing public usage.
- Keep command replies, API responses, and events on their respective dispatch paths. Pass `EventFormat.json` explicitly when subscribing to events decoded by `Event.fromPacket`.
- Use `dart pub get`, `dart analyze`, and `dart test` from the repository root. For parser changes, run `dart test test/packet_transformer_test.dart`. For connection or authentication changes, run `dart test test/authentication_handler_test.dart`.
- The authentication tests bind to `127.0.0.1:18021` and require permission to open a loopback socket. They use the dummy server and do not require a FreeSWITCH instance.
