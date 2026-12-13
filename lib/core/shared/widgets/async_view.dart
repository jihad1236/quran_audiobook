import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../error/exceptions.dart';
import '../../error/failures.dart';

/// Loads a future once and shows spinner / error-with-retry / content.
///
/// The future is created in `initState` (and again only when [loadKey]
/// changes or the user taps retry), never during `build`.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.load,
    required this.builder,
    this.loadKey,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  /// Change this value to force a reload.
  final Object? loadKey;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  void didUpdateWidget(AsyncView<T> old) {
    super.didUpdateWidget(old);
    if (old.loadKey != widget.loadKey) _future = widget.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const AppLoadingView();
        }
        if (snap.hasError) {
          return AppErrorView(
            message: errorMessage(snap.error),
            onRetry: () => setState(() {
              _future = widget.load();
            }),
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}

/// Human readable message for an exception / failure.
String errorMessage(Object? e) {
  if (e is Failure) return e.message;
  if (e is ServerException) return e.message;
  if (e is NetworkException) return e.message;
  return 'Something went wrong. Check your connection.';
}

/// Centered spinner. Reusable by state-driven pages.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(),
    ),
  );
}

/// Centered error message with a retry button.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(context),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ],
      ),
    ),
  );
}
