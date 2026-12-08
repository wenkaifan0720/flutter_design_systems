// Labels (ui_core's DesignLabelCheck): every labelled control's words and glyph on the middle of its face, as
// laid out and as drawn, under each density the look ships by default (standard on a phone, compact on a desktop), on
// every gallery page, the ordinary screens and Papers' windows, at 390 and 1440, in Platinum and Chisel. What the
// check misreads here is named by kind, with its reason, in misreads.dart; the rest must be empty.
// ignore_for_file: avoid_relative_lib_imports — the example app's pages are what this test checks; example/ is not a dependency of the package.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/face_bounds.dart';

import '../example/lib/kit_gallery/demos/charts.dart';
import '../example/lib/kit_gallery/demos/chrome.dart';
import '../example/lib/kit_gallery/demos/complete.dart';
import '../example/lib/kit_gallery/demos/controls.dart';
import '../example/lib/kit_gallery/demos/coverage.dart';
import '../example/lib/kit_gallery/demos/entries.dart';
import '../example/lib/kit_gallery/demos/foundations.dart';
import '../example/lib/kit_gallery/demos/frames.dart';
import '../example/lib/kit_gallery/demos/lists.dart';
import '../example/lib/kit_gallery/demos/objects.dart';
import '../example/lib/kit_gallery/demos/ordinary.dart';
import '../example/lib/kit_gallery/demos/papers.dart';
import '../example/lib/kit_gallery/demos/raised.dart';
import '../example/lib/kit_gallery/demos/rows.dart';
import '../example/lib/kit_gallery/kit.dart';

import 'misreads.dart';
import 'support.dart';
import 'palettes.dart';
import 'support/plain_page.dart';

final _pages = <String, Widget Function(Brightness)>{
  'foundations': kitFoundationsDemo,
  'controls': kitControlsDemo,
  'entries': kitEntriesDemo,
  'lists': kitListsDemo,
  'rows': kitRowsDemo,
  'objects': kitObjectsDemo,
  'frames': kitFramesDemo,
  'chrome': kitChromeDemo,
  'raised': kitRaisedDemo,
  'charts': kitChartsDemo,
  'complete': kitCompleteDemo,
  'coverage': kitCoverageDemo,
  'everyday': kitOrdinaryDemo,
};

void main() {
  setUpAll(() async {
    await loadRetroDesktopFonts();
    await loadRetroDesktopGlyphFace();
    await loadRetroDesktopManifestFonts();
  });
  tearDown(() => kitShownTheme = null);
  for (final width in [390.0, 1440.0]) {
    for (final appearance in [
      RetroDesktopAppearance.platinum,
      RetroDesktopAppearance.chisel,
    ]) {
      for (final density in [
        RetroDesktopDensity.standard,
        RetroDesktopDensity.compact,
      ]) {
        testWidgets('labels at $width in ${appearance.name}, '
            '${density.share}', (tester) async {
          // Tall enough to hold most of a page: the check reads what is on
          // screen.
          // At the check's own pixel ratio, 3: the look's painters draw their
          // faces on the view's device pixels, and at 1 a face standing on a
          // fractional logical y moved up to a whole pixel against its words,
          // which the check reads on a grid three times as fine (a screen of
          // any density draws both on its own grid).
          tester.view.devicePixelRatio = 3;
          tester.view.physicalSize = Size(width, width > 600 ? 1600 : 2400) * 3;
          addTearDown(tester.view.reset);
          RetroDesktopThemeData theme(Brightness b) => paletteTheme(
            kitShownPreset,
            b,
          ).copyWith(appearance: appearance, density: density);
          kitShownTheme = theme;
          final problems = <String>[];
          Future<void> read(String screen) async {
            // The screen's images decoded and drawn first, as the check asks.
            await tester.runAsync(
              () => Future.wait([
                for (final e in find.byType(Image).evaluate())
                  precacheImage(
                    (e.widget as Image).image,
                    e,
                    onError: (_, _) {},
                  ),
              ]),
            );
            await tester.pump();
            final report = await const DesignLabelCheck(
              label: 'Retro Desktop',
              drawnTolerance: 0.5,
              // Faces whose pixels don't show their edge, taken by their box: a well, and the faces that have no widget
              // of their own (a Chisel face on the window's grey, a tab over the panel's rule, a row's check box).
              faces: {RetroDesktopWell, RetroDesktopFaceBounds},
            ).check(tester.binding.rootElement!, runAsync: tester.runAsync);
            for (final p in report.problems) {
              debugPrint(
                'LABELP $width ${appearance.name} ${density.share} $screen: $p',
              );
              problems.add('$screen: $p');
            }
          }

          Future<void> show(String screen, Widget app) async {
            await tester.pumpWidget(
              KeyedSubtree(
                key: ValueKey('$screen/$width/$appearance/$density'),
                child: app,
              ),
            );
            await tester.pumpAndSettle();
            await read(screen);
          }

          for (final MapEntry(:key, :value) in _pages.entries) {
            await show(key, value(Brightness.light));
          }
          for (final screen in kitOrdinaryScreens) {
            await show(screen, kitOrdinaryScreen(screen, Brightness.light));
          }
          for (final front in [
            KitPapersWindow.documents,
            KitPapersWindow.details,
            KitPapersWindow.settings,
            KitPapersWindow.prints,
          ]) {
            await show(
              'Papers ${front.name}',
              WidgetsApp(
                color: const Color(0xFF000000),
                pageRouteBuilder: retroDesktopPages,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => RetroDesktopTheme(
                  data: theme(Brightness.light)
                      .atWidth(MediaQuery.sizeOf(context).width),
                  child: child!,
                ),
                home: KitPapers(front: front),
              ),
            );
          }
          debugPrint(
            'LABELS $width ${appearance.name} ${density.share}: '
            '${problems.length}',
          );
          final real = withoutMisreads('labels', problems, labelMisreads);
          expect(real, isEmpty, reason: real.join('\n'));
        }, tags: const ['goldens']);
      }
    }
  }
}
