// The style layers end to end: Tin, a made-up design system on ui_core's
// types. Its button takes an app's style over its part theme, over its
// theme-wide style, over its own defaults, state by state; its theme holds a
// glyph set, a typeface, an app's token, motion and a shape scheme; and an
// app gives it a custom OutlinedBorder, a per-corner mix, a dashed border, a
// lit edge and a pattern fill, and turns its motion off.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// Tin: a made-up look on ui_core 2.0.

RawLitEdge _edge(RawLitEdge a, RawLitEdge b, double t) =>
    RawLitEdge.lerp(a, b, t)!;
RawPattern _pattern(RawPattern a, RawPattern b, double t) =>
    RawPattern.lerp(a, b, t)!;

/// Tin's own slots on any part's style.
abstract final class TinSlots {
  static const edge = RawStyleSlot<RawLitEdge>('tin.edge', lerp: _edge);
  static const pattern = RawStyleSlot<RawPattern>(
    'tin.pattern',
    lerp: _pattern,
  );
}

/// An app's token on Tin's theme: the glow round a focused part.
class TinGlow extends RawThemeExtension<TinGlow> {
  const TinGlow(this.color);

  final Color color;

  @override
  TinGlow copyWith({Color? color}) => TinGlow(color ?? this.color);

  @override
  TinGlow lerp(TinGlow? other, double t) =>
      other == null ? this : TinGlow(Color.lerp(color, other.color, t)!);
}

/// Tin's glyphs: characters, in Tin's mono face.
final tinGlyphs = RawGlyphs.text(const {
  RawGlyph.check: '+',
  RawGlyph.chevronEnd: '>',
}, style: const TextStyle(fontFamily: 'TinMono'));

/// Tin's button as it ships: the last layer, under every style given.
const tinButtonDefaults = RawStyle(
  backgroundColor: WidgetStatePropertyAll(Color(0xFF444444)),
  foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
  iconSize: WidgetStatePropertyAll(16),
);

/// Tin's theme: its own API over ui_core's types.
class TinThemeData {
  const TinThemeData({
    this.style,
    this.buttonStyle,
    this.glyphs,
    this.typeface = const RawTypeface(family: 'TinSans', capHeight: 0.7),
    this.extensions = RawThemeExtensions.empty,
    this.press = const RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.linear,
    ),
    this.shapes = const RawShapeScheme(),
  });

  /// Tin's design, for its docs and its preset tests: nothing holds an
  /// app's scheme to it.
  static const ranges = RawShapeRanges(
    medium: RawBand(4, 8),
    stroke: RawBand(1, 2),
  );

  /// The style every part takes.
  final RawStyle? style;

  /// The buttons' own: a component theme.
  final RawStyle? buttonStyle;

  /// The glyphs; null: Tin's own.
  final RawGlyphs? glyphs;
  RawGlyphs get glyphSet => glyphs ?? tinGlyphs;

  final RawTypeface typeface;
  final RawThemeExtensions extensions;
  final RawMotion press;
  final RawShapeScheme shapes;

  static TinThemeData lerp(TinThemeData a, TinThemeData b, double t) =>
      TinThemeData(
        style: RawStyle.lerp(a.style, b.style, t),
        buttonStyle: RawStyle.lerp(a.buttonStyle, b.buttonStyle, t),
        glyphs: RawGlyphs.lerp(a.glyphSet, b.glyphSet, t),
        typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
        extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
        press: RawMotion.lerp(a.press, b.press, t) ?? b.press,
        shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
      );
}

class TinTheme extends InheritedWidget {
  const TinTheme({super.key, required this.data, required super.child});

  final TinThemeData data;

  static TinThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TinTheme>()?.data ??
      const TinThemeData();

  @override
  bool updateShouldNotify(TinTheme oldWidget) => data != oldWidget.data;
}

