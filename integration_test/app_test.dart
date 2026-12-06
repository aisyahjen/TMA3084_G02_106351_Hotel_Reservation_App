import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lesson_08_widgets/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('StayEase app launches and displays its login page', (
    WidgetTester tester,
  ) async {
    await app.main();

    // Ensure the app starts on the login page.
    await FirebaseAuth.instance.signOut();

    await tester.pumpAndSettle();

    expect(find.text('StayEase Account'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
