import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_notice.dart';

void main() {
  late AuthNotice notice;

  setUp(() => notice = AuthNotice());
  tearDown(() => notice.dispose());

  test('consume returns the posted message once, then null', () {
    notice.post('Profile could not be created');

    expect(notice.consume(), 'Profile could not be created');
    expect(notice.consume(), isNull);
  });

  test('notifies listeners when a message is posted', () {
    var notified = 0;
    notice.addListener(() => notified++);

    notice.post('Profile could not be created');

    expect(notified, 1);
  });
}
