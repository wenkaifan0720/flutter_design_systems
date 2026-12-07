// What Minimal paints for ui_core's builders: the states a behaviour hands
// over, turned into the look's wash, ring, highlight and panel on a part's
// own outline. Not exported: the parts call it, pages never do.
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show DiagnosticPropertiesBuilder, DiagnosticsProperty, DoubleProperty;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../shapes.dart';
import 'slots.dart';
import '../theme.dart';
import 'styled.dart';

/// The states a ui_core builder hands over, read the way Minimal paints
/// them: pressed and focused count only while the part is enabled. This file
/// applies it by name (`MinimalKitStates(states).down`), so a copy of the file
/// in an app, beside the package's own, reads its own copy unambiguously.
extension MinimalKitStates on Set<WidgetState> {
  /// A finger or a button is down on it.
  bool get down =>
      contains(WidgetState.pressed) && !contains(WidgetState.disabled);

  /// The keyboard is on it (ui_core sets focused for the keyboard only).
  bool get ring =>
      contains(WidgetState.focused) && !contains(WidgetState.disabled);

  /// It is chosen, on, or its menu is open.
  bool get chosen => contains(WidgetState.selected);

  /// It cannot be used.
  bool get off => contains(WidgetState.disabled);

  /// It is wrong.
  bool get wrong => contains(WidgetState.error);
}

/// The colour a press lays over a part at 8%: of the page's text colour and
/// the part's own [foregroundColor], the darker on a light or mid
/// [backgroundColor] and the lighter on a dark one, so a press always
/// deepens or lifts the part it lands on (the dark appearance's pale accent
/// deepens; a black solid button lifts). No [backgroundColor] reads the
/// page's background.
Color minimalPressColor(
  MinimalThemeData t, {
  Color? backgroundColor,
  Color? foregroundColor,
}) {
  final page = t.foreground;
  final own = foregroundColor ?? page;
  final pageDarker = page.computeLuminance() <= own.computeLuminance();
  final dark = pageDarker ? page : own;
  final light = pageDarker ? own : page;
  return (backgroundColor ?? t.background).computeLuminance() > 0.05
      ? dark
      : light;
}

/// The colour a press lays over a part; the same as [minimalPressColor].
@Deprecated('Use minimalPressColor. This was deprecated in minimal_ui 4.1.0.')
Color minimalPressInk(MinimalThemeData t, {Color? face, Color? faceInk}) =>
    minimalPressColor(t, backgroundColor: face, foregroundColor: faceInk);

/// The press overlay and the keyboard focus ring over a part on [shape]: the
/// press colour at 8% while pressed ([minimalPressColor]), the focus ring
/// while the keyboard is on it: [minimalRingFrame]'s, outside the edge past a
/// gap of [gapColor] (the page's background when null), or inside the edge
/// with [inside]. A hovering pointer changes nothing. Always a decoration, so
/// a container that wears it never re-parents its child as the states
/// change.
///
/// The ring is the theme's [MinimalThemeData.ring] as given, at
/// [MinimalThemeData.focusWidth] (none at 0); [backgroundColor] and
/// [foregroundColor] (the part's own fill and text colour) set the press
/// colour. [overlay] replaces the press overlay.
Decoration minimalStateLayer(
  MinimalThemeData t,
  OutlinedBorder shape,
  Set<WidgetState> states, {
  bool inside = false,
  Color? overlay,
  Color? backgroundColor,
  Color? foregroundColor,
  Color? gapColor,
  @Deprecated('Use backgroundColor. This was deprecated in minimal_ui 4.1.0.')
  Color? face,
  @Deprecated('Use foregroundColor. This was deprecated in minimal_ui 4.1.0.')
  Color? faceInk,
  @Deprecated('Use gapColor. This was deprecated in minimal_ui 4.1.0.')
  Color? ground,
}) {
  backgroundColor ??= face;
  foregroundColor ??= faceInk;
  gapColor ??= ground;
  final wash =
      overlay ??
      (MinimalKitStates(states).down
          ? minimalPressColor(
              t,
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            ).withValues(alpha: 0.08)
          : null);
  if (MinimalKitStates(states).ring && !inside) {
    return minimalRingFrame(
      shape,
      overlayColor: wash,
      ring: t.ring,
      gapColor: gapColor ?? t.background,
      width: t.focusWidth,
    );
  }
  return minimalFrame(
    shape,
    fill: wash,
    side: MinimalKitStates(states).ring
        ? minimalLineSide(
            t.ring,
            t.focusWidth,
          ).copyWith(strokeAlign: BorderSide.strokeAlignInside)
        : BorderSide.none,
  );
}

/// The gap left between a part's edge and its focus ring.
const double _focusGap = 2;

