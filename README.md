# libesl-dart

A Dart 3 client for the FreeSWITCH Event Socket Library (ESL) protocol. Connect to FreeSWITCH over TCP to run API commands, subscribe to JSON events, and receive disconnect notices.

## Installation

The package is named `esl` and requires Dart 3. To develop against a local checkout, add a path dependency to your application's `pubspec.yaml`. The path is relative to that file.

```yaml
dependencies:
  esl:
    path: ../libesl-dart
```

Run `dart pub get` from your application directory.

## Connect, authenticate, and subscribe

Enable the event socket on your FreeSWITCH server and use its configured host, port, and password. This example connects to the local server on the default port, waits for the authentication challenge and reply, and subscribes to channel creation events.

```dart
import 'dart:io';

import 'package:esl/constants.dart';
import 'package:esl/esl.dart';
import 'package:esl/util.dart';

Future<void> main() async {
  final String? password = Platform.environment['FREESWITCH_ESL_PASSWORD'];
  if (password == null || password.isEmpty) {
    throw StateError('Set FREESWITCH_ESL_PASSWORD before connecting.');
  }

  final Socket socket = await Socket.connect('127.0.0.1', defaultPort);
  final Connection connection = Connection(socket);

  try {
    await authHandler(connection, password);
    connection.eventStream.listen((Event event) => print(event.eventName));

    final Reply reply = await connection.event(
      <String>[EventType.channelCreate],
      format: EventFormat.json,
    );
    if (!reply.isOk) {
      throw StateError('Event subscription failed: ${reply.replyRaw}');
    }
  } catch (_) {
    socket.destroy();
    rethrow;
  }
}
```

`authHandler` listens for the server's `AuthRequest` and completes with an `AuthenticationFailure` if FreeSWITCH rejects the password. Use `connection.api('status')` to await an API response, or `connection.bgapi('status')` to await acknowledgment of a background command. Background job results arrive as events when subscribed to `EventType.backgroundJob`.

See [example/main.dart](example/main.dart) for direct handling of requests, events, and notices.

## Logging

To see library logs, add `logging` as a direct dependency with `dart pub add logging` and configure the root logger before connecting.

```dart
import 'package:logging/logging.dart';

void enableLogging() {
  Logger.root.level = Level.FINE;
  Logger.root.onRecord.listen((LogRecord record) {
    print('${record.level.name} ${record.loggerName} ${record.message}');
  });
}
```

## Development

```sh
dart pub get
dart analyze
dart test
```

The test suite uses packet fixtures and a local test server that binds to `127.0.0.1:18021`. You can run it without a FreeSWITCH installation.

Report bugs and request features in the [issue tracker](https://github.com/rostgaard/libesl-dart/issues).
