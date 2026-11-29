import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/app/app.dart';

void main() {
  testWidgets('application starts at Home and exposes all five tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UniConnectApp());
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Alex 👋'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Create an account'), findsNothing);

    for (final tab in ['Groups', 'Events', 'Chats', 'Profile', 'Home']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }

    expect(find.text('Good morning, Alex 👋'), findsOneWidget);
  });
}
