import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../router/app_router.dart' show rootNavigatorKey;
import 'connectivity_cubit.dart';

/// Shows a single "No internet connection" dialog when the link drops and
/// dismisses it (with a short snackbar) when it returns.
class ConnectivityListener extends StatefulWidget {
  const ConnectivityListener({super.key, required this.child});
  final Widget child;

  @override
  State<ConnectivityListener> createState() => _ConnectivityListenerState();
}

class _ConnectivityListenerState extends State<ConnectivityListener> {
  bool _dialogOpen = false;

  BuildContext? get _overlayContext =>
      rootNavigatorKey.currentState?.overlay?.context;

  void _onChanged(bool online) {
    final ctx = _overlayContext;
    if (ctx == null) return;
    if (!online) {
      if (_dialogOpen) return;
      _dialogOpen = true;
      showDialog<void>(
        context: ctx,
        useRootNavigator: true,
        builder: (_) => const _OfflineDialog(),
      ).whenComplete(() => _dialogOpen = false);
    } else if (_dialogOpen) {
      Navigator.of(ctx, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectivityCubit, bool>(
      listener: (_, online) => _onChanged(online),
      child: widget.child,
    );
  }
}

class _OfflineDialog extends StatelessWidget {
  const _OfflineDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.wifi_off_rounded, size: 32),
      title: const Text('No internet connection'),
      content: const Text(
        'You are offline. Surahs you have already downloaded keep playing, '
        'and everything else will sync automatically when you are back online.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Continue offline'),
        ),
      ],
    );
  }
}
