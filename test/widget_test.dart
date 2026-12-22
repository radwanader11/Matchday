
import 'package:flutter_test/flutter_test.dart';
import 'package:matchday/main.dart';

void main() {
  testWidgets('MatchDay app starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MatchDayApp());

    expect(find.text('MatchDay'), findsOneWidget);
  });
}
