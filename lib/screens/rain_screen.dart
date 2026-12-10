// Biblioteca de matematică din Dart; de aici folosim Random.
import 'dart:math';

// Pachetul cu lista emoji-urilor, pentru clasa Emoji.
import 'package:emojis/emoji.dart';

// Ticker, ceasul care apelează o funcție la fiecare cadru desenat.
import 'package:flutter/scheduler.dart';

// Serviciile platformei; de aici folosim modul ecran complet.
import 'package:flutter/services.dart';

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

// Pachetul care ține ecranul aprins cât timp plouă.
import 'package:wakelock_plus/wakelock_plus.dart';

import '../common/strings.dart' as strings;
import '../logic/count.dart';
import '../rain/rain_drop.dart';
import '../rain/rain_painter.dart';

/// Câte picături cad cel mult în același timp, oricât de mare ar fi numărul ales.
///
/// Numărul arătat la final este cel adevărat; limita ține doar animația fluidă, chiar și pentru
/// un milion.
const int _maxDrops = 200;

/// Etapele ploii, în ordinea în care se petrec.
enum _RainPhase {
  /// Picăturile cad, iar cele ieșite din ecran reapar sus.
  raining,

  /// Nu mai apar picături noi, iar cele rămase ies din ecran.
  stopping,

  /// Ploaia s-a terminat și numărul e afișat în mijloc.
  revealed,
}

/// Ecranul cu ploaia de emoji-uri: pe tot ecranul, mereu întunecat, fără bară și fără butoane.
///
/// Prima atingere oprește ploaia și arată numărul, a doua întoarce la ecranul anterior.
class const RainScreen({
  super.key,

  /// Emoji-ul care plouă.
  required final Emoji emoji,

  /// Câte copii au fost alese.
  required final int count,
}) extends StatefulWidget {
  /// Creează ecranul cu ploaia.
  this;

  // Un StatefulWidget își ține datele care se schimbă într-un obiect separat, de tip State.
  @override
  State<RainScreen> createState() => _RainScreenState();
}

/// Starea ploii: picăturile, etapa în care e ploaia și ceasul care o mișcă.
///
/// `with SingleTickerProviderStateMixin` adaugă clasei metoda createTicker; un mixin aduce metode
/// gata scrise într-o clasă, ca o interfață cu metode implicite din Java.
class _RainScreenState extends State<RainScreen> with SingleTickerProviderStateMixin {
  /// Generatorul de numere aleatorii pentru poziția, mărimea și viteza picăturilor.
  final _random = Random();

  /// Picăturile care cad acum.
  final _drops = <RainDrop>[];

  /// Anunță pânza că trebuie redesenată; valoarea e timpul scurs, care se schimbă la fiecare cadru.
  final _frame = ValueNotifier(Duration.zero);

  /// Ceasul care apelează _onTick la fiecare cadru.
  late final Ticker _ticker = createTicker(_onTick);

  /// Pictorul care desenează picăturile; e creat o singură dată, ca textele să fie pregătite o
  /// singură dată.
  late final RainPainter _painter = RainPainter(
    drops: _drops,
    emoji: widget.emoji.char,
    repaint: _frame,
  );

  /// Dimensiunea ecranului, pe care plouă.
  Size _area = Size.zero;

  /// Etapa în care e ploaia acum.
  _RainPhase _phase = _RainPhase.raining;

  /// Pornește modul ecran complet și ține ecranul aprins.
  @override
  void initState() {
    super.initState();

    // Ascunde barele sistemului (ceasul, butoanele de navigare) cât timp plouă.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Dacă ecranul nu poate rămâne aprins, ploaia merge oricum, așa că ignorăm o eventuală eroare.
    WakelockPlus.enable().ignore();
  }

  /// Află dimensiunea ecranului și, prima dată, creează picăturile și pornește ceasul.
  ///
  /// Flutter apelează metoda după initState și din nou când se schimbă ceva de care depinde
  /// ecranul, de exemplu dimensiunea ferestrei.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _area = MediaQuery.sizeOf(context);

    if (_drops.isEmpty && _phase == _RainPhase.raining) {
      // spread: 1 împrăștie picăturile pe un ecran întreg deasupra, ca să intre treptat.
      for (var i = 0; i < _maxDrops; i++) {
        _drops.add(RainDrop.random(_random, _area, spread: 1));
      }
      _ticker.start();
    }
  }

  /// Oprește ceasul, eliberează resursele și readuce barele sistemului și stingerea ecranului.
  @override
  void dispose() {
    _ticker.dispose();
    _painter.dispose();
    _frame.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable().ignore();
    super.dispose();
  }

  /// Mută picăturile la fiecare cadru; elapsed este timpul scurs de la pornirea ceasului.
  void _onTick(Duration elapsed) {
    // Câte secunde au trecut de la cadrul anterior, de obicei în jur de 1/60.
    final seconds = (elapsed - _frame.value).inMicroseconds / Duration.microsecondsPerSecond;

    for (var i = 0; i < _drops.length; i++) {
      _drops[i].advance(seconds);

      // Cât plouă, o picătură ieșită jos reapare sus, ca o picătură nouă.
      if (_phase == _RainPhase.raining && _drops[i].isBelow(_area.height)) {
        _drops[i] = RainDrop.random(_random, _area);
      }
    }

    if (_phase == _RainPhase.stopping) {
      _drops.removeWhere((drop) => drop.isBelow(_area.height));

      // Ultima picătură a ieșit: oprim ceasul și arătăm numărul.
      if (_drops.isEmpty) {
        _ticker.stop();
        setState(() => _phase = _RainPhase.revealed);
      }
    }

    // Noua valoare anunță pânza, care se redesenează fără să reconstruiască ecranul.
    _frame.value = elapsed;
  }

  /// Prima atingere oprește ploaia, iar după ce numărul apare, următoarea închide ecranul.
  void _onTap() {
    switch (_phase) {
      case _RainPhase.raining:
        setState(() => _phase = _RainPhase.stopping);
      case _RainPhase.stopping:
        // Cât timp ultimele picături ies din ecran, atingerile nu fac nimic.
        break;
      case _RainPhase.revealed:
        Navigator.pop(context);
    }
  }

  // Metoda build descrie ecranul; Flutter o apelează doar când se schimbă etapa ploii.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Un Scaffold fără bară, doar cu fundal negru; el dă și stilul de bază al textelor.
    return Scaffold(
      backgroundColor: Colors.black,

      // GestureDetector primește atingerile; opaque le prinde pe tot ecranul, nu doar pe emoji-uri.
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,

        // Stack pune copiii unul peste altul: ploaia, iar deasupra textul.
        child: Stack(
          children: [
            // CustomPaint dă pânza pictorului; SizedBox.expand o întinde pe tot ecranul.
            CustomPaint(painter: _painter, child: const SizedBox.expand()),

            if (_phase == _RainPhase.raining)
              Align(
                alignment: const Alignment(0, 0.85),
                child: Text(
                  strings.tapToStop,
                  style: textTheme.titleMedium!.copyWith(color: Colors.white70),
                ),
              ),

            if (_phase == _RainPhase.revealed)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),

                  // FittedBox micșorează textul cât să încapă pe ecran, oricât de lung e numărul.
                  child: FittedBox(
                    child: Text(
                      '×${formatCount(widget.count)} ${widget.emoji.char}',
                      style: textTheme.displayLarge!.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
