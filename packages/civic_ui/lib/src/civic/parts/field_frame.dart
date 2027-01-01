import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'content.dart';
import 'fit_words.dart';

import 'spring.dart';

/// The label, help text and error text above a field. With an error it gets a
/// red line at its side.
class CivicFieldFrame extends StatelessWidget {
  /// A frame for the field in [parts].
  const CivicFieldFrame({
    super.key,
    required this.parts,
    this.isPageHeading = false,
    this.isLegend = false,
    this.labelFocuses = false,
    this.control,
  });

  /// The label, help text, error text and control.
  final RawInputDecoratorDetails parts;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// Whether the label is for a group of fields, and so larger.
  final bool isLegend;

  /// Whether a press on the label moves the focus to the field.
  final bool labelFocuses;

  /// The control; the one of [parts] when null.
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final labelText = parts.labelText;
    var label = parts.label;
    if (label != null && labelFocuses && parts.enabled) {
      label = MouseRegion(cursor: SystemMouseCursors.click, child: label);
    }
    if (label != null && isPageHeading && labelText != null) {
      // The page's one heading: the size of every page's heading, grown
      // with the text size as theirs are.
      final words = label;
      label = Semantics(
        header: true,
        label: labelText,
        child: LayoutBuilder(
          builder: (context, constraints) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: CivicFitText.scalerFor(
                context,
                labelText,
                text.headingXL,
                constraints.maxWidth,
              ),
            ),
            child: words,
          ),
        ),
      );
    }
    final helper = parts.helper;
    final error = parts.error;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          DefaultTextStyle(
            // A field's own label is in the body's weight, as the reference
            // style's are: the question over the fields reads first.
            style: isPageHeading
                ? text.headingXL
                : isLegend
                ? text.headingM
                : text.body,
            child: label,
          ),
        if (helper != null) ...[
          if (label != null)
            SizedBox(
              height: isPageHeading
                  ? CivicSpacing.s12
                  : isLegend
                  ? CivicSpacing.s8
                  : CivicSpacing.s4,
            ),
          DefaultTextStyle(style: text.caption, child: helper),
        ],
        if (error != null) ...[
          if (label != null || helper != null)
            const SizedBox(height: CivicSpacing.s8),
          DefaultTextStyle(
            style: text.label.copyWith(color: t.danger),
            child: error,
          ),
        ],
        if (label != null || helper != null || error != null)
          SizedBox(
            height: isPageHeading
                ? CivicSpacing.s20
                : isLegend
                ? CivicSpacing.s16
                : CivicSpacing.s8,
          ),
        control ?? parts.control,
      ],
    );
    // The rule shows while the value is invalid, with words or without.
    return CivicErrorRule(show: parts.isError, child: column);
  }
}

/// Shows a red line at the side of [child].
class CivicErrorRule extends StatelessWidget {
  /// A red line beside [child] when [show] is true.
  const CivicErrorRule({super.key, required this.show, required this.child});

  /// Whether the line is shown.
  final bool show;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // A field inside a group in error stands on that group's rule: one rule
    // down the edge, as a form group in error has.
    final ruled =
        show &&
        !(context.dependOnInheritedWidgetOfExactType<_OnErrorRule>()?.on ??
            false);
    return CivicSpringValue(
      value: ruled ? 1 : 0,
      role: CivicMotionRole.state,
      child: _OnErrorRule(on: show, child: child),
      builder: (context, v, child) {
        final rule = t.noticeRule * v.clamp(0, 1);
        final gap = CivicSpacing.s16 * v.clamp(0, 1);
        return CustomPaint(
          painter: CivicRulePainter(
            width: rule,
            color: t.danger,
            direction: Directionality.of(context),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: rule + gap),
            child: child,
          ),
        );
      },
    );
  }
}

/// Tells whether a line is already shown further up.
class _OnErrorRule extends InheritedWidget {
  const _OnErrorRule({required this.on, required super.child});

  final bool on;

  @override
  bool updateShouldNotify(_OnErrorRule old) => old.on != on;
}

/// Paints a line at the start.
class CivicRulePainter extends CustomPainter {
  /// A line of [width] in [color].
  CivicRulePainter({
    required this.width,
    required this.color,
    required this.direction,
  });

  /// The width.
  final double width;

  /// The colour.
  final Color color;

  /// The reading direction.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final x = direction == TextDirection.rtl ? size.width - width : 0.0;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, width, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(CivicRulePainter old) =>
      old.width != width || old.color != color || old.direction != direction;
}

/// The label, help text and error as plain text, taken from the widgets when
/// the texts are null.
({String? label, String? helper, String? error}) civicFieldText({
  String? labelText,
  String? helperText,
  String? errorText,
  Widget? label,
  Widget? helper,
  Widget? error,
}) => (
  label: labelText ?? civicTextOf(label),
  helper: helperText ?? civicTextOf(helper),
  error: errorText ?? civicTextOf(error),
);

/// [parts] with widgets instead of the texts. The field says the words of an
/// [error]; one without any (not a [Text], and no error text) is read itself.
RawInputDecoratorDetails civicFieldSlots(
  BuildContext context,
  RawInputDecoratorDetails parts, {
  Widget? label,
  Widget? helper,
  Widget? error,
  FocusNode? focusNode,
}) {
  if (label == null && helper == null && error == null) return parts;
  final node = focusNode;
  return RawInputDecoratorDetails(
    control: parts.control,
    labelText: parts.labelText,
    helperText: parts.helperText,
    errorText: parts.errorText,
    label: label == null
        ? parts.label
        : ExcludeSemantics(
            child: parts.enabled && node != null
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: node.requestFocus,
                    child: label,
                  )
                : label,
          ),
    helper: helper == null ? parts.helper : ExcludeSemantics(child: helper),
    error: error == null
        ? parts.error
        : ExcludeSemantics(excluding: parts.errorText != null, child: error),
    required: parts.required,
    enabled: parts.enabled,
    focused: parts.focused,
    isError: parts.isError || error != null,
  );
}
