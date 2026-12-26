import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_transitions.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../bloc/auth_form_cubit.dart';
import '../validators.dart';
import '../widgets/auth_buttons.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_scaffold.dart';

/// Emails a reset link; the new password is chosen on Firebase's page.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<AuthFormCubit>().sendPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthFormCubit>().state;
    void toLogin() => context.go(RouteNames.login);
    return AuthScaffold(
      title: 'Forgot password?',
      subtitle: "We'll email you a link to reset it",
      onBack: toLogin,
      child: AnimatedSwitcher(
        duration: AppMotion.swap,
        child: state.succeeded
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Check your email',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headingMedium(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'If an account exists for ${_email.text.trim()}, a reset '
                    'link is on its way. Check your spam folder too.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(context),
                  ),
                  const SizedBox(height: 20),
                  AuthPrimaryButton(
                    label: 'Back to log in',
                    onPressed: toLogin,
                  ),
                  TextButton(
                    onPressed: context.read<AuthFormCubit>().reset,
                    child: const Text("Didn't get it? Send again"),
                  ),
                ],
              )
            : Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      controller: _email,
                      label: 'Email',
                      icon: Icons.mail_outline_rounded,
                      validator: AuthValidators.email,
                      enabled: !state.busy,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      onSubmitted: _submit,
                    ),
                    AuthError(state.error),
                    AuthPrimaryButton(
                      label: 'Send reset link',
                      loading: state.busy,
                      onPressed: state.busy ? null : _submit,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
