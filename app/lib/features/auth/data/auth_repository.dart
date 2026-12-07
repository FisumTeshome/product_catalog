import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../../shared/models/user_model.dart';

class AuthRepository {
  final ApiClient _api;
  final TokenStorage _storage;

  AuthRepository(this._api, this._storage);

  Future<UserPrivate> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? city,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'email': email.trim(),
        'password': password,
        'full_name': fullName.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      },
    );
    final pair = AuthTokenPair.fromJson(resp.data!);
    await _storage.saveTokens(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
    );
    return pair.user;
  }

  Future<UserPrivate> login({
    required String email,
    required String password,
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    final pair = AuthTokenPair.fromJson(resp.data!);
    await _storage.saveTokens(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
    );
    return pair.user;
  }

  Future<UserPrivate?> restoreSession() async {
    final access = await _storage.getAccessToken();
    final refresh = await _storage.getRefreshToken();
    if (access == null && refresh == null) return null;

    try {
      if (access == null && refresh != null) {
        final resp = await _api.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refresh_token': refresh},
        );
        final pair = AuthTokenPair.fromJson(resp.data!);
        await _storage.saveTokens(
          accessToken: pair.accessToken,
          refreshToken: pair.refreshToken,
        );
        return pair.user;
      }
      final me = await _api.get<Map<String, dynamic>>('/users/me');
      return UserPrivate.fromJson(me.data!);
    } catch (_) {
      await _storage.clear();
      return null;
    }
  }

  Future<UserPrivate> refreshProfile() async {
    final resp = await _api.get<Map<String, dynamic>>('/users/me');
    return UserPrivate.fromJson(resp.data!);
  }

  Future<UserPrivate> updateProfile({
    String? fullName,
    String? phone,
    String? bio,
    String? city,
    String? avatarUrl,
  }) async {
    final resp = await _api.patch<Map<String, dynamic>>(
      '/users/me',
      data: {
        if (fullName != null) 'full_name': fullName,
        if (phone != null) 'phone': phone,
        if (bio != null) 'bio': bio,
        if (city != null) 'city': city,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      },
    );
    return UserPrivate.fromJson(resp.data!);
  }

  Future<void> verifyEmail(String token) async {
    await _api.post<void>('/auth/verify-email', data: {'token': token.trim()});
  }

  Future<void> resendVerification() async {
    await _api.post<void>('/auth/resend-verification');
  }

  Future<void> forgotPassword(String email) async {
    await _api.post<void>(
      '/auth/forgot-password',
      data: {'email': email.trim()},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _api.post<void>(
      '/auth/reset-password',
      data: {'token': token.trim(), 'new_password': newPassword},
    );
  }

  Future<void> logout() async {
    final refresh = await _storage.getRefreshToken();
    try {
      await _api.post<void>('/auth/logout', data: {'refresh_token': refresh});
    } catch (_) {
      // Always clear local tokens even if offline
    }
    await _storage.clear();
  }

  Future<void> deleteAccount({required String password, String? reason}) async {
    await _api.delete<void>(
      '/users/me',
      data: {
        'password': password,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
    await _storage.clear();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  ),
);
