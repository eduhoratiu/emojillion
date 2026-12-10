/// Rădăcina aplicației, cu tema luminoasă și cea întunecată.
library;

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

// Textele aplicației; cu `as strings` le folosim cu prefix, de exemplu strings.appName.
import 'common/strings.dart' as strings;

/// Culoarea de accent din care Flutter generează toate culorile temei.
const Color _accentColor = Colors.amber;

/// Rădăcina aplicației: configurează MaterialApp, cu temele și primul ecran.
class const EmojillionApp({super.key}) extends StatelessWidget {
  /// Creează aplicația.
  this;

  // Metoda build descrie ce afișează widget-ul; Flutter o apelează când are nevoie să-l deseneze.
  @override
  Widget build(BuildContext context) {
    // MaterialApp pregătește aplicația: tema, direcția textului, navigarea între ecrane.
    return MaterialApp(
      // Ascunde eticheta roșie "DEBUG" din colțul ecranului.
      debugShowCheckedModeBanner: false,

      // Numele aplicației folosit de sistem, de exemplu titlul tab-ului în browser.
      title: strings.appName,

      // Tema luminoasă; fromSeed generează din culoarea de accent toate culorile potrivite.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _accentColor),
      ),

      // Tema întunecată, generată din aceeași culoare de accent.
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accentColor,
          brightness: Brightness.dark,
        ),
      ),

      // Alege tema după setarea telefonului sau a browserului: luminoasă sau întunecată.
      themeMode: ThemeMode.system,

      // Ecranul afișat când pornește aplicația.
      home: const _PlaceholderHome(),
    );
  }
}

/// Ecran temporar, până când există ecranul de alegere a emoji-ului.
class const _PlaceholderHome() extends StatelessWidget {
  /// Creează ecranul temporar.
  this;

  // Metoda build descrie ce afișează ecranul.
  @override
  Widget build(BuildContext context) {
    // Scaffold este scheletul unui ecran Material; aici are doar un text în mijloc.
    return const Scaffold(
      body: Center(child: Text(strings.appName)),
    );
  }
}
