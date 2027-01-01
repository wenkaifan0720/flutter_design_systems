import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'faces.dart';
import 'support/padded_host.dart';
import 'support/value_owner.dart';

void main() {
  group('MinimalSegmentedButton', () {
    testWidgets("the chosen segment's line is the style's where it gives one", (
      tester,
    ) async {
      const purple = Color(0xFF7D4CDB);
      const frame = BorderSide(color: purple, width: 2);
      Future<BoxDecoration> thumb(WidgetStateProperty<BorderSide?> side) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          paddedHost(
            MinimalSegmentedButton(
              segments: const [
                MinimalButtonSegment(0, Text('Board')),
                MinimalButtonSegment(1, Text('List')),
              ],
              value: 0,
              semanticLabel: 'View',
              onChanged: (_) {},
              style: MinimalStyle(
                side: side,
                backgroundColor: WidgetStateProperty.resolveWith(
                  (states) =>
                      states.contains(WidgetState.selected) ? purple : null,
                ),
              ),
            ),
          ),
        );
        final boxes = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(MinimalSegmentedButton<int>),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>();
        // The strip's frame is the style's either way.
        expect(
          boxes.map((box) => box.border),
          contains(const Border.fromBorderSide(frame)),
        );
        return boxes.firstWhere((box) => box.color == purple);
      }

      final t = MinimalThemeData.standard();
      expect(
        (await thumb(const WidgetStatePropertyAll(frame))).border,
        Border.all(color: t.foreground, width: t.borderWidth),
      );
      final plain = await thumb(
        WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? BorderSide.none : frame,
        ),
      );
      expect(plain.border, isNull);
    });

    testWidgets(
      'it is as wide whichever segment is chosen, for the chosen name '
      'is heavier',
      (tester) async {
        await tester.pumpWidget(
          paddedHost(
            Row(
              children: [
                ValueOwner<int>(
                  initial: 0,
                  builder: (v, set) => MinimalSegmentedButton(
                    expand: false,
                    segments: const [
                      MinimalButtonSegment(0, Text('Board')),
                      MinimalButtonSegment(1, Text('Timeline')),
                      MinimalButtonSegment(2, Text('List')),
                    ],
                    value: v,
                    semanticLabel: 'View',
                    onChanged: set,
                  ),
                ),
              ],
            ),
          ),
        );
        final control = find.byType(MinimalSegmentedButton<int>);
        final width = tester.getSize(control).width;
        for (final name in ['Timeline', 'List', 'Board']) {
          await tester.tap(find.text(name));
          for (var frame = 0; frame < 20; frame++) {
            await tester.pump(const Duration(milliseconds: 16));
            expect(tester.getSize(control).width, width, reason: name);
          }
        }
      },
    );

    testWidgets('a tap picks a segment, which announces itself checked, '
        'one of a radio group', (tester) async {
      final handle = tester.ensureSemantics();
      final seen = <int>[];
      await tester.pumpWidget(
        paddedHost(
          SizedBox(
            width: 300,
            child: ValueOwner<int>(
              initial: 0,
              builder: (v, set) => MinimalSegmentedButton(
                segments: [
                  const MinimalButtonSegment(0, Text('Week')),
                  const MinimalButtonSegment(1, Text('Month')),
                  const MinimalButtonSegment(2, Text('Year')),
                ],
                value: v,
                semanticLabel: 'Range',
                onChanged: (next) {
                  seen.add(next);
                  set(next);
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(seen, [2]);
      final year = tester.getSemantics(find.text('Year')).getSemanticsData();
      expect(year.label, 'Year');
      expect(year.flagsCollection.isButton, isFalse);
      expect(year.flagsCollection.isChecked, CheckedState.isTrue);
      expect(year.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(year.flagsCollection.isSelected, Tristate.none);
      expect(year.flagsCollection.isEnabled, Tristate.isTrue);
      expect(year.hasAction(SemanticsAction.tap), isTrue);
      // Tapping the current segment reports nothing.
      await tester.tap(find.text('Year'));
      expect(seen, [2]);
      handle.dispose();
    });

    testWidgets('the arrow keys move the choice; taps above the strip land', (
      tester,
    ) async {
      final seen = <int>[];
      // The strip stands in a taller band, as in a row, so its padded hit
      // area is not clipped by a parent hugging its 32 px.
      await tester.pumpWidget(
        paddedHost(
          SizedBox(
            width: 300,
            height: 60,
            child: ValueOwner<int>(
              initial: 0,
              builder: (v, set) => Center(
                child: MinimalSegmentedButton(
                  segments: [
                    const MinimalButtonSegment(0, Text('List')),
                    const MinimalButtonSegment(1, Text('Board')),
                  ],
                  value: v,
                  onChanged: (next) {
                    seen.add(next);
                    set(next);
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen, [1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(seen, [1, 0]);

      final strip = faceOf(
        tester,
        find.bySubtype<MinimalSegmentedButton<Object?>>(),
      );
      expect(strip.height, MinimalChromeMetrics.control);
      // In the tap floor's band above the strip: (40 - 32) / 2.
      final reach = (MinimalLayout.tapTargets.touch.height - strip.height) / 2;
      await tester.tapAt(strip.topRight + Offset(-20, 1 - reach));
      await tester.pumpAndSettle();
      expect(seen, [1, 0, 1]);
    });

    testWidgets('null selects none; a tap and the keys choose one', (
      tester,
    ) async {
      final seen = <String?>[];
      final t = MinimalThemeData.standard();
      // The lines in the ink: the thumb's.
      int thumbs() => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(MinimalSegmentedButton<String?>),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where(
            (box) =>
                box.border ==
                Border.all(color: t.foreground, width: t.borderWidth),
          )
          .length;
      await tester.pumpWidget(
        paddedHost(
          SizedBox(
            width: 300,
            child: ValueOwner<String?>(
              initial: null,
              builder: (v, set) => MinimalSegmentedButton<String?>(
                segments: const [
                  MinimalButtonSegment('7', Text('7 days')),
                  MinimalButtonSegment('30', Text('30 days')),
                  MinimalButtonSegment('all', Text('All')),
                ],
                value: v,
                onChanged: (next) {
                  seen.add(next);
                  set(next == 'all' ? null : next);
                },
              ),
            ),
          ),
        ),
      );
      expect(thumbs(), 0);
      await tester.tap(find.text('30 days'));
      await tester.pumpAndSettle();
      expect(seen, ['30']);
      expect(thumbs(), 1);
      // The app takes it back to none.
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(thumbs(), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen, ['30', 'all', '7']);
      expect(thumbs(), 1);
    });

    testWidgets('it is one focus stop: after an arrow, Enter and Space keep '
        'the new choice', (tester) async {
      final seen = <int>[];
      await tester.pumpWidget(
        paddedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 300,
                child: ValueOwner<int>(
                  initial: 0,
                  builder: (v, set) => MinimalSegmentedButton(
                    segments: [
                      const MinimalButtonSegment(0, Text('Week')),
                      const MinimalButtonSegment(1, Text('Month')),
                      const MinimalButtonSegment(2, Text('Year')),
                    ],
                    value: v,
                    onChanged: (next) {
                      seen.add(next);
                      set(next);
                    },
                  ),
                ),
              ),
              MinimalButton(onPressed: () {}, child: const Text('After')),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(seen, [1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(seen, [1, 2]);
      // The next Tab leaves the control rather than visiting each segment.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.ancestor(
          of: find.byWidget(focused.widget),
          matching: find.byType(MinimalButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('expand: false hugs its labels; small is 28 px; no onChanged '
        'disables it', (tester) async {
      await tester.pumpWidget(
        paddedHost(
          const SizedBox(
            width: 300,
            child: Align(
              alignment: Alignment.centerRight,
              child: MinimalSegmentedButton(
                segments: [
                  MinimalButtonSegment(0, Text('List')),
                  MinimalButtonSegment(1, Text('Board')),
                ],
                value: 0,
                small: true,
                expand: false,
              ),
            ),
          ),
        ),
      );
      final box = faceOf(
        tester,
        find.bySubtype<MinimalSegmentedButton<Object?>>(),
      );
      expect(box.width, lessThan(300));
      expect(box.height, MinimalChromeMetrics.controlSm);
      final list = tester.getSize(find.text('List')).width;
      final board = tester.getSize(find.text('Board')).width;
      // The two segments share the widest label's width.
      expect(box.width, greaterThan(2 * (list > board ? list : board)));
      // Disabled, the whole track dims — thumb and frame, not just labels.
      final dim = tester.widget<Opacity>(
        find
            .descendant(
              of: find.bySubtype<MinimalSegmentedButton<Object?>>(),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(dim.opacity, 0.45);
      expect(find.byType(MinimalPressable), findsNothing);
      // The disabled choice is the thumb's hairline alone: its words keep
      // the rest's muted ink and regular weight.
      final t = MinimalThemeData.standard(Brightness.light);
      final chosen = tester.widget<Text>(find.text('List')).style!;
      expect(chosen.color, t.mutedForeground);
      expect(chosen.fontWeight, FontWeight.w400);
    });
  });
}
