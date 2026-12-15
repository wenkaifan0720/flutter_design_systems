/// The uppercase group label with its mono count.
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

/// The header over a group of full-bleed rows — `MORNING  2/3`: the label
/// upper-cased in the label register, with a mono count (or any trailing
/// widget) at the end, on the gutter with 14 px of space above and 6 below.
/// No rule of its own: the rows under it draw theirs.
///
/// With [onExpansionChanged] the header collapses its group: a chevron leads
/// the label, the band from the chevron to the count is the control, and it
/// announces [expanded]. A [trailing] widget stays outside that control,
/// its own node beside it, so a small icon button or a menu there never
/// nests a button in a button.
/// Pass [padding] to set it inside an already padded body.
///
/// ```dart
/// MinimalSectionHeader('Morning', count: Text('2/3'))
/// ```
class MinimalSectionHeader extends StatelessWidget {
  /// A header labelling the group under it.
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

  /// The group's name, printed upper-cased.
  final String label;

  /// A mono figure at the end (`2/3`, `12`, `71 / 84`).
  final Widget? count;

  /// Any other end widget (a small icon button, a menu); with
  /// [onExpansionChanged] it sits beside the disclosure control, not inside
  /// it.
  final Widget? trailing;

  /// A mark before the label (a status glyph for a status group).
  final Widget? leading;

  /// Whether the group's rows are showing; read only with
  /// [onExpansionChanged].
  final bool expanded;

  /// Makes the header a disclosure control for its group: called with the
  /// next state, the opposite of [expanded].
  final ValueChanged<bool>? onExpansionChanged;

  /// Space round the header; null takes the style's `padding`, else
  /// [inset].
  final EdgeInsetsGeometry? padding;

  /// The header's style, over `components.sectionHeader` (`selected` while
  /// its group shows, with [onExpansionChanged]): `padding` the band's space,
  /// `minimumSize`, `maximumSize` and `fixedSize` its height (the minimum tap target
  /// at least when it folds), `foreground` and `textStyle` the label's colour
  /// and type, `iconColor` and `iconSize` the chevron, and `tapTargetSize`
  /// the press target.
  final MinimalStyle? style;

  /// The header's band inset: the gutter at the sides, 14 above, 6 below.
  static const EdgeInsets inset = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.gutter,
    14,
    MinimalChromeMetrics.gutter,
    6,
  );

  @override
  Widget build(BuildContext context) {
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
      return Semantics(
        header: true,
        child: so.sized(Padding(padding: resolved, child: heading)),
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
    if (!split) return disclosure;
    return Row(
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
