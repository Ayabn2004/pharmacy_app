
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_app/main.dart';

void main() {
  testWidgets('Pharmacy app test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: PharmacyApp(),
      ),
    );

    await tester.pump();

    expect(find.byType(PharmacyApp), findsOneWidget);
  });
}
