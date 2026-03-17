import 'package:flutter_test/flutter_test.dart';
import 'package:yks_quiz/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const YksQuizApp());
    expect(find.text('YKS Quiz'), findsOneWidget);
  });
}