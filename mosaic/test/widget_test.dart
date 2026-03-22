import 'package:flutter_test/flutter_test.dart';
import 'package:mosaic/main.dart';

void main() {
  testWidgets('Mosaic app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MosaicApp());
    expect(find.byType(MosaicApp), findsOneWidget);
  });
}
