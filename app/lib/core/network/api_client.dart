import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/local_cache.dart';
import '../storage/token_storage.dart';
import 'connectivity_provider.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final localCacheProvider = Provider<LocalCache>((ref) => LocalCache());

/// Callback invoked when refresh token fails permanently so auth state clears.
final sessionExpiredSignalProvider = StateProvider<int>((ref) => 0);

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  final void Function(bool waking) onServerWakingChanged;
  final void Function() onSessionExpired;

  Completer<String?>? _refreshCompleter;

  ApiClient({
    required this.tokenStorage,
    required this.onServerWakingChanged,
    required this.onSessionExpired,
    Dio? customDio,
  }) : dio =
           customDio ??
           Dio(
             BaseOptions(
               baseUrl: AppConfig.apiV1BaseUrl,
               connectTimeout: const Duration(seconds: 45),
               receiveTimeout: const Duration(seconds: 45),
               sendTimeout: const Duration(seconds: 45),
               headers: const {
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    dio.interceptors.addAll([
      _ColdStartInterceptor(onServerWakingChanged),
      _AuthAndRetryInterceptor(
        dio: dio,
        tokenStorage: tokenStorage,
        refreshAccessToken: _refreshAccessToken,
        onSessionExpired: onSessionExpired,
      ),
    ]);
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: dio.options.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: const {'Content-Type': 'application/json'},
        ),
      );

      final resp = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      final data = resp.data;
      if (data != null &&
          data['access_token'] is String &&
          data['refresh_token'] is String) {
        final newAccess = data['access_token'] as String;
        final newRefresh = data['refresh_token'] as String;
        await tokenStorage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
        completer.complete(newAccess);
        return newAccess;
      }
      await tokenStorage.clear();
      onSessionExpired();
      completer.complete(null);
      return null;
    } catch (_) {
      await tokenStorage.clear();
      onSessionExpired();
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await dio.patch<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await dio.delete<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }
}

/// Detects Render free-tier cold starts (> 4s pending response) and surfaces a
/// friendly banner to the user until the server responds.
class _ColdStartInterceptor extends Interceptor {
  final void Function(bool waking) onWakingChanged;
  int _slowPending = 0;

  _ColdStartInterceptor(this.onWakingChanged);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final timer = Timer(const Duration(seconds: 4), () {
      _slowPending++;
      options.extra['_triggeredWaking'] = true;
      onWakingChanged(true);
    });
    options.extra['_wakingTimer'] = timer;
    handler.next(options);
  }

  void _finish(RequestOptions options) {
    final timer = options.extra['_wakingTimer'] as Timer?;
    timer?.cancel();
    if (options.extra['_triggeredWaking'] == true) {
      _slowPending = (_slowPending - 1).clamp(0, 999);
      if (_slowPending == 0) {
        onWakingChanged(false);
      }
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _finish(response.requestOptions);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _finish(err.requestOptions);
    handler.next(err);
  }
}

class _AuthAndRetryInterceptor extends Interceptor {
  final Dio dio;
  final TokenStorage tokenStorage;
  final Future<String?> Function() refreshAccessToken;
  final void Function() onSessionExpired;

  _AuthAndRetryInterceptor({
    required this.dio,
    required this.tokenStorage,
    required this.refreshAccessToken,
    required this.onSessionExpired,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;
    final status = err.response?.statusCode;

    // 1. Auto-refresh rotating token on 401 (once per request, never on /auth/refresh)
    if (status == 401 &&
        req.extra['_retriedAuth'] != true &&
        !req.path.contains('/auth/login') &&
        !req.path.contains('/auth/register') &&
        !req.path.contains('/auth/refresh')) {
      req.extra['_retriedAuth'] = true;
      final newToken = await refreshAccessToken();
      if (newToken != null) {
        req.headers['Authorization'] = 'Bearer $newToken';
        try {
          final response = await dio.fetch(req);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          handler.next(retryErr);
          return;
        }
      }
    }

    // 2. Retry idempotent GET requests once on transient Render cold-start 502/503/504
    final retries = (req.extra['_retryCount'] as int?) ?? 0;
    final isTransient =
        status == 502 ||
        status == 503 ||
        status == 504 ||
        err.type == DioExceptionType.connectionTimeout;
    if (req.method.toUpperCase() == 'GET' && isTransient && retries < 2) {
      req.extra['_retryCount'] = retries + 1;
      await Future<void>.delayed(Duration(milliseconds: 800 * (retries + 1)));
      try {
        final response = await dio.fetch(req);
        handler.resolve(response);
        return;
      } on DioException catch (retryErr) {
        handler.next(retryErr);
        return;
      }
    }

    handler.next(err);
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  final netNotifier = ref.read(networkStatusProvider.notifier);
  return ApiClient(
    tokenStorage: storage,
    onServerWakingChanged: netNotifier.setServerWaking,
    onSessionExpired: () {
      ref.read(sessionExpiredSignalProvider.notifier).state++;
    },
  );
});
