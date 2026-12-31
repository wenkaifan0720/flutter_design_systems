import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:liquid_glass_design_ui/src/unfold.dart' show UnfoldWords;

import 'scene.dart';

enum _Sort { due, title, project }

void main() {
  SceneBinding.instance;
  String label(_Sort s) => switch (s) {
    _Sort.due => 'Due date',
    _Sort.title => 'Title',
    _Sort.project => 'Project',
  };

  Widget picker(
    _Sort value,
    ValueChanged<_Sort>? onChanged, {
    bool glass = false,
  }) => Overlay.wrap(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: GlassMenuPicker<_Sort>(
          value: value,
          options: _Sort.values,
          labelOf: label,
          onChanged: onChanged,
          semanticLabel: 'Sort by',
          glass: glass,
        ),
      ),
    ),
  );

  Future<void> open(WidgetTester t) async {
    await t.tap(find.byType(GlassMenuPicker<_Sort>));
    await t.pumpAndSettle();
  }

  testWidgets(
    'the button shows the value; the menu lists every option and checks the one chosen',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(picker(_Sort.title, (_) {})));
      expect(find.text('Title'), findsOneWidget);
      await open(t);
      for (final s in _Sort.values) {
        expect(
          find.descendant(
            of: find.byType(GlassRow),
            matching: find.text(label(s)),
          ),
          findsOneWidget,
        );
      }
      CustomPaint? check(String name) {
        final paints = find.descendant(
          of: find.ancestor(
            of: find.text(name),
            matching: find.byType(GlassRow),
          ),
          matching: find.byType(CustomPaint),
        );
        return paints
            .evaluate()
            .map((e) => e.widget as CustomPaint)
            .where((p) => p.painter != null)
            .firstOrNull;
      }

      expect(check('Title'), isNotNull);
      expect(check('Due date'), isNull);
      expect(check('Project'), isNull);
      // Every option's words start at the same place, after the check's column.
      final starts = {
        for (final s in _Sort.values)
          t
              .getRect(
                find.descendant(
                  of: find.byType(GlassRow),
                  matching: find.text(label(s)),
                ),
              )
              .left,
      };
      expect(starts, hasLength(1));
    },
  );

  testWidgets('an option chosen is given; the menu closes', (t) async {
    await ready(t);
    final chosen = <_Sort>[];
    await t.pumpWidget(stage(picker(_Sort.due, chosen.add)));
    await open(t);
    await t.tap(
      find.descendant(
        of: find.byType(GlassRow),
        matching: find.text('Project'),
      ),
    );
    await t.pumpAndSettle();
    expect(chosen, [_Sort.project]);
    expect(find.byType(GlassRow), findsNothing);
  });

  testWidgets(
    'a screen reader hears its name and value, and the chosen option checked',
    (t) async {
      final semantics = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(stage(picker(_Sort.title, (_) {})));
      expect(find.bySemanticsLabel('Sort by, Title'), findsOneWidget);
      await open(t);
      final title = t.getSemantics(
        find.ancestor(of: find.text('Title'), matching: find.byType(GlassRow)),
      );
      expect(
        title.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isTrue,
      );
      final due = t.getSemantics(
        find.ancestor(
          of: find.text('Due date'),
          matching: find.byType(GlassRow),
        ),
      );
      expect(
        due.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isFalse,
      );
      // A browser tells of a check on this role alone.
      for (final row in [title, due]) {
        expect(row.role, SemanticsRole.menuItemCheckbox);
      }
      semantics.dispose();
    },
  );

  testWidgets(
    'in a row its value comes home with the menu as it folds, not once the glass has gone',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(picker(_Sort.title, (_) {})));
      // The button's words, not the menu row's, and whether anything hides them.
      bool shown() {
        final words = find
            .text('Title')
            .evaluate()
            .where((e) => e.findAncestorWidgetOfExactType<GlassRow>() == null)
            .toList();
        expect(words, hasLength(1));
        for (
          var r = words.single.renderObject!;
          r.parent != null;
          r = r.parent!
        ) {
          if (!r.parent!.paintsChild(r)) return false;
        }
        return true;
      }

      expect(shown(), isTrue);
      await open(t);
      expect(shown(), isFalse);
      // A tap beside the menu, on a 10 ms clock: iPhone's is back in the row by 250 ms, under the folding glass before that.
      await t.tapAt(const Offset(30, 400));
      var ms = 0;
      Future<void> at(int until) async {
        while (ms < until) {
          await t.pump(const Duration(milliseconds: 10));
          ms += 10;
        }
      }

      await at(50);
      expect(shown(), isFalse, reason: 'covered by the glass at 50 ms');
      await at(300);
      expect(shown(), isTrue, reason: 'home at 300 ms');
      await t.pumpAndSettle();
      expect(shown(), isTrue);
    },
  );

  testWidgets('pressed beside its words, they go faint as well', (t) async {
    await ready(t);
    await t.pumpWidget(stage(picker(_Sort.title, (_) {})));
    final all = t.getRect(find.byType(GlassMenuPicker<_Sort>)),
        words = find.text('Title');
    double shown() => t
        .widgetList<Strength>(
          find.ancestor(of: words, matching: find.byType(Strength)),
        )
        .fold(1, (k, o) => k * o.strength);
    final above = all.topCenter + const Offset(0, 3);
    expect(t.getRect(words).contains(above), isFalse);
    expect(shown(), 1);
    final press = await t.startGesture(above);
    await t.pump();
    expect(shown(), .3);
    await press.up();
    await t.pumpAndSettle();
    expect(find.byType(GlassRow), findsNWidgets(_Sort.values.length));
  });

  testWidgets("one that can't be used doesn't open", (t) async {
    await ready(t);
    await t.pumpWidget(stage(picker(_Sort.title, null)));
    await t.tap(find.byType(GlassMenuPicker<_Sort>), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(GlassRow), findsNothing);
  });

  testWidgets(
    'a menu whose rows are neither on nor off keeps no column for a check',
    (t) async {
      await ready(t);
      Widget menu(bool? checked) => Overlay.wrap(
        child: Align(
          alignment: AlignmentDirectional.topEnd,
          child: GlassMenu(
            semanticLabel: 'Options',
            items: [
              GlassMenuItem(label: 'Copy', onPressed: () {}),
              GlassMenuItem(label: 'Share', checked: checked, onPressed: () {}),
            ],
            child: const SizedBox.square(key: Key('button'), dimension: 48),
          ),
        ),
      );
      await t.pumpWidget(stage(menu(null)));
      await t.tap(find.byKey(const Key('button')));
      await t.pumpAndSettle();
      final plain = t.getRect(find.text('Copy')).left;
      expect(t.getRect(find.text('Share')).left, plain);
      await t.pumpWidget(stage(const SizedBox()));
      await t.pumpWidget(stage(menu(false)));
      await t.tap(find.byKey(const Key('button')));
      await t.pumpAndSettle();
      // With a row that can be on, both are set in 15.3 points further, as on iPhone, to leave room for the check.
      expect(t.getRect(find.text('Copy')).left, closeTo(plain + 15.3, .01));
      expect(
        t.getRect(find.text('Share')).left,
        t.getRect(find.text('Copy')).left,
      );
    },
  );

  testWidgets(
    'on the page its words are the accent, fainter while held, grey when off, with no glass behind them',
    (t) async {
      await ready(t);
      // The test's font draws each letter as a block of the words' colour.
      Offset word() => t.getRect(find.text('Title')).center;
      await t.pumpWidget(
        stage(picker(_Sort.title, (_) {}), color: const Color(0xFFF2F2F7)),
      );
      final rest = await see(t);
      expect(rest.colour(word()), [0, 0x88, 0xFF]);
      // Beside the words lies the page itself.
      final words = t.getRect(find.text('Title'));
      expect(rest.colour(Offset(words.left - 3, words.center.dy)), [
        0xF2,
        0xF2,
        0xF7,
      ]);
      final finger = await t.startGesture(word());
      await t.pump(const Duration(milliseconds: 50));
      final held = await see(t);
      expect(held.colour(word())[0], greaterThan(0xA0));
      await finger.cancel();
      await t.pumpAndSettle();
      await t.pumpWidget(
        stage(picker(_Sort.title, null), color: const Color(0xFFF2F2F7)),
      );
      await t.pumpAndSettle();
      final off = (await see(t)).colour(word());
      expect(off[0], inInclusiveRange(0xB0, 0xC4));
      expect(off[2] - off[0], inInclusiveRange(2, 8));
    },
  );

  testWidgets(
    'its menu opens out of the words, which give way to it, and on glass the button is a capsule',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(picker(_Sort.title, (_) {}), color: const Color(0xFFF2F2F7)),
      );
      final words = t.getRect(find.text('Title'));
      await open(t);
      expect(
        find.descendant(
          of: find.byType(GlassRow),
          matching: find.text('Due date'),
        ),
        findsOneWidget,
      );
      // The words on the page are hidden while it is open.
      final opened = await see(t);
      expect(opened.colour(words.center), isNot([0, 0x88, 0xFF]));
      await t.pumpWidget(stage(const SizedBox()));
      await t.pumpWidget(
        stage(
          picker(_Sort.title, (_) {}, glass: true),
          color: const Color(0xFFF2F2F7),
        ),
      );
      final glassy = await see(t);
      final on = t.getRect(find.text('Title'));
      // On glass the words take the glass's ink, and the capsule's edge lies before them.
      expect(glassy.colour(on.center), isNot([0, 0x88, 0xFF]));
      expect(
        glassy.colour(Offset(on.left - 3, on.center.dy)),
        isNot([0xF2, 0xF2, 0xF7]),
      );
    },
  );

  group('where the menu opens', () {
    Rect menu(WidgetTester t) => t.getRect(
      find.ancestor(
        of: find.byType(GlassRow).first,
        matching: find.byType(UnfoldWords),
      ),
    );
    Rect button(WidgetTester t) =>
        t.getRect(find.byType(GlassMenuPicker<_Sort>));

    testWidgets(
      'standing alone on a page, over its words, as iPhone opens a picker that stands alone',
      (t) async {
        await ready(t);
        await t.pumpWidget(stage(picker(_Sort.title, (_) {})));
        final b = button(t), words = t.getRect(find.text('Title'));
        await open(t);
        final m = menu(t);
        // Measured on iPhone mid-screen: the menu's top level with the top of a button the words' line and 14 high round
        // the words, so it covers them; its end 13.6 past theirs.
        expect(m.top, closeTo(b.center.dy - (.597 * 17 + 7), .01));
        expect(
          m.top,
          lessThanOrEqualTo(words.top),
          reason: 'over the words: $m, words $words',
        );
        final screen = t.view.physicalSize / t.view.devicePixelRatio;
        expect(
          m.right,
          closeTo((b.right + 13.6).clamp(0, screen.width - 16), .01),
          reason: 'past its end, as far as the capsule round the words reaches',
        );
        expect(
          b.right + 13.6,
          greaterThan(screen.width - 16),
          reason: 'here the margin holds it',
        );
      },
    );

    testWidgets('at the end of a list row, over itself, as before', (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: GlassListSection(
                  children: [
                    GlassListRow(
                      title: const Text('Sort by'),
                      trailing: GlassMenuPicker<_Sort>(
                        value: _Sort.title,
                        options: _Sort.values,
                        labelOf: label,
                        onChanged: (_) {},
                        semanticLabel: 'Sort by',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final b = button(t);
      await open(t);
      // Apple's: level with the top of a button the words' line and 14 high round the value (339 for the button 339 to 373.3).
      expect(menu(t).top, closeTo(b.center.dy - (.597 * 17 + 7), .01));
    });

    testWidgets(
      'standing alone with room past its end, the menu reaches 13.6 points past it',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 60, 20),
                child: Align(
                  alignment: Alignment.topRight,
                  child: GlassMenuPicker<_Sort>(
                    value: _Sort.title,
                    options: _Sort.values,
                    labelOf: label,
                    onChanged: (_) {},
                    semanticLabel: 'Sort by',
                  ),
                ),
              ),
            ),
          ),
        );
        final b = button(t);
        await open(t);
        expect(menu(t).right, closeTo(b.right + 13.6, .01));
      },
    );

    testWidgets(
      'in a list, stacked under its name as at the larger text sizes, over itself, as iPhone does',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: GlassListSection(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sort by'),
                          GlassMenuPicker<_Sort>(
                            value: _Sort.title,
                            options: _Sort.values,
                            labelOf: label,
                            onChanged: (_) {},
                            semanticLabel: 'Sort by',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        final b = button(t);
        await open(t);
        expect(
          menu(t).top,
          closeTo(b.center.dy - (.597 * 17 + 7), .01),
          reason: 'Apple: over the value, under the name, level with the top of a box the line and 14 high round it',
        );
      },
    );

    // iOS's text sizes: large, xxxLarge, accessibility 1 and 2.
    for (final (scale, wide, row) in const [
      (1.0, false, 42.0),
      (23 / 17, false, 56.7),
      (28 / 17, true, 67.3),
      (33 / 17, true, 80.0),
    ]) {
      testWidgets(
        'at ${scale.toStringAsFixed(2)}x text the menu is ${wide ? 'as wide as the screen\'s margins' : '250 wide'}, its rows grow with the words',
        (t) async {
          await ready(t);
          await t.pumpWidget(
            stage(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: Overlay.wrap(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: GlassMenuPicker<String>(
                        value: 'Guide',
                        options: const ['Map', 'Guide', 'Print'],
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.tap(find.text('Guide'));
          await t.pumpAndSettle();
          final m = menu(t),
              screen = t.view.physicalSize / t.view.devicePixelRatio;
          // Apple's: 250 up to xxxLarge, 358 on a screen of 390 from accessibility 1 on; rows 42, 56.7 (xxxLarge), 67.3 (AX1), 80 (AX2).
          expect(m.width, closeTo(wide ? screen.width - 32 : 250, .01));
          final rows = find.byType(GlassRow);
          expect(rows, findsNWidgets(3));
          for (final r in rows.evaluate()) {
            expect(
              t.getSize(find.byWidget(r.widget)).height,
              closeTo(row, 1.5),
              reason: 'row at ${scale}x',
            );
          }
        },
      );
    }

    testWidgets('with no room under it, over itself', (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: GlassMenuPicker<_Sort>(
                  value: _Sort.title,
                  options: _Sort.values,
                  labelOf: label,
                  onChanged: (_) {},
                  semanticLabel: 'Sort by',
                ),
              ),
            ),
          ),
        ),
      );
      final b = button(t);
      await open(t);
      expect(menu(t).bottom, closeTo(b.bottom, .01));
      // Its values stay in their order, where the rows of a menu go up from the button.
      double top(_Sort s) => t
          .getRect(
            find.descendant(
              of: find.byType(GlassRow),
              matching: find.text(label(s)),
            ),
          )
          .top;
      expect(top(_Sort.due), lessThan(top(_Sort.title)));
      expect(top(_Sort.title), lessThan(top(_Sort.project)));
    });

    testWidgets('on glass, over itself, as other menus', (t) async {
      await ready(t);
      await t.pumpWidget(stage(picker(_Sort.title, (_) {}, glass: true)));
      final b = button(t);
      await open(t);
      expect(menu(t).top, closeTo(b.top, .01));
    });
  });
}
