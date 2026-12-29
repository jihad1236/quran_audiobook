import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import 'profile_decoration.dart';

/// Password, log-out and account deletion for accounts, sign-in for guests,
/// and the privacy policy.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit?>();
    final canSignIn = auth?.isAvailable ?? false;
    final user = auth?.state;
    final error = Theme.of(context).colorScheme.error;
    return Container(
      decoration: profileCardDecoration(context, 24),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            if (canSignIn && user == null)
              ListTile(
                leading: const Icon(Icons.login_rounded),
                title: Text(
                  'Log in or sign up',
                  style: AppTextStyles.headingSmall(context),
                ),
                subtitle: const Text('Save your progress to your account'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go(RouteNames.login),
              ),
            if (canSignIn && user != null) ...[
              if (user.hasPassword)
                ListTile(
                  leading: const Icon(Icons.lock_reset_rounded),
                  title: Text(
                    'Reset password',
                    style: AppTextStyles.headingSmall(context),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(RouteNames.resetPassword),
                ),
              ListTile(
                leading: Icon(Icons.logout_rounded, color: error),
                title: Text(
                  'Log out',
                  style: AppTextStyles.headingSmall(context)
                      .copyWith(color: error),
                ),
                onTap: () => confirmSignOut(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Asks first, then logs out and opens the sign-in screen.
Future<void> confirmSignOut(BuildContext context) async {
  final auth = context.read<AuthCubit>();
  final router = GoRouter.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('Your data stays saved in your account.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Log out'),
        ),
      ],
    ),
  );
  if (!(confirmed ?? false)) return;
  await auth.signOut();
  router.go(RouteNames.login);
}
