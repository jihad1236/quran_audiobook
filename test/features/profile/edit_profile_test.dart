import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/app/router/route_guards.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/features/auth/domain/repositories/auth_repository.dart';
import 'package:quran_audiobook/features/profile/presentation/bloc/edit_profile_cubit.dart';

class _Repository extends Mock implements AuthRepository {}

void main() {
  test('guests cannot open edit profile', () {
    expect(
      authRedirect(
        RouteNames.editProfile,
        isAvailable: true,
        isSignedIn: false,
      ),
      RouteNames.login,
    );
    expect(
      authRedirect(RouteNames.editProfile, isAvailable: true, isSignedIn: true),
      isNull,
    );
  });

  test('loads the cloud name, saves it, and keeps it on failure', () async {
    final repository = _Repository();
    when(repository.loadProfileName).thenAnswer((_) async => 'Old');
    when(() => repository.updateProfile(name: 'New')).thenAnswer((_) async {});
    when(() => repository.updateProfile(name: 'Bad'))
        .thenThrow(const AuthException('No internet connection.'));
    final cubit = EditProfileCubit(repository);

    await cubit.load();
    expect(cubit.state.name, 'Old');

    await cubit.save('Bad');
    expect(cubit.state.saved, false);
    expect(cubit.state.name, 'Old');
    expect(cubit.state.error, 'No internet connection.');

    await cubit.save('New');
    expect(cubit.state.saved, true);
    await cubit.close();
  });
}
