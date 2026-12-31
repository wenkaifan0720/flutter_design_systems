import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

import 'scene.dart';

// What an app builds its own components from: a button that lies on a pane, a group and a pane that come and go, text styles.
void main() {
  const sign = Icon(IconData(0xe000));

  Future<void> show(
    WidgetTester t,
    Widget child, {
    Brightness brightness = Brightness.light,
    bool desktop = false,
  }) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        desktop
            ? GlassSizes.desktop(child: Center(child: child))
            : GlassSizes.touch(child: Center(child: child)),
        brightness: brightness,
      ),
    );
    await t.pumpAndSettle();
  }

  Color inkOf(WidgetTester t) =>
      IconTheme.of(t.element(find.byWidget(sign))).color!;
  Size drawn(WidgetTester t) => t.getSize(
    find.descendant(of: find.byType(GlassButton), matching: find.byType(Ring)),
  );

  group('a button on a pane', () {
    testWidgets('has the pane\'s ink and no glass of its own', (t) async {
      for (final brightness in Brightness.values) {
        await show(
          t,
          Glass(
            child: GlassButton.onGlass(
              onPressed: () {},
              semanticLabel: 'Play',
              icon: sign,
            ),
          ),
          brightness: brightness,
        );
        expect(find.byType(Glass), findsOneWidget);
        expect(
          inkOf(t),
          brightness == Brightness.light
              ? const Color(0xFF000000)
              : const Color(0xFFFFFFFF),
        );
      }
    });

    for (final (desktop, size, large) in const [
      (false, 36.0, 64.0),
      (true, 28.0, 48.0),
    ]) {
      testWidgets(
        'is as large as one of a group, and larger with a diameter, ${desktop ? 'a Mac' : 'a phone'}',
        (t) async {
          Future<Size> of(double? diameter) async {
            await show(
              t,
              Glass(
                child: GlassButton.onGlass(
                  onPressed: () {},
                  semanticLabel: 'Play',
                  diameter: diameter,
                  icon: sign,
                ),
              ),
              desktop: desktop,
            );
            return drawn(t);
          }

          expect(await of(null), Size.square(size));
          final small = IconTheme.of(t.element(find.byWidget(sign))).size!;
          expect(small, closeTo(size * 26 / 36, .01));
          expect(await of(large), Size.square(large));
          expect(
            IconTheme.of(t.element(find.byWidget(sign))).size!,
            closeTo(large * 26 / 36, .01),
          );
        },
      );
    }

    testWidgets('with words it is as high, also with a small picture', (
      t,
    ) async {
      for (final (desktop, picture, high) in const [
        (false, null, 36.0),
        (false, 28.0, 36.0),
        (true, null, 28.0),
        (true, 20.0, 28.0),
      ]) {
        await show(
          t,
          Glass(
            child: GlassButton.onGlass(
              onPressed: () {},
              icon: picture == null
                  ? null
                  : SizedBox.square(dimension: picture),
              child: const Text('Morning Walk'),
            ),
          ),
          desktop: desktop,
        );
        expect(drawn(t).height, high);
      }
    });

    testWidgets(
      'chosen it is white on the accent, and a screen reader hears it',
      (t) async {
        final semantics = t.ensureSemantics();
        for (final selected in [false, true]) {
          await show(
            t,
            Glass(
              child: GlassButton.onGlass(
                onPressed: () {},
                semanticLabel: 'Bold',
                selected: selected,
                icon: sign,
              ),
            ),
          );
          expect(
            inkOf(t),
            selected ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          );
          expect(
            t.getSemantics(find.bySemanticsLabel('Bold')),
            isSemantics(
              label: 'Bold',
              isButton: true,
              hasSelectedState: true,
              isSelected: selected,
            ),
          );
        }
        semantics.dispose();
      },
    );

    testWidgets(
      'held it goes pale on a pane that doesn\'t answer, and not on one that does',
      (t) async {
        for (final answers in [false, true]) {
          await show(
            t,
            Glass(
              touch: answers ? const GlassTouch() : null,
              child: GlassButton.onGlass(
                onPressed: () {},
                semanticLabel: 'Play',
                icon: sign,
              ),
            ),
          );
          final finger = await t.startGesture(
            t.getCenter(find.byType(GlassButton)),
          );
          await t.pump(const Duration(milliseconds: 200));
          await t.pump();
          expect(
            t
                .widget<Strength>(
                  find.descendant(
                    of: find.byType(GlassButton),
                    matching: find.byType(Strength),
                  ),
                )
                .strength,
            closeTo(answers ? 1 : .3, .001),
          );
          await finger.up();
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets('off it is faint and does nothing', (t) async {
      await show(
        t,
        const Glass(
          child: GlassButton.onGlass(
            onPressed: null,
            semanticLabel: 'Play',
            icon: sign,
          ),
        ),
      );
      expect(inkOf(t).a, closeTo(.32, .01));
    });
  });

  // Counts what Tab reaches: before, what is under test, after.
  Future<int> stops(WidgetTester t) async {
    final seen = <FocusNode>{};
    for (var i = 0; i < 8; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      seen.add(FocusManager.instance.primaryFocus!);
    }
    return seen.length;
  }

  testWidgets('glass has no focus node of its own', (t) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await show(
      t,
      Focus(
        focusNode: node,
        child: const Glass(child: Text('On it')),
      ),
    );
    expect(Focus.of(t.element(find.text('On it'))), node);
  });

  testWidgets(
    'what lies on glass keeps its state and loses the focus as the glass goes',
    (t) async {
      final words = TextEditingController(text: 'Kept'), node = FocusNode();
      addTearDown(words.dispose);
      addTearDown(node.dispose);
      Widget page({required bool shown}) => Overlay.wrap(
        child: Center(
          child: Glass(
            shown: shown,
            child: SizedBox(
              width: 200,
              child: GlassTextField(
                controller: words,
                focusNode: node,
                semanticLabel: 'Name',
              ),
            ),
          ),
        ),
      );
      await show(t, page(shown: true));
      final state = t.state(find.byType(EditableText));
      node.requestFocus();
      await t.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      await show(t, page(shown: false));
      expect(node.hasFocus, isFalse);
      node.requestFocus();
      await t.pumpAndSettle();
      expect(node.hasFocus, isFalse);
      await show(t, page(shown: true));
      expect(t.state(find.byType(EditableText)), state);
      node.requestFocus();
      await t.pumpAndSettle();
      expect(node.hasFocus, isTrue);
    },
  );

  testWidgets('glass that isn\'t there keeps the keyboard out', (t) async {
    Widget page({required bool shown}) => Column(
      children: [
        GlassButton(onPressed: () {}, child: const Text('Before')),
        Glass(
          shown: shown,
          child: GlassButton.plain(
            onPressed: () {},
            child: const Text('On it'),
          ),
        ),
      ],
    );
    await show(t, page(shown: true));
    expect(await stops(t), 2);
    await show(t, page(shown: false));
    expect(await stops(t), 1);
    await show(t, page(shown: true));
    expect(await stops(t), 2);
  });

  testWidgets('glass without any room comes and goes in a group', (t) async {
    Widget page({required bool shown}) => GlassGroup(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 0,
            child: Glass(
              from: const ValueKey('button'),
              shown: shown,
              child: const Text('No room'),
            ),
          ),
          GlassButton.round(
            key: const ValueKey('button'),
            onPressed: () {},
            semanticLabel: 'Record',
            icon: sign,
          ),
        ],
      ),
    );
    await show(t, page(shown: false));
    await show(t, page(shown: true));
    expect(t.takeException(), isNull);
    await show(t, page(shown: false));
    expect(t.takeException(), isNull);
  });

  group('a group of buttons', () {
    var pressed = 0;
    setUp(() => pressed = 0);
    Widget dock({required bool open}) => GlassGroup(
      child: Stack(
        alignment: Alignment.center,
        children: [
          GlassButton.round(
            key: const ValueKey('tools'),
            shown: !open,
            onPressed: () {},
            semanticLabel: 'Tools',
            icon: const SizedBox(),
          ),
          GlassButtonGroup(
            shown: open,
            from: const ValueKey('tools'),
            items: [
              GlassBarItem(
                onPressed: () => pressed++,
                semanticLabel: 'Crop',
                icon: sign,
              ),
              GlassBarItem(
                onPressed: () {},
                semanticLabel: 'Draw',
                icon: const SizedBox(),
              ),
            ],
          ),
        ],
      ),
    );

    testWidgets('comes out of other glass and goes back into it', (t) async {
      await show(t, dock(open: false));
      expect(t.takeException(), isNull);
      expect(await stops(t), 1);
      await t.tap(find.byWidget(sign), warnIfMissed: false);
      expect(pressed, 0);
      await show(t, dock(open: true));
      expect(await stops(t), 2);
      await t.tap(find.byWidget(sign));
      await t.pumpAndSettle();
      expect(pressed, 1);
    });

    testWidgets('that isn\'t there is not read', (t) async {
      final semantics = t.ensureSemantics();
      await show(t, dock(open: false));
      expect(find.semantics.byLabel('Crop'), findsNothing);
      expect(find.semantics.byLabel('Tools'), findsOneWidget);
      await show(t, dock(open: true));
      expect(find.semantics.byLabel('Crop'), findsOneWidget);
      expect(find.semantics.byLabel('Tools'), findsNothing);
      semantics.dispose();
    });
  });

  testWidgets('an icon beside toned words is as faint as they are', (t) async {
    Future<Color> under(GlassTextTone tone) async {
      await show(
        t,
        Glass(
          child: DefaultGlassTextTone(tone: tone, child: sign),
        ),
      );
      return inkOf(t);
    }

    expect(await under(GlassTextTone.primary), const Color(0xFF000000));
    expect(await under(GlassTextTone.secondary), const Color(0x993C3C43));
    expect(await under(GlassTextTone.tertiary), const Color(0x4D3C3C43));
  });

  testWidgets('the text styles are a phone\'s, and a Mac\'s with its sizes', (
    t,
  ) async {
    Future<List<(double, double)>> styles({required bool desktop}) async {
      late GlassTextStyles s;
      await show(
        t,
        Builder(
          builder: (context) {
            s = GlassTextStyles.of(context);
            return const SizedBox();
          },
        ),
        desktop: desktop,
      );
      return [
        for (final style in [
          s.largeTitle,
          s.title,
          s.title2,
          s.title3,
          s.headline,
          s.body,
          s.callout,
          s.subheadline,
          s.footnote,
          s.caption,
          s.caption2,
        ])
          (style.fontSize!, (style.height! * style.fontSize!).roundToDouble()),
      ];
    }

    expect(await styles(desktop: false), const [
      (34.0, 41.0),
      (28.0, 34.0),
      (22.0, 28.0),
      (20.0, 25.0),
      (17.0, 22.0),
      (17.0, 22.0),
      (16.0, 21.0),
      (15.0, 20.0),
      (13.0, 18.0),
      (12.0, 16.0),
      (11.0, 13.0),
    ]);
    expect(await styles(desktop: true), const [
      (26.0, 32.0),
      (22.0, 26.0),
      (17.0, 22.0),
      (15.0, 20.0),
      (13.0, 16.0),
      (13.0, 16.0),
      (12.0, 15.0),
      (11.0, 14.0),
      (10.0, 13.0),
      (10.0, 13.0),
      (10.0, 13.0),
    ]);
  });
}
