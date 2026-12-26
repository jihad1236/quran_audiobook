import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../bloc/auth_form_cubit.dart';
import '../validators.dart';
import '../widgets/auth_buttons.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_scaffold.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    context.read<AuthFormCubit>().signUp(
      _username.text,
      _email.text,
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthFormCubit>().state;
    final busy = state.busy;
    void toLogin() => context.go(RouteNames.login);
    return AuthScaffold(
      title: 'Create account',
      subtitle: 'Join us and keep your progress with your account',
      onBack: toLogin,
      footer: AuthSwitchLink(
        question: 'Already have an account?',
        action: 'Log in',
        onPressed: busy ? null : toLogin,
      ),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _username,
                label: 'Username',
                icon: Icons.person_outline_rounded,
                validator: AuthValidators.username,
                enabled: !busy,
                autofillHints: const [AutofillHints.newUsername],
              ),
              AuthTextField(
                controller: _email,
                label: 'Email',
                icon: Icons.mail_outline_rounded,
                validator: AuthValidators.email,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
              AuthTextField(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_outline_rounded,
                validator: AuthValidators.newPassword,
                obscure: true,
                enabled: !busy,
                autofillHints: const [AutofillHints.newPassword],
              ),
              AuthTextField(
                controller: _confirm,
                label: 'Confirm password',
                icon: Icons.lock_outline_rounded,
                validator: (v) => AuthValidators.confirm(v, _password.text),
                obscure: true,
                enabled: !busy,
                onSubmitted: _submit,
              ),
              AuthError(state.error),
              TextButton(
                onPressed: () => context.push(RouteNames.privacy),
                child: const Text(
                  'By signing up you agree to our Privacy Policy',
                  textAlign: TextAlign.center,
                ),
              ),
              AuthPrimaryButton(
                label: 'Sign up',
                loading: state.pending == AuthAction.submit,
                onPressed: busy ? null : _submit,
              ),
              GoogleSection(
                loading: state.pending == AuthAction.google,
                onPressed: busy
                    ? null
                    : context.read<AuthFormCubit>().signInWithGoogle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
