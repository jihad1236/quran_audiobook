import 'dart:async';

import 'package:flutter/foundation.dart';

/// Makes GoRouter re-run its redirect whenever [stream] emits.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
