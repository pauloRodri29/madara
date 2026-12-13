// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/errors/errors.dart';

void main() {
  test('Failure.from converte cada AppException', () {
    expect(Failure.from(const NetworkException()), isA<NetworkFailure>());
    expect(Failure.from(const UnauthorizedException('x')),
        const UnauthorizedFailure('x'));
    final server = Failure.from(const ServerException('boom', statusCode: 500));
    expect(server, isA<ServerFailure>());
    expect((server as ServerFailure).statusCode, 500);
    expect(Failure.from(const CacheException()), isA<CacheFailure>());
    expect(Failure.from(StateError('?')), isA<UnexpectedFailure>());
    expect(Failure.from(const ValidationFailure('v')),
        const ValidationFailure('v'));
  });

  test('guard devolve Right com o valor ou Left com a Failure', () async {
    expect(await guard(() async => 3), const Right<Failure, int>(3));
    final left = await guard<int>(() async => throw const NetworkException());
    expect(left.isLeft(), isTrue);
    left.fold((f) => expect(f, isA<NetworkFailure>()), (_) => fail('Right'));
  });
}
