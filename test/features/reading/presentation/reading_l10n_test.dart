import 'dart:convert';
import 'dart:io';

import 'package:evangelion/features/reading/presentation/reading_l10n.dart';
import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsAr ar = AppLocalizationsAr();

  group('the CTA caption', () {
    test('both arms, at a singular and a plural count', () {
      expect(en.quizCaption(3), 'quiz · 3 questions');
      expect(ar.quizCaption(3), 'اختبار · ٣ أسئلة');

      expect(en.quizCaption(1), 'quiz · 1 questions');
      expect(ar.quizCaption(1), 'اختبار · ١ أسئلة');
    });

    test('a count of zero is still a caption, and it is reachable', () {
      expect(en.quizCaption(0), 'quiz · 0 questions');
      expect(ar.quizCaption(0), 'اختبار · ٠ أسئلة');
      expect(en.quizCaption(0), isNot(en.quizCaption(1)));
    });

    test('the separator is U+00B7, and NOT the ARABIC COMMA', () {
      const String separator = ' · ';
      expect(separator.runes, <int>[
        0x20,
        0x00B7,
        0x20,
      ], reason: 'U+0020 · U+00B7 · U+0020, exactly as `:1347` writes it');
      expect(en.quizCaption(1).contains(separator), isTrue);
      expect(ar.quizCaption(1).contains(separator), isTrue);
      expect(
        en.quizCaption(1).contains('،'),
        isFalse,
        reason: 'the Arabic arm keeps the prototype\'s middle dot too',
      );
      expect(ar.quizCaption(1).contains('،'), isFalse);

      expect(
        en.quizCaption(1).split(separator),
        hasLength(2),
        reason: 'two clauses, one separator, no more',
      );
    });

    test('the numeral is the ARM\'s, and U+0663 is Arabic-block', () {
      expect(ar.quizCaption(3).runes.where(_isArabicIndicDigit), <int>[
        0x0663,
      ], reason: 'U+0663, and it is the only digit in the Arabic caption');
      expect(en.quizCaption(3).runes.where(_isAsciiDigit), <int>[
        0x33,
      ], reason: 'U+0033 on the Latin arm, and it is the only one there too');
      expect(
        ar.quizCaption(3).contains('3'),
        isFalse,
        reason:
            'an ASCII digit on the Arabic arm is the §2.1 numeral regression',
      );
      expect(en.quizCaption(3), isNot(contains('٣')));
    });

    test(
      'and the caption carries no duration, because the payload has none',
      () {
        expect(
          en.quizCaption(5),
          isNot(contains('5 questions · about a minute')),
          reason:
              'the prototype\'s literal was false by a factor of five anyway',
        );
        expect(en.quizCaption(5).contains('min'), isFalse);
        expect(en.quizCaption(5).contains('minute'), isFalse);
      },
    );
  });

  group('listeningUnavailable — the suffix is a PARAMETER', () {
    test('both arms, with the prototype\'s own em dash', () {
      expect(
        en.listeningUnavailable(en.readingUnavailableSuffix),
        'listen — unavailable in this build',
      );
      expect(
        ar.listeningUnavailable(ar.readingUnavailableSuffix),
        'استمع — غير متاح في هذه النسخة',
      );

      expect(' — '.runes, <int>[0x20, 0x2014, 0x20]);
      expect(en.listeningUnavailable('X').runes, contains(0x2014));
    });

    test(
      'and the method must not PICK a suffix — the three screens differ',
      () {
        const String sentinel = 'ZZZ-SENTINEL';
        expect(en.listeningUnavailable(sentinel), 'listen — $sentinel');
        expect(ar.listeningUnavailable(sentinel), 'استمع — $sentinel');
        expect(
          en.listeningUnavailable(sentinel),
          isNot(en.listeningUnavailable(en.readingUnavailableSuffix)),
        );

        expect(
          en.listeningUnavailable('a'),
          isNot(en.listeningUnavailable('b')),
        );
      },
    );
  });

  group('the six new rows take NO placeholder, on either arm', () {
    test('neither a `{…}` slot nor a `placeholders` block, in either ARB', () {
      const List<String> sources = <String>[
        'readingVerses',
        'readingQuiz',
        'readingQuestions',
        'readingListen',
        'readingBookmarkOn',
        'readingBookmarkOff',
      ];
      for (final String arm in <String>['en', 'ar']) {
        final Map<String, dynamic> table = _arb(arm);
        for (final String key in sources) {
          expect(
            table[key],
            isA<String>().having(
              (String value) => value.contains('{'),
              'contains a placeholder',
              isFalse,
            ),
            reason: '`$arm.$key` must be a whole literal',
          );
          expect(
            table[key],
            isA<String>().having(
              (String value) => value.isNotEmpty,
              'is non-empty',
              isTrue,
            ),
            reason: '`$arm.$key` renders nothing on screen if it is blank',
          );
          expect(
            (table['@$key'] as Map<String, dynamic>?)?['placeholders'],
            isNull,
            reason:
                '`$arm.@$key` declares placeholders, which is the shape '
                '`reading_l10n.dart` refuses: the composition is Dart\'s and the '
                'reason is the Latin-script gate a placeholder name would fail',
          );
        }
      }
    });

    test('and none of the six holds a digit, on either arm', () {
      const List<String> rows = <String>[
        'readingVerses',
        'readingQuiz',
        'readingQuestions',
        'readingListen',
        'readingBookmarkOn',
        'readingBookmarkOff',
      ];
      for (final String arm in <String>['en', 'ar']) {
        final Map<String, dynamic> table = _arb(arm);
        for (final String key in rows) {
          expect(
            RegExp(r'[0-9٠-٩]').hasMatch(table[key] as String),
            isFalse,
            reason:
                'ar/en `$arm.$key` holds a digit — every number on this screen is '
                'composed by `digits`, and a literal one is a count nobody measured',
          );
        }
      }
    });
  });

  group('the ARB citation hygiene', () {
    test('and the two stale lines an earlier phase carried in are gone', () {
      final Map<String, dynamic> en = _arb('en');
      expect(
        ((en['@homeSecondsOfSilence']! as Map<String, dynamic>)['description']!
            as String),
        contains('redesign.html:970'),
        reason: '`secs:` is on `:970`, beside `selah:`',
      );
      expect(
        ((en['@authEnterTheWord']! as Map<String, dynamic>)['description']!
            as String),
        isNot(contains('redesign.html:954')),
        reason: '`enter:` is on `:965`, beside `listen:`',
      );
    });
  });

  group('the strings that name `/reading`\'s controls', () {
    test('every interactive node has a name that is not its glyph', () {
      expect(en.readingBack, isNotEmpty);
      expect(en.readingTextSize, isNotEmpty);
      expect(en.readingBookmark, isNotEmpty);

      expect(
        en.readingTextSize,
        isNot('Aa'),
        reason:
            'and if it ever were, the glyph would need to be the name and the '
            'widget would have to change',
      );
    });

    test(
      'the unavailable reason is appended by the CALL SITE, not baked in',
      () {
        expect(
          en.readingBookmark,
          isNot(contains(en.readingUnavailableSuffix)),
        );
        expect(
          en.readingBookmark,
          isNot(contains(ar.readingUnavailableSuffix)),
        );
        expect(en.readingUnavailableSuffix, isNotEmpty);
      },
    );

    test('and `readingTextSize` and `readingFontSize` stay TWO keys', () {
      expect(en.readingTextSize, isNot(en.readingFontSize));
      expect(ar.readingTextSize, isNot(ar.readingFontSize));
    });

    test(
      'the bookmark has an ON and an OFF word, and they are not each other',
      () {
        expect(en.readingBookmarkOn, 'bookmarked');
        expect(en.readingBookmarkOff, 'bookmark removed');
        expect(ar.readingBookmarkOn, 'تم الحفظ');
        expect(ar.readingBookmarkOff, 'أُزيل الحفظ');
        expect(en.readingBookmarkOn, isNot(en.readingBookmarkOff));
        expect(ar.readingBookmarkOn, isNot(ar.readingBookmarkOff));

        expect(en.readingBookmarkOn, isNot(contains('✦')));
      },
    );
  });
}

Map<String, dynamic> _arb(String arm) =>
    jsonDecode(File('lib/l10n/app_$arm.arb').readAsStringSync())
        as Map<String, dynamic>;

bool _isArabicIndicDigit(int rune) => 0x0660 <= rune && rune <= 0x0669;

bool _isAsciiDigit(int rune) => 0x30 <= rune && rune <= 0x39;