/// A part's press [overlayColor] and keyboard [ring] on [shape], as one
/// foreground decoration: the overlay over the part; with a ring, 2 px of
/// [gapColor] outside the edge, opaque, and the ring at [width] outside that,
/// concentric with the part. The gap is what lets a ring read on a part
/// filled in its own colour (an accent button's accent ring), and on an
/// outlined or quiet part it is only a clean margin. With no ring the
/// shape's own side, if it has one, paints as [minimalFrame] would. It
/// animates between states (the ring and the gap fade in together).
Decoration minimalRingFrame(
  OutlinedBorder shape, {
  Color? overlayColor,
  Color? ring,
  Color? gapColor,
  double width = 2,
  @Deprecated('Use overlayColor. This was deprecated in minimal_ui 4.1.0.')
  Color? wash,
  @Deprecated('Use gapColor. This was deprecated in minimal_ui 4.1.0.')
  Color? ground,
}) => _RingFrame(
  shape: shape,
  wash: overlayColor ?? wash,
  ring: ring,
  ground: gapColor ?? ground,
  width: width,
);

/// The background under the parts at [context]: the fill of the card, dialog,
/// sheet, panel, toast or banner they stand in ([MinimalBackgroundFill]), made
/// opaque over the background around it; else the page's background. What a
/// focus ring's gap paints.
Color minimalBackgroundColor(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_GroundMark>()?.fill ??
    context.minimalTheme.background;

/// Publishes [fill] as the background the parts in [child] stand on (see
/// [minimalBackgroundColor]). A translucent fill is laid over the background around it.
class MinimalBackgroundFill extends StatelessWidget {
  /// Stands [child] on [fill].
  const MinimalBackgroundFill({
    super.key,
    required this.fill,
    required this.child,
  });

  /// The surface's fill; null publishes nothing.
  final Color? fill;

  /// What stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final own = fill;
    if (own == null || own.a == 0) return child;
    return _GroundMark(
      fill: own.a == 1
          ? own
          : Color.alphaBlend(own, minimalBackgroundColor(context)),
      child: child,
    );
  }
}

class _GroundMark extends InheritedWidget {
  const _GroundMark({required this.fill, required super.child});

  final Color fill;

  @override
  bool updateShouldNotify(_GroundMark old) => old.fill != fill;
}

class _RingFrame extends Decoration {
  const _RingFrame({
    required this.shape,
    required this.wash,
    required this.ring,
    required this.ground,
    required this.width,
  });

  final OutlinedBorder shape;
  final Color? wash;
  final Color? ring;
  final Color? ground;
  final double width;

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      shape.getOuterPath(rect, textDirection: textDirection);

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      shape
          .getOuterPath(Offset.zero & size, textDirection: textDirection)
          .contains(position);

  @override
  Decoration? lerpFrom(Decoration? a, double t) =>
      a is _RingFrame && a.shape == shape ? _lerp(a, this, t) : null;

  @override
  Decoration? lerpTo(Decoration? b, double t) =>
      b is _RingFrame && b.shape == shape ? _lerp(this, b, t) : null;

  static _RingFrame _lerp(_RingFrame a, _RingFrame b, double t) => _RingFrame(
    shape: b.shape,
    wash: Color.lerp(a.wash, b.wash, t),
    ring: Color.lerp(a.ring, b.ring, t),
    // The gap fades with the ring it belongs to.
    ground: Color.lerp(
      a.ring == null ? null : a.ground,
      b.ring == null ? null : b.ground,
      t,
    ),
    width: b.ring == null ? a.width : b.width,
  );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _RingFramePainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is _RingFrame &&
      other.shape == shape &&
      other.wash == wash &&
      other.ring == ring &&
      other.ground == ground &&
      other.width == width;

  @override
  int get hashCode => Object.hash(shape, wash, ring, ground, width);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(ColorProperty('wash', wash, defaultValue: null))
      ..add(ColorProperty('ring', ring, defaultValue: null))
      ..add(ColorProperty('ground', ground, defaultValue: null))
      ..add(DoubleProperty('width', width));
  }
}

class _RingFramePainter extends BoxPainter {
  _RingFramePainter(this._frame, super.onChanged);

