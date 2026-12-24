import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_form_cubit.dart';
import '../validators.dart';
import '../widgets/auth_buttons.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_scaffold.dart';

/// Signed-in password change (needs the current password).
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    context.read<AuthFormCubit>().changePassword(_current.text, _next.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthFormCubit>().state;
    final busy = state.busy;
    return BlocListener<AuthFormCubit, AuthFormState>(
      listenWhen: (p, c) => !p.succeeded && c.succeeded,
      listener: (context, _) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Password updated')));
        context.pop();
      },
      child: AuthScaffold(
        title: 'Reset password',
        subtitle: 'Choose a new password for your account',
        onBack: () => context.pop(),
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTextField(
                  controller: _current,
                  label: 'Current password',
                  icon: Icons.lock_clock_outlined,
                  validator: AuthValidators.required,
                  obscure: true,
                  enabled: !busy,
                  autofillHints: const [AutofillHints.password],
                ),
                AuthTextField(
                  controller: _next,
                  label: 'New password',
                  icon: Icons.lock_outline_rounded,
                  validator: AuthValidators.newPassword,
                  obscure: true,
                  enabled: !busy,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                AuthTextField(
                  controller: _confirm,
                  label: 'Confirm new password',
                  icon: Icons.lock_outline_rounded,
                  validator: (v) => AuthValidators.confirm(v, _next.text),
                  obscure: true,
                  enabled: !busy,
                  onSubmitted: _submit,
                ),
                AuthError(state.error),
                AuthPrimaryButton(
                  label: 'Update password',
                  loading: busy,
                  onPressed: busy ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
