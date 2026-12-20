import 'package:flutter_test/flutter_test.dart';
import 'package:ilcin_tv/app.dart';

void main() {
  testWidgets('IlcinTvApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const IlcinTvApp());
    await tester.pump();

    expect(find.byType(IlcinTvApp), findsOneWidget);
  });
}