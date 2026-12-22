import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://parsagram.onrender.com');

class Api {
  Api(this.onExpired) {
    if (kReleaseMode && !apiUrl.startsWith('https://')) {
      throw StateError('Release builds require an HTTPS API_URL');
    }
    dio.interceptors.add(QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _store.read(key: 'access');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode != 401 || request.path.startsWith('/auth/login')) {
          return handler.next(error);
        }
        try {
          var access = await _store.read(key: 'access');
          if (request.headers['Authorization'] == 'Bearer $access') {
            final refresh = await _store.read(key: 'refresh');
            final res = await _plain.post('/auth/refresh', data: {'refresh_token': refresh});
            await save(res.data);
            access = res.data['access_token'];
          }
          request.headers['Authorization'] = 'Bearer $access';
          handler.resolve(await _plain.fetch(request));
        } on DioException catch (e) {
          if (e.response?.statusCode == 401) {
            await clear();
            onExpired();
          }
          handler.next(e);
        }
      },
    ));
  }

  final void Function() onExpired;
  static final _options = BaseOptions(
    baseUrl: apiUrl,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
  );
  final dio = Dio(_options);
  final _plain = Dio(_options);
  final _store = const FlutterSecureStorage();

  Future<bool> hasSession() async => await _store.read(key: 'refresh') != null;

  Future<void> save(dynamic tokens) async {
    await _store.write(key: 'access', value: tokens['access_token']);
    await _store.write(key: 'refresh', value: tokens['refresh_token']);
  }

  Future<void> clear() => _store.deleteAll();
}
