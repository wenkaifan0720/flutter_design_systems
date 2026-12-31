// An app in another language shows and reads out no English that comes from a
// design system: every example of the documentation in Arabic, as it is and
// with what its first buttons open. That each text has a translation in the
// other languages too is asked in the packages' test/translations_test.dart.
//
// On the same pages: a text style never comes with both leading distributions,
// which would put the same words now higher and now lower.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/all.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core_test/no_english_left.dart';
import 'package:ui_core_test/text_leading.dart';

import 'look_fonts.dart';

/// Flutter's own libraries, whose texts Flutter translates.
const _flutter = {'material', 'cupertino'};

/// Still has both leading distributions in two styles.
const _mixesLeadings = {'liquid_glass'};

void main() {
  setUpAll(loadLookFonts);

  final looks = jsonDecode(File('../looks.json').readAsStringSync()) as Map;
  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    if (_flutter.contains(id)) continue;
    final package = (looks[id] as Map)['package'];
    final english = DesignTexts.read('../../packages/$package/lib');
    testWidgets('$id: no English of the design system is left', (tester) async {
      final leadings = TextLeadings();
      final left = await englishLeft(
        tester,
        english: english,
        onShown: (part) => leadings.add(tester, part),
        given: (part) =>
            DesignTexts.read('lib/components/${part.split('/').first}/$id'),
        app: (child) => look.wrapTheme(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => Localizations.override(
            context: context,
            locale: const Locale('ar'),
            delegates: RawWidgetsLocalizations.delegates,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          child,
        ),
        // How a colour's code is written, and the name of the area with the
        // toasts: that is above the example, in the app's own language.
        allowed: const {'#RRGGBB', 'HEX', 'Notifications'},
        parts: {
          for (final MapEntry(key: name, value: build) in look.examples.entries)
            name: () => Center(child: Builder(builder: build)),
        },
      );
      expect(left, isEmpty, reason: left.join('\n'));
      final mixed = leadings.mixed;
      expect(
        mixed,
        _mixesLeadings.contains(id) ? isNotEmpty : isEmpty,
        reason: mixed.isEmpty
            ? 'Clean now: take it out of _mixesLeadings.'
            : 'Both leading distributions:\n${mixed.join('\n')}',
      );
    });
  }
}
