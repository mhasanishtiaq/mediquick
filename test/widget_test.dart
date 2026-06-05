import 'package:flutter_test/flutter_test.dart';
import 'package:mediquick/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MediQuickApp());
    expect(find.byType(MediQuickApp), findsOneWidget);
  });
}
