import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ulush/core/services/auth_service.dart';

class FakeAuthService implements AuthService {
  final _changes = StreamController<AppSession?>.broadcast();
  AppSession? session;
  String? resetEmail;
  String? updatedPassword;
  bool failPasswordUpdate = false;

  @override
  Stream<AppSession?> watchSession() async* {
    yield session;
    yield* _changes.stream;
  }

  void _setSession(AppSession? value) {
    session = value;
    _changes.add(value);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (email != 'demo@ulush.kg' || password != 'ulush123') {
      throw const AuthException('invalid credentials',
          code: 'invalid_credentials');
    }
    _setSession(const AppSession(
      uid: 'donor',
      email: 'demo@ulush.kg',
      name: 'Тестовый пользователь',
    ));
  }

  @override
  Future<bool> signInFoundation(String email, String password) async {
    if (email != 'fund@ulush.kg' || password != 'UlushFund2026!') {
      throw const AuthException('invalid credentials',
          code: 'invalid_credentials');
    }
    _setSession(const AppSession(
      uid: 'foundation',
      email: 'fund@ulush.kg',
      name: 'Тестовый фонд',
      foundationId: 'approved-foundation',
    ));
    return true;
  }

  @override
  Future<bool> signUp(String name, String email, String password) async {
    _setSession(AppSession(uid: 'new-user', email: email, name: name));
    return true;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetEmail = email;
  }

  @override
  Future<void> updatePassword(String password) async {
    if (failPasswordUpdate) {
      throw const AuthException('invalid recovery session');
    }
    updatedPassword = password;
  }

  @override
  Future<void> updatePhone(String phone) async {
    final current = session!;
    _setSession(AppSession(
      uid: current.uid,
      email: current.email,
      name: current.name,
      phone: phone,
      foundationId: current.foundationId,
    ));
  }

  @override
  Future<void> signOut() async => _setSession(null);
}
