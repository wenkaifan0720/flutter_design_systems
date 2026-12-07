// An app on NeumorphicApp alone, with no Material in its code: its routes take the look's page change, it follows the
// platform's light or dark unless pinned, an Arabic locale reads right to left, a text field's menu has its words, and
// a dialog and a toast work. The MaterialApp + NeumorphicHost path keeps its own tests (page_transitions_test and the
// suite's hosts).
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  testWidgets(
    "a named route is the look's page, on the look's change, on a Mac too",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async {
      await t.pumpWidget(
        NeumorphicApp(
          routes: {
            '/': (context) => NeumorphicButton(
              onPressed: () => Navigator.of(context).pushNamed('/book'),
              child: const Text('Open'),
            ),
            '/book': (context) => const Text('Middlemarch'),
          },
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Open'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      final route = ModalRoute.of(t.element(find.text('Middlemarch')))!;
      expect(route, isA<NeumorphicPageRoute<dynamic>>());
      expect(
        route.transitionDuration,
        NeumorphicThemeData.porcelain().motion.travel,
      );
      // The look's change (its step), not the platform's slide or zoom.
      expect(
        find.ancestor(
          of: find.text('Middlemarch'),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_PageStep',
          ),
        ),
        findsOneWidget,
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('it follows the platform, and brightness pins it', (t) async {
    late NeumorphicThemeData seen;
    Widget app({Brightness? brightness}) => NeumorphicApp(
      brightness: brightness,
      home: Builder(
        builder: (context) {
          seen = NeumorphicTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(seen.dark, isTrue);
    await t.pumpWidget(app(brightness: Brightness.light));
    await t.pumpAndSettle();
    expect(seen.dark, isFalse);
  });

  testWidgets('an Arabic locale reads right to left, in its words', (t) async {
    late TextDirection direction;
    await t.pumpWidget(
      NeumorphicApp(
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            direction = Directionality.of(context);
            return const NeumorphicCard(title: Text('كتب'));
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(direction, TextDirection.rtl);
    expect(t.takeException(), isNull);
  });

  testWidgets("a text field's menu has its words, with no Material above it", (
    t,
  ) async {
    await t.pumpWidget(
      NeumorphicApp(
        home: Center(
          child: SizedBox(
            width: 320,
            child: NeumorphicTextField(labelText: 'Title', onChanged: (_) {}),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'Middlemarch');
    await t.pumpAndSettle();
    await t.longPress(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // The word is selected, so the menu offers to copy it, in the platform's words.
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a dialog opens and closes, and a toast shows', (t) async {
    await t.pumpWidget(
      NeumorphicApp(
        home: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeumorphicButton(
                onPressed: () => showNeumorphicDialog<void>(
                  context,
                  builder: (context) => NeumorphicDialog(
                    title: const Text('Delete the book?'),
                    actions: [
                      NeumorphicButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Keep'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Ask'),
              ),
              NeumorphicButton(
                onPressed: () =>
                    showNeumorphicSnackBar(context, message: 'Saved'),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    expect(find.text('Delete the book?'), findsOneWidget);
    await t.tap(find.text('Keep'));
    await t.pumpAndSettle();
    expect(find.text('Delete the book?'), findsNothing);
    await t.tap(find.text('Save'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Saved'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets(
    "a bare Text reads in the theme's ink on its ground, by day, by night and after a change",
    (t) async {
      double contrast(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return (math.max(x, y) + .05) / (math.min(x, y) + .05);
      }

      void check(String when) {
        final paragraph = t.renderObject<RenderParagraph>(
          find.text('Middlemarch'),
        );
        final ink = paragraph.text.style?.color;
        final ground = NeumorphicTheme.of(t.element(find.text('Middlemarch')))
            .colors
            .background;
        expect(ink, isNotNull, reason: when);
        debugPrint(
          'BARETEXT $when: ${contrast(ink!, ground).toStringAsFixed(2)}',
        );
        expect(contrast(ink, ground), greaterThanOrEqualTo(4.5), reason: when);
      }

      Widget app(Brightness brightness, [NeumorphicThemeData? theme]) =>
          NeumorphicApp(
            theme: theme,
            darkTheme: theme,
            brightness: brightness,
            home: const Center(child: Text('Middlemarch')),
          );
      await t.pumpWidget(app(Brightness.light));
      await t.pumpAndSettle();
      check('by day');
      await t.pumpWidget(app(Brightness.dark));
      await t.pumpAndSettle();
      check('by night');
      final sage = NeumorphicThemeData.from(
        background: const Color(0xFFE3E9E3),
        pigment: const Color(0xFF14694F),
      );
      await t.pumpWidget(app(Brightness.light, sage));
      await t.pumpAndSettle();
      check('after a change to your own colours');
      expect(
        NeumorphicTheme.of(t.element(find.text('Middlemarch')))
            .colors
            .background,
        sage.colors.background,
      );
    },
  );
}
