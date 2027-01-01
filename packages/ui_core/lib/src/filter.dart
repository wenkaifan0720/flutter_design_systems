/// Conditions that people put together and an app applies to its own rows.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'calendar.dart';
import 'combobox.dart' show RawOptionSearch;
import 'internal/announce.dart';
import 'internal/dates.dart';
import 'internal/filter_texts.dart';
import 'internal/key_owner.dart';
import 'internal/period_names.dart';
import 'internal/templates.dart';
import 'localizations.dart' show RawTranslations, RawWidgetsLocalizations;
import 'money.dart';
import 'money_field.dart';
import 'motion.dart' show RawMotion;
import 'number_field.dart';
import 'pressable.dart';
import 'roving_focus.dart';
import 'tap_target.dart';
import 'type_to_find.dart';

part 'filter_editor.dart';
part 'filter_value.dart';
part 'filter_words.dart';

/// How a [RawFilterCondition] compares a field with its value.
///
/// A new one can come in a minor version, so keep a last case for them in a
/// `switch` of your own.
///
/// {@category Forms & fields}
enum RawFilterOperator {
  /// It is the value. Text is the same in upper and lower case, and a date is
  /// one of the value's days.
  equalTo,

  /// It isn't the value.
  notEqualTo,

  /// The value is in the text.
  contains,

  /// The value isn't in the text.
  notContains,

  /// The text begins with the value.
  startsWith,

  /// The number or amount is greater.
  greaterThan,

  /// The number is the same or greater.
  atLeast,

  /// The number is smaller.
  lessThan,

  /// The number is the same or smaller.
  atMost,

  /// The number is one of the two in the value, or between them.
  between,

  /// The date is before the first of the value's days.
  before,

  /// The date is after the last of the value's days.
  after,

  /// It is one of the value's choices, or has at least one of them.
  anyOf,

  /// It has all of the value's choices.
  allOf,

  /// It is or has none of the value's choices.
  noneOf,

  /// There is nothing in the field. The condition has no value.
  empty,

  /// There is something in the field. The condition has no value.
  notEmpty;

  /// Whether a condition with it has a value: all but [empty] and [notEmpty].
  bool get takesValue => this != empty && this != notEmpty;
}

/// What a [RawFilterField] holds, which decides how it can be compared and how
/// a design system lets people give a value.
///
/// A new one can come in a minor version.
///
/// {@category Forms & fields}
enum RawFilterKind {
  /// Text. The value of a condition is a [String].
  text([
    RawFilterOperator.contains,
    RawFilterOperator.notContains,
    RawFilterOperator.startsWith,
    RawFilterOperator.equalTo,
    RawFilterOperator.notEqualTo,
  ]),

  /// A number. The value is a [num], and two of them, `(2, 5)`, for
  /// [RawFilterOperator.between].
  number([
    RawFilterOperator.equalTo,
    RawFilterOperator.notEqualTo,
    RawFilterOperator.greaterThan,
    RawFilterOperator.atLeast,
    RawFilterOperator.lessThan,
    RawFilterOperator.atMost,
    RawFilterOperator.between,
  ]),

  /// An amount of money. The value is a [RawMoney], and two of them for
  /// [RawFilterOperator.between]. An amount in another currency is never the
  /// same, greater or smaller.
  money([
    RawFilterOperator.equalTo,
    RawFilterOperator.notEqualTo,
    RawFilterOperator.greaterThan,
    RawFilterOperator.atLeast,
    RawFilterOperator.lessThan,
    RawFilterOperator.atMost,
    RawFilterOperator.between,
  ]),

  /// A day. The value is a [RawFilterDate].
  date([
    RawFilterOperator.equalTo,
    RawFilterOperator.notEqualTo,
    RawFilterOperator.before,
    RawFilterOperator.after,
  ]),

  /// One of several choices. The value is a `Set<String>` of their ids.
  choice([RawFilterOperator.anyOf, RawFilterOperator.noneOf]),

  /// Several of several choices. The value is a `Set<String>` of their ids.
  choices([
    RawFilterOperator.anyOf,
    RawFilterOperator.allOf,
    RawFilterOperator.noneOf,
  ]),

  /// Yes or no. The value is a [bool].
  yesNo([RawFilterOperator.equalTo]);

  const RawFilterKind(this.operators);

