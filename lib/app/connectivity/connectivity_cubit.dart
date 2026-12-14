import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/network_info.dart';

/// App-wide online/offline flag (`true` = online).
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._network) : super(true);

  final NetworkInfo _network;
  StreamSubscription<bool>? _sub;

  /// Idempotent. Reads the current state, then follows changes.
  Future<void> start() async {
    if (_sub != null) return;
    _sub = _network.onConnectionChanged.listen(_set);
    _set(await _network.isConnected);
  }

  void _set(bool online) {
    if (!isClosed && online != state) emit(online);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
