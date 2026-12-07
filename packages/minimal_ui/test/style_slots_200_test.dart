// 2.0's style slots (the 12-01 rule): every slot that applies to what a part
// draws resolves as Material's do: the part's style, then its theme's, then
// the look's own. An app's sizes and corners change the drawing, a small face
// keeps a 40 px target, nested corners stay concentric, and RTL holds.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

WidgetStatePropertyAll<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

Finder _face(Type part) => find
    .descendant(
      of: find.byType(part),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
      ),
    )
    .first;

/// A part's face: the first animated box under it that wears a decoration
/// (the press wash round it wears only a foreground one).
Finder _animated(Type part) => find
    .descendant(
      of: find.byType(part),
      matching: find.byWidgetPredicate(
        (w) => w is AnimatedContainer && w.decoration != null,
      ),
    )
    .first;

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) {
  final Object widget = tester.widget(finder);
  final decoration = switch (widget) {
    AnimatedContainer(:final decoration) => decoration,
    Container(:final decoration) => decoration,
    // MinimalAnimatedBox, the parts' private face.
    _ => (widget as dynamic).decoration as Decoration?,
  };
  return decoration! as BoxDecoration;
}

/// The switch's thumb: the box the track's align carries.
Finder _thumb() => find
    .descendant(
      of: find.descendant(
        of: find.byType(MinimalSwitch),
        matching: find.byType(AnimatedAlign),
      ),
      matching: find.byType(AnimatedContainer),
    )
    .first;

