import 'package:flutter_test/flutter_test.dart';
import 'package:ngo_volunteer_app/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NGOVolunteerApp());
    expect(find.byType(NGOVolunteerApp), findsOneWidget);
  });
}
