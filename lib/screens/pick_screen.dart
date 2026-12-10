// Pachetul cu lista emoji-urilor, pentru clasa Emoji.
import 'package:emojis/emoji.dart';

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

import '../common/strings.dart' as strings;
import '../logic/emoji_catalog.dart';
import 'make_screen.dart';

/// Ecranul principal: caută și alege un emoji dintr-o grilă cu toate emoji-urile.
///
/// Câmpul de căutare și butoanele de grup filtrează grila împreună. Atingerea unui emoji deschide
/// ecranul în care alegi câte copii vrei.
class const PickScreen({super.key}) extends StatefulWidget {
  /// Creează ecranul principal.
  this;

  // Un StatefulWidget își ține datele care se schimbă într-un obiect separat, de tip State.
  @override
  State<PickScreen> createState() => _PickScreenState();
}

/// Starea ecranului principal: textul căutat și grupul ales.
///
/// Starea rămâne în viață cât timp ecranul următor e deschis peste el, așa că la întoarcere
/// căutarea și filtrul sunt tot acolo, fără niciun cod în plus.
class _PickScreenState extends State<PickScreen> {
  /// Controlează câmpul de căutare: de aici citim textul scris.
  final _searchController = TextEditingController();

  /// Grupul ales; null înseamnă toate grupurile.
  EmojiCategory? _category;

  /// Eliberează controller-ul când ecranul dispare, ca să nu rămână memorie ocupată degeaba.
  @override
  void dispose() {
    _searchController.dispose();

    // Lasă apoi clasa State să-și facă și ea curățenia, ca super.metoda() din Java.
    super.dispose();
  }

  /// Deschide ecranul următor pentru emoji-ul atins.
  void _openMakeScreen(Emoji emoji) {
    // Navigator.push deschide un ecran nou peste cel curent; săgeata Back îl închide.
    Navigator.push(
      context,

      // MaterialPageRoute construiește ecranul nou și animația de trecere spre el.
      MaterialPageRoute(builder: (context) => MakeScreen(emoji: emoji)),
    );
  }

  // Metoda build descrie ce afișează ecranul; Flutter o apelează din nou după fiecare setState.
  @override
  Widget build(BuildContext context) {
    // Lista se recalculează la fiecare build; pentru câteva mii de emoji-uri e destul de rapid.
    final emojis = searchEmojis(_searchController.text, category: _category);

    // Scaffold este scheletul unui ecran Material: bară sus și conținut.
    return Scaffold(
      appBar: AppBar(title: const Text(strings.appName)),

      // Column așază copiii unul sub altul: căutarea, butoanele de grup, apoi grila.
      body: Column(
        children: [
          _SearchField(
            controller: _searchController,

            // setState cu o funcție goală: textul e deja în controller, doar reconstruim ecranul.
            onChanged: (text) => setState(() {}),
          ),
          _CategoryChips(
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),

          // Expanded îi dă grilei tot spațiul rămas sub căutare și butoane.
          Expanded(
            // Operatorul ? : alege mesajul sau grila, ca în Java și JavaScript.
            child: emojis.isEmpty
                ? const Center(child: Text(strings.noEmojisFound))
                : _EmojiGrid(emojis: emojis, onTap: _openMakeScreen),
          ),
        ],
      ),
    );
  }
}

/// Câmpul de căutare din partea de sus a ecranului.
class const _SearchField({
  /// Controller-ul care ține textul scris.
  required final TextEditingController controller,

  /// Funcția apelată după fiecare literă scrisă sau ștearsă.
  required final ValueChanged<String> onChanged,
}) extends StatelessWidget {
  /// Creează câmpul de căutare.
  this;

  // Metoda build descrie câmpul de căutare.
  @override
  Widget build(BuildContext context) {
    // Padding lasă 16 pixeli logici la stânga și la dreapta, 8 sus și jos.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,

        // InputDecoration desenează tot ce e în jurul textului: iconița, indiciul, chenarul.
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search_rounded),
          hintText: strings.searchHint,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Rândul de butoane pentru filtrarea pe grupuri, care se derulează orizontal.
class const _CategoryChips({
  /// Grupul ales acum; null înseamnă "All".
  required final EmojiCategory? selected,

  /// Funcția apelată cu grupul atins; null pentru "All".
  required final ValueChanged<EmojiCategory?> onSelected,
}) extends StatelessWidget {
  /// Creează rândul de butoane.
  this;

  // Metoda build descrie rândul de butoane.
  @override
  Widget build(BuildContext context) {
    // SingleChildScrollView face rândul derulabil când nu încape pe lățimea ecranului.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),

      // Row așază butoanele unul lângă altul; spacing lasă 8 pixeli logici între ele.
      child: Row(
        spacing: 8,
        children: [
          // ChoiceChip este un buton mic care poate fi ales; selected îl arată ca ales.
          ChoiceChip(
            label: const Text(strings.allCategories),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),

          // Un buton pentru fiecare grup, construit cu for direct în lista de copii.
          for (final category in EmojiCategory.values)
            ChoiceChip(
              label: Text(category.icon),

              // Numele grupului apare când ții mouse-ul deasupra butonului sau apeși lung pe el.
              tooltip: category.label,
              selected: selected == category,
              showCheckmark: false,

              // Parametrul primit nu ne trebuie, așa că îl numim _, ca în multe limbaje.
              onSelected: (_) => onSelected(category),
            ),
        ],
      ),
    );
  }
}

/// Grila de emoji-uri, cu atâtea coloane câte încap pe lățimea ecranului.
class const _EmojiGrid({
  /// Emoji-urile afișate.
  required final List<Emoji> emojis,

  /// Funcția apelată cu emoji-ul atins.
  required final ValueChanged<Emoji> onTap,
}) extends StatelessWidget {
  /// Creează grila.
  this;

  // Metoda build descrie grila.
  @override
  Widget build(BuildContext context) {
    // GridView.builder construiește doar celulele vizibile, nu toate miile de emoji-uri deodată.
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: emojis.length,

      // Fiecare celulă are cel mult 56 de pixeli logici lățime, deci pe un ecran lat încap mai
      // multe coloane, nu emoji-uri mai mari.
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 56),

      // Construiește celula de la poziția index, când ajunge pe ecran.
      itemBuilder: (context, index) {
        final emoji = emojis[index];

        // Numele emoji-ului apare când ții mouse-ul deasupra lui sau apeși lung pe el.
        return Tooltip(
          message: emoji.name,

          // InkWell face celula apăsabilă și desenează efectul de undă la atingere.
          child: InkWell(
            onTap: () => onTap(emoji),
            borderRadius: BorderRadius.circular(8),
            child: Center(
              child: Text(emoji.char, style: const TextStyle(fontSize: 32)),
            ),
          ),
        );
      },
    );
  }
}
