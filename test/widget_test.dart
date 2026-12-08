import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:user_feedback/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('splash screen shows the brand while the session is restored', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('echo'), findsOneWidget);
    expect(find.text('Opening your feedback vault…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
