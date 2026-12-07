import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists authentication tokens safely across platforms.
///
/// Platform security trade-off (documented in docs/ASSUMPTIONS.md):
/// - Android & iOS: uses hardware-backed Android Keystore / iOS Keychain via
///   `flutter_secure_storage`.
/// - Flutter Web: access tokens are kept ONLY in memory (never written to
///   localStorage) while the rotating refresh token uses `flutter_secure_storage`'s
///   WebCrypto-backed localStorage adapter. Although WebCrypto encrypts at rest,
///   any same-origin XSS script could still invoke decryption; this risk is
///   mitigated via short-lived access tokens (15m), refresh-token rotation with
///   replay/family revocation, and strict CSP headers. Deploying web + API under
///   the same apex domain enables upgrading refresh tokens to HttpOnly cookies.
class TokenStorage {
  static const _accessKey = 'bazaar_access_token';
  static const _refreshKey = 'bazaar_refresh_token';

  final FlutterSecureStorage _secure;
  String? _inMemoryAccessToken;

  TokenStorage({FlutterSecureStorage? secureStorage})
    : _secure =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _inMemoryAccessToken = accessToken;
    if (!kIsWeb) {
      await _secure.write(key: _accessKey, value: accessToken);
    }
    await _secure.write(key: _refreshKey, value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    if (_inMemoryAccessToken != null) return _inMemoryAccessToken;
    if (kIsWeb) return null;
    _inMemoryAccessToken = await _secure.read(key: _accessKey);
    return _inMemoryAccessToken;
  }

  Future<String?> getRefreshToken() async {
    try {
      return await _secure.read(key: _refreshKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    _inMemoryAccessToken = null;
    try {
      await _secure.delete(key: _accessKey);
      await _secure.delete(key: _refreshKey);
    } catch (_) {
      // Ignore storage cleanup errors on private browser windows
    }
  }
}
