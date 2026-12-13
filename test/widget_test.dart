import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/app/app.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(setUpTestApp);

  testWidgets('App boots to splash screen', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Quran Audiobook'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
