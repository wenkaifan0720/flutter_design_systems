/// The heading of a group of rows.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// The heading of a group of rows, such as "Morning", with an optional number
/// at its end. With [onExpansionChanged] it opens and closes the group.
///
/// ```dart
/// MinimalSectionHeader('Morning', count: Text('2/3'))
/// ```
class MinimalSectionHeader extends StatelessWidget {
  /// A heading that says [label].
  const MinimalSectionHeader(
    this.label, {
    super.key,
    this.count,
    this.trailing,
    this.leading,
    this.expanded = true,
    this.onExpansionChanged,
    this.padding,
    this.style,
  }) : assert(
         count == null || trailing == null,
         'a group header ends in a count or a trailing widget, not both',
       );

  /// The heading, shown in capitals.
  final String label;

  /// A number at the end, such as `2/3`. Not together with [trailing].
  final Widget? count;

  /// Something else at the end, such as a small button or a menu.
  final Widget? trailing;

  /// Something before the text: an icon or a status.
  final Widget? leading;

  /// Whether the group is open. Only used with [onExpansionChanged].
  final bool expanded;

  /// Called with whether the group should be open; your app shows or hides the
  /// rows. Null for a group that is always open.
  final ValueChanged<bool>? onExpansionChanged;

  /// The padding; null uses the style's, or [inset].
  final EdgeInsetsGeometry? padding;

  /// Its style, over [MinimalComponentThemes.sectionHeader];
  /// [WidgetState.selected] is an open group. `side` is a line above it.
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners`, `depth`
  /// and `shadows`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The usual padding: the page margin at the sides, 14 above and 6 below.
  static const EdgeInsets inset = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.gutter,
    14,
    MinimalChromeMetrics.gutter,
    6,
  );

  @override
  Widget build(BuildContext context) => RawContentsHeading(
    label: label,
    includeSemantics: false,
    child: _heading(context),
  );

  Widget _heading(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.sectionHeader],
      {if (this.onExpansionChanged != null && expanded) WidgetState.selected},
    );
    final onExpansionChanged = this.onExpansionChanged;
    final toggle = onExpansionChanged == null
        ? null
        : () => onExpansionChanged(!expanded);
    final end = count;
    final action = trailing;
    final turn = MinimalMotion.of(context).fast;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final resolved =
        padding?.resolve(Directionality.of(context)) ??
        so.paddingIn(context) ??
        MinimalSectionHeader.inset;
    final endInset = rtl ? resolved.left : resolved.right;
    // With a toggle the trailing widget stands outside the pressable, so
    // the pressable's band stops short of the end inset and the trailing
    // widget carries it instead.
    final split = toggle != null && action != null;
    // The rule a style gives stands over the band, outside what is pressed.
    final rule = so.borderSide(null, t.hairline);
    Widget ruled(Widget band) => rule.width <= 0
        ? band
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                margin: EdgeInsets.only(
                  left: resolved.left,
                  right: resolved.right,
                ),
                height: rule.width,
                decoration: BoxDecoration(border: Border(top: rule)),
              ),
              band,
            ],
          );
    final heading = Row(
      children: [
        if (toggle != null) ...[
          AnimatedRotation(
            turns: expanded ? 0 : -0.25,
            duration: turn,
            curve: MinimalMotion.of(context).curve,
            child: MinimalGlyph(
              RawGlyph.expand,
              size: so.iconSize ?? MinimalIconSize.i14,
              color: so.iconColor,
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s4),
        ],
        if (leading != null) ...[
          leading!,
          const SizedBox.square(dimension: MinimalSpacing.s8),
        ],
        Expanded(
          child: minimalCapLabel(
            Text(
              upperCaseFor(label, Localizations.maybeLocaleOf(context)),
              semanticsLabel: label,
              style: so.textStyle == null && so.foregroundColor == null
                  ? t.label
                  : so.text(t.label, so.foregroundColor ?? t.label.color!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (end != null) ...[
          const SizedBox.square(dimension: MinimalSpacing.s8),
          // Figures, written left to right whatever the line's direction:
          // `71 / 82` keeps its order in Arabic.
          minimalCapLabel(
            minimalText(
              end,
              style: t.mono.medium.c(t.mutedForeground),
              textDirection: TextDirection.ltr,
            ),
          ),
        ] else if (action != null && !split) ...[
          const SizedBox.square(dimension: MinimalSpacing.s8),
          action,
        ],
      ],
    );
    if (toggle == null) {
      return ruled(
        Semantics(
          header: true,
          child: so.sized(Padding(padding: resolved, child: heading)),
        ),
      );
    }
    // The pressable is the outermost layer of the disclosure (its hit area
    // and its node); the expanded flag lands on that node from inside, and
    // it is a heading too.
    final disclosure = RawPressableHeading(
      child: MinimalPressable(
        onPressed: toggle,
        radius: 0,
        style: so.press,
        child: Semantics(
          expanded: expanded,
          // A header that folds its group stands at least the tap floor (40
          // at a finger), its words centred in it.
          child: Container(
            constraints: so.boxConstraints(
              BoxConstraints(minHeight: minimalTapTargetHeight(context)),
            ),
            alignment: AlignmentDirectional.centerStart,
            padding: !split
                ? resolved
                : rtl
                ? resolved.copyWith(left: 0)
                : resolved.copyWith(right: 0),
            child: heading,
          ),
        ),
      ),
    );
    if (!split) return ruled(disclosure);
    return ruled(
      Row(
        children: [
          Expanded(child: disclosure),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: MinimalSpacing.s8,
              top: resolved.top,
              end: endInset,
              bottom: resolved.bottom,
            ),
            child: action,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<Widget>('count', count, defaultValue: null))
      ..add(
        FlagProperty('expanded', value: expanded, ifFalse: 'expanded: false'),
      )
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
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
