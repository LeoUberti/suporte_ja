import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../data/models/app_user.dart';
import '../data/models/enums.dart';
import '../data/repositories/user_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/preferences_service.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

/// Estado da sessão: quem está logado, carregamento e erros.
class AuthController extends ChangeNotifier {
  AuthController(this._authService, this._userRepository, this._prefs) {
    _subscription = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  final UserRepository _userRepository;
  final PreferencesService _prefs;
  StreamSubscription<User?>? _subscription;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _isLoading = false;
  bool _registering = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _onAuthChanged(User? firebaseUser) async {
    // Durante o cadastro quem define o perfil é o método register().
    if (_registering) return;

    if (firebaseUser == null) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    AppUser? profile;
    try {
      profile = await _userRepository.getUser(firebaseUser.uid);
    } catch (_) {
      profile = null;
    }
    _user = profile ??
        AppUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? firebaseUser.email ?? 'Usuário',
          email: firebaseUser.email ?? '',
          role: UserRole.usuario,
        );
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) => _run(() async {
        await _authService.signIn(email, password);
        await _prefs.setLastEmail(email.trim());
      });

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String sector = '',
  }) async {
    _registering = true;
    final ok = await _run(() async {
      final firebaseUser = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      final profile = AppUser(
        uid: firebaseUser.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        sector: sector.trim(),
      );
      await _userRepository.saveUser(profile);
      await _prefs.setLastEmail(email.trim());
      _user = profile;
      _status = AuthStatus.authenticated;
    });
    _registering = false;

    // Se a conta foi criada mas algo falhou depois, sincroniza o estado.
    if (!ok && _authService.currentUser != null) {
      await _onAuthChanged(_authService.currentUser);
    }
    notifyListeners();
    return ok;
  }

  Future<bool> resetPassword(String email) =>
      _run(() => _authService.sendPasswordReset(email));

  Future<bool> updateProfile({required String name, required String sector}) {
    final current = _user;
    if (current == null) return Future.value(false);
    return _run(() async {
      final updated = current.copyWith(name: name.trim(), sector: sector.trim());
      await _userRepository.saveUser(updated);
      _user = updated;
    });
  }

  Future<void> signOut() => _authService.signOut();

  /// Executa uma ação controlando `isLoading` e `errorMessage`.
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Erro inesperado. Tente novamente.';
      debugPrint('AuthController: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
