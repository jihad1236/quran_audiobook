import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/main.dart';

void main() {
  testWidgets('App boots to splash screen', (tester) async {
    await tester.pumpWidget(const QuranAudiobookApp());
    expect(find.text('Al-Quran AudioBook'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