/// Tin's button: every slot from the first layer that sets it.
class TinButton extends StatefulWidget {
  const TinButton({
    super.key,
    required this.label,
    this.onPressed,
    this.style,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final RawStyle? style;
  final FocusNode? focusNode;

  @override
  State<TinButton> createState() => _TinButtonState();
}

class _TinButtonState extends State<TinButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(vsync: this);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  List<RawStyle?> _layers(TinThemeData tin) => [
    widget.style,
    tin.buttonStyle,
    tin.style,
    tinButtonDefaults,
  ];

  void _changed(Set<WidgetState> states) {
    final tin = TinTheme.of(context);
    final motion = RawStyleOf(_layers(tin), states).motion ?? tin.press;
    motion.drive(
      _press,
      states.contains(WidgetState.pressed) ? 1 : 0,
      mode: RawMotionScope.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tin = TinTheme.of(context);
    final layers = _layers(tin);
    final direction = Directionality.of(context);
    return RawTapTargetPadding(
      minSize: RawStyleOf(layers, const {}).tapTargetSize,
      child: RawButton(
        onPressed: widget.onPressed,
        focusNode: widget.focusNode,
        onStatesChanged: _changed,
        builder: (context, states, child) {
          final look = RawStyleOf(layers, states);
          final rest = RawStyleOf(
            layers,
            states.difference(const {WidgetState.pressed}),
          );
          final down = RawStyleOf(layers, {...states, WidgetState.pressed});
          final radius = look.borderRadius;
          final ShapeBorder shape =
              look.shape ??
              (radius != null
                  ? RawCornerBorder(
                      style: tin.shapes.corners.style,
                      borderRadius: radius,
                    )
                  : tin.shapes.corners.border(RawCorner.medium));
          final foreground = look.foregroundColor ?? const Color(0xFFFFFFFF);
          final pattern = look.slot(TinSlots.pattern);
          final edge = look.slot(TinSlots.edge);
          final glow = tin.extensions.get<TinGlow>();
          return AnimatedBuilder(
            animation: _press,
            builder: (context, _) {
              final fill = Color.lerp(
                rest.backgroundColor,
                down.backgroundColor,
                _press.value,
              );
              Widget face = DecoratedBox(
                key: const ValueKey('tin.face'),
                decoration: pattern == null
                    ? ShapeDecoration(shape: shape, color: fill)
                    : RawPatternDecoration(
                        pattern: pattern,
                        shape: shape,
                        color: fill,
                      ),
                child: CustomPaint(
                  key: const ValueKey('tin.edge'),
                  foregroundPainter: _EdgePainter(edge, shape, direction),
                  child: Padding(
                    padding: look.padding(direction) ?? EdgeInsets.zero,
                    child: IconTheme(
                      data: IconThemeData(
                        color: foreground,
                        size: look.iconSize ?? 16,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          tin.glyphSet.build(context, RawGlyph.check),
                          RawLabel(
                            child: Text(
                              widget.label,
                              style: tin.typeface
                                  .apply(look.textStyle ?? const TextStyle())
                                  .copyWith(color: foreground),
                            ),
                          ),
                          tin.glyphSet.build(context, RawGlyph.chevronEnd),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              if (states.contains(WidgetState.focused) && glow != null) {
                face = DecoratedBox(
                  key: const ValueKey('tin.glow'),
                  decoration: BoxDecoration(
                    boxShadow: [BoxShadow(color: glow.color, blurRadius: 6)],
                  ),
                  child: face,
                );
              }
              return face;
            },
          );
        },
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.edge, this.shape, this.direction);

  final RawLitEdge? edge;
  final ShapeBorder shape;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) =>
      edge?.paint(canvas, Offset.zero & size, shape, textDirection: direction);

  @override
  bool shouldRepaint(_EdgePainter oldDelegate) =>
      oldDelegate.edge != edge ||
      oldDelegate.shape != shape ||
      oldDelegate.direction != direction;
}

/// An app's own outline: a ticket, a half-round notch cut from each side.
class TicketBorder extends OutlinedBorder {
  const TicketBorder({super.side, this.notch = 6});

  final double notch;

  Path _ticket(Rect rect) => Path.combine(
    PathOperation.difference,
    Path()..addRect(rect),
    Path()
      ..addOval(Rect.fromCircle(center: rect.centerLeft, radius: notch))
      ..addOval(Rect.fromCircle(center: rect.centerRight, radius: notch)),
  );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _ticket(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _ticket(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(_ticket(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  TicketBorder scale(double t) =>
      TicketBorder(side: side.scale(t), notch: notch * t);

  @override
  TicketBorder copyWith({BorderSide? side}) =>
      TicketBorder(side: side ?? this.side, notch: notch);

  @override
  bool operator ==(Object other) =>
      other is TicketBorder && other.side == side && other.notch == notch;

  @override
  int get hashCode => Object.hash(side, notch);
}

// The test's app: Tin's theme and faces round [child].
Widget _app(
  Widget child, {
  TinThemeData theme = const TinThemeData(),
  TextDirection direction = TextDirection.ltr,
  RawMotionMode? motion,
  List<RawTypeface> appFaces = const [],
}) {
  Widget tree = TinTheme(
    data: theme,
    child: RawTypefaceScope(
      typefaces: [theme.typeface],
      child: RawTypefaceScope.merge(
        typefaces: appFaces,
        child: Center(child: child),
      ),
    ),
  );
  if (motion != null) tree = RawMotionScope(mode: motion, child: tree);
  return harness(tree, textDirection: direction);
}

Decoration _decoration(WidgetTester tester) => tester
    .widget<DecoratedBox>(find.byKey(const ValueKey('tin.face')))
    .decoration;

Color? _fill(WidgetTester tester) => switch (_decoration(tester)) {
  ShapeDecoration(:final color) => color,
  RawPatternDecoration(:final color) => color,
  _ => null,
};

ShapeBorder _shape(WidgetTester tester) => switch (_decoration(tester)) {
  ShapeDecoration(:final shape) => shape,
  RawPatternDecoration(:final shape) => shape,
  _ => throw StateError('no shape'),
};

Rect _faceRect(WidgetTester tester) =>
    Offset.zero & tester.getSize(find.byKey(const ValueKey('tin.face')));

RawLitEdge? _paintedEdge(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(find.byKey(const ValueKey('tin.edge')))
                .foregroundPainter!
            as _EdgePainter)
        .edge;

const _default = Color(0xFF444444);
const _themePressed = Color(0xFF00AA00);
const _partHovered = Color(0xFF0000AA);
const _partPressed = Color(0xFF0055FF);
const _ownHovered = Color(0xFFAA0000);
const _ownFocused = Color(0xFFFF8800);

final _themeWide = RawStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.pressed) ? _themePressed : null,
  ),
);
final _partTheme = RawStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.pressed)
        ? _partPressed
        : states.contains(WidgetState.hovered)
        ? _partHovered
        : null,
  ),
);
final _own = RawStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused)
        ? _ownFocused
        : states.contains(WidgetState.hovered)
        ? _ownHovered
        : null,
  ),
);

const _lit = RawLitEdge(
  highlight: Color(0x99FFFFFF),
  shade: Color(0x66000000),
  width: 2,
);
const _litApp = RawLitEdge(
  highlight: Color(0xFFFFFFFF),
  shade: Color(0xFF000000),
  light: AlignmentDirectional.bottomEnd,
);

void main() {
  setUp(() {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group("a button's fill, state by state", () {
    testWidgets('its own style over the part theme, over the theme, over '
        "Tin's own", (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Save',
            onPressed: () {},
            style: _own,
            focusNode: focus,
          ),
          theme: TinThemeData(style: _themeWide, buttonStyle: _partTheme),
        ),
      );
      // At rest no layer sets a fill: Tin's own.
      expect(_fill(tester), _default);

      // Hovered: the button's own beats the part theme's.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(TinButton)));
      await tester.pumpAndSettle();
      expect(_fill(tester), _ownHovered);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_fill(tester), _default);

      // Focused: the button's own.
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(_fill(tester), _ownFocused);
      focus.unfocus();
      await tester.pumpAndSettle();

      // Pressed: the part theme's beats the theme's; the button sets none.
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TinButton)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), _partPressed);
      await finger.up();
      await tester.pumpAndSettle();
      expect(_fill(tester), _default);
    });

