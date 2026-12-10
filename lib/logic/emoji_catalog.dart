/// Emoji-urile oferite de aplicație, grupurile lor și căutarea printre ele.
library;

// Pachetul cu lista tuturor emoji-urilor: caracterul, numele și grupul fiecăruia.
import 'package:emojis/emoji.dart';

/// Un grup de emoji-uri, afișat ca buton de filtrare, în ordinea butoanelor.
///
/// Un enum Dart poate avea câmpuri, ca un enum din Java: fiecare valoare își dă grupul din
/// pachet, numele afișat și emoji-ul care îl reprezintă.
enum EmojiCategory(final EmojiGroup group, final String label, final String icon) {
  /// Fețe, inimi și alte emoții.
  smileys(EmojiGroup.smileysEmotion, 'Smileys & Emotion', '😀'),

  /// Oameni, mâini și părți ale corpului.
  people(EmojiGroup.peopleBody, 'People & Body', '👋'),

  /// Animale și plante.
  animals(EmojiGroup.animalsNature, 'Animals & Nature', '🐶'),

  /// Mâncare și băuturi.
  food(EmojiGroup.foodDrink, 'Food & Drink', '🍕'),

  /// Sporturi, jocuri și evenimente.
  activities(EmojiGroup.activities, 'Activities', '⚽'),

  /// Vehicule, clădiri, vreme și locuri.
  travel(EmojiGroup.travelPlaces, 'Travel & Places', '✈️'),

  /// Obiecte de zi cu zi.
  objects(EmojiGroup.objects, 'Objects', '💡'),

  /// Semne și simboluri.
  symbols(EmojiGroup.symbols, 'Symbols', '🔣'),

  /// Steaguri de țări și alte steaguri.
  flags(EmojiGroup.flags, 'Flags', '🏁'),
}

/// Toate emoji-urile oferite de aplicație, în ordinea din pachet.
///
/// O variabilă globală `final` se calculează o singură dată, prima dată când e folosită.
final List<Emoji> catalogEmojis = List.unmodifiable(Emoji.all().where(_isOffered));

/// Spune dacă emoji-ul e oferit: nu e o piesă din grupul Component și nu e o variantă de nuanță
/// a pielii.
bool _isOffered(Emoji emoji) =>
    emoji.emojiGroup != EmojiGroup.component && !emoji.name.contains('skin tone');

/// Întoarce emoji-urile oferite al căror nume conține textul query, fără să țină cont de litere
/// mari sau mici.
///
/// Un query gol se potrivește cu toate emoji-urile. Când category este dat, întoarce doar
/// emoji-urile din acel grup.
List<Emoji> searchEmojis(String query, {EmojiCategory? category}) {
  // Textul căutat, fără spații la capete și cu litere mici, ca să se potrivească oricum e scris.
  final needle = query.trim().toLowerCase();

  // O listă construită cu for și if în interiorul parantezelor, ca list comprehension din Python.
  return [
    for (final emoji in catalogEmojis)
      if ((category == null || emoji.emojiGroup == category.group) &&
          emoji.name.toLowerCase().contains(needle))
        emoji,
  ];
}
