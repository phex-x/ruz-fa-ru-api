import 'package:flutter_test/flutter_test.dart';
import 'package:furshed/main.dart';

void main() {
  testWidgets('ScheduleApp renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const ScheduleApp());
    expect(find.text('Расписание ФА'), findsOneWidget);
  });
}
