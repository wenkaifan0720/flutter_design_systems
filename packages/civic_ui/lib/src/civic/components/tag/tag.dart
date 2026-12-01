import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../theme.dart';

/// A status in words on its tone's tint: Not started, In progress,
/// Approved, Refused. Square, bold, its words in the tone's ink, plain to
/// read, so the words carry the status and the tint only sorts it. A theme
/// whose [CivicThemeData.tagForm] is [CivicTagForm.solid] turns the pair
/// round: the tint's colour on the tone's ink.
///
/// Reads [CivicStyle]'s fill (the tint), foreground (the words), padding,
/// textStyle and corners (or shape): its `style:`, then [CivicThemeData.tagStyle], over its
/// tone's. Keep the words plain to read on the tint: they carry the status.
///
/// ```dart
/// CivicTag(label: Text('In progress'), tone: CivicTone.info)
/// ```
class CivicTag extends StatelessWidget {
  /// A tag saying [label] in [tone].
  const CivicTag({
    super.key,
    required this.label,
    this.tone = CivicTone.neutral,
    this.style,
  });

  /// The words.
  final Widget label;

  /// The tone.
  final CivicTone tone;

  /// Overrides for this tag's look.
  ///
  /// Reads only `fill`, `foreground`, `shape`, `corners`, `padding` and
  /// `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.tagStyle], const {});
    final (tint, toneInk) = t.toneOf(tone);
    // Solid: the same pair the other way round, the tint's colour on the ink.
    final solid = t.tagForm == CivicTagForm.solid;
    final (fill, ink) = solid ? (toneInk, tint) : (tint, toneInk);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: so.fill ?? fill,
        shape: civicShape(t, so, RawCorner.small),
      ),
      child: Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: CivicSpacing.s8,
              vertical: CivicSpacing.s4,
            ),
        child: civicText(
          label,
          context.civicText.bodySmall
              .copyWith(fontWeight: FontWeight.w700, height: 1.25)
              .merge(so.textStyle)
              .copyWith(color: so.foreground ?? ink),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<CivicTone>('tone', tone, defaultValue: CivicTone.neutral),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
