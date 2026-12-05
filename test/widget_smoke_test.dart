import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hundred_focus/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows onboarding brand and honesty copy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HundredFocusApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('100'), findsWidgets);
    expect(find.textContaining('Focus'), findsWidgets);
    expect(
      find.textContaining('cannot true PIN-lock'),
      findsOneWidget,
    );
  });
}
