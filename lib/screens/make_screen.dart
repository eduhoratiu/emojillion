// Pachetul cu lista emoji-urilor, pentru clasa Emoji.
import 'package:emojis/emoji.dart';

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

/// Ecranul în care alegi câte copii vrei din emoji și ce faci cu ele.
///
/// Deocamdată afișează doar emoji-ul ales; restul ecranului vine la pasul următor.
class const MakeScreen({
  super.key,

  /// Emoji-ul ales pe ecranul principal.
  required final Emoji emoji,
}) extends StatelessWidget {
  /// Creează ecranul.
  this;

  // Metoda build descrie ce afișează ecranul.
  @override
  Widget build(BuildContext context) {
    // Flutter adaugă singur săgeata Back în bara de sus, fiindcă ecranul a fost deschis cu push.
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Text(emoji.char, style: const TextStyle(fontSize: 96)),
      ),
    );
  }
}
