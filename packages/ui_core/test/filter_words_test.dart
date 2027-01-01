// RawFilterWords: a condition as a sentence in every language.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/filter_texts.dart';
import 'package:ui_core/ui_core.dart';

const _fields = <RawFilterField<Object?>>[
  RawFilterField.text('title', label: 'Title'),
  RawFilterField.number('hours', label: 'Hours'),
  RawFilterField.money('fee', label: 'Fee', currency: 'EUR'),
  RawFilterField.date('due', label: 'Due date'),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: [
      RawFilterOption('guide', 'Field guide'),
      RawFilterOption('shop', 'Workshop'),
      RawFilterOption('park', 'Park'),
    ],
  ),
  RawFilterField.choices(
    'labels',
    label: 'Labels',
    options: [RawFilterOption('a', 'Alpha'), RawFilterOption('b', 'Beta')],
  ),
  RawFilterField.yesNo('done', label: 'Done'),
];

const _friday = RawFilterDate.weekday(DateTime.friday);

RawFilterWords _in(String language) =>
    RawFilterWords.forLocale(switch (language.split('_')) {
      [final code, final country] => Locale(code, country),
      _ => Locale(language),
    });

void main() {
  final en = _in('en');
  String say(RawFilter filter, [RawFilterWords? words]) =>
      (words ?? en).describe(filter, _fields);

  test('a condition of each kind', () {
    final said = <RawFilterCondition, String>{
      const RawFilterCondition('title', RawFilterOperator.contains, 'moss'):
          'Title: contains “moss”',
      const RawFilterCondition('title', RawFilterOperator.equalTo, 'moss'):
          'Title: “moss”',
      const RawFilterCondition('title', RawFilterOperator.empty):
          'Title: empty',
      const RawFilterCondition('hours', RawFilterOperator.greaterThan, 2.5):
          'Hours: more than 2.5',
      const RawFilterCondition('hours', RawFilterOperator.between, (5, 2)):
          'Hours: 2 to 5',
      const RawFilterCondition(
        'fee',
        RawFilterOperator.atLeast,
        RawMoney(8500, 'EUR'),
      ): 'Fee: at least €85.00',
      const RawFilterCondition('fee', RawFilterOperator.between, (
        RawMoney(900, 'EUR'),
        RawMoney(500, 'EUR'),
      )): 'Fee: €5.00 to €9.00',
      const RawFilterCondition('due', RawFilterOperator.before, _friday):
          'Due date: before Friday',
      const RawFilterCondition(
        'due',
        RawFilterOperator.equalTo,
        RawFilterDate.thisWeek(),
      ): 'Due date: this week',
      const RawFilterCondition('project', RawFilterOperator.anyOf, {
        'guide',
        'shop',
      }): 'Project: Field guide or Workshop',
      const RawFilterCondition('project', RawFilterOperator.anyOf, {
        'guide',
        'shop',
        'park',
      }): 'Project: Field guide, Workshop, or Park',
      const RawFilterCondition('project', RawFilterOperator.noneOf, {
        'guide',
        'shop',
      }): 'Project: not Field guide or Workshop',
      const RawFilterCondition('labels', RawFilterOperator.allOf, {'a', 'b'}):
          'Labels: Alpha and Beta',
      const RawFilterCondition('done', RawFilterOperator.equalTo, true):
          'Done: Yes',
    };
    for (final MapEntry(:key, :value) in said.entries) {
      expect(say(key), value);
    }
  });

  test('a filter of several conditions, and groups in it', () {
    const hours = RawFilterCondition('hours', RawFilterOperator.lessThan, 2);
    const due = RawFilterCondition('due', RawFilterOperator.before, _friday);
    expect(say(const RawFilterGroup.all([])), '');
    expect(say(const RawFilterGroup.any([due])), 'Due date: before Friday');
    expect(
      say(
        const RawFilterGroup.all([
          due,
          RawFilterGroup.any([hours, due]),
          RawFilterGroup.any([]),
        ]),
      ),
      'Due date: before Friday · '
      'Any of these (Hours: less than 2 · Due date: before Friday)',
    );
    expect(
      say(const RawFilterGroup.any([hours, due])),
      'Any of these: Hours: less than 2 · Due date: before Friday',
    );
  });

  test('the name of each date', () {
    final names = {
      const RawFilterDate.today(): 'today',
      const RawFilterDate.daysFromToday(1): 'tomorrow',
      const RawFilterDate.daysFromToday(-1): 'yesterday',
      const RawFilterDate.daysFromToday(3): 'in 3 days',
      const RawFilterDate.daysFromToday(-3): '3 days ago',
      const RawFilterDate.lastDays(1): 'last 1 day',
      const RawFilterDate.lastDays(7): 'last 7 days',
      const RawFilterDate.nextDays(30): 'next 30 days',
      const RawFilterDate.lastWeek(): 'last week',
      const RawFilterDate.nextMonth(): 'next month',
      const RawFilterDate.thisQuarter(): 'this quarter',
      const RawFilterDate.lastYear(): 'last year',
      RawFilterDate.day(DateTime(2026, 3, 5)): 'Mar 5, 2026',
      RawFilterDate.range(DateTime(2026, 3, 5), DateTime(2026, 3, 9)):
          'Mar 5, 2026 to Mar 9, 2026',
    };
    for (final MapEntry(:key, :value) in names.entries) {
      expect(en.dateLabel(key), value);
    }
  });

  test('the name of a date for a list begins with a capital letter', () {
    expect(en.dateTitle(const RawFilterDate.today()), 'Today');
    expect(en.dateTitle(_friday), 'Friday');
    expect(
      en.dateTitle(RawFilterDate.day(DateTime(2026, 3, 5))),
      'Mar 5, 2026',
    );
    // In each language by its own rules.
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      final words = RawFilterWords.forLocale(locale);
      for (final date in const [
        RawFilterDate.today(),
        RawFilterDate.thisWeek(),
      ]) {
        final label = words.dateLabel(date);
        final title = words.dateTitle(date);
        expect(title, isNotEmpty, reason: '$locale');
        expect(
          title.characters.skip(1).string,
          label.characters.skip(1).string,
          reason: '$locale',
        );
        if (locale.languageCode == 'tr' && label.startsWith('i')) {
          expect(title, startsWith('İ'));
        }
      }
    }
  });

  test('a choice whose name is not known never shows its id', () {
    String project({
      List<RawFilterOption> options = const [],
      FutureOr<RawFilterOption?> Function(String id)? optionOf,
    }) => en.describe(
      const RawFilterCondition('p', RawFilterOperator.anyOf, {'id-7'}),
      [
        RawFilterField.choice(
          'p',
          label: 'P',
          options: options,
          optionOf: optionOf,
        ),
      ],
    );
    expect(project(), 'P: …');
    expect(project(optionOf: (id) async => null), 'P: …');
    expect(project(optionOf: (id) async => throw StateError('gone')), 'P: …');
    expect(project(optionOf: (id) => RawFilterOption(id, 'Seven')), 'P: Seven');
    expect(project(optionOf: (id) => null), 'P: Unavailable');
    expect(
      project(options: const [RawFilterOption('id-8', 'Eight')]),
      'P: Unavailable',
    );
    // A field that the app no longer has.
    expect(
      say(const RawFilterCondition('gone', RawFilterOperator.empty)),
      'Unavailable: empty',
    );
  });

  test('the value before the operator, where the language has it so', () {
    const before = RawFilterCondition('due', RawFilterOperator.before, _friday);
    expect(say(before, _in('ja')), 'Due date：金曜日より前');
    expect(say(before, _in('tr')), 'Due date: Cuma öncesi');
    expect(say(before, _in('de')), 'Due date: vor Freitag');
    expect(_in('ja').operatorComesLast, isTrue);
    expect(_in('de').operatorComesLast, isFalse);
    expect(
      _in('ja').operatorLabel(RawFilterOperator.before, RawFilterKind.date),
      'より前',
    );
  });

  test('a Latin name keeps its place in Arabic', () {
    expect(
      say(
        const RawFilterCondition('project', RawFilterOperator.noneOf, {'shop'}),
        _in('ar'),
      ),
      '\u{2068}Project\u{2069}: ما عدا \u{2068}Workshop\u{2069}',
    );
    expect(
      say(
        const RawFilterCondition('project', RawFilterOperator.anyOf, {
          'shop',
          'park',
          'guide',
        }),
        _in('he'),
      ),
      'Project: \u{2068}Workshop\u{2069}, \u{2068}Park\u{2069} או '
      '\u{2068}Field guide\u{2069}',
    );
  });

  group('each language has every text:', () {
    final names = {
      for (final name in rawFilterTexts['en']!.keys) name.split('.').first,
    };
    for (final MapEntry(key: language, value: texts)
        in rawFilterTexts.entries) {
      test(language, () {
        expect(
          {for (final name in texts.keys) name.split('.').first}
            ..remove('valueFirst'),
          names,
        );
        expect(
          RawWidgetsLocalizations.supportedLocales.map((l) => '$l'),
          contains(language),
        );
        final words = _in(language);
        for (final operator in RawFilterOperator.values) {
          final text = texts[operator.name];
          if (text == null || !text.contains('{field}')) continue;
          expect('['.allMatches(text), hasLength(1), reason: text);
          expect(
            text,
            matches(
              operator.takesValue
                  ? RegExp(r'\[.+\].*\{value\}|\{value\}.*\[.+\]')
                  : RegExp(r'\[.+\]$'),
            ),
          );
        }
        for (final kind in RawFilterKind.values) {
          final labels = [
            for (final operator in [
              ...kind.operators,
              RawFilterOperator.empty,
              RawFilterOperator.notEmpty,
            ])
              words.operatorLabel(operator, kind),
          ];
          expect(labels, everyElement(isNotEmpty));
          expect(labels.toSet(), hasLength(labels.length), reason: '$labels');
        }
        for (final count in [1, 2, 3, 7, 14, 21, 30, 100]) {
          for (final date in [
            RawFilterDate.lastDays(count),
            RawFilterDate.nextDays(count),
            RawFilterDate.daysFromToday(count),
            RawFilterDate.daysFromToday(-count),
          ]) {
            final label = words.dateLabel(date);
            expect(label, isNotEmpty);
            expect(label, isNot(contains('{')));
            if (language != 'en') expect(label, isNot(en.dateLabel(date)));
          }
        }
        final said = words.describe(
          const RawFilterGroup.any([
            RawFilterCondition('title', RawFilterOperator.startsWith, 'a'),
            RawFilterCondition('hours', RawFilterOperator.between, (1, 2)),
            RawFilterCondition('due', RawFilterOperator.notEqualTo, _friday),
            RawFilterCondition('labels', RawFilterOperator.allOf, {'a', 'b'}),
            RawFilterCondition('done', RawFilterOperator.equalTo, false),
          ]),
          _fields,
        );
        expect(said, isNot(matches(r'[\[\]{}]')));
      });
    }
    test('and there are as many as of the others', () {
      expect(
        rawFilterTexts.keys.toSet(),
        RawWidgetsLocalizations.supportedLocales.map((l) => '$l').toSet(),
      );
    });
  });

  testWidgets('the language at a context, and a text of an app', (
    tester,
  ) async {
    late RawFilterWords words;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('fr'),
        delegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            words = _OwnWords.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(words.addFilterLabel, 'Affiner');
    expect(words.addGroupLabel, 'Ajouter un groupe');
    expect(
      say(
        const RawFilterCondition('title', RawFilterOperator.contains, 'x'),
        words,
      ),
      'Title\u{A0}: contient «\u{A0}x\u{A0}»',
    );
  });
}

class _OwnWords extends RawFilterWords {
  _OwnWords.of(super.context) : super.of();

  @override
  String get addFilterLabel => 'Affiner';
}
