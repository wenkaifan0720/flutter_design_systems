import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'content.dart';
import 'corners.dart';
import 'glyph_slot.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

// A row's glyph, before the reader's text size.
const double _glyph = 24;

/// One row of a menu Civic opens (a menu's, a split button's, a command
/// palette's), each state its own and none read as another, as an open
/// list's options are:
///
/// * a pointer over it: the row greys between the panel's edges (a press a
///   step deeper);
/// * the keyboard's: the yellow plate over the text colour bar, the look's focus;
/// * one that destroys something says so in the error colour;
/// * one that cannot be chosen, in the disabled words.
///
/// Every change moves on Civic's springs. Plumbing; pages never place one.
class CivicMenuRow extends StatelessWidget {
  /// A row saying [label] in [states].
  const CivicMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.labelWidget,
    this.icon,
    this.glyphColumn = false,
    this.trailing,
    this.destructive = false,
    this.inset = CivicSpacing.s16,
    this.style,
  });

  /// What it does.
  final String label;

  /// What stands in place of [label]'s words; null shows [label].
  final Widget? labelWidget;

  /// Its pressable's states.
  final Set<WidgetState> states;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether its list has glyphs: one without [icon] keeps the glyph's
  /// column empty, so every row's words start on one line.
  final bool glyphColumn;

  /// Words at its end in the quieter colour (a shortcut, a count).
  final String? trailing;

  /// Whether it destroys something: its text in the error colour.
  final bool destructive;

  /// The room either side of its words, where no style sets a padding.
  final double inset;

  /// The menu's style ([CivicThemeData.menuStyle] under it): foreground,
  /// padding and textStyle, by state.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.menuStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final focused = !disabled && states.contains(WidgetState.focused);
    final wash = disabled
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 0.8
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;
    final rest = disabled
        ? t.textDisabled
        : so.foregroundColor ?? (destructive ? t.danger : t.textPrimary);
    final quiet = disabled ? t.textDisabled : t.textSecondary;
    return CivicSpringValue(
      value: wash,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, w, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) {
          final grey = Color.lerp(
            t.surface,
            civicRowWash(t),
            w.clamp(0.5, 0.8),
          )!;
          final fill = Color.lerp(
            t.background,
            grey,
            (w / 0.5).clamp(0.0, 1.0),
          )!;
          final ink = Color.lerp(rest, t.onFocus, focus)!;
          return CustomPaint(
            painter: CivicSurfacePainter(
              fill: fill,
              edgeColor: t.onFocus,
              edgeHeight: 0,
              press: 0,
              focus: focus,
              focusColor: t.focus,
              barColor: t.focusBar,
            ),
            child: ConstrainedBox(
              constraints: civicAsksSize(so)
                  ? civicAskedBox(so, own: Size(0, t.controlHeight))
                  : BoxConstraints(minHeight: t.controlHeight),
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: inset,
                      vertical: CivicSpacing.s8,
                    ),
                child: Row(
                  spacing: CivicSpacing.s12,
                  children: [
                    if (icon case final glyph?)
                      CivicGlyphSlot(
                        glyph,
                        size: _glyph,
                        color: ink,
                        applyTextScaling: true,
                      )
                    else if (glyphColumn)
                      // The glyph's column, as wide as a glyph at the
                      // reader's text size, so the words line up.
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(_glyph),
                      ),
                    Expanded(
                      child: civicText(
                        labelWidget ?? Text(label),
                        text.body.merge(so.textStyle).copyWith(color: ink),
                      ),
                    ),
                    if (trailing case final words?)
                      Text(
                        words,
                        style: text.bodySmall.copyWith(
                          color: Color.lerp(quiet, t.onFocus, focus),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The panel a menu's rows stand on: the page's surface (in dark mode the raised
/// band) floating on a hairline and the soft shadow, as an open list does,
/// [minWidth] to [maxWidth] wide. Its rows reach the panel's edges.
class CivicMenuPanel extends StatelessWidget {
  /// A panel round [child].
  const CivicMenuPanel({
    super.key,
    required this.child,
    this.style,
    this.minWidth = 200,
    this.maxWidth = 320,
  });

  /// The rows.
  final Widget child;

  /// The menu's style ([CivicThemeData.menuStyle] under it): fill and edge.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `shadows`.
  final CivicStyle? style;

  /// The least it stands.
  final double minWidth;

  /// The widest it stands.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.menuStyle], const {});
    const inset = 1.0;
    final face = so.backgroundColor ?? (t.isDark ? t.surface : t.background);
    final shape = civicShape(t, so, RawCorner.small);
    final room =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          vertical: CivicSpacing.s4,
          horizontal: inset,
        );
    final rows = CivicTheme(
      data: t.copyWith(background: face),
      child: IntrinsicWidth(child: child),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
      child: civicSized(
        so,
        DecoratedBox(
          decoration: civicFloating(
            color: face,
            hairline: so.sideColor ?? t.floatingEdge,
            dark: t.isDark,
            shape: shape,
            shadows: so.shadows,
            side: civicSignalSide(t, so) ?? so.side,
          ),
          child: Padding(
            padding: room,
            // As wide as its widest row, within its bounds; the rows take the
            // panel's face for their page. In an app's outline, they stand
            // inside its corners, concentric.
            child: civicGivesOutline(so)
                ? civicClipInside(
                    context,
                    shape,
                    math.min(room.left, room.right),
                    rows,
                  )
                : ClipRect(child: rows),
          ),
        ),
      ),
    );
  }
}

/// The rise of an anchored surface: a fade and 8 of travel from the side it
/// opens on, on [animation] (Reduce Motion's quick fade under it).
Widget civicRise({
  required Animation<double> animation,
  required bool fromAbove,
  required Widget child,
}) => AnimatedBuilder(
  animation: animation,
  builder: (context, surface) {
    final p = animation.value.clamp(0.0, 1.0);
    final d = (1 - p) * CivicSpacing.s8;
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: Offset(0, fromAbove ? -d : d),
        child: surface,
      ),
    );
  },
  child: child,
);
