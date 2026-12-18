import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(Widget child, {PixelThemeData? theme}) => PixelApp(
  theme: theme,
  home: Center(child: child),
);

void main() {
  final colors = PixelColors.day();
  const grid = PixelGrid(devicePixelRatio: 2.625);

  group('PixelStyleOf', () {
    test('a face colour shades a ramp of its own; a whole ramp wins', () {
      const green = Color(0xFF2E9A4A);
      final shaded = const PixelStyleOf([
        PixelStyle(backgroundColor: WidgetStatePropertyAll(green)),
      ], {}).ramp(colors.key);
      expect(shaded.face, green);
      expect(shaded.light, isNot(green));
      expect(shaded.onFace, colors.key.onFace);
      final whole = PixelStyleOf([
        PixelStyle(
          backgroundColor: const WidgetStatePropertyAll(green),
          slots: {PixelStyleSlots.ramp: WidgetStatePropertyAll(colors.danger)},
        ),
      ], {}).ramp(colors.key);
      expect(whole, colors.danger);
      expect(const PixelStyleOf([], {}).ramp(colors.key), colors.key);
    });

    test('the first layer wins, state by state', () {
      final look = PixelStyleOf(
        [
          PixelStyle(
            foregroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.hovered)
                  ? const Color(0xFF00FF00)
                  : null,
            ),
          ),
          const PixelStyle(
            foregroundColor: WidgetStatePropertyAll(Color(0xFFFF0000)),
          ),
        ],
        {WidgetState.hovered},
      );
      expect(look.words(colors.text), const Color(0xFF00FF00));
      final rest = PixelStyleOf(look.layers, const {});
      expect(rest.words(colors.text), const Color(0xFFFF0000));
    });

    test('sizes are whole art pixels on any grid', () {
      const look = PixelStyleOf([
        PixelStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(13, 5, 3, 0),
          ),
          minimumSize: WidgetStatePropertyAll(Size(41, 9)),
        ),
      ], {});
      final ltr = look.artPadding(grid, TextDirection.ltr)!;
      final rtl = look.artPadding(grid, TextDirection.rtl)!;
      expect(
        (ltr.left, ltr.top, ltr.right, ltr.bottom),
        (grid.round(13), grid.round(5), grid.round(3), 0),
      );
      expect(rtl.left, ltr.right);
      expect(look.artMinimumSize(grid), (grid.ceil(41), grid.ceil(9)));
      expect(
        const PixelStyleOf([], {}).artPadding(grid, TextDirection.ltr),
        isNull,
      );
    });

    test('corners map onto Pixel\'s steps, alike on all four', () {
      List<int> steps(RawCorner c) => PixelStyleOf([
        PixelStyle(corners: WidgetStatePropertyAll(RawCorners.all(c))),
      ], const {}).cornerSteps(PixelCorners.medium, height: 12);
      expect(steps(RawCorner.none), PixelCorners.none);
      expect(steps(RawCorner.extraSmall), PixelCorners.small);
      expect(steps(RawCorner.small), PixelCorners.small);
      expect(steps(RawCorner.medium), PixelCorners.medium);
      expect(steps(RawCorner.large), PixelCorners.large);
      expect(steps(RawCorner.extraLarge), PixelCorners.large);
      expect(steps(RawCorner.full), PixelCorners.circle(12));
      expect(
        const PixelStyleOf([], {}).cornerSteps(PixelCorners.large, height: 9),
        PixelCorners.large,
      );
    });

    test('depth scales the front band in whole pixels; 0 sets it flat', () {
      PixelStyleOf deep(double d) => PixelStyleOf([
        PixelStyle(depth: WidgetStatePropertyAll(d)),
      ], const {});
      expect(deep(0).band(2), 0);
      expect(deep(1.5).band(2), 3);
      expect(deep(2).band(2), 4);
      expect(const PixelStyleOf([], {}).band(2), 2);
    });
  });

  group('a button\'s style', () {
    testWidgets('padding from the theme slot, and the instance over it', (
      tester,
    ) async {
      Future<Size> sizeOf(PixelThemeData? theme, {PixelStyle? style}) async {
        await tester.pumpWidget(
          _host(
            PixelButton(
              style: style,
              onPressed: () {},
              child: const Text('Save'),
            ),
            theme: theme,
          ),
        );
        return tester.getSize(find.byType(PixelButton));
      }

      final plain = await sizeOf(null);
      final themed = await sizeOf(
        PixelThemeData(
          buttonStyle: const PixelStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 24),
            ),
          ),
        ),
      );
      // 7 art pixels a side of its own; 12 from the theme.
      expect(themed.width - plain.width, 2 * (12 - 7) * 2.0);
      final instance = await sizeOf(
        PixelThemeData(
          buttonStyle: const PixelStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 24),
            ),
          ),
        ),
        style: const PixelStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
        ),
      );
      expect(instance.width - plain.width, 2 * (2 - 7) * 2.0);
    });

    testWidgets('depth 0 sets the key flat', (tester) async {
      await tester.pumpWidget(
        _host(PixelButton(onPressed: () {}, child: const Text('Save'))),
      );
      // The key as drawn: its target round it is the reach a finger needs.
      Finder key() => find
          .descendant(
            of: find.byType(PixelButton),
            matching: find.byType(PixelPaint),
          )
          .first;
      final raised = tester.getSize(key()).height;
      await tester.pumpWidget(
        _host(
          PixelButton(
            style: const PixelStyle(depth: WidgetStatePropertyAll(0)),
            onPressed: () {},
            child: const Text('Save'),
          ),
        ),
      );
      final flat = tester.getSize(key()).height;
      expect(raised - flat, 2 * 2.0);
    });

    testWidgets('the cursor comes from the style', (tester) async {
      await tester.pumpWidget(
        _host(
          PixelButton(
            style: const PixelStyle(
              mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
            ),
            onPressed: () {},
            child: const Text('Save'),
          ),
        ),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(
        location: tester.getCenter(find.byType(PixelButton)),
      );
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.help,
      );
      await gesture.removePointer();
    });
  });

  group('each part reads its theme slot', () {
    // Twenty art pixels a side, more than any part's least size leaves
    // room for, so the words sit exactly that far in.
    const wide = PixelStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.all(40)),
    );
    // A part, the theme with its slot set, and the art pixels of the part's
    // own frame around the padding.
    final cases = <String, (Widget, PixelThemeData, int)>{
      'chip': (
        const PixelChip(label: Text('Studio')),
        PixelThemeData(chipStyle: wide),
        0,
      ),
      'card': (
        const PixelCard(child: Text('Studio')),
        PixelThemeData(cardStyle: wide),
        0,
      ),
      'list row': (
        const PixelListTile(title: Text('Studio')),
        PixelThemeData(listTileStyle: wide),
        0,
      ),
      'select': (
        PixelSelect<int>(
          items: const [PixelSelectItem(value: 1, label: 'Studio')],
          value: 1,
          onChanged: (_) {},
        ),
        PixelThemeData(selectStyle: wide),
        0,
      ),
      'text field': (
        const SizedBox(width: 300, child: PixelTextField(hintText: 'Studio')),
        PixelThemeData(textFieldStyle: wide),
        0,
      ),
      'tab bar': (
        PixelTabBar(
          tabs: const [PixelTab(label: Text('Studio'))],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        PixelThemeData(tabStyle: wide),
        2,
      ),
      'dialog': (
        const PixelDialog(title: Text('Studio')),
        PixelThemeData(dialogStyle: wide),
        0,
      ),
    };
    for (final MapEntry(key: name, value: (part, theme, frame))
        in cases.entries) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_host(part, theme: theme));
        final unit = PixelGrid.of(tester.element(find.byWidget(part))).unit;
        final inset =
            tester.getTopLeft(find.text('Studio')) -
            tester.getTopLeft(find.byWidget(part));
        expect(inset.dx, (20 + frame) * unit, reason: 'start');
        expect(inset.dy, (20 + frame) * unit, reason: 'top');
      });
    }
  });
}
