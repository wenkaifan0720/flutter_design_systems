// An app that changes one text of RawWidgetsLocalizations: the others stay in
// the user's language, in ui_core and in a design system's own texts.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _AppTexts extends DefaultRawWidgetsLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get searchFieldLabel => 'Find it';
}

class _Delegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _Delegate(this.texts);

  final RawWidgetsLocalizations Function(Locale locale) texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(texts(locale));

  @override
  bool shouldReload(_Delegate old) => false;
}

/// Some texts of each kind: plain, with a name, a number or a count, and
/// numbers and dates.
Map<String, Object?> _some(RawWidgetsLocalizations l) => {
  'cancelButtonLabel': l.cancelButtonLabel,
  'selectAllButtonLabel': l.selectAllButtonLabel,
  'positionLabel': l.positionLabel(2, 5),
  'removeForLabel': l.removeForLabel('Plan.pdf'),
  'nightCountLabel': l.nightCountLabel(3),
  'commandPaletteResultsMessage': l.commandPaletteResultsMessage(2),
  'formatDecimal': l.formatDecimal(1234.5),
  'parseDecimal': l.parseDecimal('1,5'),
  'formatPercent': l.formatPercent(0.42),
  'formatFullDate': l.formatFullDate(DateTime(2026, 11, 9)),
  'formatMediumDate': l.formatMediumDate(DateTime(2026, 11, 9)),
  'formatShortMonth': l.formatShortMonth(DateTime(2026, 11, 9)),
  'formatTimeOfDay': l.formatTimeOfDay(const RawTimeOfDay(hour: 9, minute: 5)),
  'dateFieldPattern': l.dateFieldPattern,
  'firstDayOfWeek': l.firstDayOfWeek,
  'formatFileSize': l.formatFileSize(1572864),
  'tourStepLabel': l.tourStepLabel(2, 5),
  'datePickerHelpText': l.datePickerHelpText,
};

Future<T> _read<T>(
  WidgetTester tester,
  Locale locale,
  RawWidgetsLocalizations Function(Locale locale) texts,
  T Function(BuildContext context) read, {
  TargetPlatform? platform,
}) async {
  late T found;
  final reader = Builder(
    builder: (context) {
      found = read(context);
      return const SizedBox();
    },
  );
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: [_Delegate(texts), DefaultWidgetsLocalizations.delegate],
      child: platform == null
          ? reader
          : RawPlatformScope(platform: platform, child: reader),
    ),
  );
  return found;
}

void main() {
  test('one text is the app\'s, the others are the language\'s', () {
    for (final locale in [
      ...RawWidgetsLocalizations.supportedLocales,
      const Locale('en', 'GB'),
    ]) {
      final texts = _AppTexts(locale);
      expect(texts.searchFieldLabel, 'Find it');
      expect(
        _some(texts),
        _some(RawWidgetsLocalizations.forLocale(locale)),
        reason: '$locale',
      );
    }
    expect(_AppTexts(const Locale('de')).cancelButtonLabel, 'Abbrechen');
    expect(_AppTexts(const Locale('sw')).cancelButtonLabel, 'Cancel');
  });

  test('every translation reaches the class', () {
    final code = File('lib/src/localizations.dart').readAsStringSync();
    final member = RegExp(
      r'^  (?:[\w<>?]+) (?:get )?(\w+)(?=\(| =>)',
      multiLine: true,
    );
    String classCode(String head) {
      final from = code.indexOf(head);
      return code.substring(from, code.indexOf('\n}\n', from));
    }

    final english = classCode('class DefaultRawWidgetsLocalizations ');
    final translated = {
      for (final match in member.allMatches(
        classCode('class _TranslatedDesignLocalizations '),
      ))
        match[1]!,
    };
    expect(translated, hasLength(greaterThan(200)));
    expect({
      for (final match in member.allMatches(english))
        if (translated.contains(match[1]) &&
            match[1] != '_on' &&
            !english.contains(RegExp('_translated\\?\\s*\\.${match[1]}\\b')))
          match[1],
    }, isEmpty);
  });

  testWidgets('a design system\'s own texts stay in the language', (
    tester,
  ) async {
    const texts = {
      'de': {'week': 'Woche'},
    };
    Future<bool> english(
      String language,
      RawWidgetsLocalizations Function(Locale locale) app,
    ) async => _read(
      tester,
      Locale(language),
      app,
      (context) => RawTranslations.of(context, texts).isEnglish,
    );
    expect(await english('de', _AppTexts.new), isFalse);
    expect(await english('en', _AppTexts.new), isTrue);
    // The class as it is, not extended.
    expect(
      await english('de', DefaultRawWidgetsLocalizations.forLocale),
      isFalse,
    );
    expect(
      await english('de', (_) => const DefaultRawWidgetsLocalizations()),
      isTrue,
    );
  });

  testWidgets('the menu for selected text has the platform\'s words', (
    tester,
  ) async {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      Future<String> share(
        RawWidgetsLocalizations Function(Locale locale) app,
      ) => _read(
        tester,
        const Locale('de'),
        app,
        (context) => RawWidgetsLocalizations.of(context).shareButtonLabel,
        platform: platform,
      );
      expect(
        await share(DefaultRawWidgetsLocalizations.forLocale),
        await share(RawWidgetsLocalizations.forLocale),
        reason: '$platform',
      );
    }
  });
}
