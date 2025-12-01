// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:arduino_usb_app/main.dart';

void main() {
  testWidgets('Car control app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CarControlApp());

    // Verify that the app shows disconnected status initially.
    expect(find.text('Disconnected'), findsOneWidget);

    // Verify that control buttons are present.
    expect(find.text('Connect to Arduino'), findsOneWidget);
    expect(find.text('FORWARD'), findsOneWidget);
    expect(find.text('LEFT'), findsOneWidget);
    expect(find.text('STOP'), findsOneWidget);
    expect(find.text('RIGHT'), findsOneWidget);
    expect(find.text('BACKWARD'), findsOneWidget);
  });
}
