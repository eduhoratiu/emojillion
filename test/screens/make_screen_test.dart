// Pachetul cu lista emoji-urilor, pentru a alege un emoji de test.
import 'package:emojis/emoji.dart';

// Serviciile platformei, pentru canalul prin care aplicația vorbește cu clipboard-ul.
import 'package:flutter/services.dart';

// Instrumentele pentru teste: testWidgets, find, expect.
import 'package:flutter_test/flutter_test.dart';

// Pachetul Material, pentru widget-urile căutate pe ecran.
import 'package:material_ui/material_ui.dart';

import 'package:emojillion/screens/make_screen.dart';
import 'package:emojillion/screens/rain_screen.dart';

/// Construiește ecranul Make pentru 🍕, în interiorul unei aplicații Material.
Future<void> _pumpMakeScreen(WidgetTester tester) async {
  // Semnul ! spune că emoji-ul sigur există în pachet.
  final pizza = Emoji.byChar('🍕')!;
  await tester.pumpWidget(MaterialApp(home: MakeScreen(emoji: pizza)));
}

/// Găsește butonul cu textul dat, oricare ar fi tipul lui.
Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

/// Spune dacă butonul cu textul dat poate fi apăsat.
bool _isEnabled(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(_button(label)).enabled;

/// Teste pentru ecranul Make: câmpul cu numărul, butoanele rapide și copierea.
void main() {
  testWidgets('A quick-pick chip fills the field', (WidgetTester tester) async {
    await _pumpMakeScreen(tester);

    await tester.tap(find.text('1M'));
    await tester.pump();

    expect(find.widgetWithText(TextField, '1000000'), findsOneWidget);
  });

  testWidgets('Invalid input disables the buttons and shows the hint', (
    WidgetTester tester,
  ) async {
    await _pumpMakeScreen(tester);

    // Câmpul gol, apoi 0: amândouă sunt invalide.
    for (final text in ['', '0']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();

      expect(find.text('Enter a number from 1 to 1,000,000'), findsOneWidget);
      for (final label in ['Show', 'Send', 'Copy']) {
        expect(_isEnabled(tester, label), isFalse, reason: '$label with "$text"');
      }
    }
  });

  testWidgets('Valid input enables the buttons', (WidgetTester tester) async {
    await _pumpMakeScreen(tester);

    await tester.enterText(find.byType(TextField), '42');
    await tester.pump();

    expect(find.textContaining('Enter a number'), findsNothing);
    for (final label in ['Show', 'Send', 'Copy']) {
      expect(_isEnabled(tester, label), isTrue, reason: label);
    }
  });

  testWidgets('Copy puts the emojis on the clipboard', (WidgetTester tester) async {
    // În teste nu există un clipboard adevărat, așa că prindem noi mesajul trimis către el.
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        // as transformă valoarea în tipul dat, ca un cast din Java.
        copiedText = (call.arguments as Map)['text'] as String;
      }
      return null;
    });

    await _pumpMakeScreen(tester);
    await tester.enterText(find.byType(TextField), '3');
    await tester.pump();
    await tester.tap(_button('Copy'));
    await tester.pump();

    expect(copiedText, '🍕🍕🍕');
    expect(find.text('Copied!'), findsOneWidget);
  });

  testWidgets('Show opens the rain screen', (WidgetTester tester) async {
    await _pumpMakeScreen(tester);

    // Ploaia nu se oprește singură, deci pumpAndSettle ar aștepta la nesfârșit; lăsăm doar o
    // secundă pentru animația de trecere la ecranul nou.
    await tester.tap(_button('Show'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RainScreen), findsOneWidget);
  });
}
