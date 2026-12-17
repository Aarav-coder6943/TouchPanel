import 'package:flutter_test/flutter_test.dart';
import 'package:touchpanel/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TouchPanelApp());
    await tester.pump();
  });
}