void main() {
  final light = MinimalThemeData.standard();
  MinimalThemeData themed(
    MinimalComponentThemes Function(MinimalComponentThemes c) f,
  ) => light.copyWith(components: f(light.components));

  group('choice controls', () {
    testWidgets("a checkbox takes the app's size and corners from the theme", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalCheckbox(value: true, onChanged: (_) {}),
          ),
          theme: themed(
            (c) => c.copyWith(
              checkbox: MinimalStyle(
                fixedSize: _all(const Size.square(28)),
                borderRadius: _all(BorderRadius.circular(6)),
              ),
            ),
          ),
        ),
      );
      final face = _animated(MinimalCheckbox);
      expect(tester.getSize(face), const Size.square(28));
      expect(
        _decorationOf(tester, face).borderRadius,
        BorderRadius.circular(6),
      );
    });

    testWidgets('a small checkbox keeps a 40 px target', (tester) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalCheckbox(
              value: false,
              onChanged: (_) {},
              style: MinimalStyle(fixedSize: _all(const Size.square(12))),
            ),
          ),
        ),
      );
      expect(tester.getSize(_animated(MinimalCheckbox)), const Size.square(12));
      final target = tester.getSize(find.byType(MinimalCheckbox));
      expect(target.width, greaterThanOrEqualTo(40));
      expect(target.height, greaterThanOrEqualTo(40));
    });

    testWidgets("a radio takes the app's size, and its corners over the disc", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalRadio(
              selected: true,
              onPressed: () {},
              style: MinimalStyle(
                fixedSize: _all(const Size.square(24)),
                borderRadius: _all(BorderRadius.circular(4)),
              ),
            ),
          ),
        ),
      );
      final face = _animated(MinimalRadio);
      expect(tester.getSize(face), const Size.square(24));
      expect(
        _decorationOf(tester, face).borderRadius,
        BorderRadius.circular(4),
      );
    });

    testWidgets("a switch's track and thumb take the app's size and room", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          MinimalSwitch(
            value: true,
            onChanged: (_) {},
            style: MinimalStyle(
              fixedSize: _all(const Size(48, 28)),
              padding: _all(const EdgeInsets.all(3)),
            ),
          ),
        ),
      );
      expect(tester.getSize(_animated(MinimalSwitch)), const Size(48, 28));
      expect(tester.getSize(_thumb()), const Size.square(22));
    });

    testWidgets("a radio group's words stay centred on a grown circle", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          MinimalRadioGroup<int>(
            options: const [MinimalRadioOption(value: 0, label: Text('Daily'))],
            value: 0,
            onChanged: (_) {},
            style: MinimalStyle(fixedSize: _all(const Size.square(28))),
          ),
        ),
      );
      final mark = tester.getRect(_animated(MinimalRadio));
      final words = tester.getRect(find.text('Daily'));
      expect(mark.height, 28);
      expect(words.center.dy, moreOrLessEquals(mark.center.dy, epsilon: 1));
    });

    testWidgets(
      'in RTL a sized checkbox stands on the start edge of its target',
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            Directionality(
              textDirection: TextDirection.rtl,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: MinimalCheckbox(
                  value: true,
                  onChanged: (_) {},
                  style: MinimalStyle(fixedSize: _all(const Size.square(28))),
                ),
              ),
            ),
          ),
        );
        final face = tester.getRect(_animated(MinimalCheckbox));
        final target = tester.getRect(find.byType(MinimalCheckbox));
        expect(face.size, const Size.square(28));
        expect(face.right, moreOrLessEquals(target.right));
      },
    );
  });

  group('buttons', () {
    testWidgets("a button's face takes the theme's fixed size", (tester) async {
      await tester.pumpWidget(
        columnHost(
          MinimalButton(onPressed: () {}, child: const Text('Save')),
          theme: themed(
            (c) => c.copyWith(
              primaryButton: MinimalStyle(fixedSize: _all(const Size(160, 40))),
            ),
          ),
        ),
      );
      expect(tester.getSize(_face(MinimalButton)), const Size(160, 40));
    });

    testWidgets("a button's tapTargetSize raises its target, never lowers it", (
      tester,
    ) async {
      Future<Size> target(Size want) async {
        await tester.pumpWidget(
          columnHost(
            Align(
              alignment: Alignment.topLeft,
              child: MinimalButton(
                onPressed: () {},
                style: MinimalStyle(tapTargetSize: want),
                child: const Text('Go'),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(MinimalButton));
      }

      expect((await target(const Size.square(56))).height, 56);
      expect(
        (await target(const Size.square(8))).height,
        greaterThanOrEqualTo(40),
      );
    });

    testWidgets(
      "an icon button's square takes the app's size; its target stays",
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            Align(
              alignment: Alignment.topLeft,
              child: MinimalIconButton(
                const MinimalGlyph(RawGlyph.close),
                semanticLabel: 'Close',
                onPressed: () {},
                style: MinimalStyle(fixedSize: _all(const Size.square(24))),
              ),
            ),
          ),
        );
        expect(tester.getSize(_face(MinimalIconButton)), const Size.square(24));
        expect(
          tester.getSize(find.byType(MinimalIconButton)).height,
          greaterThanOrEqualTo(40),
        );
      },
    );

    testWidgets("a chip takes the app's control height", (tester) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalChip(
              const Text('Open'),
              onPressed: () {},
              style: MinimalStyle(
                fixedSize: _all(const Size(double.infinity, 40)),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(_face(MinimalChip)).height, 40);
    });

    testWidgets("a segmented control's strip takes the app's height", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          MinimalSegmentedButton<int>(
            segments: const [
              MinimalButtonSegment(0, Text('Day')),
              MinimalButtonSegment(1, Text('Week')),
            ],
            value: 0,
            onChanged: (_) {},
            style: MinimalStyle(
              fixedSize: _all(const Size(double.infinity, 48)),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(MinimalSegmentedButton<int>)).height,
        48,
      );
    });
  });

  group('fields and sliders', () {
    testWidgets("a field group takes the theme's control height", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalInputGroup(hintText: 'Search'),
          theme: themed(
            (c) => c.copyWith(
              textField: MinimalStyle(
                fixedSize: _all(const Size(double.infinity, 48)),
              ),
            ),
          ),
        ),
      );
      final box = find
          .descendant(
            of: find.byType(MinimalInputGroup),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first;
      expect(tester.getSize(box).height, 48);
    });

    testWidgets(
      "a slider's thumb takes the app's size, its strip grown round it",
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            MinimalSlider(
              value: .5,
              onChanged: (_) {},
              showLabel: false,
              style: MinimalStyle(fixedSize: _all(const Size.square(40))),
            ),
          ),
        );
        // The thumb and its 4 px halo each side.
        expect(tester.getSize(find.byType(MinimalSlider)).height, 48);
      },
    );
  });

  group('surfaces', () {
    testWidgets("an avatar takes the app's size and corners", (tester) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalAvatar(
              'Ana Lima',
              style: MinimalStyle(
                fixedSize: _all(const Size.square(48)),
                borderRadius: _all(BorderRadius.circular(8)),
              ),
            ),
          ),
        ),
      );
      final face = find
          .descendant(
            of: find.byType(MinimalAvatar),
            matching: find.byType(Container),
          )
          .first;
      expect(tester.getSize(face), const Size.square(48));
      expect(
        _decorationOf(tester, face).borderRadius,
        BorderRadius.circular(8),
      );
    });

    testWidgets(
      "a card casts the app's shadows, and its depth scales its own",
      (tester) async {
        const shadow = [BoxShadow(blurRadius: 6, offset: Offset(0, 2))];
        BoxDecoration card(WidgetTester tester) => _decorationOf(
          tester,
          find
              .descendant(
                of: find.byType(MinimalCard),
                matching: find.byType(Container),
              )
              .first,
        );
        await tester.pumpWidget(
          columnHost(
            MinimalCard(
              style: MinimalStyle(shadows: _all(shadow)),
              child: const Text('a'),
            ),
          ),
        );
        expect(card(tester).boxShadow, shadow);

        await tester.pumpWidget(
          columnHost(
            MinimalCard(
              treatment: MinimalCardTreatment.raised,
              style: MinimalStyle(depth: _all(2.0)),
              child: const Text('a'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(card(tester).boxShadow, [
          for (final s in light.shadowSm) s.scale(2),
        ]);
      },
    );
  });

  group('nested corners stay concentric under an app radius', () {
    testWidgets("a menu's rows are its radius less its room and rim", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          Align(
            alignment: Alignment.topLeft,
            child: MinimalMenu.button(
              const MinimalGlyph(RawGlyph.close),
              text: const Text('More'),
              semanticLabel: 'Actions',
              items: [MinimalMenuItem('Rename', onPressed: () {})],
            ),
          ),
          theme: themed(
            (c) => c.copyWith(
              menu: MinimalStyle(
                borderRadius: _all(BorderRadius.circular(20)),
                padding: _all(const EdgeInsets.all(6)),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final row = find
          .ancestor(
            of: find.text('Rename'),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration != null,
            ),
          )
          .first;
      final radius = switch (tester.widget<Container>(row).decoration) {
        BoxDecoration(:final borderRadius) => borderRadius,
        ShapeDecoration(shape: RoundedRectangleBorder(:final borderRadius)) =>
          borderRadius,
        _ => null,
      };
      // 20 less the 6 px room and the 1 px rim inside the card's edge.
      expect(radius, BorderRadius.circular(13));
    });
    testWidgets(
      "a segmented control's thumb is the strip's radius less its inset",
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            MinimalSegmentedButton<int>(
              segments: const [
                MinimalButtonSegment(0, Text('Day')),
                MinimalButtonSegment(1, Text('Week')),
              ],
              value: 0,
              onChanged: (_) {},
            ),
            theme: themed(
              (c) => c.copyWith(
                segmentedButton: MinimalStyle(
                  borderRadius: _all(BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        );
        expect(
          _decorationOf(
            tester,
            _animated(MinimalSegmentedButton<int>),
          ).borderRadius,
          BorderRadius.circular(10),
        );
      },
    );

    testWidgets(
      "an outlined toggle group's end cells are its radius less its side",
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            MinimalToggleGroup<int>(
              items: const [
                MinimalToggleItem(0, label: Text('B')),
                MinimalToggleItem(1, label: Text('I')),
              ],
              selected: const {0},
              onSelectionChanged: (_) {},
              style: MinimalStyle(
                borderRadius: _all(BorderRadius.circular(12)),
                side: _all(const BorderSide(width: 2)),
              ),
            ),
          ),
        );
        final first = _decorationOf(tester, _face(MinimalToggleGroup<int>));
        final r = first.borderRadius!.resolve(TextDirection.ltr);
        // 12 less the 2 px side the frame draws.
        expect(r.topLeft, const Radius.circular(10));
        expect(r.topRight, Radius.zero);
      },
    );

    testWidgets(
      "a switch's thumb is the track's radius less the room round it",
      (tester) async {
        await tester.pumpWidget(
          columnHost(
            MinimalSwitch(
              value: true,
              onChanged: (_) {},
              style: MinimalStyle(borderRadius: _all(BorderRadius.circular(6))),
            ),
          ),
        );
        expect(
          _decorationOf(tester, _thumb()).borderRadius,
          BorderRadius.circular(4),
        );
      },
    );
  });
}
