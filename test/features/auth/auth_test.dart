import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/app/router/route_guards.dart';
import 'package:quran_audiobook/app/router/route_names.dart';
import 'package:quran_audiobook/features/auth/domain/repositories/auth_repository.dart';
import 'package:quran_audiobook/features/auth/presentation/bloc/auth_form_cubit.dart';
import 'package:quran_audiobook/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:quran_audiobook/features/auth/presentation/pages/login_page.dart';
import 'package:quran_audiobook/features/auth/presentation/pages/reset_password_page.dart';
import 'package:quran_audiobook/features/auth/presentation/pages/signup_page.dart';
import 'package:quran_audiobook/features/auth/presentation/validators.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late MockAuthRepository repository;
  setUp(() => repository = MockAuthRepository());

  Future<void> pump(WidgetTester tester, Widget page, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthFormCubit(repository),
        child: MaterialApp(home: page),
      ),
    );
  }

  test('guard: signed out goes to login, signed in leaves it', () {
    String? guard(String path, {bool signedIn = false, bool on = true}) =>
        authRedirect(path, isAvailable: on, isSignedIn: signedIn);

    expect(guard(RouteNames.home), RouteNames.login);
    expect(guard(RouteNames.resetPassword), RouteNames.login);
    expect(guard(RouteNames.signup), isNull);
    expect(guard(RouteNames.splash), isNull);
    expect(guard(RouteNames.login, signedIn: true), RouteNames.home);
    expect(guard(RouteNames.home, signedIn: true), isNull);
    expect(guard(RouteNames.home, on: false), isNull);
  });

  test('validators', () {
    expect(AuthValidators.email('a@b.co'), isNull);
    expect(AuthValidators.email('a@b'), isNotNull);
    expect(AuthValidators.newPassword('abcdefgh'), isNotNull);
    expect(AuthValidators.newPassword('abcd1234'), isNull);
    expect(AuthValidators.username('ab'), isNotNull);
  });

  for (final size in const [Size(320, 568), Size(390, 844), Size(1440, 900)]) {
    for (final page in const <Widget>[
      LoginPage(),
      SignupPage(),
      ForgotPasswordPage(),
      ResetPasswordPage(),
    ]) {
      testWidgets('$page fits at $size', (tester) async {
        await pump(tester, page, size);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('login validates, then shows the repository error', (
    tester,
  ) async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthException('Incorrect email or password.'));
    await pump(tester, const LoginPage(), const Size(390, 844));

    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.co');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });
}
