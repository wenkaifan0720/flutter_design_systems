// What people ask for as a value: its conditions, dates, JSON and the test of a
// row.
import 'dart:convert';

import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

typedef _Task = ({
  String? title,
  num? hours,
  DateTime? due,
  String? project,
  Set<String>? labels,
  bool? done,
  RawMoney? fee,
});

_Task _task({
  String? title,
  num? hours,
  DateTime? due,
  String? project,
  Set<String>? labels,
  bool? done,
  RawMoney? fee,
}) => (
  title: title,
  hours: hours,
  due: due,
  project: project,
  labels: labels,
  done: done,
  fee: fee,
);

final _fields = <RawFilterField<_Task>>[
  RawFilterField.text('title', label: 'Title', valueOf: (task) => task.title),
  RawFilterField.number('hours', label: 'Hours', valueOf: (task) => task.hours),
  RawFilterField.date('due', label: 'Due date', valueOf: (task) => task.due),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: const [RawFilterOption('guide', 'Field guide')],
    valueOf: (task) => task.project,
  ),
  RawFilterField.choices(
    'labels',
    label: 'Labels',
    valueOf: (task) => task.labels,
  ),
  RawFilterField.yesNo('done', label: 'Done', valueOf: (task) => task.done),
  RawFilterField.money(
    'fee',
    label: 'Fee',
    currency: 'EUR',
    valueOf: (task) => task.fee,
  ),
];

// A Wednesday.
final _today = DateTime(2026, 11, 18, 15, 30);

