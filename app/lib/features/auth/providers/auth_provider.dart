import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/push_service.dart';
import '../../../shared/models/user_model.dart';
import '../data/auth_repository.dart';

class AuthState {
  final UserPrivate? user;
  final bool isInitializing;
  final bool isBusy;
  final String? error;

  const AuthState({
    this.user,
    this.isInitializing = true,
    this.isBusy = false,
    this.error,
  });

  bool get isAuthenticated => user != null;
  bool get isAdmin => user?.role == 'admin';

  AuthState copyWith({
    UserPrivate? user,
    bool clearUser = false,
    bool? isInitializing,
    bool? isBusy,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isInitializing: isInitializing ?? this.isInitializing,
      isBusy: isBusy ?? this.isBusy,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<int>(sessionExpiredSignalProvider, (_, __) {
      state = const AuthState(isInitializing: false);
    });
    _restore();
    return const AuthState(isInitializing: true);
  }

  Future<void> _restore() async {
    final repo = ref.read(authRepositoryProvider);
    final user = await repo.restoreSession();
    state = AuthState(user: user, isInitializing: false);
    if (user != null) {
      ref.read(pushNotificationServiceProvider).syncTokenWithBackend();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      state = AuthState(user: user, isInitializing: false);
      ref.read(analyticsServiceProvider).logEvent('auth_login');
      ref.read(pushNotificationServiceProvider).syncTokenWithBackend();
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? city,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .register(
            email: email,
            password: password,
            fullName: fullName,
            phone: phone,
            city: city,
          );
      state = AuthState(user: user, isInitializing: false);
      ref.read(analyticsServiceProvider).logEvent('auth_register');
      ref.read(pushNotificationServiceProvider).syncTokenWithBackend();
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, error: e.toString());
      return false;
    }
  }

  Future<void> refreshProfile() async {
    if (!state.isAuthenticated) return;
    try {
      final fresh = await ref.read(authRepositoryProvider).refreshProfile();
      state = state.copyWith(user: fresh);
    } catch (_) {
      // Keep current cached user
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? bio,
    String? city,
    String? avatarUrl,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateProfile(
            fullName: fullName,
            phone: phone,
            bio: bio,
            city: city,
            avatarUrl: avatarUrl,
          );
      state = state.copyWith(user: updated, isBusy: false);
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(pushNotificationServiceProvider).unregisterCurrentToken();
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState(isInitializing: false);
  }

  Future<bool> deleteAccount({required String password, String? reason}) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .deleteAccount(password: password, reason: reason);
      state = const AuthState(isInitializing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, error: e.toString());
      return false;
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
