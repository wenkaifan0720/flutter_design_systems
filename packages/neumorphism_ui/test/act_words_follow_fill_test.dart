// A theme that fills the act with a colour of its own and names no foreground: the act's words and glyph take the
// look's ink for that face, the accent's ink on the accent, the wall's ink on the wall, and on any other colour
// whichever of the two reads better. A foreground the style gives still wins, and with no fill the act is drawn as it
// always was. The same holds for the split button, the send key and a slid row's actions, whose faces a theme fills
// too.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart' show loadNeumorphicFonts;

void _none() {}

/// Every colour the words and glyphs under [of] are drawn in.
Set<Color> _inks(WidgetTester tester, Finder of) {
  final found = <Color>{};
  void visit(InlineSpan span) {
    if (span is TextSpan) {
      final text = span.text;
      final color = span.style?.color;
      if (text != null && text.trim().isNotEmpty && color != null) {
        found.add(color);
      }
      span.children?.forEach(visit);
    }
  }

  for (final rich in tester.widgetList<RichText>(
    find.descendant(of: of, matching: find.byType(RichText)),
  )) {
    visit(rich.text);
  }
  return found;
}

Future<void> _pump(
  WidgetTester tester,
  NeumorphicThemeData theme,
  Widget child,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NeumorphicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      brightness: theme.colors.dark ? Brightness.dark : Brightness.light,
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

/// The look's two inks for a face, ordered by how well they read on [face]: the better first.
(Color, Color) _byReading(NeumorphicColors c, Color face) {
  final onAccent = RawPalette.contrastRatio(c.onAccent, face);
  final ink = RawPalette.contrastRatio(c.text, face);
  return onAccent >= ink ? (c.onAccent, c.text) : (c.text, c.onAccent);
}

const _act = NeumorphicButton.filled(
  icon: Icon(NeumorphicGlyphs.power),
  onPressed: _none,
  child: Text('Turn off'),
);

const _cap = NeumorphicRoundButton.filled(
  Icon(NeumorphicGlyphs.power),
  semanticLabel: 'Turn off',
  onPressed: _none,
);

NeumorphicStyle _filled(Color fill, {Color? foreground}) => NeumorphicStyle(
  backgroundColor: WidgetStatePropertyAll(fill),
  foregroundColor: foreground == null
      ? null
      : WidgetStatePropertyAll(foreground),
);

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final brightness in Brightness.values) {
    final own = NeumorphicThemeData.porcelain(brightness);
    final c = own.colors;
    final night = brightness.name;

    group('by $night', () {
      testWidgets('with no fill the act keeps the accent\'s ink', (
        tester,
      ) async {
        await _pump(tester, own, _act);
        expect(_inks(tester, find.byType(NeumorphicButton)), {c.onAccent});
        await _pump(tester, own, _cap);
        expect(_inks(tester, find.byType(NeumorphicRoundButton)), {c.onAccent});
      });

      testWidgets(
        'every button\'s style filled with the wall: the act\'s words and glyph take the wall\'s ink',
        (tester) async {
          final theme = own.copyWith(buttonStyle: _filled(c.background));
          await _pump(tester, theme, _act);
          expect(_inks(tester, find.byType(NeumorphicButton)), {c.text});
          await _pump(tester, theme, _cap);
          expect(_inks(tester, find.byType(NeumorphicRoundButton)), {c.text});
        },
      );

      testWidgets(
        'the filled button\'s own style filled with the wall reads the same',
        (tester) async {
          final theme = own.copyWith(filledButtonStyle: _filled(c.background));
          await _pump(tester, theme, _act);
          expect(_inks(tester, find.byType(NeumorphicButton)), {c.text});
        },
      );

      testWidgets('a widget\'s own fill is followed as the theme\'s is', (
        tester,
      ) async {
        await _pump(
          tester,
          own,
          NeumorphicButton.filled(
            style: _filled(c.background),
            onPressed: _none,
            child: const Text('Turn off'),
          ),
        );
        expect(_inks(tester, find.byType(NeumorphicButton)), {c.text});
      });

      testWidgets('filled with the accent, the act keeps the accent\'s ink', (
        tester,
      ) async {
        final theme = own.copyWith(buttonStyle: _filled(c.accent));
        await _pump(tester, theme, _act);
        expect(_inks(tester, find.byType(NeumorphicButton)), {c.onAccent});
      });

      for (final (name, face) in [
        ('near black', const Color(0xFF1C1C1E)),
        ('near white', const Color(0xFFF4F4F2)),
        ('a mid red', const Color(0xFFC0392B)),
      ]) {
        testWidgets(
          'filled $name, the act takes whichever ink reads better on it',
          (tester) async {
            final theme = own.copyWith(buttonStyle: _filled(face));
            final (better, worse) = _byReading(c, face);
            await _pump(tester, theme, _act);
            expect(
              _inks(tester, find.byType(NeumorphicButton)),
              {better},
              reason:
                  'better ${RawPalette.contrastRatio(better, face).toStringAsFixed(2)}, '
                  'other ${RawPalette.contrastRatio(worse, face).toStringAsFixed(2)}',
            );
          },
        );
      }

      testWidgets('a foreground the style gives still wins', (tester) async {
        const mine = Color(0xFF7A1F5C);
        final theme = own.copyWith(
          buttonStyle: _filled(c.background, foreground: mine),
        );
        await _pump(tester, theme, _act);
        expect(_inks(tester, find.byType(NeumorphicButton)), {mine});
        await _pump(tester, theme, _cap);
        expect(_inks(tester, find.byType(NeumorphicRoundButton)), {mine});
      });

      testWidgets('the split button follows its fill too', (tester) async {
        const split = NeumorphicSplitButton(
          label: Text('Save'),
          onPressed: _none,
          actions: [
            NeumorphicSplitAction(label: Text('Save a copy'), onPressed: _none),
          ],
        );
        await _pump(tester, own, split);
        expect(_inks(tester, find.byType(NeumorphicSplitButton)), {c.onAccent});
        await _pump(
          tester,
          own.copyWith(buttonStyle: _filled(c.background)),
          split,
        );
        expect(_inks(tester, find.byType(NeumorphicSplitButton)), {c.text});
      });

      testWidgets('the send key follows the icon keys\' fill', (tester) async {
        const send = NeumorphicSendButton(onPressed: _none);
        await _pump(tester, own, send);
        expect(_inks(tester, find.byType(NeumorphicSendButton)), {c.onAccent});
        await _pump(
          tester,
          own.copyWith(iconButtonStyle: _filled(c.background)),
          send,
        );
        expect(_inks(tester, find.byType(NeumorphicSendButton)), {c.text});
      });

      testWidgets('a slid row\'s act follows its fill; its destructive '
          'key keeps the wall\'s ink', (tester) async {
        const row = SizedBox(
          width: 360,
          child: NeumorphicSwipeActions(
            initiallyOpen: true,
            endActions: [
              RawSwipeAction(label: 'Archive', onPressed: _none),
              RawSwipeAction(
                label: 'Delete',
                isDestructiveAction: true,
                onPressed: _none,
              ),
            ],
            child: SizedBox(height: 64, child: Text('A row')),
          ),
        );
        Set<Color> inksOf(String label) => _inks(
          tester,
          find
              .ancestor(of: find.text(label), matching: find.byType(Center))
              .first,
        );
        await _pump(tester, own, row);
        expect(inksOf('Archive'), {c.onAccent});
        expect(inksOf('Delete'), {c.text});
        await _pump(
          tester,
          own.copyWith(swipeActionsStyle: _filled(c.background)),
          row,
        );
        expect(inksOf('Archive'), {c.text});
        expect(inksOf('Delete'), {c.text});
      });
    });
  }
}
