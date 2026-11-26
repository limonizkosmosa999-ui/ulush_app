import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class AppSession {
  const AppSession({
    required this.uid,
    required this.email,
    required this.name,
    this.phone,
    this.foundationId,
  });

  final String uid;
  final String email;
  final String name;
  final String? phone;
  final String? foundationId;

  bool get isFoundation => foundationId != null;
}

abstract interface class AuthService {
  Stream<AppSession?> watchSession();
  Future<void> signIn(String email, String password);
  Future<bool> signInFoundation(String email, String password);
  Future<bool> signUp(String name, String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> updatePhone(String phone);
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);
  final SupabaseClient _client;

  @override
  Stream<AppSession?> watchSession() => Stream.multi((controller) {
        StreamSubscription<List<Map<String, dynamic>>>? profiles;
        StreamSubscription<List<Map<String, dynamic>>>? foundations;
        var generation = 0;

        Future<void> setUser(User? user) async {
          final current = ++generation;
          await profiles?.cancel();
          await foundations?.cancel();
          if (current != generation) return;
          if (user == null) {
            controller.add(null);
            return;
          }
          List<Map<String, dynamic>>? profileRows;
          List<Map<String, dynamic>>? foundationRows;
          void emit() {
            if (current != generation || profileRows == null || foundationRows == null) return;
            final foundation = foundationRows!.where((row) => row['status'] == 'approved');
            controller.add(AppSession(
              uid: user.id,
              email: user.email ?? '',
              name: (user.userMetadata?['name'] as String?) ?? '',
              phone: profileRows!.isEmpty ? null : profileRows!.first['phone'] as String?,
              foundationId: foundation.isEmpty ? null : foundation.first['id'] as String,
            ));
          }
          profiles = _client.from('profiles').stream(primaryKey: ['id'])
              .eq('id', user.id).listen((rows) {
            profileRows = rows;
            emit();
          }, onError: controller.addError);
          foundations = _client.from('foundations').stream(primaryKey: ['id'])
              .eq('owner_id', user.id).listen((rows) {
            foundationRows = rows;
            emit();
          }, onError: controller.addError);
        }

        final auth = _client.auth.onAuthStateChange.listen(
          (state) => setUser(state.session?.user),
          onError: controller.addError,
        );
        setUser(_client.auth.currentUser);
        controller.onCancel = () async {
          generation++;
          await auth.cancel();
          await profiles?.cancel();
          await foundations?.cancel();
        };
      });

  @override
  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<bool> signInFoundation(String email, String password) async {
    final result = await _client.auth.signInWithPassword(email: email, password: password);
    final user = result.user;
    if (user == null) return false;
    try {
      final foundation = await _client.from('foundations').select('id')
          .eq('owner_id', user.id).eq('status', 'approved').maybeSingle();
      if (foundation != null) return true;
      await _client.auth.signOut();
      return false;
    } on PostgrestException {
      await _client.auth.signOut();
      rethrow;
    }
  }

  @override
  Future<bool> signUp(String name, String email, String password) async {
    final result = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
      emailRedirectTo: 'https://ulushapp.vercel.app/',
    );
    return result.session != null;
  }

  @override
  Future<void> sendPasswordReset(String email) => _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'https://ulushapp.vercel.app/?reset=1',
      );

  @override
  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  @override
  Future<void> updatePhone(String phone) async {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Sign in required', code: 'session_not_found');
    await _client.from('profiles').upsert({'id': user.id, 'phone': phone});
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}

String authErrorMessage(AuthException error) {
  switch (error.code) {
    case 'user_already_exists':
    case 'email_exists':
      return 'Аккаунт с этой почтой уже существует. Войдите или восстановите пароль.';
    case 'invalid_credentials':
      return 'Неверная почта или пароль.';
    case 'email_not_confirmed':
      return 'Подтвердите почту по ссылке из письма.';
    case 'weak_password':
      return 'Пароль слишком простой.';
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return 'Слишком много попыток. Попробуйте позже.';
    default:
      return 'Не удалось выполнить операцию. Проверьте соединение и попробуйте ещё раз.';
  }
}
