import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('app opens the welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const Motatwi3App());

    expect(find.text('MOTATWI3'), findsOneWidget);
    expect(find.text('Ensemble pour un Maroc\nplus solidaire'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget);
  });
}
