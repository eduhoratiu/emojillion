// Pachetul cu lista emoji-urilor, pentru clasa Emoji și grupurile ei.
import 'package:emojis/emoji.dart';

// Instrumentele pentru teste: group, test, expect.
import 'package:flutter_test/flutter_test.dart';

import 'package:emojillion/logic/emoji_catalog.dart';

/// Caracterele emoji-urilor din listă, ca rezultatele testelor să fie ușor de citit.
List<String> _chars(List<Emoji> emojis) => [for (final emoji in emojis) emoji.char];

/// Teste pentru lista de emoji-uri și pentru căutare; rulează cu `flutter test`.
void main() {
  // group adună sub un nume comun testele care verifică același lucru.
  group('catalogEmojis', () {
    test('hides the Component group', () {
      expect(catalogEmojis.where((emoji) => emoji.emojiGroup == EmojiGroup.component), isEmpty);
    });

    test('hides skin tone variants but keeps the base emoji', () {
      expect(catalogEmojis.where((emoji) => emoji.name.contains('skin tone')), isEmpty);
      expect(_chars(catalogEmojis), contains('👌'));
    });

    test('has a category for every offered group', () {
      // Un set construit cu for, ca lista din searchEmojis; un set nu are elemente duplicate.
      final categoryGroups = {for (final category in EmojiCategory.values) category.group};
      expect(categoryGroups, containsAll({for (final emoji in catalogEmojis) emoji.emojiGroup}));
    });
  });

  group('searchEmojis', () {
    test('matches part of the name', () {
      expect(_chars(searchEmojis('piz')), ['🍕']);
    });

    test('ignores case and surrounding spaces', () {
      expect(_chars(searchEmojis('  PIZ ')), ['🍕']);
    });

    test('returns every emoji for an empty query', () {
      expect(searchEmojis(''), hasLength(catalogEmojis.length));
    });

    test('combines the query with the category', () {
      final cats = searchEmojis('cat', category: EmojiCategory.smileys);

      // Fețele de pisică sunt în grupul Smileys, iar pisica 🐈 este în grupul Animals.
      expect(cats, isNotEmpty);
      expect(cats.every((emoji) => emoji.emojiGroup == EmojiGroup.smileysEmotion), isTrue);
      expect(_chars(cats), isNot(contains('🐈')));
      expect(_chars(searchEmojis('cat', category: EmojiCategory.animals)), contains('🐈'));
    });

    test('returns an empty list when nothing matches', () {
      expect(searchEmojis('no such emoji'), isEmpty);
    });
  });
}
