// Every example of the documentation in German, in the look's own fonts, on a
// window 360 wide at 200 % text size, as it is and with what its first buttons
// open: its long words fit, and nothing that comes from the design system is in
// English, seen or read out. An example that has no room in English either is left
// to its own tests. The other languages are asked for in the packages'
// test/translations_test.dart.
//
// On the same pages no text style comes with both leading distributions, which
// would put the same words now higher and now lower.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/all.dart';
import 'package:design_system_examples/preview_look.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core_test/no_english_left.dart';
import 'package:ui_core_test/text_leading.dart';

import 'look_fonts.dart';

/// Flutter's own libraries, whose texts Flutter translates.
const _flutter = {'material', 'cupertino'};

/// Still comes with both leading distributions in two text styles.
const _mixesLeadings = {'liquid_glass'};

/// Words that are the same in German, the code of a country, how a colour's code
/// is written, and the name of the area with the toasts: that is above the
/// example, in the app's own language. Of the months, Mar, May, Oct and Dec are
/// not: they show whether a calendar is in English.
const _allowed = {
  'Mo',
  'Fr',
  'Sa',
  'MO',
  'FR',
  'SA',
  'AM',
  'PM',
  'November',
  'Jan',
  'Feb',
  'Apr',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Nov',
  'Minute',
  'Information',
  'Maximum',
  'Minimum',
  'OK',
  'Tabs',
  'US',
  '#RRGGBB',
  'HEX',
  'Notifications',
};

/// What had no room in Russian though it had in German: "Копировать" is longer
/// than "Kopieren".
const _inRussian = {
  'code-block/review-change',
  'date-range-picker/named-ranges',
};

/// The texts of [english] in the example [name] of [look] in [locale], and the
/// first thing that goes wrong in it. [leadings] gets its text styles.
Future<(List<String>, String?)> _look(
  WidgetTester tester,
  PreviewLook look,
  String name,
  Locale locale,
  DesignTexts english,
  DesignTexts given, [
  TextLeadings? leadings,
]) async {
  String? wrong;
  final report = FlutterError.onError;
  FlutterError.onError = (details) =>
      wrong ??= '${details.exception}'.split('\n').first;
  try {
    final left = await englishLeft(
      tester,
      english: english,
      given: (_) => given,
      allowed: _allowed,
      onShown: (part) => leadings?.add(tester, part),
      app: (child) => look.wrapTheme(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => Localizations.override(
          context: context,
          locale: locale,
          delegates: RawWidgetsLocalizations.delegates,
          child: child,
        ),
        child,
      ),
      parts: {
        name: () => Center(child: Builder(builder: look.examples[name]!)),
      },
    );
    return (left, wrong);
  } finally {
    FlutterError.onError = report;
  }
}

void main() {
  setUpAll(loadLookFonts);

  final looks = jsonDecode(File('../looks.json').readAsStringSync()) as Map;
  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    if (_flutter.contains(id)) continue;
    testWidgets('$id: long words fit, and no English is left', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 780)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final package = (looks[id] as Map)['package'];
      final texts = DesignTexts.read('../../packages/$package/lib');
      final faults = <String>[];
      final leadings = TextLeadings();
      for (final name in look.examples.keys) {
        final given = DesignTexts.read(
          'lib/components/${name.split('/').first}/$id',
        );
        Future<(List<String>, String?)> lookIn(String language) =>
            _look(tester, look, name, Locale(language), texts, given, leadings);
        var (left, wrong) = await lookIn('de');
        if (_inRussian.contains(name)) wrong ??= (await lookIn('ru')).$2;
        if (left.isEmpty && wrong == null) continue;
        // What is left in English is there in English too: a design system may
        // have German texts in its code.
        final (english, wrongInEnglish) = await lookIn('en');
        faults.addAll(left.where(english.contains));
        if (wrong != null && wrongInEnglish == null) {
          faults.add('$wrong in $name');
        }
      }
      if (!_mixesLeadings.contains(id)) {
        faults.addAll([
          for (final style in leadings.mixed)
            'Both leading distributions in $style',
        ]);
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    });
  }
}
