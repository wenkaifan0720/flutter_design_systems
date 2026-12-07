/// A titled row that opens to show more: a disclosure, an accordion's item.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'reveal.dart';

/// A row that opens to show what is under it — an FAQ's answer, advanced
/// settings, a group of details: the [title] (and a quiet [subtitle]) with
/// a chevron at the end that turns as it opens, then [child] growing into
/// place under it in [MinimalMotion.base]. Like every Minimal row it draws
/// its own bottom rule, so a column of them is an accordion.
///
/// It keeps its own open state from [initiallyExpanded]; pass [expanded]
/// and [onExpansionChanged] to hold it in the page instead (an accordion that
/// closes the others). The whole row is the control, a full-bleed one: its
/// pressed overlay fills it and its focus ring runs inside its edge. A screen
/// reader hears the title and whether it is expanded.
///
/// ```dart
/// MinimalDisclosure(title: Text('Advanced'), child: Text('Webhooks, API keys and audit logs.'))
/// ```
class MinimalDisclosure extends StatefulWidget {
  /// A row titled [title] that opens [child] under it.
  const MinimalDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.padding = const EdgeInsets.only(bottom: MinimalSpacing.s12),
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What it holds.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// A glyph before the title.
  final Widget? icon;

  /// What opens under the row.
  final Widget child;

  /// Open on first build, when the page does not hold the state.
  final bool initiallyExpanded;

  /// The open state, when the page holds it.
  final bool? expanded;

  /// Told when the row is pressed: the state to move to.
  final ValueChanged<bool>? onExpansionChanged;

  /// The space around [child] under the row.
  final EdgeInsetsGeometry padding;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The row's style, over `components.disclosure`, for its state
  /// (`selected` while open): `fill` is the row's surface, `side` (or `edge`)
  /// the rule under the item, `shape`, `borderRadius` and `corners`
  /// outline the row's surface and pressed overlay, `shadows` and `depth` lift
  /// the row, `padding` is its space (8 above and below unless given),
  /// `minimumSize`, `maximumSize` and `fixedSize` its height (the row
  /// height at least unless given), `foreground` and `textStyle` the
  /// title's colour and text style, `iconColor` and `iconSize` the glyph's and the
  /// chevron's, and `tapTargetSize` raises its press target. [padding] is
  /// the space round what opens.
  final MinimalStyle? style;

  @override
  State<MinimalDisclosure> createState() => _MinimalDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.only(bottom: MinimalSpacing.s12),
        ),
      )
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

class _MinimalDisclosureState extends State<MinimalDisclosure> {
  late bool _open = widget.initiallyExpanded;

  bool get _expanded => widget.expanded ?? _open;

  void _toggle() {
    final next = !_expanded;
    if (widget.expanded == null) setState(() => _open = next);
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final open = _expanded;
    final duration = MinimalMotion.of(context).base;
    final subtitle = widget.subtitle;
    final leading = widget.icon;
    final l = MinimalLocalizations.of(context);
    final so = RawStyleOf(
      [widget.style, t.components.disclosure],
      {if (open) WidgetState.selected},
    );
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.none)
        : null;
    final fill = so.backgroundColor;
    final lift = so.lift(t, null);
    final glyph = so.iconSize ?? MinimalIconSize.i16;
    final ink = so.iconColor;
    Widget row = Padding(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      child: Row(
        children: [
          if (leading != null) ...[
            minimalGlyph(leading, size: glyph, color: ink),
            const SizedBox.square(dimension: MinimalSpacing.s8 + 2),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                minimalText(
                  widget.title,
                  style: so.text(
                    t.body.medium,
                    so.foregroundColor ?? t.foreground,
                  ),
                ),
                if (subtitle != null)
                  minimalText(
                    subtitle,
                    style: t.bodySmall.c(t.mutedForeground),
                  ),
              ],
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8),
          AnimatedRotation(
            turns: open ? 0.5 : 0,
            duration: duration,
            curve: MinimalMotion.of(context).curve,
            child: MinimalGlyph(RawGlyph.expand, size: glyph, color: ink),
          ),
        ],
      ),
    );
    if (fill != null || lift != null || face != null) {
      row = DecoratedBox(
        decoration: minimalFrame(
          face ?? const RoundedRectangleBorder(),
          fill: fill,
          shadows: lift,
        ),
        child: row,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: so.rule(t.rule))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MinimalPressable(
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            onPressed: _toggle,
            radius: face == null ? 0 : null,
            shape: face,
            style: so.press,
            semanticLabel: switch (minimalSlotText(widget.title)) {
              final words? => '$words, ${l.expandedState(expanded: open)}',
              null => l.expandedState(expanded: open),
            },
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: so.boxConstraints(
                  BoxConstraints(
                    minHeight: math.max(
                      t.rowHeight,
                      so.tapTargetSize?.height ?? 0,
                    ),
                  ),
                ),
                child: row,
              ),
            ),
          ),
          MinimalReveal(
            visible: open,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ],
      ),
    );
  }
}
