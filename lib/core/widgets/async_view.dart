import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

/// Loads a future and shows spinner / error-with-retry / content.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 44,
                    color: QuranAppColors.muted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _message(snap.error),
                    textAlign: TextAlign.center,
                    style: QuranAppTextStyles.body(context),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() => _future = widget.load()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }

  static String _message(Object? e) {
    final s = '$e';
    return s.startsWith('ApiException')
        ? s.replaceFirst(RegExp(r'^ApiException\(.*?\): '), '')
        : 'Something went wrong. Check your connection.';
  }
}
