import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/features/goals/presentation/bloc/goals_cubit.dart';
import 'package:quran_audiobook/features/profile/presentation/pages/profile_page.dart';

class MockGoalsCubit extends MockCubit<GoalsState> implements GoalsCubit {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('ProfilePage renders without overflow at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final goals = MockGoalsCubit();
      when(() => goals.state).thenReturn(const GoalsState());

      await tester.pumpWidget(
        BlocProvider<GoalsCubit>.value(
          value: goals,
          child: const MaterialApp(home: ProfilePage()),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Muslim User'), findsOneWidget);
    });
  }
}
