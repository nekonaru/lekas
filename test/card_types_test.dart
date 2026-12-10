import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/card_types.dart';

void main() {
  group('typed answers', () {
    test('case, spacing and a trailing period are forgiven', () {
      expect(typedMatches('Mitochondria', '  mitochondria '), isTrue);
      expect(typedMatches('Hukum Ohm', 'hukum   ohm'), isTrue);
      expect(typedMatches('Fotosintesis.', 'fotosintesis'), isTrue);
      expect(typedMatches('Kloroplas', 'klorofil'), isFalse);
    });

    test('an empty expected answer never matches', () {
      expect(typedMatches('', ''), isFalse);
      expect(typedMatches('   ', 'x'), isFalse);
    });

    test('normalizeAnswer collapses whitespace', () {
      expect(normalizeAnswer('  A  B '), 'a b');
    });

    test('typed is one of the card kinds', () {
      expect(kCardKinds, contains('typed'));
    });
  });

  test('choices split on semicolons and ignore blanks', () {
    expect(
      parseChoices('A; B ;; C'),
      ['A', 'B', 'C'],
    );
    expect(parseChoices(null), isEmpty);
  });

  test('answer must match a listed option, case-insensitively', () {
    expect(choiceMatches('A; B; C', 'B', ' b '), isTrue);
    expect(choiceMatches('A; B; C', 'D', 'D'), isFalse);
    expect(choiceMatches('A; B', 'B', 'Z'), isFalse);
  });

  test('cloze blank detection uses the four-underscore marker', () {
    expect(hasClozeBlank('Ibu kota Indonesia ____ Jakarta'), isTrue);
    expect(hasClozeBlank('Ibu kota Indonesia Jakarta'), isFalse);
  });

  test('order steps and pairs parse from the front field', () {
    expect(parseOrderSteps('Iris\nTumis\nSajikan'), ['Iris', 'Tumis', 'Sajikan']);
    expect(parsePairs('Air|H2O\nGaram|NaCl'), [
      (prompt: 'Air', answer: 'H2O'),
      (prompt: 'Garam', answer: 'NaCl'),
    ]);
  });
}
