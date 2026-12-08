import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/router/auth_refresh_listenable.dart';

void main() {
  late StreamController<bool> controller;
  late AuthRefreshListenable listenable;
  late int notifications;

  setUp(() {
    controller = StreamController<bool>();
    listenable = AuthRefreshListenable(
      controller.stream,
      initiallySignedIn: true,
    );
    notifications = 0;
    listenable.addListener(() => notifications++);
  });

  tearDown(() async {
    listenable.dispose();
    await controller.close();
  });

  test('starts with the initial auth state', () {
    expect(listenable.isSignedIn, isTrue);
  });

  test('notifies the router when the user signs out', () async {
    controller.add(false);
    await Future<void>.delayed(Duration.zero);

    expect(listenable.isSignedIn, isFalse);
    expect(notifications, 1);
  });

  test('does not notify when the state is unchanged', () async {
    controller.add(true);
    await Future<void>.delayed(Duration.zero);

    expect(notifications, 0);
  });
}
