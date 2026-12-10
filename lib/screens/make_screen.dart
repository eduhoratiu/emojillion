// Pachetul cu lista emoji-urilor, pentru clasa Emoji.
import 'package:emojis/emoji.dart';

// Serviciile platformei; de aici folosim filtrul care lasă în câmp doar cifre.
import 'package:flutter/services.dart';

// Pachetul Material: widget-uri de bază, culori și iconițe.
import 'package:material_ui/material_ui.dart';

import '../common/strings.dart' as strings;
import '../logic/count.dart';
import '../logic/send.dart';
import 'rain_screen.dart';

/// Ecranul în care alegi câte copii vrei din emoji și ce faci cu ele: le arăți, le trimiți sau le
/// copiezi.
class const MakeScreen({
  super.key,

  /// Emoji-ul ales pe ecranul principal.
  required final Emoji emoji,
}) extends StatefulWidget {
  /// Creează ecranul.
  this;

  // Un StatefulWidget își ține datele care se schimbă într-un obiect separat, de tip State.
  @override
  State<MakeScreen> createState() => _MakeScreenState();
}

/// Starea ecranului: textul din câmpul cu numărul și dacă o trimitere e în curs.
class _MakeScreenState extends State<MakeScreen> {
  /// Controlează câmpul cu numărul; pornește cu 100, ca în schița ecranului.
  final _countController = TextEditingController(text: '100');

  /// Adevărat cât timp o trimitere sau o copiere e în curs, ca butoanele să nu fie apăsate de
  /// două ori.
  bool _busy = false;

  /// Eliberează controller-ul când ecranul dispare.
  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  /// Pune numărul ales în câmp, de la un buton de alegere rapidă.
  void _pickCount(int count) {
    setState(() => _countController.text = count.toString());
  }

  /// Deschide ploaia de emoji-uri.
  void _show(int count) {
    Navigator.push(
      context,

      // widget este widget-ul MakeScreen căruia îi aparține această stare; de acolo luăm emoji-ul.
      MaterialPageRoute(
        builder: (context) => RainScreen(emoji: widget.emoji, count: count),
      ),
    );
  }

  /// Trimite sau copiază emoji-urile, cu funcția send dată, și afișează rezultatul.
  ///
  /// `Future<SendOutcome> Function(String)` este tipul unei funcții care primește un text și
  /// întoarce mai târziu un SendOutcome, ca un Promise din JavaScript.
  Future<void> _send(int count, Future<SendOutcome> Function(String text) send) async {
    // ScaffoldMessenger se ia înainte de await, cât timp context e sigur valid.
    final messengerState = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    final outcome = await send(repeatEmoji(widget.emoji.char, count));

    // După await, ecranul poate să fi fost închis între timp; mounted spune dacă mai există.
    if (!mounted) return;
    setState(() => _busy = false);

    // Un switch pe un enum, scris ca expresie: fiecare caz întoarce direct o valoare.
    final message = switch (outcome) {
      SendOutcome.done => null,
      SendOutcome.copied => strings.copiedSnack,
      SendOutcome.failed => strings.sendFailedSnack,
    };
    if (message != null) {
      messengerState
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // Metoda build descrie ce afișează ecranul; Flutter o apelează din nou după fiecare setState.
  @override
  Widget build(BuildContext context) {
    // null când textul din câmp nu e un număr valid; atunci butoanele sunt dezactivate.
    final count = parseCount(_countController.text);

    // O funcție (sau null) pentru fiecare buton; un buton cu onPressed null apare dezactivat.
    // Dart ține minte că enabled a verificat count != null, așa că după `enabled ?` știe că count
    // nu e null și îl putem folosi ca int.
    final enabled = count != null && !_busy;
    final onShow = enabled ? () => _show(count) : null;
    final onSend = enabled ? () => _send(count, shareText) : null;
    final onCopy = enabled ? () => _send(count, copyText) : null;

    final textTheme = Theme.of(context).textTheme;

    // Flutter adaugă singur săgeata Back în bara de sus, fiindcă ecranul a fost deschis cu push.
    return Scaffold(
      appBar: AppBar(),

      // Pe un ecran mic, cu tastatura deschisă, conținutul se poate derula.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          // Pe un ecran lat, cum e browserul, coloana nu trece de 400 de pixeli logici.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              // stretch întinde copiii pe toată lățimea coloanei, de exemplu butoanele.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(
                  widget.emoji.char,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 96),
                ),
                Text(
                  widget.emoji.name,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                _CountField(
                  controller: _countController,
                  isValid: count != null,
                  onChanged: (text) => setState(() {}),
                ),
                _QuickPickChips(onPicked: _pickCount),

                // Butonul principal, plin; ceilalți doi sunt doar conturați, fiind mai puțin
                // importanți.
                FilledButton.icon(
                  onPressed: onShow,
                  icon: const Icon(Icons.water_drop_rounded),
                  label: const Text(strings.showAction),
                ),

                // Row cu Expanded: Send și Copy împart lățimea în mod egal.
                Row(
                  spacing: 16,
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onSend,
                        icon: const Icon(Icons.share_rounded),
                        label: const Text(strings.sendAction),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCopy,
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text(strings.copyAction),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Câmpul în care scrii numărul de emoji-uri, cu un indiciu dedesubt când numărul nu e valid.
class const _CountField({
  /// Controller-ul care ține textul scris.
  required final TextEditingController controller,

  /// Dacă textul scris este un număr valid.
  required final bool isValid,

  /// Funcția apelată după fiecare cifră scrisă sau ștearsă.
  required final ValueChanged<String> onChanged,
}) extends StatelessWidget {
  /// Creează câmpul.
  this;

  // Metoda build descrie câmpul.
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,

      // Pe telefon, deschide tastatura cu cifre în locul celei cu litere.
      keyboardType: TextInputType.number,

      // Lasă în câmp doar cifre și cel mult 7, cât are 1000000.
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxCount.toString().length),
      ],
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: strings.countLabel,
        border: const OutlineInputBorder(),

        // errorText colorează câmpul în roșu și afișează textul sub el; null îl ascunde.
        errorText: isValid ? null : strings.countHint(formatCount(maxCount)),
      ),
    );
  }
}

/// Butoanele de alegere rapidă a numărului: 10, 100, 1K, 1M.
class const _QuickPickChips({
  /// Funcția apelată cu numărul ales.
  required final ValueChanged<int> onPicked,
}) extends StatelessWidget {
  /// Creează butoanele.
  this;

  // Metoda build descrie butoanele.
  @override
  Widget build(BuildContext context) {
    // Wrap așază butoanele pe un rând și trece pe rândul următor doar dacă nu încap.
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        // ActionChip este un buton mic care face o acțiune, aici pune numărul în câmp.
        for (final count in quickPickCounts)
          ActionChip(
            label: Text(formatShortCount(count)),
            onPressed: () => onPicked(count),
          ),
      ],
    );
  }
}