  final _RingFrame _frame;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    final direction = configuration.textDirection;
    final shape = _frame.shape;
    final wash = _frame.wash;
    if (wash != null && wash.a > 0) {
      final paint = Paint()..color = wash;
      if (shape is RoundedRectangleBorder) {
        // As BoxDecoration fills it, pixel for pixel.
        canvas.drawRRect(
          shape.borderRadius.resolve(direction).toRRect(rect),
          paint,
        );
      } else if (shape.preferPaintInterior) {
        shape.paintInterior(canvas, rect, paint, textDirection: direction);
      } else {
        canvas.drawPath(
          shape.getOuterPath(rect, textDirection: direction),
          paint,
        );
      }
    }
    final ring = _frame.ring;
    if (ring == null || ring.a == 0 || _frame.width <= 0) {
      if (shape.side != BorderSide.none) {
        shape.paint(canvas, rect, textDirection: direction);
      }
      return;
    }
    final ground = _frame.ground;
    if (ground != null && ground.a > 0) {
      shape
          .copyWith(
            side: BorderSide(
              color: ground,
              width: _focusGap,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          )
          .paint(canvas, rect, textDirection: direction);
    }
    // A stroke aligned past "outside" stands off the edge: its inner side at
    // the gap, its outer at gap + width, corners grown to stay concentric.
    final width = _frame.width;
    shape
        .copyWith(
          side: BorderSide(
            color: ring,
            width: width,
            strokeAlign: 1 + 2 * _focusGap / width,
          ),
        )
        .paint(canvas, rect, textDirection: direction);
  }
}

/// A floating panel (a popover, a menu, a list of options): the surface on
/// `shapes.medium` with its hairline border and the menu's shadow, clipped to
/// the outline. [style]'s fill, edge or side and shape win.
class MinimalKitPanel extends StatelessWidget {
  /// A floating panel around [child].
  const MinimalKitPanel({
    super.key,
    required this.child,
    this.style,
    this.padding = EdgeInsets.zero,
    this.width,
    this.maxHeight,
  });

  /// The panel's content.
  final Widget child;

  /// Its style, over `components.menu`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final MinimalStyle? style;

  /// Space inside its border.
  final EdgeInsetsGeometry padding;

  /// Its width; null sizes it to its content.
  final double? width;

  /// The tallest it grows before its content scrolls.
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.menu], const {});
    final shape = so.outline(t, RawCorner.medium);
    Widget panel = DecoratedBox(
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? t.card,
        side: so.borderSide(t.border, t.borderWidth),
        shadows: so.lift(t, t.shadowMd),
      ),
      child: minimalClip(
        shape,
        child: Padding(
          padding: so.paddingIn(context) ?? padding,
          child: DefaultTextStyle(
            style: so.text(t.bodySmall, t.foreground),
            child: MinimalBackgroundFill(
              fill: so.backgroundColor ?? t.card,
              child: child,
            ),
          ),
        ),
      ),
    );
    // [width], or a style's `minimumSize`, `fixedSize` and `maximumSize`;
    // never taller than [maxHeight], the room the screen leaves.
    final box = so
        .boxConstraints(
          BoxConstraints(
            minWidth: width ?? 0,
            maxWidth: width ?? double.infinity,
          ),
        )
        .enforce(BoxConstraints(maxHeight: maxHeight ?? double.infinity));
    if (box != const BoxConstraints()) {
      panel = ConstrainedBox(constraints: box, child: panel);
    }
    return panel;
  }
}

/// A surface arriving from its anchor: it fades in and slides 4 px from the
/// side it opens on, on the overlay's spring; still under Reduce Motion
/// (the spring is then critically damped and the slide nothing).
Widget minimalKitPresence(
  BuildContext context,
  RawPopoverInfo info,
  Widget child,
) {
  final still = context.minimalStill;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return AnimatedBuilder(
    animation: info.animation,
    child: child,
    builder: (context, child) {
      final p = info.animation.value;
      final double shift = still ? 0.0 : (1.0 - math.min<double>(p, 1.0)) * 4.0;
      final offset = switch (info.side) {
        RawPopoverSide.below => Offset(0, -shift),
        RawPopoverSide.above => Offset(0, shift),
        RawPopoverSide.start => Offset(rtl ? -shift : shift, 0),
        RawPopoverSide.end => Offset(rtl ? shift : -shift, 0),
      };
      return Opacity(
        opacity: p.clamp(0.0, 1.0),
        child: Transform.translate(offset: offset, child: child),
      );
    },
  );
}

/// The outline of a row inside a panel: the panel's own, moved in by the
/// panel's 4 px padding so the two stay concentric.
/// Its style reads `shape`, `borderRadius`, `corners` and `padding` (the
/// panel's space, which the row's corners shrink by).
OutlinedBorder minimalKitRowShape(MinimalThemeData t, [MinimalStyle? style]) {
  final so = RawStyleOf([style, t.components.menu], const {});
  // Moved in by the panel's padding (a style's own, else 4 px), so a row's
  // corners stay concentric with the panel's whatever radius it takes.
  return MinimalShapes.inset(
    so.outline(t, RawCorner.medium),
    so.padding(TextDirection.ltr)?.top ?? MinimalSpacing.s4,
  );
}

