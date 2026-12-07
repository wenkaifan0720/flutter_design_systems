import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/style_slots.dart';
import '../../theme.dart';

/// How far a [CivicSectionBreak] stands from what is round it.
enum CivicSectionBreakSize {
  /// No space: a rule between rows.
  none,

  /// A little space: between parts of a section.
  medium,

  /// A section's space: between sections of a page.
  large,
}

/// A hairline rule across the column that parts what is above from what is
/// below, with [size]'s space on either side. A heading parts sections
/// better; a rule is for the page whose parts have none.
///
/// Reads [CivicStyle]'s edge (the rule's colour): its `style:`, then
/// [CivicThemeData.dividerStyle].
///
/// ```dart
/// const CivicSectionBreak(size: CivicSectionBreakSize.large)
/// ```
class CivicSectionBreak extends StatelessWidget {
  /// A rule.
  const CivicSectionBreak({
    super.key,
    this.size = CivicSectionBreakSize.none,
    this.style,
  });

  /// The space on either side.
  final CivicSectionBreakSize size;

  /// Overrides for this rule's look.
  ///
  /// Reads only `edge`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final room = switch (size) {
      CivicSectionBreakSize.none => 0.0,
      CivicSectionBreakSize.medium => CivicSpacing.s16,
      CivicSectionBreakSize.large => CivicSpacing.s32,
    };
    final so = RawStyleOf([style, context.civicTheme.dividerStyle], const {});
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(vertical: room),
      child: SizedBox(
        // An app's size asks the rule's thickness (its height) and length.
        height: civicAsksSize(so)
            ? civicAskedSize(so, const Size(0, _hairline)).height
            : _hairline,
        width: so.fixedSize?.width ?? double.infinity,
        child: ColoredBox(color: civicDividerColor(context, style)),
      ),
    );
  }

  static const double _hairline = 1;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<CivicSectionBreakSize>(
          'size',
          size,
          defaultValue: CivicSectionBreakSize.none,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A divider's rule colour: [style]'s edge, then
/// [CivicThemeData.dividerStyle]'s, then the theme's rule.
///
/// [style] reads only `edge`.
Color civicDividerColor(BuildContext context, CivicStyle? style) {
  final t = context.civicTheme;
  return RawStyleOf([style, t.dividerStyle], const {}).sideColor ?? t.rule;
}

/// The same as [civicDividerColor].
@Deprecated('Use civicDividerColor. This was deprecated in civic_ui 4.1.0.')
Color civicRuleInk(BuildContext context, CivicStyle? style) =>
    civicDividerColor(context, style);
