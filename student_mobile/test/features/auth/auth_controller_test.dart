import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:student_mobile/core/error/app_exception.dart';
import 'package:student_mobile/core/providers/core_providers.dart';
import 'package:student_mobile/features/auth/application/auth_controller.dart';
import 'package:student_mobile/features/auth/application/auth_providers.dart';
import 'package:student_mobile/features/auth/domain/auth_repository.dart';
import 'package:student_mobile/features/auth/domain/auth_state.dart';
import 'package:student_mobile/features/auth/domain/auth_user.dart';

import '../../helpers/fake_token_storage.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late FakeTokenStorage storage;
  late MockAuthRepository repository;
  late ProviderContainer container;

  const AuthUser user = AuthUser(
    id: 1,
    name: 'Test Student',
    email: 'stud1@campus.test',
    role: 'student',
    campusId: 1,
  );

  setUp(() {
    storage = FakeTokenStorage();
    repository = MockAuthRepository();
    container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  test('restoreSession with no stored token becomes unauthenticated', () async {
    await container.read(authControllerProvider.notifier).restoreSession();
    expect(container.read(authControllerProvider).status, AuthStatus.unauthenticated);
  });

  test('restoreSession validates the stored token via /auth/me', () async {
    storage.value = 'stored.jwt';
    when(() => repository.currentUser()).thenAnswer((_) async => user);

    await container.read(authControllerProvider.notifier).restoreSession();

    expect(container.read(authControllerProvider).status, AuthStatus.authenticated);
    expect(container.read(authControllerProvider).user, user);
    verify(() => repository.currentUser()).called(1);
  });

  test('restoreSession clears an expired token', () async {
    storage.value = 'expired.jwt';
    when(() => repository.currentUser())
        .thenAnswer((_) async => throw const UnauthorizedException());

    await container.read(authControllerProvider.notifier).restoreSession();

    expect(container.read(authControllerProvider).status, AuthStatus.unauthenticated);
    expect(storage.value, isNull);
  });

  test('restoreSession keeps session on network failure', () async {
    storage.value = 'stored.jwt';
    when(() => repository.currentUser())
        .thenAnswer((_) async => throw const NetworkException());

    await container.read(authControllerProvider.notifier).restoreSession();

    expect(container.read(authControllerProvider).status, AuthStatus.authenticated);
    expect(storage.value, 'stored.jwt');
  });

  test('signOut clears the token and session', () async {
    storage.value = 'stored.jwt';
    await container.read(authControllerProvider.notifier).signOut();
    expect(storage.value, isNull);
    expect(container.read(authControllerProvider).status, AuthStatus.unauthenticated);
  });
}
