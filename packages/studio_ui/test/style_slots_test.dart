// ui_core 2.0's style slots and theme settings on Studio: each slot a style sets is drawn, a part with none keeps its
// face, and the theme holds an app's glyphs, face, motion, tap areas and tokens.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

import 'support/plain_page.dart';

Widget host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  StudioThemeData? theme,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: studioPages,
  home: StudioTheme(
    data: theme ?? StudioThemeData.light(),
    child: Directionality(
      textDirection: direction,
      child: Center(child: child),
    ),
  ),
);

Widget button(StudioStyle? style, {Widget? icon, String words = 'Save'}) =>
    StudioButton(Text(words), onPressed: () {}, icon: icon, style: style);

// The face the button's surface is moving to.
StudioDecoration faceOf(WidgetTester tester) => tester
    .widget<AnimatedStudioSurface>(
      find.descendant(
        of: find.byType(StudioButton),
        matching: find.byType(AnimatedStudioSurface),
      ),
    )
    .decoration;

// The face the button's surface stands at now.
StudioDecoration drawnOf(WidgetTester tester) => tester
    .widget<StudioSurface>(
      find.descendant(
        of: find.byType(StudioButton),
        matching: find.byType(StudioSurface),
      ),
    )
    .decoration;

@immutable
class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.accent);

  final Color accent;

  @override
  _Brand copyWith({Color? accent}) => _Brand(accent ?? this.accent);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(accent, other.accent, t)!);
}

