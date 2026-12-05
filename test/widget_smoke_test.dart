import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hundred_focus/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows onboarding brand and honesty copy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HundredFocusApp());
    // PixelMan idle animation loops forever — avoid pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('100Focus'), findsWidgets);
    expect(
      find.textContaining('cannot true PIN-lock'),
      findsOneWidget,
    );
  });
}
