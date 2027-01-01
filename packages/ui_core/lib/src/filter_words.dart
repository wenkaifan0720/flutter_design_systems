part of 'filter.dart';

/// The texts of a filter in the app's language, such as "Due date: before
/// Friday".
///
/// [describe] says a whole filter, such as for a list of saved ones:
///
/// ```dart
/// Text(RawFilterWords.of(context).describe(filter, fields))
/// ```
///
/// They come in the 30 languages of [RawWidgetsLocalizations], and in English
/// where that is in English. To change one, extend the class and give your own to
/// the filter's editor:
///
/// ```dart
/// class TaskFilterWords extends RawFilterWords {
///   TaskFilterWords.of(super.context) : super.of();
///
///   @override
///   String get addFilterLabel => 'Narrow down';
/// }
/// ```
///
/// {@category Localization}
class RawFilterWords {
  /// The texts for the language at [context].
  RawFilterWords.of(BuildContext context)
    : _locale = Localizations.maybeLocaleOf(context),
      _texts = RawTranslations.of(context, rawFilterTexts),
      _words = RawWidgetsLocalizations.of(context);

  /// The texts for [locale], where there is no context.
  RawFilterWords.forLocale(Locale locale)
    : _locale = locale,
      _texts = RawTranslations.forLocale(locale, rawFilterTexts),
      _words = RawWidgetsLocalizations.forLocale(locale);

  final Locale? _locale;
  final RawTranslations _texts;
  final RawWidgetsLocalizations _words;

  // The text called [name], with its places.
  String _text(String name) =>
      _texts.text(name, rawFilterTexts['en']![name] ?? '');

  String _filled(String name, Map<String, String> values) =>
      fillTemplate(_text(name), (place) => values[place]);

  // The form of [name] for [count].
  String _counted(String name, int count) {
    final form = '$name.${pluralCategory(_text('plural'), count)}';
    final own = _texts.text(form, _texts.text(name, ''));
    return fillTemplate(
      own.isEmpty ? _text(form) : own,
      (_) => _words.formatDecimal(count),
    );
  }

  /// Whether the operator stands after the value, as in Japanese: "Friday,
  /// before". An editor puts its controls in this order.
  bool get operatorComesLast => _text('valueFirst').isNotEmpty;

  /// The button that adds a condition.
  String get addFilterLabel => _text('addFilter');

  /// The button that adds a group of conditions.
  String get addGroupLabel => _text('addGroup');

  /// The name of a group: "All of these", or "Any of these" for [isAny].
  String groupLabel({required bool isAny}) => _text(isAny ? 'any' : 'all');

  /// The name of the control that chooses a condition's field.
  String get fieldLabel => _text('field');

  /// The name of the control that chooses a condition's operator.
  String get operatorFieldLabel => _text('condition');

  /// The value true.
  String get yesLabel => _text('yes');

  /// The value false.
  String get noLabel => _text('no');

  /// Stands for a choice that is no longer there.
  String get unavailableLabel => _text('unavailable');

  /// What a screen reader says when [name] was removed.
  String removedLabel(String name) => _filled('removed', {'name': name});

  /// The name of [operator] for a field of [kind], such as "before".
  String operatorLabel(RawFilterOperator operator, RawFilterKind kind) =>
      switch ((operator, kind)) {
        (RawFilterOperator.equalTo, _) ||
        (RawFilterOperator.anyOf, RawFilterKind.choice) => _text('is'),
        (RawFilterOperator.notEqualTo, _) ||
        (RawFilterOperator.noneOf, RawFilterKind.choice) => _text('isNot'),
        (
          RawFilterOperator.between ||
              RawFilterOperator.anyOf ||
              RawFilterOperator.allOf ||
              RawFilterOperator.noneOf,
          _,
        ) =>
          _text(operator.name),
        _ => _inBrackets.firstMatch(_text(operator.name))![1]!,
      };

  /// The name of [date], such as "this week" or "last 7 days".
  String dateLabel(RawFilterDate date) {
    final count = date._count;
    return switch (date._period) {
      _Period.fixed when date._from == date._to => _words.formatMediumDate(
        date._from!,
      ),
      _Period.fixed => _words.chartRangeLabel(
        _words.formatMediumDate(date._from!),
        _words.formatMediumDate(date._to!),
      ),
      _Period.days => switch (count) {
        -1 => _text('yesterday'),
        0 => _text('today'),
        1 => _text('tomorrow'),
        _ when count < 0 => _counted('daysAgo', -count),
        _ => _counted('inDays', count),
      },
      _Period.weekday => _words.formatWeekday(count),
      _Period.last => _counted('lastDays', count),
      _Period.next => _counted('nextDays', count),
      _Period.week => _text('${RawFilterDate._which[count + 1]}Week'),
      _Period.month => _text('${RawFilterDate._which[count + 1]}Month'),
      _Period.quarter => _text('${RawFilterDate._which[count + 1]}Quarter'),
      _Period.year => _text('${RawFilterDate._which[count + 1]}Year'),
    };
  }

