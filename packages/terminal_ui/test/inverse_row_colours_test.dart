// On a chosen row's inverse bar every colour still reads: what stands at the
// row's ends and in its action is given a theme whose words and statuses keep
// 4.5:1 on the bar and whose brackets keep 3:1, in every palette.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'support/plain_page.dart';

void main() {
  setUpAll(termLoadFonts);

  final seen = <String, TermThemeData>{};
  Widget probe(String slot) => Builder(
    builder: (context) {
      seen[slot] = TermTheme.of(context);
      return const Text('x');
    },
  );

  Future<void> pump(
    WidgetTester tester, {
    required TermThemeData theme,
    Widget? action,
    Widget? leading,
    Widget? trailing,
    TextDirection direction = TextDirection.ltr,
    double width = 390,
    double scale = 1,
    bool active = true,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: TermTheme(
          data: theme,
          child: plainPage(
            TermPaneScope(
              active: active,
              child: TermListTile(
                title: const Text('proof the map'),
                selected: true,
                onTap: () {},
                leading: leading,
                trailing: trailing,
                action: action,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void reads(TermThemeData inverse, Color bar, String reason) {
    for (final (name, colour) in [
      ('foreground', inverse.foreground),
      ('dim', inverse.dim),
      ('accent', inverse.accent),
      ('success', inverse.success),
      ('danger', inverse.danger),
      ('warning', inverse.warning),
      ('info', inverse.info),
    ]) {
      expect(
        RawPalette.contrastRatio(colour, bar),
        greaterThanOrEqualTo(4.5),
        reason: '$name $reason',
      );
    }
    expect(
      RawPalette.contrastRatio(inverse.rule, bar),
      greaterThanOrEqualTo(3),
      reason: 'rule $reason',
    );
    expect(
      RawPalette.contrastRatio(inverse.onAccent, inverse.accent),
      greaterThanOrEqualTo(4.5),
      reason: 'onAccent $reason',
    );
  }

  for (final palette in termPalettes) {
    for (final brightness in Brightness.values) {
      testWidgets('${palette.id}, ${brightness.name}', (tester) async {
        final theme = termPaletteTheme(palette, brightness);
        seen.clear();
        await pump(
          tester,
          theme: theme,
          action: probe('action'),
          leading: probe('leading'),
          trailing: probe('trailing'),
        );
        expect(seen.keys, containsAll(['action', 'leading', 'trailing']));
        for (final MapEntry(key: slot, value: inverse) in seen.entries) {
          reads(inverse, theme.foreground, 'in $slot');
        }
        // A pane without the keyboard has no inverse bar: nothing turns.
        seen.clear();
        await pump(
          tester,
          theme: theme,
          action: probe('action'),
          trailing: probe('trailing'),
          active: false,
        );
        expect(seen['trailing']!.accent, theme.accent);
        expect(seen['action']!.accent, theme.accent);
      });
    }
  }

  for (final palette in termPalettes) {
    testWidgets('a tag on the chosen row, ${palette.id}', (tester) async {
      for (final brightness in Brightness.values) {
        final theme = termPaletteTheme(palette, brightness);
        for (final tone in TermTone.values) {
          await pump(
            tester,
            theme: theme,
            trailing: TermTag(label: const Text('state'), tone: tone),
          );
          final ground = tester.widget<ColoredBox>(
            find
                .ancestor(
                  of: find.text('state'),
                  matching: find.byType(ColoredBox),
                )
                .first,
          );
          final words = tester.widget<RichText>(
            find.descendant(
              of: find.text('state'),
              matching: find.byType(RichText),
            ),
          );
          expect(
            RawPalette.contrastRatio(words.text.style!.color!, ground.color),
            greaterThanOrEqualTo(4.5),
            reason: '${tone.name}, ${brightness.name}',
          );
        }
      }
    });
  }

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('a ticked box on the chosen row, $width wide at $scale, '
            '${direction.name}', (tester) async {
          for (final brightness in Brightness.values) {
            final theme = TermThemeData.of(brightness);
            await pump(
              tester,
              theme: theme,
              action: TermCheckbox(
                value: true,
                onChanged: (_) {},
                semanticLabel: 'done',
              ),
              direction: direction,
              width: width,
              scale: scale,
            );
            final tick = find.descendant(
              of: find.byType(TermCheckbox),
              matching: find.byWidgetPredicate(
                (w) => w is RichText && w.text.toPlainText() == 'x',
              ),
            );
            double contrast() => RawPalette.contrastRatio(
              tester.widget<RichText>(tick.first).text.style!.color!,
              theme.foreground,
            );
            expect(contrast(), greaterThanOrEqualTo(4.5));
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: Offset.zero);
            await mouse.moveTo(tester.getCenter(find.byType(TermCheckbox)));
            await tester.pumpAndSettle();
            expect(contrast(), greaterThanOrEqualTo(4.5), reason: 'hovered');
            await mouse.removePointer();
          }
        });
      }
    }
  }
}
