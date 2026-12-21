import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/main.dart';

void main() {
  testWidgets('App builds and shows navigation destinations', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusLostFoundApp());

    expect(find.text(appTitle), findsOneWidget);
    expect(find.text('Found'), findsOneWidget);
    expect(find.text('Report Lost'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });
}