import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../bloc/delete_account_cubit.dart';

/// Warns, counts down, then deletes the account and opens the sign-in screen.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  final auth = context.read<AuthCubit>();
  final user = auth.state;
  if (user == null) return;
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        DeleteAccountDialog(auth: auth, askPassword: user.hasPassword),
  );
  if (!(deleted ?? false)) return;
  router.go(RouteNames.login);
  messenger.showSnackBar(
    const SnackBar(content: Text('Your account has been deleted.')),
  );
}

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({
    super.key,
    required this.auth,
    required this.askPassword,
  });

  final AuthCubit auth;
  final bool askPassword;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => DeleteAccountCubit(auth, askPassword: askPassword),
    child: BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (before, after) => !before.deleted && after.deleted,
      listener: (context, _) => Navigator.pop(context, true),
      builder: _dialog,
    ),
  );

  Widget _dialog(BuildContext context, DeleteAccountState state) {
    final cubit = context.read<DeleteAccountCubit>();
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !state.busy,
      child: AlertDialog(
        scrollable: true,
        icon: Icon(Icons.warning_amber_rounded, color: colors.error, size: 40),
        title: const Text('Delete account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'This is permanent and cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'You will lose your profile, bookmarks, memorization, goals, '
              'streak, listening and reading history, and favorites.',
            ),
            if (askPassword) ...[
              const SizedBox(height: 16),
              TextField(
                controller: cubit.password,
                enabled: !state.busy,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
            ],
            const SizedBox(height: 16),
            if (state.secondsLeft > 0) ...[
              LinearProgressIndicator(
                value: state.secondsLeft / DeleteAccountCubit.waitSeconds,
                color: colors.error,
              ),
              const SizedBox(height: 8),
              Text(
                'You can delete in ${state.secondsLeft} s',
                textAlign: TextAlign.center,
              ),
            ],
            if (state.error != null)
              Text(
                state.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: state.busy ? null : () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: state.canDelete ? cubit.delete : null,
            child: state.busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    state.secondsLeft > 0
                        ? 'Delete (${state.secondsLeft})'
                        : 'Delete',
                  ),
          ),
        ],
      ),
    );
  }
}
