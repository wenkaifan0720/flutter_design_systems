import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// A filter's side padding (shared through [MinimalChromeMetrics]).
abstract final class _FilterMetrics {
  static const double pad = MinimalChromeMetrics.filterPad;
}

/// One count filter: a quiet word with its mono count beside it (`Open 2`).
/// The selected filter takes an colour hairline and the text colour at medium weight,
/// as a chosen chip does; the rest print in the secondary colour on nothing at
/// all.
///
/// A set of them lives in a [MinimalFilterBar], one selected at a time, the
/// page holding the index. A screen reader meets the bar as a radio group and
/// each filter as a radio of it, checked when selected, as ui_core's
/// `RawSegmentedButton` says a single choice.
///
/// ```dart
/// MinimalFilter(const Text('Open'), count: 2, selected: view == 1, onPressed: () => setView(1))
/// ```
class MinimalFilter extends StatelessWidget {
  /// A filter saying [label].
  const MinimalFilter(
    this.label, {
    super.key,
    this.count,
    this.icon,
    this.leading,
    this.selected = false,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What it filters by.
  final Widget label;

  /// How many records the filter keeps, printed in mono after the label;
  /// null prints none.
  final int? count;

  /// A glyph before the label, for filters by kind.
  final Widget? icon;

  /// A drawn mark before the label in place of [icon] — a filter by status
  /// leads with the state's own glyph:
  /// `leading: MinimalStatusIcon(MinimalTaskStatus.done, size: 14)`.
  final Widget? leading;

  /// Whether it is on.
  final bool selected;

  /// Null disables the filter (a view with nothing to show yet).
  final VoidCallback? onPressed;

  /// The filter's height: a small control's.
  static const double height = MinimalChromeMetrics.controlSm;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The filter's style, over `components.filter`, for its state
  /// (`selected`, `hovered`, `pressed`, `focused`, `disabled`): `fill` its
  /// surface (the hover tint unless given), `side` (or `edge`) its border (the
  /// colour's hairline while selected, unless given), `shape`, `borderRadius`
  /// and `corners` its outline, `shadows` and `depth` a lift, `padding`
  /// its space, `minimumSize`, `maximumSize` and `fixedSize` its size,
  /// `foreground` and `textStyle` the label's colour and text style, `iconColor`
  /// and `iconSize` the glyph, and `tapTargetSize` the press target.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final count = this.count;
    final icon = this.icon;
    final leading = this.leading;
    final ink = selected ? t.foreground : t.mutedForeground;
    final base = RawStyleOf(
      [style, t.components.filter],
      {
        if (selected) WidgetState.selected,
        if (onPressed == null) WidgetState.disabled,
      },
    );
    final outline = base.outlineOr(
      t,
      RawCorner.small,
      MinimalShapes.inset(t.shapes.small, 1),
    );
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      enabled: onPressed != null,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      shape: outline,
      style: base.press,
      semanticLabel: switch (minimalSlotText(label)) {
        final words? when count != null =>
          '$words, ${RawWidgetsLocalizations.of(context).formatDecimal(count)}',
        final words => words,
      },
      builder: (context, states) {
        final so = RawStyleOf(
          [style, t.components.filter],
          {...states, if (selected) WidgetState.selected},
        );
        return ExcludeSemantics(
          child: AnimatedContainer(
            duration: MinimalMotion.of(context).fast,
            curve: MinimalMotion.of(context).curve,
            // A small control's height at the theme's density, level with a
            // small button or icon button beside the strip.
            constraints: so.boxConstraints(
              BoxConstraints(
                minHeight: minimalGrownHeight(
                  context,
                  t.density.height(height),
                ),
              ),
            ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(horizontal: _FilterMetrics.pad),
            decoration: minimalFrame(
              outline,
              fill:
                  so.backgroundColor ??
                  t.foreground.withValues(
                    alpha: states.contains(WidgetState.hovered) ? 0.07 : 0,
                  ),
              // Every filter keeps the hairline's width so selecting one
              // never shifts its neighbours; only the selected one shows it,
              // in the ink, as a chosen chip's does (no tinted pill).
              side:
                  so.side ??
                  minimalLineSide(
                    so.sideColor ??
                        (selected
                            ? t.foreground
                            : t.foreground.withValues(alpha: 0)),
                    t.hairline,
                  ),
              shadows: so.lift(t, null),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ] else if (icon != null) ...[
                  minimalGlyph(
                    icon,
                    size: so.iconSize ?? MinimalIconSize.i14,
                    color: so.iconColor ?? ink,
                  ),
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ],
                minimalCapLabel(
                  minimalText(
                    label,
                    style: so.text(
                      selected ? t.bodySmall.medium : t.bodySmall,
                      so.foregroundColor ?? ink,
                    ),
                    maxLines: 1,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                  minimalCapLabel(
                    Text(
                      RawWidgetsLocalizations.of(context).formatDecimal(count),
                      // A count is data: the secondary ink, which clears AA,
                      // never the tertiary.
                      style: t.countFigure.c(t.mutedForeground),
                      maxLines: 1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A strip of [MinimalFilter]s over a list: full bleed, a hairline under it,
/// the filters left to right with a [trailing] control (a display menu, a
/// sort) held at the end, at the filters' height (a `small` icon button). When the filters outrun the width — more of them,
/// or a larger text scale — they scroll sideways rather than wrap, so the
/// list below never moves.
///
/// ```dart
/// MinimalFilterBar(children: [for (final (i, f) in filters.indexed) MinimalFilter(Text(f.label), count: f.count, selected: i == view, onPressed: () => setView(i))])
/// ```
class MinimalFilterBar extends StatelessWidget {
  /// A row of filters.
  const MinimalFilterBar({
    super.key,
    required this.children,
    this.trailing,
    this.divider = true,
    this.padding,
    this.style,
  });

  /// The filters, usually [MinimalFilter]s.
  final List<Widget> children;

  /// A control held at the strip's end, outside the scroll.
  final Widget? trailing;

  /// Draw the hairline under the strip; off when a table header or another
  /// rule already follows.
  final bool divider;

  /// The strip's inset, start and end in reading order: the trailing
  /// control keeps [EdgeInsetsDirectional.end] on its far side. Null takes
  /// the style's `padding`, else [defaultPadding].
  final EdgeInsetsDirectional? padding;

  /// The strip's style, over `components.filterBar`: `fill` its band (none
  /// unless given), `side` (or `edge`) the rule under it (with [divider]),
  /// `shadows` and `depth` a lift, `padding` its inset, and
  /// `minimumSize`, `maximumSize` and `fixedSize` its size. A full-bleed
  /// band with no words or glyph of its own: `shape`, `borderRadius`,
  /// `corners`, `foreground`, `textStyle`, `iconColor` and `iconSize` do
  /// not apply (each filter reads its own style).
  final MinimalStyle? style;

  /// The strip's inset: the gutter, so the first filter's frame stands on
  /// the page's keyline with the rows under it.
  static const EdgeInsetsDirectional defaultPadding =
      EdgeInsetsDirectional.symmetric(
        horizontal: MinimalChromeMetrics.gutter,
        vertical: MinimalSpacing.s8,
      );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final trailing = this.trailing;
    final so = RawStyleOf([style, t.components.filterBar], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final EdgeInsetsDirectional padding =
        this.padding ??
        switch (so.paddingIn(context)) {
          final r? => EdgeInsetsDirectional.fromSTEB(
            rtl ? r.right : r.left,
            r.top,
            rtl ? r.left : r.right,
            r.bottom,
          ),
          null => defaultPadding,
        };
    return Container(
      constraints: so.boxConstraints(),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        border: divider ? Border(bottom: so.rule(t.rule)) : null,
        boxShadow: so.lift(t, null),
      ),
      child: Row(
        children: [
          Expanded(
            child: MinimalEdgeFade(
              // No scrollbar over the filters, as over a strip of tabs.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: padding.copyWith(
                    end: trailing == null ? padding.end : MinimalSpacing.s8,
                  ),
                  // Each 28 px filter is laid out at the tap floor, the strip
                  // as tall as their targets. One filter of them is on: a
                  // radio group to a screen reader.
                  child: Semantics(
                    container: true,
                    role: SemanticsRole.radioGroup,
                    explicitChildNodes: true,
                    child: Row(
                      children: [
                        for (final (i, child) in children.indexed) ...[
                          if (i > 0)
                            const SizedBox.square(dimension: MinimalSpacing.s4),
                          child,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: padding.end),
              child: MinimalTapAlignment(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('divider', value: divider, ifFalse: 'divider: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsDirectional>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
