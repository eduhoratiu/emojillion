// Pachetul cu lista emoji-urilor, pentru clasa Emoji.
import 'package:emojis/emoji.dart';

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

/// Ecranul cu ploaia de emoji-uri.
///
/// Deocamdată afișează doar emoji-ul și numărul; ploaia vine la pasul următor.
class const RainScreen({
  super.key,

  /// Emoji-ul care plouă.
  required final Emoji emoji,

  /// Câte copii au fost alese.
  required final int count,
}) extends StatelessWidget {
  /// Creează ecranul cu ploaia.
  this;

  // Metoda build descrie ce afișează ecranul.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text('×$count ${emoji.char}', style: const TextStyle(fontSize: 48)),
      ),
    );
  }
}
