import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkStatusState {
  final bool isOffline;
  final bool isServerWaking;

  const NetworkStatusState({
    this.isOffline = false,
    this.isServerWaking = false,
  });

  NetworkStatusState copyWith({bool? isOffline, bool? isServerWaking}) {
    return NetworkStatusState(
      isOffline: isOffline ?? this.isOffline,
      isServerWaking: isServerWaking ?? this.isServerWaking,
    );
  }
}

class NetworkStatusNotifier extends Notifier<NetworkStatusState> {
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  NetworkStatusState build() {
    _listen();
    ref.onDispose(() => _sub?.cancel());
    return const NetworkStatusState();
  }

  Future<void> _listen() async {
    try {
      final connectivity = Connectivity();
      final initial = await connectivity.checkConnectivity();
      _updateConnectivity(initial);
      _sub = connectivity.onConnectivityChanged.listen(_updateConnectivity);
    } catch (_) {
      // Ignore in widget tests where platform channels aren't mocked
    }
  }

  void _updateConnectivity(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (state.isOffline != offline) {
      state = state.copyWith(isOffline: offline);
    }
  }

  void setServerWaking(bool waking) {
    if (state.isServerWaking != waking) {
      state = state.copyWith(isServerWaking: waking);
    }
  }
}

final networkStatusProvider =
    NotifierProvider<NetworkStatusNotifier, NetworkStatusState>(
      NetworkStatusNotifier.new,
    );
