import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:student_mobile/core/providers/core_providers.dart';
import 'package:student_mobile/features/auth/application/auth_providers.dart';
import 'package:student_mobile/features/auth/domain/auth_repository.dart';
import 'package:student_mobile/features/auth/domain/auth_user.dart';
import 'package:student_mobile/features/auth/presentation/login_screen.dart';

import '../helpers/fake_token_storage.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('Login shows validation errors for empty fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Login disables submit while signing in', (WidgetTester tester) async {
    final MockAuthRepository repository = MockAuthRepository();
    when(() => repository.login(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async {
      await Future<void>.delayed(const Duration(seconds: 2));
      return (
        user: const AuthUser(id: 1, name: 'Student', email: 's@c.test', role: 'student'),
        token: 'jwt',
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'stud1@campus.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'test1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();

    final Finder button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let the mocked in-flight request complete so no timer remains pending.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
