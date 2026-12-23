import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import 'profile_decoration.dart';

/// Password and log-out actions; hidden when nobody is signed in.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit?>()?.state;
    if (user == null) return const SizedBox.shrink();
    final error = Theme.of(context).colorScheme.error;
    return Container(
      margin: const EdgeInsets.only(top: 22),
      decoration: profileCardDecoration(context, 24),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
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
              onTap: () => _confirmSignOut(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to use the app.'),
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
    if (confirmed ?? false) await auth.signOut();
  }
}
