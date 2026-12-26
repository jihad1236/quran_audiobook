import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/auth/domain/repositories/auth_repository.dart';
import 'package:quran_audiobook/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:quran_audiobook/features/profile/presentation/widgets/delete_account_dialog.dart';

class _Repository extends Mock implements AuthRepository {}

void main() {
  late _Repository repository;
  late List<String> calls;
  late AuthCubit auth;

  setUp(() {
    repository = _Repository();
    calls = [];
    when(() => repository.currentUser).thenReturn(null);
    when(repository.userChanges).thenAnswer((_) => const Stream.empty());
    when(() => repository.reauthenticate(password: any(named: 'password')))
        .thenAnswer((_) async => calls.add('reauth'));
    when(repository.deleteAccount).thenAnswer((_) async => calls.add('delete'));
    auth = AuthCubit(
      repository,
      beforeDelete: () async => calls.add('pause'),
      afterDelete: (deleted) async => calls.add('resume $deleted'),
    );
  });

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(home: DeleteAccountDialog(auth: auth, askPassword: true)),
  );

  FilledButton button(WidgetTester tester) =>
      tester.widget(find.byType(FilledButton));

  testWidgets('deleting is locked until the countdown ends', (tester) async {
    await open(tester);
    expect(button(tester).onPressed, isNull);
    await tester.pump(const Duration(seconds: 9));
    expect(button(tester).onPressed, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(button(tester).onPressed, isNotNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter your password to continue.'), findsOneWidget);
    expect(calls, isEmpty);

    await tester.enterText(find.byType(TextField), 'secret123');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(calls, ['reauth', 'pause', 'delete', 'resume true']);
  });

  test('a wrong password deletes nothing', () async {
    when(() => repository.reauthenticate(password: any(named: 'password')))
        .thenThrow(const AuthException('Incorrect email or password.'));
    await expectLater(
      auth.deleteAccount(password: 'no'),
      throwsA(isA<AuthException>()),
    );
    expect(calls, isEmpty);
  });

  test('a failed deletion resumes sync to restore the data', () async {
    when(repository.deleteAccount).thenThrow(const AuthException('offline'));
    await expectLater(
      auth.deleteAccount(password: 'x'),
      throwsA(isA<AuthException>()),
    );
    expect(calls, ['reauth', 'pause', 'resume false']);
  });
}
