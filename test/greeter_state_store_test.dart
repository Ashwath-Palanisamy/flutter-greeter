import 'dart:io';

import 'package:flutter_greetd/services/greeter_state_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDirectory;
  late GreeterStateStore store;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('flutter-greetd-');
    store = GreeterStateStore(
      file: File('${tempDirectory.path}/state.json'),
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test('saves and restores the last successful user and session', () async {
    const state = GreeterState(lastUser: 'alex', lastSession: 'Wayland');

    await store.save(state);

    expect(await store.load(), isNotNull);
    expect((await store.load())?.lastUser, 'alex');
    expect((await store.load())?.lastSession, 'Wayland');
  });

  test('uses defaults when the file is absent or malformed', () async {
    expect(await store.load(), isNull);

    await File('${tempDirectory.path}/state.json').writeAsString('{invalid');

    expect(await store.load(), isNull);
  });

  test('ignores malformed fields without losing valid saved choices', () async {
    await File('${tempDirectory.path}/state.json').writeAsString(
      '{"last_user":"alex","last_session":42}',
    );

    final state = await store.load();
    expect(state?.lastUser, 'alex');
    expect(state?.lastSession, isNull);
  });
}
