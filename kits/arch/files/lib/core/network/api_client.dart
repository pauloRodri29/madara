import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../errors/app_exception.dart';
import 'api_config.dart';

/// Cliente HTTP do app (dio). Devolve o corpo da resposta já decodificado e
/// troca qualquer `DioException` por uma [AppException]:
///
/// ```dart
/// final json = await api.get('/items') as List<Object?>;
/// ```
class ApiClient {
  ApiClient({Dio? dio, String? baseUrl})
      : dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl ?? ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              contentType: Headers.jsonContentType,
            )) {
    if (dio == null && kDebugMode) {
      this.dio.interceptors.add(LogInterceptor(
            requestBody: true,
            logPrint: (line) => debugPrint('$line'),
          ));
    }
  }

  final Dio dio;

  /// Token enviado em `Authorization: Bearer <token>` (`null` remove).
  set token(String? value) {
    if (value == null) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $value';
    }
  }

  Future<Object?> get(String path, {Map<String, Object?>? query}) =>
      _send(() => dio.get<Object?>(path, queryParameters: query));

  Future<Object?> post(String path, {Object? body}) =>
      _send(() => dio.post<Object?>(path, data: body));

  Future<Object?> put(String path, {Object? body}) =>
      _send(() => dio.put<Object?>(path, data: body));

  Future<Object?> delete(String path, {Object? body}) =>
      _send(() => dio.delete<Object?>(path, data: body));

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      throw exceptionFrom(e);
    }
  }

  /// A [AppException] de um erro do dio.
  static AppException exceptionFrom(DioException e) {
    switch (e.type) {
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final message = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Erro no servidor${status == null ? '' : ' ($status)'}.';
        if (status == 401 || status == 403) {
          return UnauthorizedException(message);
        }
        return ServerException(message, statusCode: status);
      case DioExceptionType.cancel:
        return const NetworkException('Requisição cancelada.');
      default:
        return const NetworkException();
    }
  }
}
