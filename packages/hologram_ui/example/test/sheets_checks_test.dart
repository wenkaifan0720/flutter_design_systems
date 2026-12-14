// Every sheet of the gallery passes ui_core_test's shared checks by night and
// by day, left to right and right to left, on a desk by a pointer and on a
// phone by a finger at twice the text: each checkbox, radio and switch says
// what it is, each text field says a name, each control keeps a node of its
// own and takes a tap where a screen reader outlines it, a pointer over a
// control shows that it acts, and nothing overflows. Under Reduce Motion
// every sheet comes to rest: nothing keeps moving.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:hologram_ui_example/sheets/charts.dart';
import 'package:hologram_ui_example/sheets/core.dart';
import 'package:hologram_ui_example/sheets/data.dart';
import 'package:hologram_ui_example/sheets/dates.dart';
import 'package:hologram_ui_example/sheets/display.dart';
import 'package:hologram_ui_example/sheets/forms.dart';
import 'package:hologram_ui_example/sheets/navigation.dart';
import 'package:hologram_ui_example/sheets/overlays.dart';
import 'package:hologram_ui_example/sheets/pickers.dart';
import 'package:hologram_ui_example/stint/today.dart';
import 'package:ui_core_test/guidelines.dart';

final Map<String, Widget Function()> _sheets = {
  'core': () => CoreSheet(
    night: true,
    effects: HologramEffects.calm,
    onNight: (_) {},
    onEffects: (_) {},
  ),
  'navigation': () => const NavigationSheet(),
  'overlays': () => const OverlaysSheet(),
  'forms': () => const FormsSheet(),
  'display': () => const DisplaySheet(),
  'charts': () => const ChartsSheet(),
  'dates': () => const DatesSheet(),
  'data': () => const DataSheet(),
  'pickers': () => const PickersSheet(),
  'today': () => const TodayScreen(),
  'today on a desk': () => const TodayScreen(desktop: true),
};

/// Pumps [sheet] in a view tall enough that its list builds every section.
Future<void> _show(
  WidgetTester tester,
  Widget sheet, {
  required Brightness brightness,
  required TextDirection direction,
  required bool desk,
  bool reduce = false,
}) async {
  final size = desk ? const Size(1280, 6000) : const Size(390, 12000);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(desk ? 1 : 2),
        disableAnimations: reduce,
      ),
      child: HologramApp(
        brightness: brightness,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: sheet,
      ),
    ),
  );
}

void main() {
  setUpAll(
    () =>
        (FontLoader('packages/hologram_ui/Sora')..addFont(
              rootBundle.load('packages/hologram_ui/assets/fonts/Sora.ttf'),
            ))
            .load(),
  );

  for (final MapEntry(key: name, value: sheet) in _sheets.entries) {
    for (final (variant, brightness, direction, desk) in const [
      ('night on a desk', Brightness.dark, TextDirection.ltr, true),
      ('day on a desk', Brightness.light, TextDirection.ltr, true),
      ('right to left on a desk', Brightness.dark, TextDirection.rtl, true),
      ('day on a phone, text x2', Brightness.light, TextDirection.ltr, false),
      (
        'right to left on a phone, text x2',
        Brightness.dark,
        TextDirection.rtl,
        false,
      ),
    ]) {
      // Today's desk layout is the desk's; the phone has its own.
      if (name == 'today on a desk' && !desk) continue;
      testWidgets(
        '$name, $variant',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await _show(
            tester,
            sheet(),
            brightness: brightness,
            direction: direction,
            desk: desk,
          );
          // A spinner turns for ever: let the sheet come in, then read it.
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          await expectLater(tester, meetsGuideline(checkableRoleGuideline));
          await expectLater(tester, meetsGuideline(textFieldNameGuideline));
          await expectLater(tester, meetsGuideline(controlNodesGuideline));
          await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
          await expectLater(tester, meetsGuideline(tooltipNodeGuideline));
          await expectLater(tester, meetsGuideline(overflowGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          if (desk) await expectLater(tester, meetsGuideline(cursorGuideline));
          expect(tester.takeException(), isNull);
          semantics.dispose();
        },
        variant: TargetPlatformVariant.only(
          desk ? TargetPlatform.macOS : TargetPlatform.android,
        ),
      );
    }

    testWidgets('$name, Reduce Motion: it comes to rest', (tester) async {
      await _show(
        tester,
        sheet(),
        brightness: Brightness.dark,
        direction: TextDirection.ltr,
        desk: true,
        reduce: true,
      );
      // Fails with a timeout if anything still moves.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }
}
