import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Singleton service that monitors network connectivity.
/// Exposes a stream so providers and widgets can react to online/offline changes.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  /// Initialize and listen to connectivity changes
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void initialize() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);
      if (wasOnline != _isOnline) {
        debugPrint('🌐 Connectivity changed: ${_isOnline ? "ONLINE" : "OFFLINE"}');
      }
    });

    // Check initial state
    _connectivity.checkConnectivity().then((results) {
      _isOnline = results.any((r) => r != ConnectivityResult.none);
    }).catchError((_) {
      _isOnline = true; // Assume online on error
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}

/// Riverpod provider that streams online/offline status
final connectivityStreamProvider = StreamProvider<bool>((ref) {
  final connectivity = Connectivity();
  // Seed with current status
  return connectivity.onConnectivityChanged.map((results) {
    return results.any((r) => r != ConnectivityResult.none);
  });
});

/// Simple provider for quick synchronous check
final isOnlineProvider = Provider<bool>((ref) {
  return ConnectivityService.instance.isOnline;
});