/// One 32 px row of an open list or menu (an option, a menu item, an
/// action). A chosen value is said as Minimal says a choice: its text in
/// the full text colour at medium weight, with the accent check; in a list that
/// picks one ([choosing]) the other options stay in the muted text colour. The
/// active row (the keyboard's, or the pointer's: an open list follows the
/// pointer) takes the muted fill, a place and not a choice, so it never
/// reads as a second chosen row; a destructive action the destructive
/// colour. In a menu ([ring]) the keyboard's row adds the accent focus ring.
class MinimalKitRow extends StatelessWidget {
  /// A row of a list a ui_core behaviour drives.
  const MinimalKitRow({
    super.key,
    required this.states,
    required this.label,
    this.icon,
    this.leading,
    this.trailing,
    this.checked = false,
    this.choosing = false,
    this.destructive = false,
    this.start = MinimalSpacing.s8,
    this.style,
    this.ring = false,
  });

  /// The row's states from its behaviour: focused (the active row), selected,
  /// disabled.
  final Set<WidgetState> states;

  /// Whether the row the keyboard is on wears Minimal's accent focus ring,
  /// drawn inside its edge so it fits between the rows above and below: a
  /// menu's commands. The pointer's row keeps the muted fill alone. A list
  /// whose keys stay in a text field (a combobox's, a multi-select's) leaves
  /// the ring on the field.
  final bool ring;

  /// What the row says.
  final Widget label;

  /// A glyph before the label.
  final Widget? icon;

  /// A widget before the label, in place of [icon].
  final Widget? leading;

  /// A widget after the label: a shortcut, a count, a chevron.
  final Widget? trailing;

  /// Whether it is chosen: its check, and its text in the full text colour at
  /// medium weight.
  final bool checked;

  /// Whether it is one option of a list that picks one: unchosen, its text
  /// stay in the muted text colour, so the chosen one reads at a glance.
  final bool choosing;

  /// Whether it is destructive, in the destructive colour.
  final bool destructive;

  /// The space before its glyph or words: 8, or what a select's list sets so
  /// an option's words start where the field's value does.
  final double start;

  /// Its style, over `components.menu`.
  /// It reads `shape`, `borderRadius`, `corners`, `textStyle` and `iconSize`.
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize` don't apply: they
  /// hold the menu's panel (`MinimalKitPanel`), and a row keeps the list's 32
  /// px rhythm.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = minimalKitRowShape(t, style);
    final active =
        !MinimalKitStates(states).off &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered));
    final ink = MinimalKitStates(states).off
        ? t.textTertiary
        : destructive
        ? t.destructiveText
        : choosing && !checked
        ? t.mutedForeground
        : t.foreground;
    final glyph = icon;
    final lead = leading;
    final end = trailing;
    // The menu's words and glyphs: its style's `textStyle` and `iconSize`.
    final so = RawStyleOf([style, t.components.menu], states);
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: EdgeInsetsDirectional.only(
        start: start,
        end: MinimalSpacing.s8,
        top: MinimalSpacing.s4,
        bottom: MinimalSpacing.s4,
      ),
      decoration: minimalFrame(shape, fill: active ? t.muted : null),
      foregroundDecoration: minimalFrame(
        shape,
        fill: MinimalKitStates(states).down
            ? t.foreground.withValues(alpha: 0.08)
            : null,
        side: ring && MinimalKitStates(states).ring
            ? minimalLineSide(
                t.ring,
                t.focusWidth,
              ).copyWith(strokeAlign: BorderSide.strokeAlignInside)
            : BorderSide.none,
      ),
      child: Row(
        children: [
          if (glyph != null) ...[
            minimalGlyph(
              glyph,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: destructive ? t.destructiveText : t.mutedForeground,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
          ] else if (lead != null) ...[
            lead,
            const SizedBox.square(dimension: MinimalSpacing.s8),
          ],
          Expanded(
            child: minimalText(
              label,
              style: so.text(checked ? t.bodySmall.medium : t.bodySmall, ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (end != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            end,
          ],
          if (checked) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            // The chosen row's check is in its words' ink, not the accent's.
            MinimalGlyph(
              RawGlyph.check,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: ink,
            ),
          ],
        ],
      ),
    );
  }
}

/// The background under the parts at [context]; the same as
/// [minimalBackgroundColor].
@Deprecated(
  'Use minimalBackgroundColor. This was deprecated in minimal_ui 4.1.0.',
)
Color minimalGround(BuildContext context) => minimalBackgroundColor(context);

/// Publishes [fill] as the background of the parts in [child]; the same as
/// [MinimalBackgroundFill].
@Deprecated(
  'Use MinimalBackgroundFill. This was deprecated in minimal_ui 4.1.0.',
)
class MinimalGroundFill extends MinimalBackgroundFill {
  /// Stands [child] on [fill].
  const MinimalGroundFill({
    super.key,
    required super.fill,
    required super.child,
  });
}
