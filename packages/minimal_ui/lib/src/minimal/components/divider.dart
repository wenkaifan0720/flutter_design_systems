/// A hairline between two runs of content.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// A hairline that separates — two groups of fields, a toolbar's halves, a
/// menu's sections: one `t.hairline` in the border colour, across
/// the available width (or down the available height with
/// [MinimalDivider.vertical]), with [indent] and [endIndent] at its ends.
/// With a [label] it breaks in the middle for the text ("or"), quiet and
/// small. Minimal's rows draw their own rules; reach for this between
/// things that are not rows.
///
/// ```dart
/// MinimalDivider(label: Text('or'))
/// ```
class MinimalDivider extends StatelessWidget {
  /// A hairline.
  const MinimalDivider({
    super.key,
    this.label,
    this.indent = 0,
    this.endIndent = 0,
    this.space,
    this.style,
  }) : vertical = false;

  /// A rule down the available height, for a row of controls.
  const MinimalDivider.vertical({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.space,
    this.style,
  }) : vertical = true,
       label = null;

  /// Words the rule breaks for, in the middle.
  final Widget? label;

  /// Space before it.
  final double indent;

  /// Space after it.
  final double endIndent;

  /// The extent it takes across its line, the rule in the middle; null
  /// takes the style's size across, else 16.
  final double? space;

  /// The rule's style, over `components.divider`: `side` is the rule (its
  /// colour and thickness; the border colour at the theme's hairline unless
  /// given), `edge` its colour alone, `minimumSize`, `maximumSize` and
  /// `fixedSize` its extent across its line, `padding` space added to
  /// [indent] and [endIndent], and `foreground` and `textStyle` a label's
  /// colour and text style.
  final MinimalStyle? style;

  /// Whether it runs top to bottom.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.divider], const {});
    final line0 = so.side;
    final ink = line0?.color ?? so.sideColor ?? t.border;
    final thick = line0?.width ?? t.hairline;
    final rule = ColoredBox(color: ink);
    final room = so.paddingIn(context) ?? EdgeInsets.zero;
    final across = so.boxSize(Size.square(space ?? MinimalSpacing.s16));
    if (vertical) {
      return Semantics(
        // A rule says nothing to a screen reader.
        excludeSemantics: true,
        child: SizedBox(
          width: across.width,
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(
                top: indent + room.top,
                bottom: endIndent + room.bottom,
              ),
              // The height it stands in; none where that is unbounded.
              child: LimitedBox(
                maxHeight: 0,
                child: SizedBox(
                  width: thick,
                  height: double.infinity,
                  child: rule,
                ),
              ),
            ),
          ),
        ),
      );
    }
    final words = label;
    final line = SizedBox(height: thick, child: rule);
    final ends = EdgeInsetsDirectional.only(start: indent, end: endIndent)
        .resolve(Directionality.of(context))
        .add(EdgeInsets.only(left: room.left, right: room.right));
    if (words == null) {
      return ExcludeSemantics(
        child: SizedBox(
          height: across.height,
          child: Padding(
            padding: ends,
            child: Row(children: [Expanded(child: line)]),
          ),
        ),
      );
    }
    // The words keep a 24 px stretch of rule on each side; past that (large
    // text, a narrow column) they wrap, and the divider grows to hold them.
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: across.height),
        child: Padding(
          padding: ends,
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(child: line),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(
                      0,
                      box.maxWidth - 2 * MinimalSpacing.s24,
                    ),
                  ),
                  child: Padding(
                    padding: MinimalInsets.horizontal12,
                    child: minimalText(
                      words,
                      textAlign: TextAlign.center,
                      style: so.text(
                        t.caption,
                        so.foregroundColor ?? t.textTertiary,
                      ),
                    ),
                  ),
                ),
                Expanded(child: line),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0))
      ..add(DoubleProperty('space', space, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('vertical', vertical))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
