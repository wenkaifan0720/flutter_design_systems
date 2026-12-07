import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A status in words on its tone's tint: Not started, In progress,
/// Approved, Refused. Square, bold, its text in the tone's text colour, plain to
/// read, so the text carries the status and the tint only sorts it. A theme
/// whose [CivicThemeData.tagForm] is [CivicTagForm.solid] turns the pair
/// round: the tint's colour on the tone's text colour.
///
/// Reads [CivicStyle]'s fill (the tint), foreground (the text), padding,
/// textStyle and corners (or shape): its `style:`, then [CivicThemeData.tagStyle], over its
/// tone's. Keep the text plain to read on the tint: they carry the status.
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

  /// The text.
  final Widget label;

  /// The tone.
  final CivicTone tone;

  /// Overrides for this tag's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.tagStyle], const {});
    final (tint, toneInk) = t.toneOf(tone);
    // Solid: the same pair the other way round, the tint's colour on the ink.
    final solid = t.tagForm == CivicTagForm.solid;
    final (fill, ink) = solid ? (toneInk, tint) : (tint, toneInk);
    final words = civicText(
      label,
      context.civicText.bodySmall
          .copyWith(fontWeight: FontWeight.w700, height: 1.25)
          .merge(so.textStyle)
          .copyWith(color: so.foregroundColor ?? ink),
    );
    // An app's size as given, its words in the middle.
    return civicSized(
      so,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: so.backgroundColor ?? fill,
          shape: civicShape(
            t,
            so,
            RawCorner.small,
            side: so.side ?? BorderSide.none,
          ),
          shadows: so.shadows,
        ),
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: CivicSpacing.s8,
                vertical: CivicSpacing.s4,
              ),
          child: civicAsksSize(so)
              ? Center(widthFactor: 1, heightFactor: 1, child: words)
              : words,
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
