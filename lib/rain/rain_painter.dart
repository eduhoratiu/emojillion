/// Desenarea tuturor picăturilor de emoji-uri, cadru cu cadru.
library;

// Pachetul Material: aici folosim CustomPainter, Canvas și TextPainter.
import 'package:material_ui/material_ui.dart';

import 'rain_drop.dart';

/// Desenează picăturile direct pe ecran, fără un widget pentru fiecare emoji.
///
/// Un CustomPainter primește un Canvas, o pânză pe care desenează cu cod, ca elementul canvas
/// din HTML. Așa, sute de emoji-uri se mișcă lin, fiindcă la fiecare cadru se redesenează doar
/// pânza, nu se reconstruiesc widget-uri.
class RainPainter({
  /// Picăturile de desenat; lista e schimbată de ecran la fiecare cadru.
  required final List<RainDrop> drops,

  /// Emoji-ul care plouă.
  required final String emoji,

  /// Semnalul la care pânza se redesenează; ecranul îl dă la fiecare cadru.
  super.repaint,
}) extends CustomPainter {
  /// Creează pictorul pentru emoji-ul și picăturile date.
  this;

  /// Emoji-ul pregătit pentru desenare în fiecare dimensiune din dropSizes.
  ///
  /// Pregătirea textului (layout) e scumpă, așa că se face o singură dată, aici, și nu la fiecare
  /// cadru; un map din Dart este ca un HashMap din Java sau un obiect din JavaScript.
  late final Map<double, TextPainter> _textPainters = {
    for (final size in dropSizes)
      size: TextPainter(
        text: TextSpan(
          text: emoji,
          style: TextStyle(fontSize: size),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
  };

  /// Desenează toate picăturile, fiecare la poziția și cu rotația ei.
  @override
  void paint(Canvas canvas, Size size) {
    for (final drop in drops) {
      final textPainter = _textPainters[drop.size]!;

      // save și restore păstrează pânza neschimbată pentru picătura următoare: mutăm originea în
      // centrul picăturii, rotim în jurul ei, desenăm, apoi revenim.
      canvas
        ..save()
        ..translate(drop.x, drop.y)
        ..rotate(drop.angle);
      textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
  }

  /// Ecranul păstrează același painter tot timpul și îl redesenează prin repaint, așa că un
  /// painter nou nu are nevoie de o redesenare în plus.
  @override
  bool shouldRepaint(RainPainter oldDelegate) => false;

  /// Eliberează textele pregătite, când ecranul dispare.
  void dispose() {
    for (final textPainter in _textPainters.values) {
      textPainter.dispose();
    }
  }
}
