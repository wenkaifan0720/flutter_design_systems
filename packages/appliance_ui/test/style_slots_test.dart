// Every part honours its style the way Material's do (12-01): the part's
// `style:`, then its theme style, then Appliance's own. Per control family:
// a fixedSize and a shape change the drawing; a box under a finger's size
// keeps a target of 40 (and a style's tapTargetSize raises it); a
// direction-aware shape lands on the reading side in RTL.
import 'dart:typed_data';

import 'package:appliance_ui/appliance_parts.dart';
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
  final Widget Function(ApplianceStyle? style, VoidCallback? onTap) build;

  /// A size the part's face takes, larger than the touch floor.
  final Size fixed;

  /// A size under the floor.
  final Size small;
}

final _cases = <String, List<_Case>>{
  'keys': [
    _Case(
      'button',
      (style, onTap) => ApplianceButton(
        onPressed: onTap,
        style: style,
        child: const Text('Save'),
      ),
      fixed: const Size(200, 52),
      small: const Size(120, 20),
    ),
    _Case(
      'icon button',
      (style, onTap) => ApplianceIconButton(
        icon: const SizedBox.square(dimension: 16),
        semanticLabel: 'Add',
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
      (style, onTap) => ApplianceCheckbox(
        value: false,
        onChanged: onTap == null ? null : (_) => onTap(),
        semanticLabel: 'Fresh',
        style: style,
      ),
      fixed: const Size.square(52),
      small: const Size.square(16),
    ),
    _Case(
      'switch',
      (style, onTap) => ApplianceSwitch(
        value: false,
        onChanged: onTap == null ? null : (_) => onTap(),
        semanticLabel: 'Steam',
        style: style,
      ),
      fixed: const Size(80, 44),
      small: const Size(40, 20),
    ),
    _Case(
      'radio',
      (style, onTap) => ApplianceRadioGroup<int>(
        options: const [0],
        value: 1,
        labelOf: (_) => '',
        onChanged: (_) => onTap?.call(),
        style: style,
      ),
      fixed: const Size.square(52),
      small: const Size.square(16),
    ),
  ],
  'chips': [
    _Case(
      'chip',
      (style, onTap) => ApplianceChip(
        const Text('Fresh'),
        selected: false,
        onSelected: onTap == null ? null : (_) => onTap(),
        style: style,
      ),
      fixed: const Size(140, 48),
      small: const Size(90, 20),
    ),
  ],
  'display': [
    _Case(
      'avatar',
      (style, _) => ApplianceAvatar(name: 'Ada Lovelace', style: style),
      fixed: const Size.square(56),
      small: const Size.square(20),
    ),
  ],
};

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  TextDirection direction = TextDirection.ltr,
  ApplianceThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(600, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      theme: (theme ?? ApplianceThemeData.light()).copyWith(
        texture: ApplianceTexture.none,
      ),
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

// The part's outermost face; an avatar is its own.
Finder _face() {
  final faces = find.descendant(
    of: find.byKey(_k),
    matching: find.byWidgetPredicate(
      (w) => w is ApplianceSurface || w is AnimatedApplianceSurface,
    ),
  );
  return faces.evaluate().isEmpty ? find.byKey(_k) : faces.first;
}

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
  setUpAll(applianceLoadFonts);

  for (final MapEntry(key: family, value: cases) in _cases.entries) {
    group(family, () {
      for (final c in cases) {
        testWidgets("${c.name}: a fixedSize sizes its face", (tester) async {
          await _show(
            tester,
            c.build(
              ApplianceStyle(fixedSize: WidgetStatePropertyAll(c.fixed)),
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
              const ApplianceStyle(
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(3)),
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
                ApplianceStyle(fixedSize: WidgetStatePropertyAll(c.small)),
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
            await _show(
              tester,
              c.build(
                ApplianceStyle(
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
          // A square face with one round corner at the top start.
          final style = ApplianceStyle(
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
            expect(square, 255, reason: '$direction: end corner');
          }
        });
      }
    });
  }

  testWidgets("a part's style comes before its theme style", (tester) async {
    final theme = ApplianceThemeData.light().copyWith(
      toggleStyle: const ApplianceStyle(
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
        const ApplianceStyle(
          fixedSize: WidgetStatePropertyAll(Size.square(32)),
        ),
        () {},
      ),
      theme: theme,
    );
    expect(tester.getSize(_face()), const Size.square(32));
  });
}