void main() {
  bool passes(RawFilter filter, _Task task) =>
      filter.matcher(_fields, currentDate: _today)(task);

  group('A condition', () {
    // The tasks of [all] that pass, by their place.
    List<int> passing(
      String field,
      RawFilterOperator operator,
      Object? value,
      List<_Task> all,
    ) {
      final test = RawFilterCondition(
        field,
        operator,
        value,
      ).matcher(_fields, currentDate: _today);
      return [
        for (final (i, task) in all.indexed)
          if (test(task)) i,
      ];
    }

    test('on text, in upper and lower case', () {
      final all = [
        _task(title: 'Print the map'),
        _task(title: 'map'),
        _task(title: ''),
        _task(),
      ];
      List<int> of(RawFilterOperator operator, [String? value]) =>
          passing('title', operator, value, all);
      expect(of(RawFilterOperator.contains, 'Map'), [0, 1]);
      expect(of(RawFilterOperator.notContains, 'PRINT'), [1, 2, 3]);
      expect(of(RawFilterOperator.startsWith, 'print'), [0]);
      expect(of(RawFilterOperator.equalTo, 'MAP'), [1]);
      expect(of(RawFilterOperator.notEqualTo, 'map'), [0, 2, 3]);
      expect(of(RawFilterOperator.empty), [2, 3]);
      expect(of(RawFilterOperator.notEmpty), [0, 1]);
    });

    test('on a number', () {
      final all = [
        for (final hours in [1, 2, 2.5, 5, null]) _task(hours: hours),
      ];
      List<int> of(RawFilterOperator operator, [Object? value]) =>
          passing('hours', operator, value, all);
      expect(of(RawFilterOperator.equalTo, 2.0), [1]);
      expect(of(RawFilterOperator.notEqualTo, 2), [0, 2, 3, 4]);
      expect(of(RawFilterOperator.greaterThan, 2), [2, 3]);
      expect(of(RawFilterOperator.atLeast, 2), [1, 2, 3]);
      expect(of(RawFilterOperator.lessThan, 2.5), [0, 1]);
      expect(of(RawFilterOperator.atMost, 2.5), [0, 1, 2]);
      expect(of(RawFilterOperator.between, (2, 5)), [1, 2, 3]);
      expect(of(RawFilterOperator.between, (5, 2)), [1, 2, 3]);
      expect(of(RawFilterOperator.empty), [4]);
      expect(of(RawFilterOperator.notEmpty), [0, 1, 2, 3]);
    });

    test('on an amount, which another currency never matches', () {
      final all = [
        for (final fee in const [
          RawMoney(1000, 'EUR'),
          RawMoney(2000, 'EUR'),
          RawMoney(2000, 'USD'),
          null,
        ])
          _task(fee: fee),
      ];
      List<int> of(RawFilterOperator operator, [Object? value]) =>
          passing('fee', operator, value, all);
      const ten = RawMoney(1000, 'EUR');
      expect(of(RawFilterOperator.equalTo, ten), [0]);
      expect(of(RawFilterOperator.notEqualTo, ten), [1, 2, 3]);
      expect(of(RawFilterOperator.greaterThan, ten), [1]);
      expect(of(RawFilterOperator.atMost, ten), [0]);
      expect(
        of(RawFilterOperator.between, (const RawMoney(5000, 'EUR'), ten)),
        [0, 1],
      );
      expect(of(RawFilterOperator.empty), [3]);
    });

    test('on a date, whatever the time of day', () {
      final all = [
        _task(due: DateTime(2026, 11, 15, 23, 59)),
        _task(due: DateTime(2026, 11, 16)),
        _task(due: DateTime(2026, 11, 22, 23, 59)),
        _task(due: DateTime(2026, 11, 23)),
        _task(),
      ];
      List<int> of(RawFilterOperator operator, [RawFilterDate? value]) =>
          passing('due', operator, value, all);
      const week = RawFilterDate.thisWeek();
      expect(of(RawFilterOperator.equalTo, week), [1, 2]);
      expect(of(RawFilterOperator.notEqualTo, week), [0, 3, 4]);
      expect(of(RawFilterOperator.before, week), [0]);
      expect(of(RawFilterOperator.after, week), [3]);
      expect(of(RawFilterOperator.empty), [4]);
      expect(of(RawFilterOperator.notEmpty), [0, 1, 2, 3]);
    });

    test('on one of several choices', () {
      final all = [
        for (final id in ['guide', 'shop', 'maps', null]) _task(project: id),
      ];
      List<int> of(RawFilterOperator operator, [Set<String>? value]) =>
          passing('project', operator, value, all);
      expect(of(RawFilterOperator.anyOf, {'guide', 'maps'}), [0, 2]);
      expect(of(RawFilterOperator.noneOf, {'guide', 'maps'}), [1, 3]);
      expect(of(RawFilterOperator.empty), [3]);
      expect(of(RawFilterOperator.notEmpty), [0, 1, 2]);
    });

    test('on several of several choices', () {
      final all = [
        _task(labels: {'review', 'planning'}),
        _task(labels: {'review'}),
        _task(labels: {}),
        _task(),
      ];
      List<int> of(RawFilterOperator operator, [Set<String>? value]) =>
          passing('labels', operator, value, all);
      const both = {'review', 'planning'};
      expect(of(RawFilterOperator.anyOf, both), [0, 1]);
      expect(of(RawFilterOperator.allOf, both), [0]);
      expect(of(RawFilterOperator.noneOf, both), [2, 3]);
      expect(of(RawFilterOperator.empty), [2, 3]);
      expect(of(RawFilterOperator.notEmpty), [0, 1]);
    });

    test('on yes or no', () {
      final all = [
        for (final done in [true, false, null]) _task(done: done),
      ];
      expect(passing('done', RawFilterOperator.equalTo, true, all), [0]);
      expect(passing('done', RawFilterOperator.equalTo, false, all), [1]);
    });

    test('that fits no field is an error, not a wider filter', () {
      for (final wrong in const [
        RawFilterCondition('colour', RawFilterOperator.empty),
        RawFilterCondition('title', RawFilterOperator.before, 'a'),
        RawFilterCondition('title', RawFilterOperator.contains),
        RawFilterCondition('title', RawFilterOperator.contains, ''),
        RawFilterCondition('hours', RawFilterOperator.equalTo, '2'),
        RawFilterCondition('hours', RawFilterOperator.between, 2),
        RawFilterCondition('hours', RawFilterOperator.equalTo, double.nan),
        RawFilterCondition('fee', RawFilterOperator.equalTo, 2),
        RawFilterCondition('fee', RawFilterOperator.between, (
          RawMoney(1, 'EUR'),
          RawMoney(2, 'USD'),
        )),
        RawFilterCondition('due', RawFilterOperator.equalTo, 'friday'),
        RawFilterCondition('project', RawFilterOperator.anyOf, <String>{}),
        RawFilterCondition('project', RawFilterOperator.allOf, {'guide'}),
      ]) {
        expect(
          () => wrong.matcher(_fields),
          throwsArgumentError,
          reason: '$wrong',
        );
      }
      expect(
        () => const RawFilterCondition('a', RawFilterOperator.empty).matcher(
          const <RawFilterField<_Task>>[RawFilterField.text('a', label: 'A')],
        ),
        throwsArgumentError,
      );
    });
  });

  group('A group', () {
    const long = RawFilterCondition('hours', RawFilterOperator.greaterThan, 2);
    const guide = RawFilterCondition('project', RawFilterOperator.anyOf, {
      'guide',
    });
    const titled = RawFilterCondition('title', RawFilterOperator.notEmpty);
    final both = _task(hours: 3, project: 'guide', title: 'a');
    final one = _task(hours: 3, title: 'a');

    test('asks for all or any', () {
      expect(passes(const RawFilterGroup.all([long, guide]), both), isTrue);
      expect(passes(const RawFilterGroup.all([long, guide]), one), isFalse);
      expect(passes(const RawFilterGroup.any([long, guide]), one), isTrue);
      expect(passes(const RawFilterGroup.any([long, guide]), _task()), isFalse);
      const inGroup = RawFilterGroup.all([
        titled,
        RawFilterGroup.any([guide, long]),
      ]);
      expect(passes(inGroup, one), isTrue);
      expect(passes(inGroup, _task(title: 'a')), isFalse);
      expect(inGroup.conditions, [titled, guide, long]);
    });

    test(
      'without conditions lets all pass, and counts for nothing in another',
      () {
        const none = RawFilterGroup.all([RawFilterGroup.any([])]);
        expect(none.isEmpty, isTrue);
        expect(passes(none, _task()), isTrue);
        const any = RawFilterGroup.any([RawFilterGroup.all([]), long]);
        expect(any.isNotEmpty, isTrue);
        expect(passes(any, _task()), isFalse);
        expect(passes(any, one), isTrue);
      },
    );
  });

  test('Two filters with the same content are equal', () {
    RawFilterGroup filter(Set<String> ids, {num hours = 2}) =>
        RawFilterGroup.all([
          RawFilterCondition('project', RawFilterOperator.anyOf, ids),
          RawFilterGroup.any([
            RawFilterCondition('hours', RawFilterOperator.between, (hours, 5)),
            RawFilterCondition(
              'due',
              RawFilterOperator.before,
              RawFilterDate.day(DateTime(2026, 3, 5, 12)),
            ),
          ]),
        ]);
    expect(filter({'a', 'b'}), filter({'b', 'a'}));
    expect(filter({'a', 'b'}).hashCode, filter({'b', 'a'}).hashCode);
    expect(jsonEncode(filter({'a', 'b'})), jsonEncode(filter({'b', 'a'})));
    expect(filter({'a'}), isNot(filter({'b'})));
    expect(filter({'a'}), isNot(filter({'a'}, hours: 3)));
    expect(const RawFilterGroup.all([]), isNot(const RawFilterGroup.any([])));
  });

  test('Two choices with the same id and name are equal', () {
    const option = RawFilterOption('a', 'Alpha', leading: SizedBox());
    expect(option, const RawFilterOption('a', 'Alpha'));
    expect(option.hashCode, const RawFilterOption('a', 'Alpha').hashCode);
    expect(option, isNot(const RawFilterOption('a', 'Beta')));
    expect(option, isNot(const RawFilterOption('b', 'Alpha')));
  });

  test('A date without its brackets is named as the mistake it is', () {
    expect(
      () => RawFilterCondition(
        'due',
        RawFilterOperator.before,
        RawFilterDate.today,
      ),
      throwsA(
        isAssertionError.having(
          (error) => '${error.message}',
          'message',
          contains('RawFilterDate.today()'),
        ),
      ),
    );
  });

  group('As JSON', () {
    final filter = RawFilterGroup.all([
      const RawFilterCondition('title', RawFilterOperator.contains, 'a "b" ü'),
      const RawFilterCondition('hours', RawFilterOperator.between, (2, 5.5)),
      const RawFilterCondition('labels', RawFilterOperator.empty),
      const RawFilterCondition('done', RawFilterOperator.equalTo, false),
      RawFilterGroup.any([
        const RawFilterCondition('hours', RawFilterOperator.atMost, 1),
        const RawFilterCondition('project', RawFilterOperator.noneOf, {
          'shop',
          'guide',
        }),
        RawFilterCondition(
          'due',
          RawFilterOperator.equalTo,
          RawFilterDate.day(DateTime(2026, 3, 5)),
        ),
      ]),
    ]);

    test('it is short, and the same when it is read', () {
      final text = jsonEncode(filter);
      expect(
        text,
        r'{"all":[["title","contains","a \"b\" ü"],'
        '["hours","between",[2,5.5]],["labels","empty"],'
        '["done","equalTo",false],{"any":[["hours","atMost",1],'
        '["project","noneOf",["guide","shop"]],'
        '["due","equalTo","2026-03-05"]]}]}',
      );
      void fails(Object? json) => fail('left out $json');
      expect(RawFilterGroup.fromJson(text, _fields, onLeftOut: fails), filter);
      expect(
        RawFilterGroup.fromJson(jsonDecode(text), _fields, onLeftOut: fails),
        filter,
      );
      final address = Uri(queryParameters: {'filter': text}).toString();
      expect(
        RawFilterGroup.fromJson(
          Uri.parse(address).queryParameters['filter'],
          _fields,
          onLeftOut: fails,
        ),
        filter,
      );
      expect(
        RawFilterGroup.fromJson(null, _fields, onLeftOut: fails),
        const RawFilterGroup.all([]),
      );
      // One condition alone.
      expect(
        RawFilterGroup.fromJson('["labels","empty"]', _fields),
        const RawFilterGroup.all([
          RawFilterCondition('labels', RawFilterOperator.empty),
        ]),
      );
    });

    test('an amount keeps its currency', () {
      const ten = RawMoney(1000, 'EUR');
      for (final filter in const [
        RawFilterGroup.all([
          RawFilterCondition('fee', RawFilterOperator.atLeast, ten),
        ]),
        RawFilterGroup.any([
          RawFilterCondition('fee', RawFilterOperator.between, (
            ten,
            RawMoney(2000, 'EUR'),
          )),
        ]),
      ]) {
        expect(RawFilterGroup.fromJson(jsonEncode(filter), _fields), filter);
      }
    });

    test('it says what it leaves out, and never throws', () {
      const kept = ['labels', 'empty'];
      for (final wrong in <Object?>[
        ['colour', 'empty'],
        ['title', 'is', 'a'],
        ['title', 'contains', ''],
        ['title', 'contains', 3],
        ['title', 'contains'],
        ['title', 'contains', 'a', 'b'],
        ['title', 'before', 'friday'],
        ['labels', 'empty', 'a'],
        ['hours', 'equalTo', '2'],
        ['hours', 'between', 2],
        [
          'hours',
          'between',
          [2],
        ],
        [
          'hours',
          'between',
          [2, null],
        ],
        ['fee', 'equalTo', 2],
        [
          'fee',
          'equalTo',
          {'minorUnits': 2},
        ],
        [
          'fee',
          'between',
          [
            {'minorUnits': 2, 'currency': 'EUR'},
            {'minorUnits': 2, 'currency': 'Euro'},
          ],
        ],
        ['due', 'before', 'someday'],
        ['due', 'before', 5],
        ['project', 'anyOf', 'guide'],
        ['project', 'anyOf', <Object?>[]],
        [
          'project',
          'anyOf',
          [1],
        ],
        [
          'project',
          'allOf',
          ['guide'],
        ],
        ['done', 'equalTo', 'yes'],
        <Object?>[],
        [3, 4],
        [null, null, null],
        {'none': <Object?>[]},
        {'all': <Object?>[], 'any': <Object?>[]},
        {'all': 3},
        'title',
        7,
        true,
        null,
      ]) {
        final left = <Object?>[];
        expect(
          RawFilterGroup.fromJson(
            jsonEncode({
              'any': [
                kept,
                {
                  'all': [wrong],
                },
              ],
            }),
            _fields,
            onLeftOut: left.add,
          ),
          const RawFilterGroup.any([
            RawFilterCondition('labels', RawFilterOperator.empty),
          ]),
          reason: '$wrong',
        );
        expect(left, [wrong]);
      }
      for (final text in ['', '{', 'null and more', '[']) {
        final left = <Object?>[];
        expect(
          RawFilterGroup.fromJson(text, _fields, onLeftOut: left.add),
          const RawFilterGroup.all([]),
        );
        expect(left, [text]);
      }
    });

    test('a thousand groups in each other are left out', () {
      final left = <Object?>[];
      final text = '${'{"all":[' * 1000}["labels","empty"]${']}' * 1000}';
      expect(
        RawFilterGroup.fromJson(text, _fields, onLeftOut: left.add).isEmpty,
        isTrue,
      );
      expect(left, hasLength(1));
    });
  });

  group('A date', () {
    void expectDays(
      RawFilterDate date,
      String json,
      String start, [
      String? end,
      DateTime? on,
    ]) {
      final range = date.rangeOn(on ?? _today);
      expect(
        range,
        RawDateRange(DateTime.parse(start), DateTime.parse(end ?? start)),
        reason: json,
      );
      expect(date.toJson(), json);
      expect(RawFilterDate.fromJson(json), date);
      expect(RawFilterDate.fromJson(json).hashCode, date.hashCode);
    }

    test('has the days it says', () {
      expectDays(const RawFilterDate.today(), 'today', '2026-11-18');
      expectDays(const RawFilterDate.daysFromToday(1), 'today+1', '2026-11-19');
      expectDays(
        const RawFilterDate.daysFromToday(-20),
        'today-20',
        '2026-10-29',
      );
      expectDays(
        const RawFilterDate.lastDays(7),
        'last7days',
        '2026-11-12',
        '2026-11-18',
      );
      expectDays(
        const RawFilterDate.nextDays(7),
        'next7days',
        '2026-11-18',
        '2026-11-24',
      );
      expectDays(
        const RawFilterDate.thisWeek(),
        'thisWeek:monday',
        '2026-11-16',
        '2026-11-22',
      );
      expectDays(
        const RawFilterDate.thisWeek(firstWeekday: DateTime.sunday),
        'thisWeek:sunday',
        '2026-11-15',
        '2026-11-21',
      );
      expectDays(
        const RawFilterDate.lastWeek(firstWeekday: DateTime.saturday),
        'lastWeek:saturday',
        '2026-11-07',
        '2026-11-13',
      );
      expectDays(
        const RawFilterDate.nextWeek(),
        'nextWeek:monday',
        '2026-11-23',
        '2026-11-29',
      );
      expectDays(
        RawFilterDate.day(DateTime(2026, 3, 5, 18)),
        '2026-03-05',
        '2026-03-05',
      );
      expectDays(
        RawFilterDate.range(DateTime(2026, 3, 9), DateTime(2026, 3, 5)),
        '2026-03-05/2026-03-09',
        '2026-03-05',
        '2026-03-09',
      );
      expect(
        RawFilterDate.range(DateTime(2026, 3, 5), DateTime(2026, 3, 5, 9)),
        RawFilterDate.day(DateTime(2026, 3, 5)),
      );
    });

    test('a weekday is today or one of the six days after', () {
      const friday = RawFilterDate.weekday(DateTime.friday);
      expectDays(friday, 'friday', '2026-11-20');
      expectDays(friday, 'friday', '2026-11-20', null, DateTime(2026, 11, 20));
      expectDays(friday, 'friday', '2026-11-27', null, DateTime(2026, 11, 21));
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
        final date = RawFilterDate.weekday(day).rangeOn(_today).start;
        expect(date.weekday, day);
        expect(
          date.difference(DateTime(2026, 11, 18)).inDays,
          inClosedOpenRange(0, 7),
        );
        expect(
          RawFilterDate.fromJson(RawFilterDate.weekday(day).toJson()),
          RawFilterDate.weekday(day),
        );
      }
    });

    test('months, quarters and years, over the end of a year', () {
      final january = DateTime(2028, 1, 31);
      void expectJanuary(
        RawFilterDate date,
        String json,
        String from,
        String to,
      ) => expectDays(date, json, from, to, january);
      expectJanuary(
        const RawFilterDate.thisMonth(),
        'thisMonth',
        '2028-01-01',
        '2028-01-31',
      );
      expectJanuary(
        const RawFilterDate.lastMonth(),
        'lastMonth',
        '2027-12-01',
        '2027-12-31',
      );
      // A leap year, from the last day of a longer month.
      expectJanuary(
        const RawFilterDate.nextMonth(),
        'nextMonth',
        '2028-02-01',
        '2028-02-29',
      );
      expectJanuary(
        const RawFilterDate.thisQuarter(),
        'thisQuarter',
        '2028-01-01',
        '2028-03-31',
      );
      expectJanuary(
        const RawFilterDate.lastQuarter(),
        'lastQuarter',
        '2027-10-01',
        '2027-12-31',
      );
      expectJanuary(
        const RawFilterDate.nextQuarter(),
        'nextQuarter',
        '2028-04-01',
        '2028-06-30',
      );
      expectJanuary(
        const RawFilterDate.thisYear(),
        'thisYear',
        '2028-01-01',
        '2028-12-31',
      );
      expectJanuary(
        const RawFilterDate.lastYear(),
        'lastYear',
        '2027-01-01',
        '2027-12-31',
      );
      expectJanuary(
        const RawFilterDate.nextYear(),
        'nextYear',
        '2029-01-01',
        '2029-12-31',
      );
      expectDays(
        const RawFilterDate.thisWeek(),
        'thisWeek:monday',
        '2027-12-27',
        '2028-01-02',
        DateTime(2028),
      );
    });

    test('is null for a text that is none', () {
      for (final json in <Object?>[
        null,
        3,
        '',
        'Friday',
        'today+',
        'today+123456',
        'last0days',
        'last7Days',
        'thisWeek',
        'thisWeek:',
        'thisWeek:noday',
        'thisMonth:monday',
        'thisDays',
        '2026-3-5',
        '2026-02-30',
        '2026-13-01',
        '2026-03-05T10:00',
        '2026-03-05/',
        '2026-03-05/2026-03-06/2026-03-07',
      ]) {
        expect(RawFilterDate.fromJson(json), isNull, reason: '$json');
      }
    });
  });

  test('A field offers the operators of its kind', () {
    List<RawFilterOperator> all(RawFilterField<Object> field) =>
        field.operators;
    expect(all(const RawFilterField.choice('a', label: 'A')), const [
      RawFilterOperator.anyOf,
      RawFilterOperator.noneOf,
      RawFilterOperator.empty,
      RawFilterOperator.notEmpty,
    ]);
    expect(
      all(const RawFilterField.choice('a', label: 'A', isRequired: true)),
      const [RawFilterOperator.anyOf, RawFilterOperator.noneOf],
    );
    expect(all(const RawFilterField.yesNo('a', label: 'A')), const [
      RawFilterOperator.equalTo,
    ]);
    expect(
      all(
        const RawFilterField.date(
          'a',
          label: 'A',
          operators: [RawFilterOperator.before, RawFilterOperator.empty],
        ),
      ),
      const [RawFilterOperator.before, RawFilterOperator.empty],
    );
    expect(
      () => all(
        const RawFilterField.date(
          'a',
          label: 'A',
          operators: [RawFilterOperator.contains],
        ),
      ),
      throwsAssertionError,
    );
  });
}
