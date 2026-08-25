import 'package:flutter_test/flutter_test.dart';
import 'package:nerofall_mobile/main.dart';

void main() {
  testWidgets('App launches with dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const NerofallApp());
    await tester.pump();

    expect(find.text('Nerofall'), findsOneWidget);
    expect(find.text('Cloud Detection'), findsOneWidget);
  });
}
