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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    context.read<AuthFormCubit>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthFormCubit>().state;
    final busy = state.busy;
    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Sign in to continue your recitation journey',
      footer: Column(
        children: [
          AuthSwitchLink(
            question: "Don't have an account?",
            action: 'Sign up',
            onPressed: busy ? null : () => context.go(RouteNames.signup),
          ),
          TextButton(
            onPressed: busy ? null : () => context.go(RouteNames.home),
            child: const Text('Continue as guest'),
          ),
        ],
      ),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                validator: AuthValidators.required,
                obscure: true,
                enabled: !busy,
                autofillHints: const [AutofillHints.password],
                onSubmitted: _submit,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy
                      ? null
                      : () => context.go(RouteNames.forgotPassword),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 6),
              AuthError(state.error),
              AuthPrimaryButton(
                label: 'Log in',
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
