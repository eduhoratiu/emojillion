// Instrumentele pentru teste: testWidgets, find, expect.
import 'package:flutter_test/flutter_test.dart';

import 'package:emojillion/app.dart';

/// Un test simplu care pornește aplicația și verifică ce afișează; rulează cu `flutter test`.
void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    // Construiește aplicația, fără un telefon sau un browser.
    await tester.pumpWidget(const EmojillionApp());

    // findsOneWidget: pe ecran trebuie să existe exact un astfel de widget.
    expect(find.text('Emojillion'), findsOneWidget);
  });
}
