// Instrumentele pentru teste: testWidgets, find, expect.
import 'package:flutter_test/flutter_test.dart';

// Pachetul Material, pentru widget-urile căutate pe ecran.
import 'package:material_ui/material_ui.dart';

import 'package:emojillion/app.dart';
import 'package:emojillion/screens/make_screen.dart';

/// Găsește emoji-ul char doar în grilă, nu și pe butoanele de grup, care au tot emoji-uri.
Finder _gridEmoji(String char) =>
    find.descendant(of: find.byType(GridView), matching: find.text(char));

/// Teste pentru ecranul principal: căutare, filtrare și deschiderea ecranului următor.
void main() {
  testWidgets('Typing filters the grid', (WidgetTester tester) async {
    await tester.pumpWidget(const EmojillionApp());
    expect(_gridEmoji('😀'), findsOneWidget);

    // enterText scrie în câmpul de text, ca o tastatură; pump reconstruiește ecranul.
    await tester.enterText(find.byType(TextField), 'piz');
    await tester.pump();

    expect(_gridEmoji('🍕'), findsOneWidget);
    expect(_gridEmoji('😀'), findsNothing);
  });

  testWidgets('A category chip filters the grid', (WidgetTester tester) async {
    await tester.pumpWidget(const EmojillionApp());

    // Butonul grupului Animals & Nature are pe el emoji-ul 🐶.
    await tester.tap(find.widgetWithText(ChoiceChip, '🐶'));
    await tester.pump();

    expect(_gridEmoji('🐵'), findsOneWidget);
    expect(_gridEmoji('😀'), findsNothing);
  });

  testWidgets('No match shows the empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const EmojillionApp());

    await tester.enterText(find.byType(TextField), 'no such emoji');
    await tester.pump();

    expect(find.text('No emojis found'), findsOneWidget);
  });

  testWidgets('Tapping an emoji opens Screen 2, and Back keeps the search', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EmojillionApp());
    await tester.enterText(find.byType(TextField), 'piz');
    await tester.pump();

    // pumpAndSettle așteaptă până se termină animația de trecere la ecranul nou.
    await tester.tap(_gridEmoji('🍕'));
    await tester.pumpAndSettle();
    expect(find.byType(MakeScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('piz'), findsOneWidget);
    expect(_gridEmoji('🍕'), findsOneWidget);
  });
}
