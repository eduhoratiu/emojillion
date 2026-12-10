// Pachetul cu lista emoji-urilor, pentru a alege un emoji de test.
import 'package:emojis/emoji.dart';

// Instrumentele pentru teste: testWidgets, find, expect.
import 'package:flutter_test/flutter_test.dart';

// Pachetul Material, pentru widget-urile căutate pe ecran.
import 'package:material_ui/material_ui.dart';

import 'package:emojillion/screens/rain_screen.dart';

/// Teste pentru ploaie: oprirea, numărul de la final și întoarcerea.
void main() {
  testWidgets('Tap stops the rain, reveals the count, and a second tap goes back', (
    WidgetTester tester,
  ) async {
    final pizza = Emoji.byChar('🍕')!;

    // Un ecran de pornire cu un buton care deschide ploaia, ca să putem verifica întoarcerea.
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RainScreen(emoji: pizza, count: 1000000)),
            ),
            child: const Text('Start'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    // Ploaia nu se oprește singură, deci pumpAndSettle ar aștepta la nesfârșit; lăsăm doar o
    // secundă pentru animația de trecere la ecranul nou.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('tap to stop'), findsOneWidget);

    // Prima atingere: indiciul dispare, iar picăturile rămase încep să iasă din ecran.
    await tester.tapAt(const Offset(100, 100));
    await tester.pump();
    expect(find.text('tap to stop'), findsNothing);

    // pump cu o durată mută ceasul înainte; 10 secunde ajung ca toate picăturile să iasă.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('×1,000,000 🍕'), findsOneWidget);

    // A doua atingere întoarce la ecranul de pornire.
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(find.byType(RainScreen), findsNothing);
    expect(find.text('Start'), findsOneWidget);
  });
}