  /// [dateLabel] with a capital letter, for a list of dates.
  String dateTitle(RawFilterDate date) {
    final label = dateLabel(date).characters;
    return '${upperCaseFor(label.take(1).string, _locale)}${label.skip(1)}';
  }

  /// What [filter] asks for, such as "Due date: before Friday". It is empty for
  /// a filter without conditions.
  ///
  /// The names of fields and choices come from [fields]. "…" stands for a choice
  /// whose name isn't known yet: [RawFilterField.options] is empty, or
  /// [RawFilterField.optionOf] is still loading it. When you have it, let
  /// [RawFilterField.optionOf] return it at once and call this again.
  String describe(RawFilter filter, List<RawFilterField<Object?>> fields) =>
      _describe(filter, {for (final field in fields) field.id: field}, 0);

  String _describe(
    RawFilter filter,
    Map<String, RawFilterField<Object?>> fields,
    int level,
  ) {
    switch (filter) {
      case RawFilterCondition():
        return _sentence(filter, fields[filter.field]);
      case RawFilterGroup(:final isAny):
        final parts = [
          for (final part in filter.filters)
            if (part.isNotEmpty) _describe(part, fields, level + 1),
        ];
        if (parts.length < 2) return parts.firstOrNull ?? '';
        final all = parts.join(' · ');
        final name = groupLabel(isAny: isAny);
        return level > 0
            ? '$name ($all)'
            : isAny
            ? '$name: $all'
            : all;
    }
  }

  String _sentence(
    RawFilterCondition condition,
    RawFilterField<Object?>? field,
  ) {
    final RawFilterCondition(:operator, :value) = condition;
    String said({bool all = false}) => switch (value) {
      null => '',
      final String text => _filled('quote', {'text': text}),
      final num number => _words.formatDecimal(number),
      (final num a, final num b) => _words.chartRangeLabel(
        _words.formatDecimal(math.min(a, b)),
        _words.formatDecimal(math.max(a, b)),
      ),
      final RawMoney money => _words.formatMoney(money),
      (final RawMoney a, final RawMoney b) => _words.chartRangeLabel(
        _words.formatMoney(a.minorUnits > b.minorUnits ? b : a),
        _words.formatMoney(a.minorUnits > b.minorUnits ? a : b),
      ),
      final RawFilterDate date => dateLabel(date),
      final bool yes => yes ? yesLabel : noLabel,
      final Set<String> ids => _list([
        for (final id in ids) _optionLabel(field, id),
      ], all ? 'and' : 'or'),
      _ => '$value',
    };
    final template = _text(switch (operator) {
      RawFilterOperator.equalTo ||
      RawFilterOperator.between ||
      RawFilterOperator.anyOf ||
      RawFilterOperator.allOf => 'equal',
      RawFilterOperator.notEqualTo || RawFilterOperator.noneOf => 'not',
      _ => operator.name,
    });
    return fillTemplate(
      template.replaceAll(_brackets, ''),
      (place) => switch (place) {
        'field' => field?.label ?? unavailableLabel,
        'all' => said(all: true),
        _ => said(all: operator == RawFilterOperator.allOf),
      },
    );
  }

  String _optionLabel(RawFilterField<Object?>? field, String id) {
    final found = field?._choice(id);
    if (found is RawFilterOption) return found.label;
    if (found is! Future<RawFilterOption?>) return unavailableLabel;
    found.ignore();
    return '…';
  }

  // "A, B or C" with [word] 'or', "A, B and C" with 'and'.
  String _list(List<String> names, String word) {
    if (names.length == 1) return names.single;
    // The whole sentence first, so that each name keeps its place in it.
    var text = '{0}';
    for (var i = 1; i < names.length; i++) {
      final join = names.length == 2
          ? word
          : i == names.length - 1
          ? '${word}Last'
          : '${word}List';
      text = _text(join).replaceFirst('{a}', text).replaceFirst('{b}', '{$i}');
    }
    return fillTemplate(text, (place) => names[int.parse(place)]);
  }

  static final _inBrackets = RegExp(r'\[(.+)\]');
  static final _brackets = RegExp(r'[\[\]]');
}
