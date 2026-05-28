import 'package:flutter_test/flutter_test.dart';
import 'package:looply_app/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const LooplyApp());
    expect(find.byType(LooplyApp), findsOneWidget);
  });
}
