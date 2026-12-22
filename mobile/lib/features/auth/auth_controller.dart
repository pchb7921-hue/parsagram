import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';

typedef User = Map<String, dynamic>;

final authProvider = AsyncNotifierProvider<AuthController, User?>(AuthController.new);

class AuthController extends AsyncNotifier<User?> {
  late final Api _api = Api(() => state = const AsyncData(null));

  @override
  Future<User?> build() async {
    if (!await _api.hasSession()) return null;
    try {
      return await _me();
    } catch (_) {
      if (!await _api.hasSession()) return null;
      rethrow;
    }
  }

  Future<User> _me() async => (await _api.dio.get<User>('/me')).data!;

  Future<void> signIn(String path, Map<String, String> body) async {
    final res = await _api.dio.post(path, data: body);
    await _api.save(res.data);
    state = AsyncData(await _me());
  }

  Future<void> saveProfile(Map<String, String> body) async {
    final res = await _api.dio.patch<User>('/me', data: body);
    state = AsyncData(res.data);
  }

  Future<void> logout() async {
    // Tokens are removed only after the server has revoked the session.
    await _api.dio.post('/auth/logout');
    await _api.clear();
    state = const AsyncData(null);
  }
}
