import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/app/di/injection_container.dart';
import 'package:quran_audiobook/app/theme/app_theme.dart';
import 'package:quran_audiobook/features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import 'package:quran_audiobook/features/bookmarks/presentation/pages/bookmarks_page.dart';
import 'package:quran_audiobook/features/goals/presentation/bloc/goals_cubit.dart';
import 'package:quran_audiobook/features/memorization/presentation/bloc/memorization/memorization_bloc.dart';
import 'package:quran_audiobook/features/memorization/presentation/pages/memorization_page.dart';
import 'package:quran_audiobook/features/progress/presentation/pages/pages_progress_page.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';

import '../../helpers/test_app.dart';

void main() {
  setUp(setUpTestApp);

  const sizes = {
    'phone': Size(390, 844),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };
  final pages = <String, Widget>{
    'bookmarks': const BookmarksPage(),
    'memorization': const MemorizationPage(),
    'progress': const PagesProgressPage(),
  };

  for (final size in sizes.entries) {
    for (final page in pages.entries) {
      testWidgets('${page.key} lays out at ${size.key}', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<QuranLibraryBloc>()),
              BlocProvider.value(value: sl<BookmarksBloc>()),
              BlocProvider.value(value: sl<MemorizationBloc>()),
              BlocProvider.value(value: sl<GoalsCubit>()),
            ],
            child: MaterialApp(theme: AppTheme.light(), home: page.value),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
