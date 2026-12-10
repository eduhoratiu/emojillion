/// Trimiterea și copierea textului cu emoji-uri.
library;

// kIsWeb spune dacă aplicația rulează în browser.
import 'package:flutter/foundation.dart';

// Serviciile platformei; de aici folosim clipboard-ul.
import 'package:flutter/services.dart';

// Pachetul care deschide fereastra de partajare a sistemului: WhatsApp, e-mail și altele.
import 'package:share_plus/share_plus.dart';

/// Ce s-a întâmplat după o trimitere sau o copiere.
enum SendOutcome {
  /// Textul a fost trimis, sau utilizatorul a închis fereastra de partajare; nu e nimic de afișat.
  done,

  /// Textul a fost copiat în clipboard.
  copied,

  /// Trimiterea sau copierea nu a reușit, de obicei fiindcă textul e prea lung.
  failed,
}

/// Întoarce emoji-ul repetat de count ori, fără nimic între copii.
///
/// În Dart, un text înmulțit cu un număr se repetă: 'ab' * 3 dă 'ababab', ca în Python.
String repeatEmoji(String emoji, int count) => emoji * count;

/// Copiază textul în clipboard și întoarce copied sau failed.
Future<SendOutcome> copyText(String text) async {
  // try/catch prinde orice eroare a clipboard-ului, ca aplicația să nu se oprească.
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return SendOutcome.copied;
  } catch (error) {
    return SendOutcome.failed;
  }
}

/// Deschide fereastra de partajare cu textul dat.
///
/// În browser, dacă partajarea nu e posibilă, textul se copiază în locul ei.
Future<SendOutcome> shareText(String text) async {
  try {
    // Fără mailToFallbackEnabled: false, pachetul ar deschide în browser un e-mail cu tot textul.
    await SharePlus.instance.share(ShareParams(text: text, mailToFallbackEnabled: false));
    return SendOutcome.done;
  } catch (error) {
    // Pe Android, eroarea vine de obicei de la un text prea lung; copierea ar avea aceeași limită.
    return kIsWeb ? copyText(text) : SendOutcome.failed;
  }
}