void main() {
  testWidgets('a fixed size is the face\'s size', (tester) async {
    await tester.pumpWidget(
      host(
        button(
          const StudioStyle(fixedSize: WidgetStatePropertyAll(Size(200, 56))),
        ),
      ),
    );
    expect(tester.getSize(find.byType(StudioButton)), const Size(200, 56));
  });

  testWidgets('a most size holds a long label in', (tester) async {
    await tester.pumpWidget(
      host(
        button(
          const StudioStyle(
            maximumSize: WidgetStatePropertyAll(Size(120, double.infinity)),
          ),
          words: 'Send the whole episode to the shared folder',
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(StudioButton)).width,
      lessThanOrEqualTo(120),
    );
  });

  testWidgets('a square key takes a most and a fixed size', (tester) async {
    Widget key(StudioStyle style) => StudioIconButton(
      icon: const StudioGlyph(RawGlyph.close),
      tooltip: 'Close',
      style: style,
      onPressed: () {},
    );
    await tester.pumpWidget(
      host(
        key(
          const StudioStyle(
            fixedSize: WidgetStatePropertyAll(Size(72, 48)),
            tapTargetSize: Size.zero,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(StudioIconButton)), const Size(72, 48));
    await tester.pumpWidget(
      host(
        key(
          const StudioStyle(
            maximumSize: WidgetStatePropertyAll(Size.square(30)),
            tapTargetSize: Size.zero,
          ),
        ),
      ),
    );
    // The face takes the most size; the key's reach stays at the tap floor (a
    // tap target size raises it, never lowers it).
    expect(
      tester.getSize(
        find
            .descendant(
              of: find.byType(StudioIconButton),
              matching: find.byType(AnimatedStudioSurface),
            )
            .first,
      ),
      const Size(30, 30),
    );
    expect(tester.getSize(find.byType(StudioIconButton)), const Size(40, 40));
  });

  testWidgets(
    'alignment sets the words at the face\'s start, in either direction',
    (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          host(
            button(
              const StudioStyle(
                fixedSize: WidgetStatePropertyAll(Size(240, 44)),
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
            direction: direction,
          ),
        );
        final face = tester.getRect(find.byType(StudioButton));
        final words = tester.getRect(find.text('Save'));
        if (direction == TextDirection.ltr) {
          expect(words.left - face.left, lessThan(40), reason: '$direction');
        } else {
          expect(face.right - words.right, lessThan(40), reason: '$direction');
        }
      }
    },
  );

  testWidgets('a tap target size replaces the floor; zero hugs the face', (
    tester,
  ) async {
    await tester.pumpWidget(host(button(null)));
    final own = tester.getSize(find.byType(StudioButton));
    await tester.pumpWidget(
      host(button(const StudioStyle(tapTargetSize: Size(160, 64)))),
    );
    final big = tester.getSize(find.byType(StudioButton));
    expect(big.height, 64);
    expect(big.width, greaterThanOrEqualTo(160));
    await tester.pumpWidget(
      host(button(const StudioStyle(tapTargetSize: Size.zero))),
    );
    expect(
      tester.getSize(find.byType(StudioButton)).height,
      lessThanOrEqualTo(own.height),
    );
  });

  testWidgets('a style\'s cursor shows over the face', (tester) async {
    await tester.pumpWidget(
      host(
        button(
          const StudioStyle(
            mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Save')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  testWidgets('an icon colour inks the glyph, not the words', (tester) async {
    const red = Color(0xFFAA0000);
    await tester.pumpWidget(
      host(
        button(
          const StudioStyle(iconColor: WidgetStatePropertyAll(red)),
          icon: const StudioGlyph(RawGlyph.close),
        ),
      ),
    );
    final glyph = find.descendant(
      of: find.byType(StudioGlyph),
      matching: find.byType(Icon),
    );
    expect(IconTheme.of(tester.element(glyph)).color, red);
    final words = tester.renderObject<RenderParagraph>(find.text('Save'));
    expect((words.text as TextSpan).style?.color, isNot(red));
  });

  testWidgets('radius, depth and shadows reach the face', (tester) async {
    await tester.pumpWidget(host(button(null)));
    final own = faceOf(tester);
    expect(own.relief, isNull);
    expect(own.shadows, isNull);
    const shadow = BoxShadow(
      color: Color(0x66000000),
      blurRadius: 6,
      offset: Offset(0, 3),
    );
    await tester.pumpWidget(
      host(
        button(
          StudioStyle(
            borderRadius: WidgetStatePropertyAll(BorderRadius.circular(12)),
            depth: const WidgetStatePropertyAll(0),
            shadows: const WidgetStatePropertyAll([shadow]),
          ),
        ),
      ),
    );
    final face = faceOf(tester);
    expect(face.borderRadius, BorderRadius.circular(12));
    expect(face.relief, 0);
    expect(face.shadows, [shadow]);
  });

  testWidgets(
    'the builders stand behind and round the content, with the states',
    (tester) async {
      final seen = <Set<WidgetState>>[];
      await tester.pumpWidget(
        host(
          button(
            StudioStyle(
              backgroundBuilder: (context, states, child) => Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(
                      key: ValueKey('behind'),
                      color: Color(0x2200AA00),
                    ),
                  ),
                  ?child,
                ],
              ),
              foregroundBuilder: (context, states, child) {
                seen.add(states);
                return KeyedSubtree(
                  key: const ValueKey('round'),
                  child: child!,
                );
              },
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('behind')), findsOneWidget);
      expect(find.byKey(const ValueKey('round')), findsOneWidget);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.text('Save')));
      await tester.pumpAndSettle();
      expect(seen.last, contains(WidgetState.hovered));
    },
  );

  testWidgets('a style\'s motion moves the face; none lands at once', (
    tester,
  ) async {
    Future<double> travelAfterPress(StudioStyle? style) async {
      await tester.pumpWidget(host(button(style)));
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.text('Save')),
      );
      await tester.pump();
      await tester.pump();
      final travel = drawnOf(tester).travel;
      await press.up();
      await tester.pumpAndSettle();
      return travel;
    }

    expect(await travelAfterPress(null), lessThan(1));
    expect(
      await travelAfterPress(const StudioStyle(motion: RawMotion.none)),
      1,
    );
  });

  testWidgets('a part drawn whole takes the sizes and the shadows', (
    tester,
  ) async {
    const shadow = BoxShadow(color: Color(0x55000000), blurRadius: 4);
    await tester.pumpWidget(
      host(
        StudioTransportKey(
          icon: const Icon(LucideIcons.play),
          tooltip: 'Play',
          onPressed: () {},
          style: const StudioStyle(
            fixedSize: WidgetStatePropertyAll(Size.square(96)),
            backgroundColor: WidgetStatePropertyAll(Color(0x11000000)),
            shadows: WidgetStatePropertyAll([shadow]),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(StudioTransportKey)),
      const Size.square(96),
    );
    final drawn = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(StudioTransportKey),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => b.decoration)
        .whereType<ShapeDecoration>()
        .expand((d) => d.shadows ?? const <BoxShadow>[]);
    expect(drawn, contains(shadow));
  });

  testWidgets('an app\'s glyph for a role is drawn in its place', (
    tester,
  ) async {
    final theme = StudioThemeData.light().copyWith(
      glyphs: RawGlyphs({RawGlyph.close: (context) => const Text('shut')}),
    );
    await tester.pumpWidget(
      host(const StudioGlyph(RawGlyph.close), theme: theme),
    );
    expect(find.text('shut'), findsOneWidget);
    // The other roles stay the look's.
    expect(theme.glyphs.has(RawGlyph.search), isTrue);
  });

  testWidgets('an app\'s face sets the words and gives its cap height', (
    tester,
  ) async {
    const mine = RawTypeface(family: 'Mine', capHeight: 0.72);
    final theme = StudioThemeData(
      colors: const StudioColors.light(),
      typeface: mine,
    );
    expect(theme.textTheme.body.fontFamily, 'Mine');
    late BuildContext below;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            below = context;
            return const SizedBox();
          },
        ),
        theme: theme,
      ),
    );
    expect(RawTypefaceScope.capHeightOf(below, 'Mine'), 0.72);
    expect(StudioTypeface.barlow, isA<RawTypeface>());
  });

  testWidgets('the theme holds motion, tap areas and an app\'s tokens', (
    tester,
  ) async {
    const quick = RawSpringMotion(dampingRatio: 0.8, stiffness: 1400);
    const targets = RawTapTargets.material;
    final theme = StudioThemeData.dark().copyWith(
      motion: const StudioMotion(press: quick),
      tapTargets: targets,
      extensions: const [_Brand(Color(0xFF00AA88))],
    );
    expect(theme.motion.press, quick);
    expect(theme.motion.lamp, StudioMotion.standard.lamp);
    expect(theme.extension<_Brand>()?.accent, const Color(0xFF00AA88));
    final halfway = StudioThemeData.lerp(
      theme,
      theme.copyWith(extensions: const [_Brand(Color(0xFF0000FF))]),
      0.5,
    );
    expect(halfway.extension<_Brand>()?.accent, isNot(const Color(0xFF00AA88)));
    late BuildContext below;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            below = context;
            return const SizedBox();
          },
        ),
        theme: theme,
      ),
    );
    expect(RawTapTargets.of(below), targets);
  });

  testWidgets("a toggle bank's legends can be widgets, its names stay words", (
    tester,
  ) async {
    await tester.pumpWidget(
      StudioApp(
        home: StudioScreen(
          body: StudioToggleBank<int>(
            options: const [0, 1],
            selected: const {0},
            onSelectionChanged: (_) {},
            labelOf: (v) => 'Channel ${v + 1}',
            labelBuilder: (context, v) => Text.rich(
              TextSpan(
                text: 'Ch ',
                children: [
                  TextSpan(
                    text: '${v + 1}',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Ch 1', findRichText: true), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Channel 1')), findsOneWidget);
  });

  testWidgets("an app's drawn glyph keeps its size in a part's fixed cell", (
    tester,
  ) async {
    const drawn = Key('drawn');
    final theme = StudioThemeData.light().copyWith(
      glyphs: RawGlyphs({
        RawGlyph.close: (context) => CustomPaint(
          key: drawn,
          size: Size.square(IconTheme.of(context).size!),
        ),
      }),
    );
    await tester.pumpWidget(
      host(
        StudioChip(
          label: const Text('Apples'),
          onDeleted: () {},
          deleteLabel: 'Remove apples',
        ),
        theme: theme,
      ),
    );
    // The chip's cross is a cell taller and wider than its glyph: the glyph stands at the icon size, as an Icon does.
    expect(
      tester.getSize(find.byKey(drawn)),
      const Size.square(StudioIconSizes.small),
    );
  });
}
