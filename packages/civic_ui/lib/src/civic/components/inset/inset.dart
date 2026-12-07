import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// Words set apart on the inset rule: a quotation, an example, a thing to
/// know before going on. No box, no fill: the rule down the start edge (in
/// the secondary words' colour, so it never fades from the page) says "this
/// aside", and the text keeps the page's colour.
///
/// Reads [CivicStyle]'s edge (the rule), foreground, textStyle (the text)
/// and shadows: its `style:`, then [CivicThemeData.insetStyle]. The rule's
/// width is the theme's [CivicThemeData.noticeRule].
///
/// ```dart
/// const CivicInset(child: Text('It can take up to 5 working days to decide.'))
/// ```
class CivicInset extends StatelessWidget {
  /// Words on the inset rule.
  const CivicInset({super.key, required this.child, this.style});

  /// The text.
  final Widget child;

  /// Overrides for this inset's look.
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: an inset is a rule
  /// beside its text, with no outline.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `textStyle` and
  /// `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.insetStyle], const {});
    return civicCast(
      so.shadows,
      const RoundedRectangleBorder(),
      CustomPaint(
        painter: CivicRulePainter(
          width: so.side?.width ?? t.noticeRule,
          color: so.sideColor ?? so.side?.color ?? t.textSecondary,
          direction: Directionality.of(context),
        ),
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              EdgeInsetsDirectional.only(
                start: (so.side?.width ?? t.noticeRule) + CivicSpacing.s16,
                top: CivicSpacing.s8,
                bottom: CivicSpacing.s8,
              ),
          child: DefaultTextStyle(
            style: context.civicText.body
                .merge(so.textStyle)
                .copyWith(color: so.foregroundColor),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
    );
  }
}

/// A warning: the round mark with its exclamation in the text colour, the text in
/// bold beside it. For what could cost the reader (a fine, a refused
/// application), said once on a page. The mark is hidden from a screen
/// reader, which hears [assistiveLabel] before the text instead.
///
/// Reads [CivicStyle]'s fill (the mark), foreground and textStyle (the
/// words): its `style:`, then [CivicThemeData.insetStyle].
///
/// ```dart
/// const CivicWarning(
///   assistiveLabel: 'Warning',
///   child: Text('You can be fined up to 80 crowns if you park without a permit.'),
/// )
/// ```
class CivicWarning extends StatelessWidget {
  /// A warning.
  const CivicWarning({
    super.key,
    required this.child,
    required this.assistiveLabel,
    this.style,
  });

  /// The text.
  final Widget child;

  /// What a screen reader hears before the text: Warning.
  final String assistiveLabel;

  /// Overrides for this warning's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.insetStyle], const {});
    final mark = so.backgroundColor ?? t.textPrimary;
    // The mark: Civic's circle, or an app's outline, its side round it.
    final outline = civicGivesOutline(so)
        ? civicShape(t, so, RawCorner.none, side: so.side ?? BorderSide.none)
        : switch (so.side) {
            final side? => CircleBorder(side: side),
            null => null,
          };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CivicSpacing.s16,
      children: [
        ExcludeSemantics(
          child: Container(
            width: _mark,
            height: _mark,
            alignment: Alignment.center,
            decoration: outline == null
                ? BoxDecoration(color: mark, shape: BoxShape.circle)
                : ShapeDecoration(color: mark, shape: outline),
            child: Text(
              '!',
              style: text.headingM.copyWith(
                color: RawPalette.mostReadable(
                  [t.background, t.textPrimary],
                  on: [mark],
                ),
                height: 1,
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            label: assistiveLabel,
            child: DefaultTextStyle(
              style: text.label
                  .merge(so.textStyle)
                  .copyWith(color: so.foregroundColor),
              child: child,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('assistiveLabel', assistiveLabel))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }

  static const double _mark = 36;
}
