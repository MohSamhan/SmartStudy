import 'package:flutter_test/flutter_test.dart';
import 'package:smart_study/main.dart';

void main() {
  testWidgets('SmartStudy dashboard loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartStudyApp());

    expect(find.text('SmartStudy'), findsOneWidget);
    expect(find.text('Study Overview'), findsOneWidget);
  });
}