  /// The operators it has, the first one chosen at first. A field that can be
  /// empty has [RawFilterOperator.empty] and [RawFilterOperator.notEmpty] too.
  final List<RawFilterOperator> operators;
}

/// One choice of a [RawFilterField]. Two are equal with the same [id] and
/// [label], whatever their [leading].
///
/// {@category Forms & fields}
@immutable
class RawFilterOption {
  /// The choice [id], called [label].
  const RawFilterOption(this.id, this.label, {this.leading});

  /// What a condition keeps, such as the id of a project.
  final String id;

  /// Its name.
  final String label;

  /// Shown before the name, such as an icon or the picture of a person.
  final Widget? leading;

  @override
  bool operator ==(Object other) =>
      other is RawFilterOption && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);

  @override
  String toString() => 'RawFilterOption($id, $label)';
}

/// What people can ask of a row of type [T], such as when a task is due.
///
/// Your app names its fields once, and gives them to each filter over the same
/// rows. `valueOf` reads the field of a row for [RawFilter.matcher]; an app
/// whose server does the filtering leaves it out.
///
/// ```dart
/// class Task {
///   const Task(this.title, this.due);
///
///   final String title;
///   final DateTime due;
/// }
///
/// final fields = <RawFilterField<Task>>[
///   RawFilterField.text(
///     'title',
///     label: 'Title',
///     valueOf: (task) => task.title,
///   ),
///   RawFilterField.date(
///     'due',
///     label: 'Due date',
///     valueOf: (task) => task.due,
///   ),
/// ];
/// ```
///
/// {@category Forms & fields}
@immutable
class RawFilterField<T> {
  /// A field with text.
  const RawFilterField.text(
    this.id, {
    required this.label,
    this.isRequired = false,
    this._operators,
    String? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.text,
       options = const [],
       search = null,
       optionOf = null,
       currency = null;

  /// A field with a number.
  const RawFilterField.number(
    this.id, {
    required this.label,
    this.isRequired = false,
    this._operators,
    num? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.number,
       options = const [],
       search = null,
       optionOf = null,
       currency = null;

  /// A field with an amount of money. People give theirs in [currency], the
  /// ISO 4217 code of one such as 'EUR'.
  const RawFilterField.money(
    this.id, {
    required this.label,
    required String this.currency,
    this.isRequired = false,
    this._operators,
    RawMoney? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.money,
       options = const [],
       search = null,
       optionOf = null;

  /// A field with a date. Its day is the one the [DateTime] has in its own time
  /// zone, so give a time in UTC as `toLocal()`.
  const RawFilterField.date(
    this.id, {
    required this.label,
    this.isRequired = false,
    this._operators,
    DateTime? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.date,
       options = const [],
       search = null,
       optionOf = null,
       currency = null;

  /// A field with one of several choices, such as a project or a person.
  ///
  /// Give all [options], or [search] to find them while people type.
  const RawFilterField.choice(
    this.id, {
    required this.label,
    this.options = const [],
    this.search,
    this.optionOf,
    this.isRequired = false,
    this._operators,
    String? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.choice,
       currency = null;

  /// A field with several of several choices, such as labels.
  ///
  /// Give all [options], or [search] to find them while people type.
  const RawFilterField.choices(
    this.id, {
    required this.label,
    this.options = const [],
    this.search,
    this.optionOf,
    this.isRequired = false,
    this._operators,
    Iterable<String>? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.choices,
       currency = null;

  /// A field with yes or no. A row with null is neither.
  const RawFilterField.yesNo(
    this.id, {
    required this.label,
    this.isRequired = true,
    this._operators,
    bool? Function(T row)? this._valueOf,
  }) : kind = RawFilterKind.yesNo,
       options = const [],
       search = null,
       optionOf = null,
       currency = null;

  // [field] with the names of its choices from [optionOf].
  RawFilterField._named(RawFilterField<Object?> field, this.optionOf)
    : id = field.id,
      label = field.label,
      kind = field.kind,
      isRequired = field.isRequired,
      options = field.options,
      search = field.search,
      currency = field.currency,
      _operators = field._operators,
      _valueOf = null;

  /// What a condition keeps of it, such as the name of a column.
  final String id;

  /// Its name.
  final String label;

  /// What it holds.
  final RawFilterKind kind;

  /// Whether every row has a value, so that nobody is offered "is empty".
  final bool isRequired;

  /// The currency of the amounts that people give; null for another [kind].
  final String? currency;

  /// The choices.
  final List<RawFilterOption> options;

  /// Finds the choices for what people type; null searches [options].
  final RawOptionSearch<RawFilterOption>? search;

  /// The choice with an id that isn't in [options], so that a saved condition
  /// has its name.
  final FutureOr<RawFilterOption?> Function(String id)? optionOf;

  final List<RawFilterOperator>? _operators;
  final Object? Function(T row)? _valueOf;

  /// The operators people can choose, those of its [kind] unless you gave
  /// others. The first one is chosen at first.
  List<RawFilterOperator> get operators {
    final own = _operators;
    if (own == null) {
      return isRequired ? kind.operators : [...kind.operators, ..._emptiness];
    }
    assert(own.isNotEmpty, 'The field "$id" has no operators.');
    assert(
      own.every(_has),
      'A field of the kind $kind has only ${kind.operators} and $_emptiness.',
    );
    return own;
  }

  bool _has(RawFilterOperator operator) =>
      !operator.takesValue || kind.operators.contains(operator);

  // The choice with [id], a future while its name isn't known, and null when
  // there is no such choice.
  FutureOr<RawFilterOption?> _choice(String id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    final optionOf = this.optionOf;
    if (optionOf != null) return optionOf(id);
    return options.isEmpty || search != null ? _unknown : null;
  }

  static final Future<RawFilterOption?> _unknown =
      Completer<RawFilterOption?>().future;

  // Whether a condition on it can have them.
  bool _fits(RawFilterOperator operator, Object? value) {
    if (!_has(operator)) return false;
    if (!operator.takesValue) return value == null;
    return switch (kind) {
      RawFilterKind.text => value is String && value.isNotEmpty,
      RawFilterKind.number =>
        operator == RawFilterOperator.between
            ? value is (num, num) && value.$1.isFinite && value.$2.isFinite
            : value is num && value.isFinite,
      RawFilterKind.money =>
        operator == RawFilterOperator.between
            ? value is (RawMoney, RawMoney) &&
                  value.$1.currency == value.$2.currency
            : value is RawMoney,
      RawFilterKind.date => value is RawFilterDate,
      RawFilterKind.choice ||
      RawFilterKind.choices => value is Set<String> && value.isNotEmpty,
      RawFilterKind.yesNo => value is bool,
    };
  }

  @override
  String toString() => 'RawFilterField.${kind.name}($id, $label)';
}

const List<RawFilterOperator> _emptiness = [
  RawFilterOperator.empty,
  RawFilterOperator.notEmpty,
];

enum _Period { days, weekday, last, next, week, month, quarter, year, fixed }

/// The value of a condition on a date: one day or several, such as "Friday",
/// "the last 7 days" or "this week".
///
/// It stays what it says. Saved on a Monday, "before Friday" is about another
/// Friday a week later; [rangeOn] counts the days from the day you give. Only
/// [RawFilterDate.day] and [RawFilterDate.range] are always the same days.
///
/// ```dart
/// const RawFilterCondition(
///   'due',
///   RawFilterOperator.before,
///   RawFilterDate.weekday(DateTime.friday),
/// )
/// ```
///
/// {@category Forms & fields}
@immutable
final class RawFilterDate {
  const RawFilterDate._(this._period, this._count, [this._firstWeekday = 0])
    : _from = null,
      _to = null;

  RawFilterDate._fixed(DateTime a, DateTime b)
    : _period = _Period.fixed,
      _count = 0,
      _firstWeekday = 0,
      _from = dateOnly(a.isAfter(b) ? b : a),
      _to = dateOnly(a.isAfter(b) ? a : b);

  /// Always the same [day].
  RawFilterDate.day(DateTime day) : this._fixed(day, day);

  /// Always the same days, from [start] to [end], both included.
  RawFilterDate.range(DateTime start, DateTime end) : this._fixed(start, end);

  /// Today.
  const RawFilterDate.today() : this._(_Period.days, 0);

  /// The day that is [days] after today: 1 is tomorrow and -1 yesterday.
  const RawFilterDate.daysFromToday(int days) : this._(_Period.days, days);

  /// The next day that is a [weekday], from [DateTime.monday] to
  /// [DateTime.sunday]: today, if today is one, else one of the six days after.
  const RawFilterDate.weekday(int weekday)
    : assert(weekday >= DateTime.monday && weekday <= DateTime.sunday),
      _period = _Period.weekday,
      _count = weekday,
      _firstWeekday = 0,
      _from = null,
      _to = null;

  /// The last [days] days. Today is the last of them, so the last 7 days are
  /// today and the six days before.
  const RawFilterDate.lastDays(int days)
    : assert(days > 0),
      _period = _Period.last,
      _count = days,
      _firstWeekday = 0,
      _from = null,
      _to = null;

  /// The next [days] days. Today is the first of them, so the next 7 days are
  /// today and the six days after.
  const RawFilterDate.nextDays(int days)
    : assert(days > 0),
      _period = _Period.next,
      _count = days,
      _firstWeekday = 0,
      _from = null,
      _to = null;

  /// The seven days of this week, which begins on [firstWeekday].
  ///
  /// It is kept with the value, so that somebody in another country and a
  /// server count the same days.
  const RawFilterDate.thisWeek({int firstWeekday = DateTime.monday})
    : this._(_Period.week, 0, firstWeekday);

  /// The seven days of the week before this one.
  const RawFilterDate.lastWeek({int firstWeekday = DateTime.monday})
    : this._(_Period.week, -1, firstWeekday);

  /// The seven days of the week after this one.
  const RawFilterDate.nextWeek({int firstWeekday = DateTime.monday})
    : this._(_Period.week, 1, firstWeekday);

  /// This month, from its first day to its last.
  const RawFilterDate.thisMonth() : this._(_Period.month, 0);

  /// The month before this one.
  const RawFilterDate.lastMonth() : this._(_Period.month, -1);

  /// The month after this one.
  const RawFilterDate.nextMonth() : this._(_Period.month, 1);

  /// This quarter, such as 1 January to 31 March.
  const RawFilterDate.thisQuarter() : this._(_Period.quarter, 0);

  /// The quarter before this one.
  const RawFilterDate.lastQuarter() : this._(_Period.quarter, -1);

  /// The quarter after this one.
  const RawFilterDate.nextQuarter() : this._(_Period.quarter, 1);

  /// This year, from 1 January to 31 December.
  const RawFilterDate.thisYear() : this._(_Period.year, 0);

  /// The year before this one.
  const RawFilterDate.lastYear() : this._(_Period.year, -1);

  /// The year after this one.
  const RawFilterDate.nextYear() : this._(_Period.year, 1);

  /// The date that [toJson] wrote, or null for anything else.
  static RawFilterDate? fromJson(Object? json) {
    if (json is! String) return null;
    if (json == 'today') return const RawFilterDate.today();
    if (_weekdays.indexOf(json) case final at when at >= 0) {
      return RawFilterDate.weekday(at + 1);
    }
    if (_daysPattern.firstMatch(json) case final match?) {
      final days = int.parse(match[2]!);
      return RawFilterDate.daysFromToday(match[1] == '-' ? -days : days);
    }
    if (_countPattern.firstMatch(json) case final match?) {
      final days = int.parse(match[2]!);
      if (days == 0) return null;
      return match[1] == 'last'
          ? RawFilterDate.lastDays(days)
          : RawFilterDate.nextDays(days);
    }
    if (_periodPattern.firstMatch(json) case final match?) {
      final period = _Period.values.byName(match[2]!.toLowerCase());
      final first = match[3] == null ? 0 : _weekdays.indexOf(match[3]!) + 1;
      if ((period == _Period.week) != (first > 0)) return null;
      return RawFilterDate._(period, _which.indexOf(match[1]!) - 1, first);
    }
    final days = [for (final day in json.split('/')) _dayFrom(day)];
    return switch (days) {
      [final day?] => RawFilterDate.day(day),
      [final start?, final end?] => RawFilterDate.range(start, end),
      _ => null,
    };
  }

  /// Whether it is a single day, as "today" and "Friday" are and "this week"
  /// isn't.
  bool get isSingleDay => switch (_period) {
    _Period.days || _Period.weekday => true,
    _Period.last || _Period.next => _count == 1,
    _Period.fixed => _from == _to,
    _ => false,
  };

  final _Period _period;
  // How many days, which weekday, or how many periods after this one.
  final int _count;
  final int _firstWeekday;
  final DateTime? _from, _to;

  /// Its days when today is [currentDate], with both ends.
  RawDateRange rangeOn(DateTime currentDate) {
    final today = dateOnly(currentDate);
    DateTime day(int after) =>
        DateTime(today.year, today.month, today.day + after);
    // The first of the month that is [after] months after [month].
    DateTime month(int after, [int? month]) =>
        DateTime(today.year, (month ?? today.month) + after);
    RawDateRange named(RawNamedDateRange range, DateTime on) =>
        range.rangeOf(on, _firstWeekday);
    return switch (_period) {
      _Period.fixed => RawDateRange(_from!, _to),
      _Period.days => RawDateRange(day(_count), day(_count)),
      _Period.weekday => RawDateRange(
        day((_count - today.weekday) % 7),
        day((_count - today.weekday) % 7),
      ),
      _Period.last => RawDateRange(day(1 - _count), today),
      _Period.next => RawDateRange(today, day(_count - 1)),
      _Period.week => named(
        const RawNamedDateRange.thisWeek(),
        day(7 * _count),
      ),
      _Period.month => named(
        const RawNamedDateRange.thisMonth(),
        month(_count),
      ),
      _Period.quarter => named(
        const RawNamedDateRange.thisQuarter(),
        month(3 * _count),
      ),
      _Period.year => named(
        const RawNamedDateRange.thisYear(),
        month(12 * _count, 1),
      ),
    };
  }

  /// A short text: "friday", "last7days", "thisWeek:monday", "2026-03-05" or
  /// "2026-03-05/2026-03-09".
  String toJson() => switch (_period) {
    _Period.fixed when _from == _to => _dayText(_from!),
    _Period.fixed => '${_dayText(_from!)}/${_dayText(_to!)}',
    _Period.days when _count == 0 => 'today',
    _Period.days => 'today${_count > 0 ? '+' : ''}$_count',
    _Period.weekday => _weekdays[_count - 1],
    _Period.last => 'last${_count}days',
    _Period.next => 'next${_count}days',
    _Period.week => '${_which[_count + 1]}Week:${_weekdays[_firstWeekday - 1]}',
    _Period.month => '${_which[_count + 1]}Month',
    _Period.quarter => '${_which[_count + 1]}Quarter',
    _Period.year => '${_which[_count + 1]}Year',
  };

  static const _which = ['last', 'this', 'next'];
  static const _weekdays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];
  // Five digits, more than 270 years, are enough and always a date.
  static final _daysPattern = RegExp(r'^today([+-])(\d{1,5})$');
  static final _countPattern = RegExp(r'^(last|next)(\d{1,5})days$');
  static final _periodPattern = RegExp(
    r'^(last|this|next)(Week|Month|Quarter|Year)(?::([a-z]+))?$',
  );
  static final _dayPattern = RegExp(r'^(\d{4})-(\d\d)-(\d\d)$');

  static String _dayText(DateTime day) {
    String digits(int n, int width) => '$n'.padLeft(width, '0');
    return '${digits(day.year, 4)}-${digits(day.month, 2)}-'
        '${digits(day.day, 2)}';
  }

  // Null too for a day there isn't, such as 30 February.
  static DateTime? _dayFrom(String text) {
    final match = _dayPattern.firstMatch(text);
    if (match == null) return null;
    final [year, month, day] = [
      for (var i = 1; i <= 3; i++) int.parse(match[i]!),
    ];
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }

  @override
  bool operator ==(Object other) =>
      other is RawFilterDate &&
      other._period == _period &&
      other._count == _count &&
      other._firstWeekday == _firstWeekday &&
      other._from == _from &&
      other._to == _to;

  @override
  int get hashCode => Object.hash(_period, _count, _firstWeekday, _from, _to);

  @override
  String toString() => 'RawFilterDate(${toJson()})';
}

/// What people ask for: a [RawFilterCondition], or a [RawFilterGroup] of
/// several.
///
/// It is a plain value of your app: equal to another with the same content, and
/// written down with [toJson]. It knows the ids of the fields alone. To apply it
/// to rows use [matcher]; to make a query of it, walk it with a `switch`.
///
/// {@category Forms & fields}
@immutable
sealed class RawFilter {
  const RawFilter();

  /// All conditions in it, also those of groups in groups.
  Iterable<RawFilterCondition> get conditions;

  /// Whether there is no condition in it, so that every row passes.
  bool get isEmpty => conditions.isEmpty;

  /// Whether there is a condition in it.
  bool get isNotEmpty => !isEmpty;

  /// It as JSON, for `jsonEncode`. [RawFilterGroup.fromJson] reads it.
  Object toJson();

  /// Returns a test for rows, such as for `tasks.where(filter.matcher(fields))`.
  ///
  /// Dates are counted from [currentDate], today if null. A row with nothing in
  /// the field passes [RawFilterOperator.notEqualTo] and the other opposites. It
  /// throws an [ArgumentError] for a condition that doesn't fit [fields], rather
  /// than passing rows nobody asked for. [RawFilterGroup.fromJson] makes none.
  bool Function(T row) matcher<T>(
    List<RawFilterField<T>> fields, {
    DateTime? currentDate,
  }) =>
      _compile<T>({
        for (final field in fields) field.id: field,
      }, currentDate ?? DateTime.now()) ??
      (_) => true;

  // Null when there is no condition in it.
  bool Function(T row)? _compile<T>(
    Map<String, RawFilterField<T>> fields,
    DateTime today,
  );
}

/// One condition, such as "Due date: before Friday".
///
/// {@category Forms & fields}
final class RawFilterCondition extends RawFilter {
  /// Compares [field] with [value] by [operator].
  const RawFilterCondition(this.field, this.operator, [this.value])
    : assert(
        value is! Function,
        'The value is a function. Write RawFilterDate.today(), not '
        'RawFilterDate.today.',
      );

  /// The [RawFilterField.id] of the field.
  final String field;

  /// How they are compared.
  final RawFilterOperator operator;

  /// What the field is compared with. [RawFilterKind] says of which type it is;
  /// null for an operator without one.
  final Object? value;

  @override
  Iterable<RawFilterCondition> get conditions => [this];

  @override
  List<Object?> toJson() => [
    field,
    operator.name,
    if (operator.takesValue)
      switch (value) {
        final Set<String> ids => ids.toList()..sort(),
        (final num a, final num b) => [a, b],
        final RawMoney money => money.toJson(),
        (final RawMoney a, final RawMoney b) => [a.toJson(), b.toJson()],
        final RawFilterDate date => date.toJson(),
        final value => value,
      },
  ];

  // Null for what none of the fields can have.
  static RawFilterCondition? _from(
    List<Object?> json,
    Map<String, RawFilterField<Object?>> fields,
  ) {
    final field = fields[json.firstOrNull];
    final operator = json.length < 2
        ? null
        : RawFilterOperator.values.asNameMap()[json[1]];
    if (field == null || operator == null || json.length > 3) return null;
    final written = json.elementAtOrNull(2);
    final value = switch (field.kind) {
      _ when !operator.takesValue => written,
      RawFilterKind.number when operator == RawFilterOperator.between =>
        switch (written) {
          [final num a, final num b] => (a, b),
          _ => null,
        },
      RawFilterKind.money when operator == RawFilterOperator.between =>
        switch (written) {
          [final a, final b] => (_moneyFrom(a), _moneyFrom(b)),
          _ => null,
        },
      RawFilterKind.money => _moneyFrom(written),
      RawFilterKind.date => RawFilterDate.fromJson(written),
      RawFilterKind.choice || RawFilterKind.choices => switch (written) {
        final List<Object?> ids when ids.every((id) => id is String) =>
          ids.cast<String>().toSet(),
        _ => null,
      },
      _ => written,
    };
    return field._fits(operator, value)
        ? RawFilterCondition(field.id, operator, value)
        : null;
  }

  static RawMoney? _moneyFrom(Object? json) => switch (json) {
    {'minorUnits': final num minorUnits, 'currency': final String currency}
        when minorUnits.isFinite && currency.length == 3 =>
      RawMoney(minorUnits.toInt(), currency),
    _ => null,
  };

  @override
  bool Function(T row) _compile<T>(
    Map<String, RawFilterField<T>> fields,
    DateTime today,
  ) {
    final field = fields[this.field];
    if (field == null) {
      throw ArgumentError.value(this.field, 'field', 'None of the fields has');
    }
    if (!field._fits(operator, value)) {
      throw ArgumentError.value(
        value,
        'value',
        'Not for $operator of a ${field.kind}',
      );
    }
    final read = field._valueOf;
    if (read == null) {
      throw ArgumentError.notNull('valueOf of the field "${field.id}"');
    }
    final test = _test(field.kind, today);
    return (row) => test(read(row));
  }

  bool Function(Object? of) _test(RawFilterKind kind, DateTime today) {
    switch (operator) {
      case RawFilterOperator.empty:
        return _isNothing;
      case RawFilterOperator.notEmpty:
        return (of) => !_isNothing(of);
      // Each opposite, so that it takes in the rows with nothing there.
      case RawFilterOperator.notEqualTo:
        return _not(RawFilterOperator.equalTo, kind, today);
      case RawFilterOperator.notContains:
        return _not(RawFilterOperator.contains, kind, today);
      case RawFilterOperator.noneOf:
        return _not(RawFilterOperator.anyOf, kind, today);
      case _:
    }
    final bool Function(Object of) some = switch (value) {
      final String text => _testText(text.toLowerCase()),
      final num number => _testNumber(number),
      (final num a, final num b) => _testRange(a, b),
      final RawMoney money => _testMoney(
        money.currency,
        _testNumber(money.minorUnits),
      ),
      (final RawMoney a, final RawMoney b) => _testMoney(
        a.currency,
        _testRange(a.minorUnits, b.minorUnits),
      ),
      final RawFilterDate date => _testDate(date.rangeOn(today)),
      final Set<String> ids when operator == RawFilterOperator.allOf => (
        of,
      ) => (of as Iterable<String>).toSet().containsAll(ids),
      final Set<String> ids => (
        of,
      ) => of is Iterable<String> ? of.any(ids.contains) : ids.contains(of),
      final value => (of) => of == value,
    };
    return (of) => of != null && some(of);
  }

  bool Function(Object? of) _not(
    RawFilterOperator opposite,
    RawFilterKind kind,
    DateTime today,
  ) {
    final test = RawFilterCondition(field, opposite, value)._test(kind, today);
    return (of) => !test(of);
  }

  bool Function(Object of) _testText(String text) => switch (operator) {
    RawFilterOperator.contains => (of) => (of as String).toLowerCase().contains(
      text,
    ),
    RawFilterOperator.startsWith => (
      of,
    ) => (of as String).toLowerCase().startsWith(text),
    _ => (of) => (of as String).toLowerCase() == text,
  };

  bool Function(Object of) _testNumber(num number) => switch (operator) {
    RawFilterOperator.greaterThan => (of) => (of as num) > number,
    RawFilterOperator.atLeast => (of) => (of as num) >= number,
    RawFilterOperator.lessThan => (of) => (of as num) < number,
    RawFilterOperator.atMost => (of) => (of as num) <= number,
    _ => (of) => of == number,
  };

  static bool Function(Object of) _testRange(num a, num b) =>
      (of) => (of as num) >= math.min(a, b) && of <= math.max(a, b);

  static bool Function(Object of) _testMoney(
    String currency,
    bool Function(Object of) test,
  ) =>
      (of) => (of as RawMoney).currency == currency && test(of.minorUnits);

  bool Function(Object of) _testDate(RawDateRange days) => switch (operator) {
    RawFilterOperator.before => (of) => dateOnly(
      of as DateTime,
    ).isBefore(days.start),
    RawFilterOperator.after => (of) => dateOnly(
      of as DateTime,
    ).isAfter(days.end!),
    _ => (of) => days.contains(of as DateTime),
  };

  static bool _isNothing(Object? of) => switch (of) {
    null => true,
    final String text => text.isEmpty,
    final Iterable<Object?> all => all.isEmpty,
    _ => false,
  };

  @override
  bool operator ==(Object other) =>
      other is RawFilterCondition &&
      other.field == field &&
      other.operator == operator &&
      switch ((other.value, value)) {
        (final Set<String> a, final Set<String> b) => setEquals(a, b),
        (final a, final b) => a == b,
      };

  @override
  int get hashCode => Object.hash(field, operator, switch (value) {
    final Set<String> ids => Object.hashAllUnordered(ids),
    final value => value,
  });

  @override
  String toString() =>
      'RawFilterCondition($field, ${operator.name}'
      '${operator.takesValue ? ', $value' : ''})';
}

/// Several conditions, of which a row has to pass all or any. A group can have
/// groups in it.
///
/// ```dart
/// const RawFilterGroup.all([
///   RawFilterCondition(
///     'due',
///     RawFilterOperator.before,
///     RawFilterDate.weekday(DateTime.friday),
///   ),
///   RawFilterGroup.any([
///     RawFilterCondition('project', RawFilterOperator.anyOf, {
///       'guide',
///       'shop',
///     }),
///     RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
///   ]),
/// ])
/// ```
///
/// {@category Forms & fields}
final class RawFilterGroup extends RawFilter {
  /// A row has to pass all of [filters]. Without any, every row passes.
  const RawFilterGroup.all(this.filters) : isAny = false;

  /// A row has to pass one of [filters]. Without any, every row passes.
  const RawFilterGroup.any(this.filters) : isAny = true;

  /// The filter that [toJson] wrote, as JSON or as its text, such as from an
  /// address. Null is a filter without conditions.
  ///
  /// It never throws. A condition that [fields] don't have, or with a value that
  /// doesn't fit, is left out, which can let more rows pass than somebody asked
  /// for. So tell them when [onLeftOut] is called, with the JSON of each. The
  /// ids of choices aren't looked up, as yours may still be loading.
  factory RawFilterGroup.fromJson(
    Object? json,
    List<RawFilterField<Object?>> fields, {
    ValueChanged<Object?>? onLeftOut,
  }) {
    Object? read = json;
    if (json is String) {
      try {
        read = jsonDecode(json);
      } on FormatException {
        onLeftOut?.call(json);
        return const RawFilterGroup.all([]);
      }
    }
    if (read == null) return const RawFilterGroup.all([]);
    final filter = _read(
      read,
      {for (final field in fields) field.id: field},
      onLeftOut,
      0,
    );
    return switch (filter) {
      null => const RawFilterGroup.all([]),
      final RawFilterGroup group => group,
      final RawFilterCondition condition => RawFilterGroup.all([condition]),
    };
  }

  // Deeper groups than anybody makes, such as in an address made to do harm.
  static const _mostLevels = 32;

  static RawFilter? _read(
    Object? json,
    Map<String, RawFilterField<Object?>> fields,
    ValueChanged<Object?>? onLeftOut,
    int level,
  ) {
    final List<Object?>? all = switch (json) {
      {'all': final List<Object?> filters} when json.length == 1 => filters,
      {'any': final List<Object?> filters} when json.length == 1 => filters,
      _ => null,
    };
    if (all != null && level < _mostLevels) {
      final filters = [
        for (final filter in all) ?_read(filter, fields, onLeftOut, level + 1),
      ];
      if (filters.isEmpty && level > 0) return null;
      return (json! as Map).containsKey('any')
          ? RawFilterGroup.any(filters)
          : RawFilterGroup.all(filters);
    }
    final condition = json is List<Object?>
        ? RawFilterCondition._from(json, fields)
        : null;
    if (condition == null) onLeftOut?.call(json);
    return condition;
  }

  /// The conditions and groups in it, in the order they show.
  final List<RawFilter> filters;

  /// Whether passing one of [filters] is enough.
  final bool isAny;

  @override
  Iterable<RawFilterCondition> get conditions =>
      filters.expand((filter) => filter.conditions);

  @override
  Map<String, Object?> toJson() => {
    isAny ? 'any' : 'all': [for (final filter in filters) filter.toJson()],
  };

  @override
  bool Function(T row)? _compile<T>(
    Map<String, RawFilterField<T>> fields,
    DateTime today,
  ) {
    final tests = [
      for (final filter in filters) ?filter._compile<T>(fields, today),
    ];
    return switch (tests) {
      [] => null,
      [final only] => only,
      _ when isAny => (row) => tests.any((test) => test(row)),
      _ => (row) => tests.every((test) => test(row)),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RawFilterGroup &&
      other.isAny == isAny &&
      listEquals(other.filters, filters);

  @override
  int get hashCode => Object.hash(isAny, Object.hashAll(filters));

  @override
  String toString() => 'RawFilterGroup.${isAny ? 'any' : 'all'}($filters)';
}
