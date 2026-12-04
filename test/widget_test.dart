import 'package:flutter_test/flutter_test.dart';
import 'package:tasas_widget_app/main.dart';

void main() {
  testWidgets('TasasApp renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const TasasApp());
    expect(find.text('Tasas del Día'), findsOneWidget);
  });
}
