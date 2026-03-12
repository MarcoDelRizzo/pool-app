import 'package:flutter_test/flutter_test.dart';
import 'package:pool_app/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PoolApp());
    expect(find.text('POOL HALL'), findsOneWidget);
  });
}