    testWidgets('without a part theme, the theme-wide style shows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}, style: _own),
          theme: TinThemeData(style: _themeWide),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TinButton)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), _themePressed);
      await finger.up();
      await tester.pumpAndSettle();
    });

    test('RawStyleOf reads the same order without a widget', () {
      final layers = [_own, _partTheme, _themeWide, tinButtonDefaults];
      Color? at(Set<WidgetState> states) =>
          RawStyleOf(layers, states).backgroundColor;
      expect(at(const {}), _default);
      expect(at(const {WidgetState.hovered}), _ownHovered);
      expect(at(const {WidgetState.focused}), _ownFocused);
      expect(at(const {WidgetState.pressed}), _partPressed);
      expect(
        RawStyleOf(
          [null, null, _themeWide, tinButtonDefaults],
          const {WidgetState.pressed},
        ).backgroundColor,
        _themePressed,
      );
    });

    testWidgets("an app's style from one colour, in the look's tones", (
      tester,
    ) async {
      const teal = Color(0xFF0F766E);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Save',
            onPressed: () {},
            style: RawStyle.from(
              backgroundColor: teal,
              tones: const RawStateTones.tone(hovered: 6),
              tapTargetSize: const Size(56, 56),
            ),
          ),
        ),
      );
      expect(_fill(tester), teal);
      expect(tester.getSize(find.byType(TinButton)).height, 56);
      await mouse.moveTo(tester.getCenter(find.byType(TinButton)));
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(teal));
      expect(
        _fill(tester),
        const RawStateTones.tone(hovered: 6).fill(teal, {WidgetState.hovered}),
      );
    });
  });

  group("a look's own slot", () {
    testWidgets('follows the same order: the lit edge', (tester) async {
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Save',
            onPressed: () {},
            style: const RawStyle(
              slots: {TinSlots.edge: WidgetStatePropertyAll(_litApp)},
            ),
          ),
          theme: const TinThemeData(
            style: RawStyle(
              slots: {TinSlots.edge: WidgetStatePropertyAll(_lit)},
            ),
          ),
        ),
      );
      expect(_paintedEdge(tester), _litApp);
      expect(
        find.byKey(const ValueKey('tin.edge')),
        paints
          ..clipPath()
          ..path(strokeWidth: 2),
      );
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: const TinThemeData(
            style: RawStyle(
              slots: {TinSlots.edge: WidgetStatePropertyAll(_lit)},
            ),
          ),
        ),
      );
      expect(_paintedEdge(tester), _lit);
      expect(
        find.byKey(const ValueKey('tin.edge')),
        paints
          ..clipPath()
          ..path(strokeWidth: 4),
      );
    });

    test('lerps by its key: the theme moves the edge with it', () {
      const a = TinThemeData(
        style: RawStyle(slots: {TinSlots.edge: WidgetStatePropertyAll(_lit)}),
      );
      const b = TinThemeData(
        style: RawStyle(
          slots: {TinSlots.edge: WidgetStatePropertyAll(_litApp)},
        ),
      );
      final mid = TinThemeData.lerp(a, b, 0.5);
      expect(
        RawStyleOf([mid.style], const {}).slot(TinSlots.edge),
        RawLitEdge.lerp(_lit, _litApp, 0.5),
      );
    });

    testWidgets("a pattern fill: Tin's theme-wide pattern on the button", (
      tester,
    ) async {
      const dots = RawPattern(
        kind: RawPatternKind.dots,
        color: Color(0xFF222222),
        pitch: 5,
        weight: 2,
      );
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: const TinThemeData(
            style: RawStyle(
              slots: {TinSlots.pattern: WidgetStatePropertyAll(dots)},
            ),
          ),
        ),
      );
      final decoration = _decoration(tester) as RawPatternDecoration;
      expect(decoration.pattern, dots);
      expect(decoration.color, _default);
      expect(
        find.byKey(const ValueKey('tin.face')),
        paints
          ..path(color: _default)
          ..circle(color: const Color(0xFF222222)),
      );
    });
  });

  group('shapes an app gives', () {
    testWidgets('a custom OutlinedBorder is drawn as given', (tester) async {
      const ticket = TicketBorder(side: BorderSide(width: 2));
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Admit one',
            onPressed: () {},
            style: const RawStyle(shape: WidgetStatePropertyAll(ticket)),
          ),
        ),
      );
      expect(_shape(tester), same(ticket));
      final rect = _faceRect(tester);
      final outline = _shape(tester).getOuterPath(rect);
      expect(outline.contains(rect.centerLeft + const Offset(2, 0)), isFalse);
      expect(outline.contains(rect.center), isTrue);
    });

    testWidgets('a dashed border over the custom one: the same outline, '
        'its side in dashes', (tester) async {
      const dashed = RawDashedBorder(
        border: TicketBorder(side: BorderSide(width: 2)),
        dashes: [3, 2],
      );
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Admit one',
            onPressed: () {},
            style: const RawStyle(shape: WidgetStatePropertyAll(dashed)),
          ),
        ),
      );
      expect(_shape(tester), dashed);
      final rect = _faceRect(tester);
      final outline = _shape(tester).getOuterPath(rect);
      expect(outline.contains(rect.centerLeft + const Offset(2, 0)), isFalse);
      expect(outline.contains(rect.center), isTrue);
      expect(dashed.side, const BorderSide(width: 2));
      expect(
        find.byKey(const ValueKey('tin.face')),
        paints
          ..path()
          ..path(strokeWidth: 2),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('a per-corner mix: each corner its style, $direction', (
        tester,
      ) async {
        const mixed = RawCornerBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          styles: RawCornerStyles(
            topStart: RawCornerStyle.bevel,
            bottomEnd: RawCornerStyle.notch,
          ),
        );
        await tester.pumpWidget(
          _app(
            TinButton(
              label: 'Ticket',
              onPressed: () {},
              style: const RawStyle(shape: WidgetStatePropertyAll(mixed)),
            ),
            direction: direction,
          ),
        );
        expect(_shape(tester), mixed);
        final rect = _faceRect(tester);
        final outline = _shape(tester)
            .getOuterPath(rect, textDirection: direction);
        // In from a corner by 0.4 of its drawn radius (12, or half the
        // face's height if less): inside a round corner, outside a bevel's
        // cut.
        final r = math.min(12.0, rect.shortestSide / 2) * .4;
        final left = rect.topLeft + Offset(r, r);
        final right = rect.topRight + Offset(-r, r);
        final rtl = direction == TextDirection.rtl;
        expect(outline.contains(left), rtl, reason: 'top left');
        expect(outline.contains(right), !rtl, reason: 'top right');
      });
    }

    testWidgets("an app's scheme outside Tin's ranges is drawn as given", (
      tester,
    ) async {
      const scheme = RawShapeScheme(
        corners: RawCornerScale(medium: 20),
        stroke: 3,
      );
      expect(TinThemeData.ranges.describe(scheme), isNotEmpty);
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: const TinThemeData(shapes: scheme),
        ),
      );
      expect(
        (_shape(tester) as RawCornerBorder).borderRadius,
        const BorderRadius.all(Radius.circular(20)),
      );
    });
  });

  group("Tin's theme", () {
    const appCheck = IconData(0xe156, fontFamily: 'MaterialIcons');

    for (final direction in TextDirection.values) {
      testWidgets("an app's glyphs over Tin's set, $direction", (tester) async {
        await tester.pumpWidget(
          _app(
            TinButton(label: 'Save', onPressed: () {}),
            theme: TinThemeData(
              glyphs: tinGlyphs.merge(
                const RawGlyphs.icons({RawGlyph.check: appCheck}),
              ),
            ),
            direction: direction,
          ),
        );
        expect(find.byIcon(appCheck), findsOneWidget);
        expect(find.text('+'), findsNothing);
        expect(find.text('>'), findsOneWidget);
        expect(
          tester.widget<Text>(find.text('>')).style?.fontFamily,
          'TinMono',
        );
        final flipped = find.ancestor(
          of: find.text('>'),
          matching: find.byType(Transform),
        );
        expect(
          flipped,
          direction == TextDirection.rtl ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets("an app's typeface: the label in it, centred by its own cap "
        'height', (tester) async {
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: const TinThemeData(
            typeface: RawTypeface(family: 'AppFace', capHeight: 0.66),
          ),
          appFaces: const [RawTypeface(family: 'TinMono', capHeight: 0.5)],
        ),
      );
      final label = find.text('Save');
      expect(tester.widget<Text>(label).style?.fontFamily, 'AppFace');
      expect(
        find.ancestor(of: label, matching: find.byType(RawCapCenter)),
        findsOneWidget,
      );
      final context = tester.element(label);
      expect(RawTypefaceScope.capHeightOf(context, 'AppFace'), 0.66);
      expect(RawTypefaceScope.capHeightOf(context, 'TinMono'), 0.5);
    });

    testWidgets("an extension token: an app's glow, drawn while focused", (
      tester,
    ) async {
      const glow = Color(0xFF00E5FF);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}, focusNode: focus),
          theme: TinThemeData(
            extensions: RawThemeExtensions(const [TinGlow(glow)]),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('tin.glow')), findsNothing);
      focus.requestFocus();
      await tester.pumpAndSettle();
      final box = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('tin.glow')),
      );
      expect((box.decoration as BoxDecoration).boxShadow!.single.color, glow);
    });

    test('lerps every piece with the theme', () {
      final a = TinThemeData(
        extensions: RawThemeExtensions(const [TinGlow(Color(0xFF000000))]),
        press: const RawMotion.timed(duration: Duration(milliseconds: 100)),
        shapes: const RawShapeScheme(corners: RawCornerScale(medium: 4)),
      );
      final b = TinThemeData(
        glyphs: const RawGlyphs.icons({RawGlyph.check: appCheck}),
        typeface: const RawTypeface(family: 'AppFace', capHeight: 0.66),
        extensions: RawThemeExtensions(const [TinGlow(Color(0xFFFFFFFF))]),
        press: const RawMotion.timed(duration: Duration(milliseconds: 300)),
        shapes: const RawShapeScheme(corners: RawCornerScale(medium: 16)),
      );
      final mid = TinThemeData.lerp(a, b, 0.5);
      expect(
        mid.extensions.get<TinGlow>()!.color,
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5),
      );
      expect(
        (mid.press as RawTimedMotion).duration,
        const Duration(milliseconds: 200),
      );
      expect(mid.shapes.corners.medium, 10);
      expect(TinThemeData.lerp(a, b, 0.25).glyphSet, same(tinGlyphs));
      expect(TinThemeData.lerp(a, b, 0.75).glyphSet, b.glyphs);
      expect(TinThemeData.lerp(a, b, 0.75).typeface.family, 'AppFace');
    });
  });

  group('motion', () {
    testWidgets("the press runs Tin's timed motion", (tester) async {
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: TinThemeData(buttonStyle: _partTheme),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TinButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midway = _fill(tester);
      expect(midway, isNot(_default));
      expect(midway, isNot(_partPressed));
      await tester.pumpAndSettle();
      expect(_fill(tester), _partPressed);
      await finger.up();
      await tester.pumpAndSettle();
    });

    testWidgets('with motion off, the press lands at once', (tester) async {
      await tester.pumpWidget(
        _app(
          TinButton(label: 'Save', onPressed: () {}),
          theme: TinThemeData(buttonStyle: _partTheme),
          motion: RawMotionMode.off,
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TinButton)),
      );
      await tester.pump();
      await tester.pump();
      expect(_fill(tester), _partPressed);
      await finger.up();
      await tester.pumpAndSettle();
      expect(_fill(tester), _default);
    });

    testWidgets("a part's own motion: RawMotion.none lands at once too", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TinButton(
            label: 'Save',
            onPressed: () {},
            style: const RawStyle(motion: RawMotion.none),
          ),
          theme: TinThemeData(buttonStyle: _partTheme),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TinButton)),
      );
      await tester.pump();
      await tester.pump();
      expect(_fill(tester), _partPressed);
      await finger.up();
      await tester.pumpAndSettle();
    });
  });
}
