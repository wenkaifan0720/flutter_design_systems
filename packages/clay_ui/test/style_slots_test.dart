// Every part honours its style the way Material's do (12-01): the part's
// `style:`, then its theme style, then Clay's own. Per control family: a
// fixedSize and a shape change the drawing; a box under a finger's size
// keeps a target of 40 (and a style's tapTargetSize raises it); a
// direction-aware shape lands on the reading side in RTL.
import 'dart:typed_data';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _k = Key('part');

class _Case {
  const _Case(
    this.name,
    this.build, {
    required this.fixed,
    required this.small,
  });

  final String name;
  final Widget Function(ClayStyle? style, VoidCallback? onTap) build;

  /// A size the part's face takes, larger than the touch floor.
  final Size fixed;

  /// A size under the floor.
  final Size small;
}

final _cases = <String, List<_Case>>{
  'keys': [
    _Case(
      'button',
      (style, onTap) =>
          ClayButton(onPressed: onTap, style: style, child: const Text('Save')),
      fixed: const Size(200, 52),
      small: const Size(120, 20),
    ),
    _Case(
      'icon button',
      (style, onTap) => ClayIconButton(
        icon: const SizedBox.square(dimension: 16),
        tooltip: 'Add',
        onPressed: onTap,
        style: style,
      ),
      fixed: const Size.square(52),
      small: const Size.square(20),
    ),
  ],
  'choices': [
    _Case(
      'checkbox',
      (style, onTap) => ClayCheckbox(
        value: false,
        onChanged: onTap == null ? null : (_) => onTap(),
        semanticLabel: 'Walk',
        style: style,
      ),
      fixed: const Size.square(52),
      small: const Size.square(16),
    ),
    _Case(
      'switch',
      (style, onTap) => ClaySwitch(
        value: false,
        onChanged: onTap == null ? null : (_) => onTap(),
        semanticLabel: 'Remind me',
        style: style,
      ),
      fixed: const Size(80, 44),
      small: const Size(40, 20),
    ),
  ],
  'fields': [
    _Case(
      'text field',
      (style, onTap) {
        // A field's tap is its focus.
        final focus = FocusNode();
        addTearDown(focus.dispose);
        if (onTap != null) {
          focus.addListener(() {
            if (focus.hasFocus) onTap();
          });
        }
        return ClayTextField(
          hintText: 'Search',
          focusNode: focus,
          style: style,
        );
      },
      fixed: const Size(240, 52),
      small: const Size(240, 28),
    ),
  ],
  'chips': [
    _Case(
      'chip',
      (style, onTap) => ClayChip(
        label: const Text('Morning'),
        onSelected: onTap == null ? null : (_) => onTap(),
        style: style,
      ),
      fixed: const Size(160, 48),
      small: const Size(140, 20),
    ),
  ],
  'display': [
    _Case(
      'avatar',
      (style, _) => ClayAvatar(name: 'Ada Lovelace', style: style),
      fixed: const Size.square(56),
      small: const Size.square(20),
    ),
  ],
};

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  TextDirection direction = TextDirection.ltr,
  ClayThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(600, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ClayApp(
      theme: theme ?? ClayThemeData.light(),
      home: Directionality(
        textDirection: direction,
        child: Center(
          child: RepaintBoundary(key: _k, child: part),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The part's outermost face.
Finder _face() => find
    .descendant(
      of: find.byKey(_k),
      matching: find.byWidgetPredicate(
        (w) => w is ClaySurface || w is AnimatedClaySurface,
      ),
    )
    .first;

Future<(Uint8List, int)> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_k));
  return (await tester.runAsync<(Uint8List, int)>(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (bytes.buffer.asUint8List(), width);
  }))!;
}

void main() {
  for (final MapEntry(key: family, value: cases) in _cases.entries) {
    group(family, () {
      for (final c in cases) {
        testWidgets("${c.name}: a fixedSize sizes its face", (tester) async {
          await _show(
            tester,
            c.build(
              ClayStyle(fixedSize: WidgetStatePropertyAll(c.fixed)),
              () {},
            ),
          );
          expect(tester.getSize(_face()), c.fixed);
        });

        testWidgets("${c.name}: a shape changes the drawing", (tester) async {
          await _show(tester, c.build(null, () {}));
          final own = (await _pixels(tester)).$1;
          await _show(
            tester,
            c.build(
              const ClayStyle(
                shape: WidgetStatePropertyAll(
                  BeveledRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              () {},
            ),
          );
          final shaped = (await _pixels(tester)).$1;
          expect(shaped, isNot(equals(own)));
        });

        testWidgets(
          "${c.name}: a small box keeps a target of 40, a style raises it",
          (tester) async {
            var taps = 0;
            await _show(
              tester,
              c.build(
                ClayStyle(fixedSize: WidgetStatePropertyAll(c.small)),
                () => taps++,
              ),
            );
            expect(tester.getSize(_face()).height, c.small.height);
            // An avatar is no control: it has no target.
            if (c.name == 'avatar') return;
            expect(
              tester.getSize(find.byKey(_k)).height,
              greaterThanOrEqualTo(40),
            );
            // Inside the floor, outside the face.
            await tester.tapAt(tester.getCenter(_face()) + const Offset(0, 18));
            await tester.pumpAndSettle();
            expect(taps, 1);
            FocusManager.instance.primaryFocus?.unfocus();
            await _show(
              tester,
              c.build(
                ClayStyle(
                  fixedSize: WidgetStatePropertyAll(c.small),
                  tapTargetSize: const Size.square(56),
                ),
                () => taps++,
              ),
            );
            await tester.tapAt(tester.getCenter(_face()) + const Offset(0, 26));
            await tester.pumpAndSettle();
            expect(taps, 2);
          },
        );

        testWidgets("${c.name}: a start corner lands on the reading side", (
          tester,
        ) async {
          // A face with one round corner at the top start, the others square.
          final style = ClayStyle(
            fixedSize: WidgetStatePropertyAll(c.fixed),
            shape: const WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(16),
                ),
              ),
            ),
          );
          for (final direction in TextDirection.values) {
            await _show(tester, c.build(style, () {}), direction: direction);
            final (px, width) = await _pixels(tester);
            final at = tester
                .getRect(_face())
                .shift(-tester.getTopLeft(find.byKey(_k)));
            int alpha(double x, double y) =>
                px[(y.floor() * width + x.floor()) * 4 + 3];
            final left = alpha(at.left + 1.5, at.top + 1.5);
            final right = alpha(at.right - 2.5, at.top + 1.5);
            final (round, square) = direction == TextDirection.ltr
                ? (left, right)
                : (right, left);
            expect(round, lessThan(128), reason: '$direction: start corner');
            expect(square, greaterThan(200), reason: '$direction: end corner');
          }
        });
      }
    });
  }

  testWidgets("a part's style comes before its theme style", (tester) async {
    final theme = ClayThemeData.light().copyWith(
      checkboxStyle: const ClayStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(28)),
      ),
    );
    await _show(
      tester,
      _cases['choices']!.first.build(null, () {}),
      theme: theme,
    );
    expect(tester.getSize(_face()), const Size.square(28));
    await _show(
      tester,
      _cases['choices']!.first.build(
        const ClayStyle(fixedSize: WidgetStatePropertyAll(Size.square(32))),
        () {},
      ),
      theme: theme,
    );
    expect(tester.getSize(_face()), const Size.square(32));
  });
}
