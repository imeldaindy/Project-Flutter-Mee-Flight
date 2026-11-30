
import 'package:flutter_test/flutter_test.dart';
import 'package:meeflight/main.dart';

void main() {
  testWidgets('MeeFlight app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MeeFlightApp());

    expect(find.text('MeeFlight'), findsOneWidget);
  });
}
