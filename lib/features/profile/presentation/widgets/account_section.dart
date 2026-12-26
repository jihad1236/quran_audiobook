import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import 'delete_account_dialog.dart';
import 'profile_decoration.dart';

/// Password and log-out for accounts, sign-in for guests.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit?>();
    if (auth == null || !auth.isAvailable) return const SizedBox.shrink();
    final user = auth.state;
    final error = Theme.of(context).colorScheme.error;
    return Container(
      margin: const EdgeInsets.only(top: 22),
      decoration: profileCardDecoration(context, 24),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            if (user == null)
              ListTile(
                leading: const Icon(Icons.login_rounded),
                title: Text(
                  'Log in or sign up',
                  style: AppTextStyles.headingSmall(context),
                ),
                subtitle: const Text('Save your progress to your account'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go(RouteNames.login),
              )
            else ...[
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
              ListTile(
                leading: Icon(Icons.delete_forever_rounded, color: error),
                title: Text(
                  'Delete account',
                  style: AppTextStyles.headingSmall(context)
                      .copyWith(color: error),
                ),
                onTap: () => showDeleteAccountDialog(context),
              ),
            ],
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(
                'Privacy Policy',
                style: AppTextStyles.headingSmall(context),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(RouteNames.privacy),
            ),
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
