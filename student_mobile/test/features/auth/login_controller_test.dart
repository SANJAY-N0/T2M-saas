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
    id: 7,
    name: 'Student Seven',
    email: 'stud7@campus.test',
    role: 'student',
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

  test('successful sign-in saves token and authenticates the session', () async {
    when(() => repository.login(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => (user: user, token: 'fresh.jwt'));

    await container.read(loginControllerProvider.notifier).signIn(
          email: 'stud7@campus.test',
          password: 'test1234',
        );

    expect(container.read(loginControllerProvider).hasValue, isTrue);
    expect(container.read(loginControllerProvider).hasError, isFalse);
    expect(storage.value, 'fresh.jwt');
    expect(container.read(authControllerProvider).status, AuthStatus.authenticated);
    verify(() => repository.login(email: 'stud7@campus.test', password: 'test1234'))
        .called(1);
  });

  test('failed sign-in surfaces an error without changing the session', () async {
    when(() => repository.login(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => throw const ValidationException('invalid email or password'));

    await container.read(loginControllerProvider.notifier).signIn(
          email: 'bad@campus.test',
          password: 'wrongpass',
        );

    expect(container.read(loginControllerProvider).hasError, isTrue);
    expect(storage.value, isNull);
    expect(container.read(authControllerProvider).status, AuthStatus.unknown);
  });
}
