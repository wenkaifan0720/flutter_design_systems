import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/style_slots.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/option.dart';
import '../../parts/paint.dart';
import '../../theme.dart';
import '../checkbox/checkbox.dart';

/// A question answered by more than one control: its [labelText] (the
/// legend) names the group to a screen reader, its [helperText] says how to
/// answer, its [errorText] says what to fix and stands the whole group on
/// the error rule. Checkboxes, the three boxes of a date, an address's
/// lines stand in it. [isPageHeading] makes the legend the page's heading.
/// In an app its checkboxes stand on a card, each a row, as a radio group's
/// answers do.
///
/// ```dart
/// CivicFieldset(
///   labelText: 'How would you like to be contacted?',
///   helperText: 'Select all that apply.',
///   children: [
///     CivicCheckbox(value: email, onChanged: setEmail, labelText: 'Email'),
///     CivicCheckbox(value: post, onChanged: setPost, labelText: 'Post'),
///   ],
/// )
/// ```
class CivicFieldset extends StatelessWidget {
  /// A group of controls under one question.
  const CivicFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.isPageHeading = false,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The controls.
  final List<Widget> children;

  /// The question: the group's name.
  final String? labelText;

  /// How to answer.
  final String? helperText;

  /// What to fix; null while the answers are fine.
  final String? errorText;

  /// The label as a widget, in place of [labelText]: a [Text] is set as the
  /// label's words are, and a screen reader hears its text.
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: it puts the field in
  /// error. A screen reader hears a [Text]'s words; for any other widget give
  /// [errorText] too.
  final Widget? error;

  /// Whether the legend is the page's heading.
  final bool isPageHeading;

  /// Whether the controls stand down the page or along it: a date's boxes
  /// stand along it, wrapping when the line is full.
  final Axis direction;

  /// Overrides for this group's look: [CivicStyle]'s fill (a background under the
  /// controls), edge (a line round them), shape or corners (that box's
  /// outline) and padding (between the box and the controls; 16 when the box
  /// is drawn and this is null); then [CivicThemeData.fieldsetStyle]. With
  /// none of them the controls stand on the page, as a public service's
  /// fieldset does.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(
      [style, t.fieldsetStyle],
      {if (errorText != null || error != null) WidgetState.error},
    );
    final fill = so.backgroundColor, edge = so.sideColor;
    final inset = so.padding(Directionality.of(context));
    final controls = direction == Axis.vertical
        ? children.isNotEmpty &&
                  children.every((c) => c is CivicCheckbox) &&
                  CivicCardScope.cards(context)
              ? CivicOptionCard(children: children)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: CivicSpacing.s4,
                  children: children,
                )
        : Wrap(
            spacing: CivicSpacing.s16,
            runSpacing: CivicSpacing.s16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: children,
          );
    final side = civicSignalSide(t, so) ?? so.side;
    final boxed = fill != null || edge != null || inset != null || side != null;
    final outline = civicShape(
      t,
      so,
      RawCorner.medium,
      side:
          side ??
          (edge == null
              ? BorderSide.none
              : BorderSide(color: edge, width: CivicMetrics.edge)),
    );
    final said = civicFieldText(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
    );
    return RawInputDecorator(
      labelText: said.label,
      helperText: said.helper,
      errorText: said.error,
      // The fields inside say for themselves which of them is wrong (a date
      // input names its wrong boxes): the fieldset's error stops at it.
      errorMarksInside: false,
      builder: (context, parts) => CivicFieldFrame(
        parts: civicFieldSlots(
          context,
          parts,
          label: label,
          helper: helper,
          error: error,
        ),
        isPageHeading: isPageHeading,
        isLegend: true,
      ),
      child: !boxed
          ? controls
          : DecoratedBox(
              decoration: ShapeDecoration(color: fill, shape: outline),
              child: Padding(
                padding: (inset ?? const EdgeInsets.all(CivicSpacing.s16)).add(
                  outline.dimensions,
                ),
                child: controls,
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
