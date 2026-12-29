import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/validators.dart';
import '../../../auth/presentation/widgets/auth_buttons.dart';
import '../../../auth/presentation/widgets/auth_fields.dart';
import '../../../auth/presentation/widgets/auth_scaffold.dart';
import '../bloc/edit_profile_cubit.dart';

/// Signed-in users only (guarded by the router). Needs an [EditProfileCubit].
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final _email = TextEditingController(
    text: context.read<AuthCubit>().state?.email ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().save(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state.saved) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Profile updated')));
          context.pop();
        } else if (!state.busy && state.error == null) {
          _name.text = state.name;
        }
      },
      builder: (context, state) => AuthScaffold(
        title: 'Edit profile',
        subtitle: 'Update how your name appears',
        onBack: () => context.pop(),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _name,
                label: 'Name',
                icon: Icons.person_outline_rounded,
                validator: AuthValidators.username,
                enabled: !state.busy,
                onSubmitted: _submit,
              ),
              AuthTextField(
                controller: _email,
                label: 'Email',
                icon: Icons.mail_outline_rounded,
                validator: (_) => null,
                enabled: false,
              ),
              AuthError(state.error),
              AuthPrimaryButton(
                label: 'Save changes',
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
