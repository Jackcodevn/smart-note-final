import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/core/utils/errors.dart';
import 'package:smart_notes/state/providers.dart';
import 'package:smart_notes/ui/screens/auth/login_screen.dart';

import '../fakes/fakes.dart';

void main() {
  late FakeAuthApi auth;

  Future<void> pump(WidgetTester tester) async {
    auth = FakeAuthApi();
    await tester.pumpWidget(ProviderScope(
      overrides: [authApiProvider.overrideWithValue(auth)],
      child: const MaterialApp(home: LoginScreen()),
    ));
  }

  testWidgets('validates the form before calling the backend', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-email')), 'not-an-email');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(auth.signInCalls, isEmpty);
  });

  testWidgets('signs in with valid credentials', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('login-email')), 'jack@example.com');
    await tester.enterText(find.byKey(const Key('login-password')), 'secret123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(auth.signInCalls, ['jack@example.com']);
    expect(find.byKey(const Key('login-error')), findsNothing);
  });

  testWidgets('shows the backend error when sign-in fails', (tester) async {
    await pump(tester);
    auth.signInError = AppException('Incorrect email or password.');
    await tester.enterText(find.byKey(const Key('login-email')), 'jack@example.com');
    await tester.enterText(find.byKey(const Key('login-password')), 'wrong');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });
}
