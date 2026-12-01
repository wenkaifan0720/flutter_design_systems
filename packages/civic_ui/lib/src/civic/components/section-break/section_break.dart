import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// How far a [CivicSectionBreak] stands from what is round it.
enum CivicSectionBreakSize {
  /// No room: a rule between rows.
  none,

  /// A little room: between parts of a section.
  medium,

  /// A section's room: between sections of a page.
  large,
}

/// A hairline rule across the column that parts what is above from what is
/// below, with [size]'s room on either side. A heading parts sections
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

  /// The room on either side.
  final CivicSectionBreakSize size;

  /// Overrides for this rule's look.
  ///
  /// Reads only `edge`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final room = switch (size) {
      CivicSectionBreakSize.none => 0.0,
      CivicSectionBreakSize.medium => CivicSpacing.s16,
      CivicSectionBreakSize.large => CivicSpacing.s32,
    };
    return Padding(
      padding: EdgeInsets.symmetric(vertical: room),
      child: SizedBox(
        height: _hairline,
        width: double.infinity,
        child: ColoredBox(color: civicRuleInk(context, style)),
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
Color civicRuleInk(BuildContext context, CivicStyle? style) {
  final t = context.civicTheme;
  return RawStyleOf([style, t.dividerStyle], const {}).edge ?? t.rule;
}
