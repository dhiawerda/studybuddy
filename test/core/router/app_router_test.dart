import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/core/router/app_router.dart';

void main() {
  late GoRouter router;

  setUp(() => router = AppRouter.createRouter());
  tearDown(() => router.dispose());

  Future<void> pumpRouter(WidgetTester tester) =>
      tester.pumpWidget(MaterialApp.router(routerConfig: router));

  testWidgets('starts on the login route', (tester) async {
    await pumpRouter(tester);

    expect(router.state.matchedLocation, AppRouter.login);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('opens the new-note route before the note-id route', (
    tester,
  ) async {
    await pumpRouter(tester);

    router.go(AppRouter.newNote('s1'));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
  });

  testWidgets('opens the study hub nested under a note', (tester) async {
    await pumpRouter(tester);

    router.go(AppRouter.study('s1', 'n1'));
    await tester.pumpAndSettle();

    expect(find.text('Study hub'), findsOneWidget);
  });
}
