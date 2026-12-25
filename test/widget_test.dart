import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/main.dart';

void main() {
  testWidgets('App builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusLostFoundApp());
    expect(find.byType(CampusLostFoundApp), findsOneWidget);
  });
}
