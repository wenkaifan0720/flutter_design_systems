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

/// A question or a title above several controls, such as checkboxes or the
/// fields of an address.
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
  /// A group of [children].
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

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// A widget as the label, instead of [labelText].
  final Widget? label;

  /// A widget as the help text, instead of [helperText].
  final Widget? helper;

  /// A widget as the error text, instead of [errorText]. When it isn't a
  /// [Text], set [errorText] too, for a screen reader.
  final Widget? error;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// Whether the controls are one below the other or side by side.
  final Axis direction;

  /// Its style, over [CivicThemeData.fieldsetStyle]. When it sets a fill, a
  /// border or a padding, the controls are in a box.
  ///
  /// Uses only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners` and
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
      isError: error != null,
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
