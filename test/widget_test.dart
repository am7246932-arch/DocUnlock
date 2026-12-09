import 'package:docunlock/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DocUnlock app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const DocUnlockApp());
    await tester.pump();

    expect(find.text('DocUnlock'), findsOneWidget);
  });
}
