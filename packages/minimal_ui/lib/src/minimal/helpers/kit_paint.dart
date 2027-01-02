// What Minimal paints for ui_core's builders: the states a behaviour hands
// over, turned into the look's wash, ring, highlight and panel on a part's
// own outline. Not exported: the parts call it, pages never do.
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show DiagnosticPropertiesBuilder, DiagnosticsProperty, DoubleProperty;
import 'package:flutter/widgets.dart';

import 'pointer_tint.dart';

import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../shapes.dart';
import 'cap_label.dart';
import 'slots.dart';
import '../theme.dart';
import 'styled.dart';

/// The line between two groups of a menu's rows.
Widget minimalMenuLine(BuildContext context) {
  final t = context.minimalTheme;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
    child: Container(height: t.hairline, color: t.border),
  );
}

/// What the states of a control mean for how it is drawn.
extension MinimalKitStates on Set<WidgetState> {
  /// Whether it is pressed, and enabled.
  bool get down =>
      contains(WidgetState.pressed) && !contains(WidgetState.disabled);

  /// Whether it has the focus from the keyboard, and is enabled.
  bool get ring =>
      contains(WidgetState.focused) && !contains(WidgetState.disabled);

  /// Whether it is selected.
  bool get chosen => contains(WidgetState.selected);

  /// Whether it is disabled.
  bool get off => contains(WidgetState.disabled);

  /// Whether its value is wrong.
  bool get wrong => contains(WidgetState.error);
}

/// The colour of the highlight on [backgroundColor]: dark on a light one, light
/// on a dark one. When null, the page's background.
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

/// The highlight and the focus ring of a control of [shape] for its [states];
/// [inside] draws the ring inside the edge.
///
/// [overlay] replaces the highlight. [backgroundColor] and [foregroundColor]
/// are the control's own colours, and [gapColor] is the colour behind it; null
/// takes the page's.
Decoration minimalStateLayer(
  MinimalThemeData t,
  OutlinedBorder shape,
  Set<WidgetState> states, {
  bool inside = false,
  Color? overlay,
  Color? backgroundColor,
  Color? foregroundColor,
  Color? gapColor,
}) {
  final share =
      (states.contains(WidgetState.hovered) &&
              !states.contains(WidgetState.disabled)
          ? minimalHoverShare(t, backgroundColor)
          : 0.0) +
      (MinimalKitStates(states).down ? 0.08 : 0.0);
  final wash =
      overlay ??
      (share > 0
          ? minimalPressColor(
              t,
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            ).withValues(alpha: share)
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

/// The gap between a control and its focus ring.
const double _focusGap = 2;

/// The highlight [overlayColor] over [shape], and a focus [ring] around it,
/// with a gap in [gapColor].
Decoration minimalRingFrame(
  OutlinedBorder shape, {
  Color? overlayColor,
  Color? ring,
  Color? gapColor,
  double width = 2,
}) => _RingFrame(
  shape: shape,
  wash: overlayColor,
  ring: ring,
  ground: gapColor,
  width: width,
);

/// The background at [context]: that of the card, dialog or menu around it, or
/// else the page's.
Color minimalBackgroundColor(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_GroundMark>()?.fill ??
    context.minimalTheme.background;

/// Tells what is in [child] that it stands on [fill], as for
/// [minimalBackgroundColor].
class MinimalBackgroundFill extends StatelessWidget {
  /// Puts [child] on [fill].
  const MinimalBackgroundFill({
    super.key,
    required this.fill,
    required this.child,
  });

  /// The background; null changes nothing.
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
      minimalRimmed(
        shape,
        BorderSide(
          color: ground,
          width: _focusGap,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ).paint(canvas, rect, textDirection: direction);
    }
    // A stroke aligned past "outside" stands off the edge: its inner side at
    // the gap, its outer at gap + width, corners grown to stay concentric (a
    // square one stays square).
    final width = _frame.width;
    minimalRimmed(
      shape,
      BorderSide(
        color: ring,
        width: width,
        strokeAlign: 1 + 2 * _focusGap / width,
      ),
    ).paint(canvas, rect, textDirection: direction);
  }
}

/// The panel of a menu, a popover or a list of options.
class MinimalKitPanel extends StatelessWidget {
  /// A panel around [child].
  const MinimalKitPanel({
    super.key,
    required this.child,
    this.style,
    this.padding = EdgeInsets.zero,
    this.width,
    this.maxHeight,
  });

  /// What it holds.
  final Widget child;

  /// Its style, over [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `foregroundColor`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// The padding inside its border.
  final EdgeInsetsGeometry padding;

  /// Its width; as wide as its content when null.
  final double? width;

  /// The tallest it gets.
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

/// Fades a popover in and moves it 4 px from the side it opens on.
Widget minimalKitPresence(
  BuildContext context,
  RawPopoverInfo info,
  Widget child,
) => minimalKitArrival(context, info.animation, info.side, child);

/// Fades [child] in with [animation] and moves it 4 px from [side].
Widget minimalKitArrival(
  BuildContext context,
  Animation<double> animation,
  RawPopoverSide side,
  Widget child,
) {
  final still = context.minimalStill;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final p = animation.value;
      final double shift = still ? 0.0 : (1.0 - math.min<double>(p, 1.0)) * 4.0;
      final offset = switch (side) {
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

/// The shape of a row in a menu's panel, which fits the panel's corners.
/// [style] is the panel's.
OutlinedBorder minimalKitRowShape(MinimalThemeData t, [MinimalStyle? style]) {
  final so = RawStyleOf([style, t.components.menu], const {});
  // Moved in by the panel's padding (a style's own, else 4 px), so a row's
  // corners stay concentric with the panel's whatever radius it takes.
  return MinimalShapes.inset(
    so.outline(t, RawCorner.medium),
    so.padding(TextDirection.ltr)?.top ?? MinimalSpacing.s4,
  );
}

/// One row of an open menu or list of options.
class MinimalKitRow extends StatelessWidget {
  /// A row that says [label].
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
    this.shape,
    this.ring = false,
  });

  /// The shape of its highlight; [minimalKitRowShape] when null.
  final OutlinedBorder? shape;

  /// Its states: focused, hovered, pressed or disabled.
  final Set<WidgetState> states;

  /// Whether it has a focus ring when the keyboard is on it.
  final bool ring;

  /// The text.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Something before the label, in place of [icon].
  final Widget? leading;

  /// Something at the end: a shortcut, a count or an arrow.
  final Widget? trailing;

  /// Whether it is the selected one, with a check mark.
  final bool checked;

  /// Whether the list picks one: the text of the others is grey.
  final bool choosing;

  /// Whether it destroys something, which makes its text red.
  final bool destructive;

  /// The padding before its icon or text.
  final double start;

  /// The style of its menu, over [MinimalComponentThemes.menu].
  ///
  /// Uses only `shape`, `borderRadius`, `corners`, `padding`, `textStyle` and
  /// `iconSize`; `padding` is the panel's, and rounds the row's corners less.
  final MinimalStyle? style;

  // A label that is a line of words stands by its capitals.
  Widget _capitals(Widget words) =>
      label is Text ? minimalCapLabel(words) : words;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = this.shape ?? minimalKitRowShape(t, style);
    final active =
        !MinimalKitStates(states).off &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered));
    final ink = MinimalKitStates(states).off
        ? t.textTertiary
        : destructive
        ? t.destructiveText
        // Held, a row is darker: its words are in the full ink then.
        : choosing && !checked && !MinimalKitStates(states).down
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
            child: _capitals(
              minimalText(
                label,
                style: so.text(checked ? t.bodySmall.medium : t.bodySmall, ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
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
