// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/errors/app_exception.dart';
import '../../../lib/core/network/api_client.dart';

/// Responde sem rede: [status] e [body] fixos; guarda a última requisição.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body, {this.fail});

  final int status;
  final Object? body;
  final DioExceptionType? fail;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    last = options;
    if (fail != null) throw DioException(requestOptions: options, type: fail!);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _client(_FakeAdapter adapter) => ApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter);

void main() {
  test('get devolve o corpo decodificado', () async {
    final api = _client(_FakeAdapter(200, {'ok': true}));
    expect(await api.get('/x'), {'ok': true});
  });

  test('token vai no Authorization', () async {
    final adapter = _FakeAdapter(200, null);
    final api = _client(adapter)..token = 'abc';
    await api.post('/x', body: {'a': 1});
    expect(adapter.last!.headers['Authorization'], 'Bearer abc');
    api.token = null;
    await api.get('/x');
    expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
  });

  test('500 vira ServerException com a mensagem da API', () async {
    final api = _client(_FakeAdapter(500, {'message': 'Fora do ar'}));
    await expectLater(
      api.get('/x'),
      throwsA(isA<ServerException>()
          .having((e) => e.statusCode, 'statusCode', 500)
          .having((e) => e.message, 'message', 'Fora do ar')),
    );
  });

  test('401 vira UnauthorizedException', () async {
    final api = _client(_FakeAdapter(401, {}));
    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
  });

  test('sem conexão vira NetworkException', () async {
    final api =
        _client(_FakeAdapter(0, null, fail: DioExceptionType.connectionError));
    await expectLater(api.get('/x'), throwsA(isA<NetworkException>()));
  });
}
