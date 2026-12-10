/// Numărul de emoji-uri: limitele lui, citirea din text și afișarea lui.
library;

/// Cel mai mic număr de emoji-uri permis.
const int minCount = 1;

/// Cel mai mare număr de emoji-uri permis: un milion, de unde vine și numele aplicației.
const int maxCount = 1000000;

/// Numerele oferite ca butoane de alegere rapidă, în ordinea butoanelor.
const List<int> quickPickCounts = [10, 100, 1000, 1000000];

/// Citește numărul din text și întoarce null dacă textul nu e un număr între minCount și maxCount.
///
/// Tipul int? (cu semnul întrebării) înseamnă că funcția poate întoarce și null, ca un Integer
/// din Java care poate lipsi.
int? parseCount(String text) {
  // tryParse întoarce null în loc să arunce o eroare când textul nu e un număr.
  final count = int.tryParse(text.trim());

  if (count == null || count < minCount || count > maxCount) return null;
  return count;
}

/// Scrie numărul cu virgulă între grupurile de câte trei cifre, de exemplu 1,000,000.
String formatCount(int count) {
  final digits = count.toString();
  final buffer = StringBuffer();

  // Parcurge cifrele de la stânga și pune o virgulă înainte de fiecare grup de trei de la dreapta.
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Scrie numărul pe scurt pentru butoanele de alegere rapidă, de exemplu 1K sau 1M.
String formatShortCount(int count) {
  // ~/ este împărțirea întreagă din Dart, ca / între doi int în Java.
  if (count >= 1000000 && count % 1000000 == 0) return '${count ~/ 1000000}M';
  if (count >= 1000 && count % 1000 == 0) return '${count ~/ 1000}K';
  return count.toString();
}
