import 'package:connectivity_plus/connectivity_plus.dart';

enum ConnectionKind { none, wifi, mobile, other }

/// Device connectivity, behind an interface so blocs/use cases/tests never
/// touch the plugin. (Reports link state, not guaranteed internet reach.)
abstract interface class NetworkInfo {
  Future<bool> get isConnected;

  Future<ConnectionKind> get kind;

  /// Emits only when online/offline flips (de-duplicated).
  Stream<bool> get onConnectionChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl(this._connectivity);

  final Connectivity _connectivity;

  static ConnectionKind _kindOf(List<ConnectivityResult> r) {
    if (r.isEmpty || r.every((e) => e == ConnectivityResult.none)) {
      return ConnectionKind.none;
    }
    if (r.contains(ConnectivityResult.wifi) ||
        r.contains(ConnectivityResult.ethernet)) {
      return ConnectionKind.wifi;
    }
    if (r.contains(ConnectivityResult.mobile)) return ConnectionKind.mobile;
    return ConnectionKind.other;
  }

  @override
  Future<ConnectionKind> get kind async =>
      _kindOf(await _connectivity.checkConnectivity());

  @override
  Future<bool> get isConnected async => (await kind) != ConnectionKind.none;

  @override
  Stream<bool> get onConnectionChanged => _connectivity.onConnectivityChanged
      .map((r) => _kindOf(r) != ConnectionKind.none)
      .distinct();
}
