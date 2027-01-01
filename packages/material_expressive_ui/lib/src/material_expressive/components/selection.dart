/// Checkboxes, radio buttons and switches, alone or in a row with a label.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import 'form.dart' show ExpressiveFormField;
import '../parts/cap_label.dart';
import '../parts/error_line.dart';
import '../parts/group_radio.dart';
import '../parts/list_item_shapes.dart';
import '../parts/reach.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../styling.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/checkbox_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../internal/tokens/radio_button_tokens.g.dart';
import '../internal/tokens/switch_tokens.g.dart';
import '../motion.dart';
import '../spacing.dart';
import '../states.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';
import '../shape.dart';

/// No colour.
const Color _clear = expressiveTransparent;

/// Makes a control that can be pressed.
Widget _controlPressable({
  required BuildContext context,
  required double stateLayerSize,
  required VoidCallback? onPressed,
  required Widget Function(BuildContext, Set<WidgetState>) builder,
  required ExpressiveComponentThemeData style,
  bool selected = false,
  FocusNode? focusNode,
  bool autofocus = false,
  OutlinedBorder? shape,
}) {
  final t = context.expressiveTheme;
  return ExpressivePressable(
    // The halo's shape: the shape scale's full step (a circle, or a
    // square under an app's square scale) unless the part is round by
    // meaning.
    shapes: ExpressivePressShapes.all(shape ?? t.shapes.full),
    motion: ExpressiveMotionKey.fastSpatial,
    color: _clear,
    contentColor: t.colors.onSurface,
    bounded: false,
    rippleRadius: stateLayerSize / 2,
    role: ExpressivePressRole.none,
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed: onPressed,
    selected: selected,
    style: ExpressiveComponentThemeData(overlayColor: style.overlayColor),
    child: Builder(
      builder: (context) =>
          builder(context, ExpressiveStyleScope.maybeOf(context)!.states),
    ),
  );
}

/// The size of a control with its style.
Size _markSize(
  ExpressiveComponentThemeData style,
  Set<WidgetState> states,
  Size own,
) {
  final minimum = style.minimumSize?.resolve(states);
  final natural = Size(
    math.max(minimum?.width ?? 0, own.width),
    math.max(minimum?.height ?? 0, own.height),
  );
  final fixed = style.fixedSize?.resolve(states);
  final most = style.maximumSize?.resolve(states);
  return fixed == null && most == null
      ? natural
      : expressiveStyleBounds(
          own,
          minimum: minimum,
          maximum: most,
          fixed: fixed,
        ).constrain(natural);
}

// ---------------------------------------------------------------------------
// Checkbox
// ---------------------------------------------------------------------------

/// A checkbox. For one with a label use an [ExpressiveCheckboxRow].
///
/// With [tristate], a [value] of null is partly checked, such as when only some
/// items of a list are.
///
/// ```dart
/// ExpressiveCheckbox(value: done, onChanged: (v) => setState(() => done = v))
/// ```
class ExpressiveCheckbox extends StatefulWidget {
  /// A checkbox at [value].
  const ExpressiveCheckbox({
    required this.value,
    this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _markEnabled = true,
       _isMark = false,
       assert(tristate || value != null, 'null value needs tristate');

  /// Only the box, for a row that takes the press itself. It can't be pressed
  /// or focused.
  const ExpressiveCheckbox.mark({
    required this.value,
    this.tristate = false,
    bool enabled = true,
    this.isError = false,
    this.semanticLabel,
    this.style,
    super.key,
  }) : onChanged = null,
       focusNode = null,
       autofocus = false,
       _markEnabled = enabled,
       _isMark = true,
       assert(tristate || value != null, 'null value needs tristate');

  final bool _isMark;
  final bool _markEnabled;

  /// Its style, over [ExpressiveThemeData.checkboxTheme].
  ///
  /// Doesn't use `textStyle`, `iconColor`, `alignment`, `elevation`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether [value] can be null.
  final bool tristate;

  /// Whether it can be used, or for a [ExpressiveCheckbox.mark] whether its row
  /// can.
  bool get enabled => _isMark ? _markEnabled : onChanged != null;

  /// Whether it shows an error.
  final bool isError;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<ExpressiveCheckbox> createState() => _ExpressiveCheckboxState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool?>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _ExpressiveCheckboxState extends State<ExpressiveCheckbox>
    with TickerProviderStateMixin {
  late final AnimationController _draw = AnimationController.unbounded(
    vsync: this,
    value: widget.value == false ? 0 : 1,
  );
  late final AnimationController _gravitation = AnimationController.unbounded(
    vsync: this,
    value: widget.value == null ? 1 : 0,
  );

  @override
  void didUpdateWidget(ExpressiveCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    final from = oldWidget.value;
    final to = widget.value;
    if (from == to) return;
    // Compose's transitions: from Off the check draws on the default
    // spatial spring and the dash snaps to place; to Off the check stays
    // and fades with the box (its colour goes clear); between checked and
    // indeterminate the points gather or part on the spring.
    if (to == false) return;
    final spring = ExpressiveMotion.of(context)
        .spring(ExpressiveCheckboxBehavior.checkMotion);
    final gravitation = to == null ? 1.0 : 0.0;
    if (from == false) {
      _draw.value = 0;
      _draw.springTo(1, spring);
      _gravitation.value = gravitation;
    } else {
      _gravitation.springTo(gravitation, spring);
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    _gravitation.dispose();
    super.dispose();
  }

  void _toggle() => widget.onChanged?.call(widget.value != true);

  /// Whether it is drawn as enabled.
  bool get _enabled =>
      widget.enabled && (widget._isMark || widget.onChanged != null);

  Widget _mark(BuildContext context, Set<WidgetState> interaction) {
    final t = context.expressiveTheme;
    // Its own error, or the error of a field round it.
    final wrong = widget.isError || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      ...interaction,
      if (!_enabled) WidgetState.disabled,
      if (widget.value != false) WidgetState.selected,
      if (wrong) WidgetState.error,
    };
    final style = t.checkboxTheme.layeredUnder(widget.style);
    final c = context.expressiveTheme.colors;
    final state = widget.value;
    final enabled = _enabled;
    final on = state != false;
    final error = wrong && enabled;
    final selectedDisabled = c
        .role(ExpressiveCheckboxTokens.selectedDisabledContainerColor)
        .withValues(
          alpha: ExpressiveCheckboxTokens.selectedDisabledContainerOpacity,
        );

    // CheckboxColors.checkmarkColor(state) (flag off: the same enabled or
    // not), boxColor(enabled, state), borderColor(enabled, state).
    final Color tokenCheck = on
        ? c.role(
            error
                ? ExpressiveCheckboxTokens.selectedErrorIconColor
                : ExpressiveCheckboxTokens.selectedIconColor,
          )
        : _clear;
    Color box;
    Color border;
    if (enabled) {
      final checked = c.role(
        error
            ? ExpressiveCheckboxTokens.selectedErrorContainerColor
            : ExpressiveCheckboxTokens.selectedContainerColor,
      );
      box = on ? checked : _clear;
      border = on
          ? checked
          : c.role(
              error
                  ? ExpressiveCheckboxTokens.unselectedErrorOutlineColor
                  : ExpressiveCheckboxTokens.unselectedOutlineColor,
            );
    } else {
      box = on ? selectedDisabled : _clear;
      border = on
          ? selectedDisabled
          : c
                .role(ExpressiveCheckboxTokens.unselectedDisabledOutlineColor)
                .withValues(
                  alpha: ExpressiveCheckboxTokens
                      .unselectedDisabledContainerOpacity,
                );
    }
    final check = style.foregroundColor?.resolve(states) ?? tokenCheck;
    box = style.backgroundColor?.resolve(states) ?? box;
    border =
        expressiveStyleSide(style.side, states, opacity: _boxFade)?.color ??
        expressiveStyleOutline(style.outline, states, opacity: _boxFade) ??
        border;
    // A style's corners over the box's own 2dp ones.
    final corners = style.corners?.resolve(states);
    final shape =
        style.outlineIn(t, states) ??
        (corners == null
            ? null
            : expressiveCornersOver(
                t,
                corners,
                ExpressiveCornerBorder.all(
                  const ExpressiveCornerSize.dp(
                    ExpressiveCheckboxBehavior.cornerRadius,
                  ),
                  style: t.shapeScheme.corners.style,
                ),
              ));
    final inset =
        shape
            ?.copyWith(
              side: BorderSide(
                width:
                    expressiveStyleSide(style.side, states)?.width ??
                    ExpressiveCheckboxBehavior.strokeWidth,
              ),
            )
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final glyphSize =
        style.iconSize?.resolve(states) ?? ExpressiveCheckboxBehavior.boxSize;
    final markSize = _markSize(
      style,
      states,
      Size.square(glyphSize) + Offset(inset.horizontal, inset.vertical),
    );
    // Box in on the default effects spring, box out on the fast one; no
    // animation between enabled and disabled (a new spring per state).
    final colorMotion = on
        ? ExpressiveCheckboxBehavior.boxInColorMotion
        : ExpressiveCheckboxBehavior.boxOutColorMotion;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final stroke =
        ((expressiveStyleSide(style.side, states)?.width ??
                    ExpressiveCheckboxBehavior.strokeWidth) *
                dpr)
            .floorToDouble() /
        dpr;

    Widget painted = ExpressiveSpringColor(
      value: check,
      motion: colorMotion,
      builder: (context, check, _) => ExpressiveSpringColor(
        key: ValueKey<bool>(enabled),
        value: box,
        motion: colorMotion,
        builder: (context, box, _) => ExpressiveSpringColor(
          key: ValueKey<bool>(enabled),
          value: border,
          motion: colorMotion,
          builder: (context, border, _) => AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[_draw, _gravitation]),
            builder: (context, _) => CustomPaint(
              size: markSize,
              painter: _CheckboxPainter(
                box: box,
                border: border,
                check: check,
                draw: _draw.value,
                gravitation: _gravitation.value,
                stroke: stroke,
                radius: ExpressiveCheckboxBehavior.cornerRadius,
                shape: shape,
                inset: inset,
              ),
            ),
          ),
        ),
      ),
    );
    painted = Padding(
      padding:
          style.padding?.resolve(states) ??
          t.density.padding(
            const EdgeInsets.all(ExpressiveCheckboxBehavior.boxPadding),
          ),
      child: painted,
    );
    painted = Semantics(
      checked: state == true,
      mixed: state == null ? true : null,
      enabled: enabled,
      // For VoiceOver on a Mac Flutter has no mixed box: it is in the name.
      label:
          state == null &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.macOS
          ? [
              ?widget.semanticLabel,
              RawWidgetsLocalizations.of(context).mixedLabel,
            ].join('\n')
          : widget.semanticLabel,
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: painted,
    );
    return painted;
  }

  @override
  Widget build(BuildContext context) {
    if (widget._isMark) return _mark(context, const {});
    return _controlPressable(
      context: context,
      stateLayerSize: ExpressiveCheckboxTokens.stateLayerSize,
      onPressed: _enabled ? _toggle : null,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      selected: widget.value != false,
      style: context.expressiveTheme.checkboxTheme.layeredUnder(widget.style),
      builder: _mark,
    );
  }
}

/// Draws the box and its check mark.
class _CheckboxPainter extends CustomPainter {
  _CheckboxPainter({
    required this.box,
    required this.border,
    required this.check,
    required this.draw,
    required this.gravitation,
    required this.stroke,
    required this.radius,
    this.shape,
    this.inset = EdgeInsets.zero,
  });

  final Color box;
  final Color border;
  final Color check;
  final double draw;
  final double gravitation;
  final double stroke;
  final double radius;
  final OutlinedBorder? shape;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final half = stroke / 2;
    if (shape != null) {
      canvas.drawPath(
        shape!.getOuterPath(Offset.zero & size),
        Paint()..color = box,
      );
      shape!
          .copyWith(
            side: BorderSide(color: border, width: stroke),
          )
          .paint(canvas, Offset.zero & size);
    } else if (box == border) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
        Paint()..color = box,
      );
    } else {
      final inner = width - stroke * 2;
      final outline = width - stroke;
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(stroke, stroke, inner, inner),
            Radius.circular(math.max(0, radius - stroke)),
          ),
          Paint()..color = box,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(half, half, outline, outline),
            Radius.circular(math.max(0, radius - half)),
          ),
          Paint()
            ..color = border
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
    }
    final fraction = draw.clamp(0.0, 1.0);
    if (fraction <= 0 || check.a == 0) return;
    final content = inset.deflateRect(Offset.zero & size);
    final glyph = math.min(content.width, content.height);
    final origin = content.center - Offset(glyph / 2, glyph / 2);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    const center = ExpressiveCheckboxBehavior.checkCenter;
    double gravitate(double a) => a + (center - a) * gravitation;
    final path = Path()
      ..moveTo(
        glyph * ExpressiveCheckboxBehavior.checkLeftX,
        glyph * gravitate(ExpressiveCheckboxBehavior.checkLeftY),
      )
      ..lineTo(
        glyph * gravitate(ExpressiveCheckboxBehavior.checkCrossX),
        glyph * gravitate(ExpressiveCheckboxBehavior.checkCrossY),
      )
      ..lineTo(
        glyph * ExpressiveCheckboxBehavior.checkRightX,
        glyph * gravitate(ExpressiveCheckboxBehavior.checkRightY),
      );
    // PathMeasure.getSegment(0, length × fraction) over the one contour.
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * fraction),
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.square,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CheckboxPainter old) =>
      old.box != box ||
      old.border != border ||
      old.check != check ||
      old.draw != draw ||
      old.gravitation != gravitation ||
      old.stroke != stroke ||
      old.radius != radius ||
      old.shape != shape ||
      old.inset != inset;
}

// ---------------------------------------------------------------------------
// Radio button and group
// ---------------------------------------------------------------------------

/// A radio button. For one with a label use an [ExpressiveRadioRow], and for
/// several an [ExpressiveRadioGroup].
///
/// ```dart
/// ExpressiveRadio(selected: plan == 'monthly', onPressed: () => setState(() => plan = 'monthly'))
/// ```
class ExpressiveRadio extends StatelessWidget {
  /// A radio button, on when [selected].
  const ExpressiveRadio({
    required this.selected,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isError = false,
    super.key,
  }) : _isMark = false;

  /// Only the circle, for a row that takes the press itself. It can't be
  /// pressed or focused.
  const ExpressiveRadio.mark({
    required this.selected,
    this.enabled = true,
    this.semanticLabel,
    this.style,
    this.isError = false,
    super.key,
  }) : onPressed = null,
       focusNode = null,
       autofocus = false,
       _isMark = true;

  final bool _isMark;

  /// Its style, over [ExpressiveThemeData.radioTheme].
  ///
  /// Doesn't use `textStyle`, `iconColor`, `alignment`, `elevation`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether it is selected.
  final bool selected;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it can be used. It also needs [onPressed].
  final bool enabled;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it shows an error. In an [ExpressiveFormField] with an error it
  /// does so by itself.
  final bool isError;

  /// Whether it can be used.
  bool get _enabled => enabled && (_isMark || onPressed != null);

  Widget _mark(BuildContext context, Set<WidgetState> interaction) {
    final t = context.expressiveTheme;
    final enabled = _enabled;
    // Its own error, or the error of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      ...interaction,
      if (!enabled) WidgetState.disabled,
      if (selected) WidgetState.selected,
      if (wrong) WidgetState.error,
    };
    final resolved = t.radioTheme.layeredUnder(style);
    // A style's corners over the ring's circle, as over a capsule.
    final corners = resolved.corners?.resolve(states);
    final shape =
        resolved.outlineIn(t, states) ??
        (corners == null
            ? null
            : expressiveCornersOver(t, corners, const CircleBorder()));
    final inset =
        shape
            ?.copyWith(
              side: BorderSide(
                width:
                    expressiveStyleSide(resolved.side, states)?.width ??
                    ExpressiveRadioButtonBehavior.strokeWidth,
              ),
            )
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final glyphSize =
        resolved.iconSize?.resolve(states) ??
        ExpressiveRadioButtonTokens.iconSize;
    final markSize = _markSize(
      resolved,
      states,
      Size.square(glyphSize) + Offset(inset.horizontal, inset.vertical),
    );
    final c = context.expressiveTheme.colors;
    // RadioButtonColors.radioColor(enabled, selected).
    Color color;
    if (enabled && wrong) {
      // In error the ring and the dot take the error role, as a checkbox's
      // box does.
      color = c.error;
    } else if (enabled) {
      color = c.role(
        selected
            ? ExpressiveRadioButtonTokens.selectedIconColor
            : ExpressiveRadioButtonTokens.unselectedIconColor,
      );
    } else if (selected) {
      color = c
          .role(ExpressiveRadioButtonTokens.disabledSelectedIconColor)
          .withValues(
            alpha: ExpressiveRadioButtonTokens.disabledSelectedIconOpacity,
          );
    } else {
      color = c
          .role(ExpressiveRadioButtonTokens.disabledUnselectedIconColor)
          .withValues(
            alpha: ExpressiveRadioButtonTokens.disabledUnselectedIconOpacity,
          );
    }
    color = resolved.foregroundColor?.resolve(states) ?? color;
    final side =
        expressiveStyleSide(resolved.side, states, opacity: _ringFade) ??
        BorderSide(
          color:
              expressiveStyleOutline(
                resolved.outline,
                states,
                opacity: _ringFade,
              ) ??
              color,
          width: ExpressiveRadioButtonBehavior.strokeWidth,
        );
    Widget ring(Color color) => ExpressiveSpringValue(
      value: selected ? ExpressiveRadioButtonBehavior.dotSize / 2 : 0,
      motion: ExpressiveRadioButtonBehavior.dotMotion,
      builder: (context, dot, _) => CustomPaint(
        size: markSize,
        painter: _RadioPainter(
          color: color,
          dotRadius: dot,
          stroke: side.width,
          outline: side.color,
          fill: resolved.backgroundColor?.resolve(states) ?? _clear,
          shape: shape,
          inset: inset,
        ),
      ),
    );
    // Colour springs while enabled; disabled snaps (Compose's
    // rememberUpdatedState).
    Widget painted = enabled
        ? ExpressiveSpringColor(
            value: color,
            motion: ExpressiveRadioButtonBehavior.colorMotion,
            builder: (context, color, _) => ring(color),
          )
        : ring(color);
    // The ring is drawn inset in its box (the padding and the painter's
    // inset).
    painted = Padding(
      padding:
          resolved.padding?.resolve(states) ??
          t.density.padding(
            const EdgeInsets.all(ExpressiveRadioButtonBehavior.padding),
          ),
      child: painted,
    );
    painted = Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      label: semanticLabel,
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: painted,
    );
    return painted;
  }

  @override
  Widget build(BuildContext context) {
    if (_isMark) return _mark(context, const {});
    return _controlPressable(
      context: context,
      stateLayerSize: ExpressiveRadioButtonTokens.stateLayerSize,
      onPressed: _enabled ? onPressed : null,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected,
      style: context.expressiveTheme.radioTheme.layeredUnder(style),
      // A radio is a circle in every family, so it never reads as a
      // checkbox; its halo is a circle too.
      shape: const CircleBorder(),
      builder: _mark,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'));
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter({
    required this.color,
    required this.dotRadius,
    required this.stroke,
    required this.outline,
    required this.fill,
    this.shape,
    this.inset = EdgeInsets.zero,
  });

  final Color color;
  final double dotRadius;
  final double stroke;
  final Color outline;
  final Color fill;
  final OutlinedBorder? shape;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    if (shape != null) {
      canvas.drawPath(
        shape!.getOuterPath(Offset.zero & size),
        Paint()..color = fill,
      );
      shape!
          .copyWith(
            side: BorderSide(color: outline, width: stroke),
          )
          .paint(canvas, Offset.zero & size);
    } else {
      canvas.drawCircle(center, size.width / 2, Paint()..color = fill);
      canvas.drawCircle(
        center,
        size.width / 2 - stroke / 2,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
    if (dotRadius > 0) {
      canvas.drawCircle(
        center,
        math.max(
          0,
          math.min(
            dotRadius - stroke / 2,
            inset.deflateRect(Offset.zero & size).shortestSide / 2,
          ),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.color != color ||
      old.dotRadius != dotRadius ||
      old.stroke != stroke ||
      old.outline != outline ||
      old.fill != fill ||
      old.shape != shape ||
      old.inset != inset;
}

/// One option of an [ExpressiveRadioGroup].
@immutable
class ExpressiveRadioOption<T> {
  /// An option with [label] for [value].
  const ExpressiveRadioOption({
    required this.value,
    required this.label,
    this.supportingText,
    this.leading,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final Widget label;

  /// A text below the label.
  final Widget? supportingText;

  /// Something between the radio button and the label, such as a sample of a
  /// colour. A screen reader doesn't read it.
  final Widget? leading;

  /// Whether it can be selected.
  final bool enabled;
}

/// Radio buttons with labels, of which one can be selected.
///
/// Tab goes to the selected one, and the arrow keys select the next or the
/// previous.
///
/// ```dart
/// ExpressiveRadioGroup<String>(value: plan, onChanged: (v) => setState(() => plan = v), options: const [ExpressiveRadioOption(value: 'monthly', label: Text('Monthly')), ExpressiveRadioOption(value: 'yearly', label: Text('Yearly'))])
/// ```
class ExpressiveRadioGroup<T> extends StatelessWidget {
  /// A group with [options].
  const ExpressiveRadioGroup({
    required this.options,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.contentPadding,
    this.style,
    this.errorText,
    super.key,
  });

  /// The error text under it; null when there is no error. In an
  /// [ExpressiveFormField], give it to the field instead.
  final String? errorText;

  /// The style of each row, over [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`. For the radio buttons use
  /// [ExpressiveThemeData.radioRowTheme].
  final ExpressiveComponentThemeData? style;

  /// The space at the start and the end of each row. Use [EdgeInsets.zero] in a
  /// column that has its own space.
  final EdgeInsetsGeometry? contentPadding;

  /// The options.
  final List<ExpressiveRadioOption<T>> options;

  /// The value of the selected option; when no option has it, none is selected.
  final T? value;

  /// Called with the value of the option that the user selects; null disables
  /// the group.
  final ValueChanged<T>? onChanged;

  /// Whether it can be used.
  bool get enabled => onChanged != null;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: errorText,
    errorBuilder: expressiveErrorLine,
    enabled: onChanged != null,
    mergeSemantics: false,
    // In a context of its own, in which it finds the error.
    child: Builder(builder: _group),
  );

  Widget _group(BuildContext context) {
    final onChanged = this.onChanged;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // Flutter's radio group: one Tab stop (the chosen option, else the
      // first), the arrows moving and choosing. ui_core's keyboard fix inside
      // it gives the group its Tab stop when the chosen option can't be
      // chosen, and swaps Left and Right right to left, until Flutter's own
      // fixes do.
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (choice) {
          if (choice != null) onChanged?.call(choice);
        },
        child: RawRadioGroupTraversal<T>(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in options)
                ExpressiveGroupRadio<T>(
                  key: ObjectKey(option.value),
                  value: option.value,
                  enabled: onChanged != null && option.enabled,
                  control: (context, target, chosen) {
                    final enabled = onChanged != null && option.enabled;
                    // A press on the checked row still reports its value to
                    // the caller, whether it comes from a tap, Enter or
                    // Space.
                    final again = enabled && chosen
                        ? () => onChanged(option.value)
                        : null;
                    return CallbackShortcuts(
                      // Flutter's RadioGroup takes Space and reports only a
                      // new choice, so the checked row binds Space itself.
                      bindings: {
                        const SingleActivator(
                          LogicalKeyboardKey.space,
                          includeRepeats: false,
                        ): ?again,
                      },
                      child: ExpressiveRadioRow._inGroup(
                        focusTarget: target,
                        style: style,
                        contentPadding: contentPadding,
                        label: option.label,
                        supportingText: option.supportingText,
                        leading: option.leading,
                        selected: chosen,
                        enabled: enabled,
                        onPressed: enabled
                            ? again ?? () => onChanged(option.value)
                            : null,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<ExpressiveRadioOption<T>>('options', options))
      ..add(DiagnosticsProperty<T?>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Switch
// ---------------------------------------------------------------------------

/// A switch, which can be pressed or dragged. For one with a label use an
/// [ExpressiveSwitchRow].
///
/// ```dart
/// ExpressiveSwitch(value: alerts, onChanged: (v) => setState(() => alerts = v), checkedIcon: const Icon(ExpressiveSymbols.check))
/// ```
class ExpressiveSwitch extends StatefulWidget {
  /// A switch at [value].
  const ExpressiveSwitch({
    required this.value,
    this.onChanged,
    this.checkedIcon,
    this.uncheckedIcon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _markEnabled = true,
       _isMark = false;

  /// Only the switch, for a row that takes the press itself. It can't be
  /// pressed or focused. With [onChanged] a finger or a mouse can push its
  /// handle.
  const ExpressiveSwitch.mark({
    required this.value,
    this.onChanged,
    bool enabled = true,
    this.checkedIcon,
    this.uncheckedIcon,
    this.semanticLabel,
    this.style,
    super.key,
  }) : focusNode = null,
       autofocus = false,
       _markEnabled = enabled,
       _isMark = true;

  final bool _isMark;
  final bool _markEnabled;

  /// Its style, over [ExpressiveThemeData.switchTheme].
  ///
  /// Doesn't use `textStyle`, `iconColor`, `alignment`, `elevation`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it can be used, or for a [ExpressiveSwitch.mark] whether its row
  /// can.
  bool get enabled => _isMark ? _markEnabled : onChanged != null;

  /// An icon on the handle while it is on.
  final Widget? checkedIcon;

  /// An icon on the handle while it is off.
  final Widget? uncheckedIcon;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<ExpressiveSwitch> createState() => _ExpressiveSwitchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The sizes and the places of the handle.
abstract final class _Thumb {
  static const double width = ExpressiveSwitchTokens.trackWidth;
  static const double height = ExpressiveSwitchTokens.trackHeight;
  static const double outline = ExpressiveSwitchTokens.trackOutlineWidth;
  static const double diameter = ExpressiveSwitchTokens.selectedHandleWidth;
  static const double uncheckedDiameter =
      ExpressiveSwitchTokens.unselectedHandleWidth;
  static const double pressedDiameter =
      ExpressiveSwitchTokens.pressedHandleWidth;

  /// The space around the handle.
  static double get padding => (height - diameter) / 2;

  /// Where the handle is when it is on.
  static double get maxBound => (width - diameter) - padding;

  /// The size of the thumb.
  static double size({
    required bool pressed,
    required bool checked,
    required bool hasContent,
  }) {
    if (pressed) return pressedDiameter;
    return hasContent || checked ? diameter : uncheckedDiameter;
  }

  /// Where a handle of [size] is.
  static double offset({
    required bool pressed,
    required bool checked,
    required double size,
  }) {
    if (pressed) return checked ? maxBound - outline : outline;
    return checked ? maxBound : (height - size) / 2;
  }
}

class _ExpressiveSwitchState extends State<ExpressiveSwitch>
    with TickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();
  late final AnimationController _offset;
  late final AnimationController _size;
  bool _pressed = false;
  Set<WidgetState> _visualStates = {};
  double? _drag;

  bool get _interactive => widget.onChanged != null && widget.enabled;

  bool get _hasContent =>
      (widget.value ? widget.checkedIcon : widget.uncheckedIcon) != null;

  bool get _held => _pressed || _pointerDown || _drag != null;

  /// Whether a finger or a button is down on it.
  bool _pointerDown = false;

  void _pointer(bool down) {
    if (down == _pointerDown || !mounted) return;
    setState(() => _pointerDown = down);
    _retarget();
  }

  @override
  void initState() {
    super.initState();
    final size = _targetSize;
    _size = AnimationController.unbounded(vsync: this, value: size);
    _offset = AnimationController.unbounded(
      vsync: this,
      value: _targetOffset(size),
    );
    _states.addListener(_statesChanged);
  }

  double get _targetSize => _Thumb.size(
    pressed: _held,
    checked: widget.value,
    hasContent: _hasContent,
  );

  double _targetOffset(double size) =>
      _Thumb.offset(pressed: _held, checked: widget.value, size: size);

  /// Moves the handle to its place.
  void _retarget() {
    final size = _targetSize;
    final offset = _drag ?? _targetOffset(size);
    if (_held) {
      _size.value = size;
      _offset.value = offset;
      return;
    }
    // The scheme's stiffness, critically damped: Expressive's fast spatial
    // spring (0.6) carries the thumb about 9% past its end and back, which
    // reads as a jiggle on a part this small.
    final scheme = ExpressiveMotion.of(context)
        .spring(ExpressiveSwitchBehavior.thumbMotion);
    final critical = 2 * math.sqrt(scheme.stiffness * scheme.mass);
    final spring = scheme.damping >= critical
        ? scheme
        : SpringDescription(
            mass: scheme.mass,
            stiffness: scheme.stiffness,
            damping: critical,
          );
    if (_size.value != size) _size.springTo(size, spring);
    if (_offset.value != offset) _offset.springTo(offset, spring);
  }

  void _statesChanged() {
    final pressed = _states.value.contains(WidgetState.pressed);
    final visual = _states.value
        .where(
          (s) =>
              s == WidgetState.pressed ||
              s == WidgetState.hovered ||
              s == WidgetState.focused,
        )
        .toSet();
    if (!mounted || setEquals(visual, _visualStates)) return;
    setState(() {
      _pressed = pressed;
      _visualStates = visual;
    });
    _retarget();
  }

  @override
  void didUpdateWidget(ExpressiveSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive) {
      _pressed = false;
      _pointerDown = false;
      _drag = null;
    }
    _retarget();
  }

  @override
  void dispose() {
    _states
      ..removeListener(_statesChanged)
      ..dispose();
    _offset.dispose();
    _size.dispose();
    super.dispose();
  }

  void _toggle() => widget.onChanged?.call(!widget.value);

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  double get _low => _Thumb.outline;

  double get _high => _Thumb.maxBound - _Thumb.outline;

  void _dragStart(DragStartDetails _) {
    setState(() => _drag = widget.value ? _high : _low);
    _retarget();
  }

  void _dragUpdate(DragUpdateDetails details, double travel) {
    if (travel <= 0) return;
    final motion = details.delta.dx * (_high - _low) / travel;
    final delta = _rtl ? -motion : motion;
    setState(() => _drag = ((_drag ?? _low) + delta).clamp(_low, _high));
    _retarget();
  }

  void _dragEnd(DragEndDetails details) {
    final drag = _drag;
    if (drag == null) return;
    // A throw turns it too.
    final dx = details.velocity.pixelsPerSecond.dx;
    final speed = _rtl ? -dx : dx;
    final next = speed.abs() > 300 ? speed > 0 : drag > (_low + _high) / 2;
    setState(() => _drag = null);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    } else {
      _retarget();
    }
  }

  void _dragCancel() {
    setState(() => _drag = null);
    _retarget();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final checked = widget.value;
    // Enabled: [ExpressiveSwitch.enabled], and a handler unless a mark.
    final enabled =
        widget.enabled && (widget._isMark || widget.onChanged != null);
    final states = <WidgetState>{
      ..._visualStates,
      if (!enabled) WidgetState.disabled,
      if (checked) WidgetState.selected,
      if (_drag != null) WidgetState.dragged,
    };
    final style = t.switchTheme.layeredUnder(widget.style);
    Color disabled(ExpressiveColorRole role, double alpha) =>
        Color.alphaBlend(c.role(role).withValues(alpha: alpha), c.surface);
    // SwitchColors: thumb, track, border, icon by (enabled, checked).
    // Compose draws them as given: no colour animation.
    final Color thumb;
    Color track;
    Color border;
    Color icon;
    if (enabled) {
      thumb = c.role(
        checked
            ? ExpressiveSwitchTokens.selectedHandleColor
            : ExpressiveSwitchTokens.unselectedHandleColor,
      );
      track = c.role(
        checked
            ? ExpressiveSwitchTokens.selectedTrackColor
            : ExpressiveSwitchTokens.unselectedTrackColor,
      );
      border = checked
          ? _clear
          : c.role(ExpressiveSwitchTokens.unselectedFocusTrackOutlineColor);
      icon = c.role(
        checked
            ? ExpressiveSwitchTokens.selectedIconColor
            : ExpressiveSwitchTokens.unselectedIconColor,
      );
    } else if (checked) {
      thumb = disabled(
        ExpressiveSwitchTokens.disabledSelectedHandleColor,
        ExpressiveSwitchTokens.disabledSelectedHandleOpacity,
      );
      track = disabled(
        ExpressiveSwitchTokens.disabledSelectedTrackColor,
        ExpressiveSwitchTokens.disabledTrackOpacity,
      );
      border = _clear;
      icon = disabled(
        ExpressiveSwitchTokens.disabledSelectedIconColor,
        ExpressiveSwitchTokens.disabledSelectedIconOpacity,
      );
    } else {
      thumb = disabled(
        ExpressiveSwitchTokens.disabledUnselectedHandleColor,
        ExpressiveSwitchTokens.disabledUnselectedHandleOpacity,
      );
      track = disabled(
        ExpressiveSwitchTokens.disabledUnselectedTrackColor,
        ExpressiveSwitchTokens.disabledTrackOpacity,
      );
      border = disabled(
        ExpressiveSwitchTokens.disabledUnselectedTrackOutlineColor,
        ExpressiveSwitchTokens.disabledTrackOpacity,
      );
      icon = disabled(
        ExpressiveSwitchTokens.disabledUnselectedIconColor,
        ExpressiveSwitchTokens.disabledUnselectedIconOpacity,
      );
    }
    final glyph = checked ? widget.checkedIcon : widget.uncheckedIcon;
    track = style.backgroundColor?.resolve(states) ?? track;
    border =
        expressiveStyleOutline(
          style.outline,
          states,
          opacity: ExpressiveSwitchTokens.disabledTrackOpacity,
        ) ??
        border;
    icon = style.foregroundColor?.resolve(states) ?? icon;
    final side =
        expressiveStyleSide(
          style.side,
          states,
          opacity: ExpressiveSwitchTokens.disabledTrackOpacity,
        ) ??
        BorderSide(color: border, width: _Thumb.outline);
    // A style's outline, else its corners over the track's capsule.
    final corners = style.corners?.resolve(states);
    final customShape =
        style.outlineIn(t, states) ??
        (corners == null
            ? null
            : expressiveCornersOver(
                t,
                corners,
                t.shapes.of(ExpressiveSwitchTokens.trackShape),
              ));
    final trackShape =
        customShape ?? t.shapes.of(ExpressiveSwitchTokens.trackShape);
    final inset =
        customShape
            ?.copyWith(side: side)
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final minimum = style.minimumSize?.resolve(states) ?? Size.zero;
    final natural = Size(
      math.max(
        minimum.width,
        math.max(_Thumb.width, _Thumb.pressedDiameter + inset.horizontal + 16),
      ),
      math.max(
        minimum.height,
        math.max(_Thumb.height, _Thumb.pressedDiameter + inset.vertical),
      ),
    );
    // A style's own or most size sets the track; the thumb shrinks with a
    // track lower than Material's.
    final fixed = style.fixedSize?.resolve(states);
    final most = style.maximumSize?.resolve(states);
    final trackSize = fixed == null && most == null
        ? natural
        : expressiveStyleBounds(
            natural,
            minimum: style.minimumSize?.resolve(states),
            maximum: most,
            fixed: fixed,
          ).constrain(natural);
    final nativeThumb = t.shapes.of(ExpressiveSwitchTokens.handleShape);
    OutlinedBorder thumbShape(Rect rect) {
      if (customShape == null) return nativeThumb;
      final outer = customShape is ExpressiveContentBorder
          ? customShape.outline
          : customShape;
      final gap = math.max(0.0, (trackSize.height - rect.height) / 2);
      if (outer is RoundedRectangleBorder) {
        final radius = outer.borderRadius.resolve(Directionality.of(context));
        Radius inner(Radius r) =>
            Radius.elliptical(math.max(0, r.x - gap), math.max(0, r.y - gap));
        return RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: inner(radius.topLeft),
            topRight: inner(radius.topRight),
            bottomLeft: inner(radius.bottomLeft),
            bottomRight: inner(radius.bottomRight),
          ),
        );
      }
      return outer;
    }

    final rtl = _rtl;

    // Compose's ThumbNode measures and places the thumb in whole device
    // pixels, truncating its animated size and offset (`toInt()`), and
    // centres it vertically rounded (`Alignment.CenterStart`).
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Rect thumbRect(Size box) {
      final scale = math.min(1.0, box.height / _Thumb.height);
      final ownSize = _size.isAnimating ? _size.value : _targetSize;
      final baseOffset = _offset.isAnimating || _held
          ? _offset.value
          : _targetOffset(ownSize);
      final baseSize = ownSize * scale;
      final size = (baseSize * dpr).truncateToDouble();
      final nativeGap = (_Thumb.height - ownSize) / 2;
      final fraction =
          (baseOffset - nativeGap) / (_Thumb.width - _Thumb.height);
      final gap = (box.height - baseSize) / 2;
      final leading = math.max(gap, rtl ? inset.right : inset.left);
      final trailing = math.max(gap, rtl ? inset.left : inset.right);
      final travel = math.max(0.0, box.width - baseSize - leading - trailing);
      final start =
          (box == const Size(_Thumb.width, _Thumb.height) &&
                  leading == nativeGap &&
                  trailing == nativeGap
              ? baseOffset
              : leading + fraction * travel) *
          dpr;
      final pixelStart = start.truncateToDouble();
      final width = box.width * dpr;
      final left = rtl ? width - pixelStart - size : pixelStart;
      final top = ((box.height * dpr - size) / 2).roundToDouble();
      return Rect.fromLTWH(left / dpr, top / dpr, size / dpr, size / dpr);
    }

    final Widget visual = SizedBox(
      width: trackSize.width,
      height: trackSize.height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: track,
          shape: trackShape.copyWith(side: side),
        ),
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_offset, _size]),
          builder: (context, _) => CustomSingleChildLayout(
            delegate: _ThumbLayout(thumbRect),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: thumb,
                shape: thumbShape(thumbRect(trackSize)),
              ),
              child: glyph == null
                  ? const SizedBox.expand()
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ExpressiveSpacing.s4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size:
                                  style.iconSize?.resolve(states) ??
                                  ExpressiveSwitchTokens.selectedIconSize,
                              color: icon,
                            ),
                            child: glyph,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );

    // A stretching parent (a form's column) keeps the switch its own size,
    // at the start under its label: forced wide, the track, the thumb's
    // travel, its halo and the ring all took the parent's width. Inside the
    // semantics, so the switch's own node still says what it is.
    Widget own(Widget child) => Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    );
    // A finger or a mouse pushes the handle.
    Widget pushed(Widget child) => Listener(
      onPointerDown: _interactive ? (_) => _pointer(true) : null,
      onPointerUp: (_) => _pointer(false),
      onPointerCancel: (_) => _pointer(false),
      child: GestureDetector(
        excludeFromSemantics: true,
        onHorizontalDragStart: _interactive ? _dragStart : null,
        onHorizontalDragUpdate: _interactive
            ? (details) =>
                  _dragUpdate(details, trackSize.width - trackSize.height)
            : null,
        onHorizontalDragEnd: _interactive ? _dragEnd : null,
        onHorizontalDragCancel: _interactive ? _dragCancel : null,
        child: child,
      ),
    );
    if (widget._isMark) {
      return Semantics(
        toggled: checked,
        enabled: enabled,
        label: widget.semanticLabel,
        child: own(
          pushed(
            Padding(
              padding: style.padding?.resolve(states) ?? EdgeInsets.zero,
              child: visual,
            ),
          ),
        ),
      );
    }
    return MergeSemantics(
      child: Semantics(
        container: true,
        toggled: checked,
        enabled: enabled,
        label: widget.semanticLabel,
        child: own(
          pushed(
            // Press feedback is the pressable's ripple alone, over the thumb
            // (Compose's thumb carries its `indication` before its
            // `background`): `ripple(bounded = false, radius =
            // StateLayerSize / 2)` centred on the thumb while the toggleable
            // is the whole switch.
            ExpressivePressable(
              style: ExpressiveComponentThemeData(
                overlayColor: style.overlayColor,
              ),
              selected: checked,
              shapes: ExpressivePressShapes.all(trackShape),
              motion: ExpressiveSwitchBehavior.thumbMotion,
              color: _clear,
              contentColor: c.onSurface,
              bounded: false,
              rippleRadius: ExpressiveSwitchTokens.stateLayerSize / 2,
              rippleRect: thumbRect,
              role: ExpressivePressRole.none,
              // A click over the switch, the arrow while off, on every
              // platform, as material_ui's Switch (switch.dart's
              // WidgetStateMouseCursor.clickable); the ripple's own default
              // is the adaptive one, the arrow off the web.
              mouseCursor: WidgetStateMouseCursor.clickable,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              statesController: _states,
              onPressed: _interactive ? _toggle : null,
              child: Padding(
                padding: style.padding?.resolve(states) ?? EdgeInsets.zero,
                child: visual,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Places the handle.
class _ThumbLayout extends SingleChildLayoutDelegate {
  _ThumbLayout(this.rectOf);

  final Rect Function(Size box) rectOf;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(rectOf(constraints.biggest).size);

  @override
  Offset getPositionForChild(Size size, Size childSize) => rectOf(size).topLeft;

  @override
  bool shouldRelayout(_ThumbLayout oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// Labelled rows
// ---------------------------------------------------------------------------

/// A row with a control and its label.
class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.label,
    required this.control,
    required this.role,
    required this.selected,
    required this.enabled,
    required this.onPressed,
    this.supportingText,
    this.leading,
    this.controlLeads = true,
    this.contentPadding,
    this.controlInset = 0,
    this.style,
    required this.focusNode,
    required this.autofocus,
    this.focusTarget,
  });

  final Widget label;
  final Widget? supportingText;
  final Widget control;

  /// Something between the control and the label.
  final Widget? leading;

  /// What takes the focus for the row.
  final Widget? focusTarget;

  /// The space at the start and the end.
  final EdgeInsetsGeometry? contentPadding;

  /// The space between the edge of the control and what is seen of it.
  final double controlInset;
  final ExpressivePressRole role;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
  final bool controlLeads;
  final ExpressiveComponentThemeData? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final padding = contentPadding;
    if (padding == null) {
      return _row(
        context,
        ExpressiveListTokens.itemLeadingSpace,
        ExpressiveListTokens.itemTrailingSpace,
      );
    }
    final direction = Directionality.of(context);
    final p = padding.resolve(direction);
    final (padStart, padEnd) = direction == TextDirection.ltr
        ? (p.left, p.right)
        : (p.right, p.left);
    // The padding measures to the control's mark: the row and its highlight
    // keep to its own box, and the mark's own padding hangs past the space
    // the padding leaves it (none at zero: the mark on the edge).
    return _row(
      context,
      padStart - (controlLeads ? controlInset : 0.0),
      padEnd - (controlLeads ? 0.0 : controlInset),
    );
  }

  /// The row with the space [start] and [end].
  Widget _row(BuildContext context, double start, double end) {
    final t = context.expressiveTheme;
    final c = t.colors;
    // Disabled text: onSurface at the disabled content opacity.
    Color muted(Color color) => enabled
        ? color
        : c.onSurface.withValues(
            alpha: ExpressiveCheckboxTokens.unselectedDisabledContainerOpacity,
          );
    Widget headline(ExpressiveStyleScope scope) => expressiveTextChild(
      expressiveTextChild(label),
      style: t.type
          .of(ExpressiveTypeKey.bodyLarge)
          .merge(scope.style.textStyle?.resolve(scope.states))
          .copyWith(
            color:
                scope.style.foregroundColor?.resolve(scope.states) ??
                muted(c.onSurface),
          ),
    );
    // A one-line row's label by its capitals on the row's middle, as a
    // list row's one-line headline is.
    Widget text(ExpressiveStyleScope scope) => supportingText == null
        ? expressiveCapLabel(headline(scope))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              expressiveTextChild(
                expressiveTextChild(label),
                style: t.type
                    .of(ExpressiveTypeKey.bodyLarge)
                    .merge(scope.style.textStyle?.resolve(scope.states))
                    .copyWith(
                      color:
                          scope.style.foregroundColor?.resolve(scope.states) ??
                          muted(c.onSurface),
                    ),
              ),
              if (supportingText != null)
                expressiveTextChild(
                  expressiveTextChild(supportingText!),
                  style: t.type
                      .of(ExpressiveTypeKey.bodyMedium)
                      .merge(scope.style.textStyle?.resolve(scope.states))
                      .copyWith(
                        color:
                            scope.style.foregroundColor?.resolve(
                              scope.states,
                            ) ??
                            muted(c.onSurfaceVariant),
                      ),
                ),
            ],
          );
    final rows = role == ExpressivePressRole.radio
        ? t.listTileTheme
        : _notChosen(t.listTileTheme);
    // A theme's line round its list rows needs room inside. A row whose words
    // or control stand on its own edge lies bare in a column and has none.
    final bare = contentPadding != null && (start <= 0 || end <= 0);
    final hung = start >= 0 && end >= 0
        ? control
        : ExpressiveReach(
            start: controlLeads ? math.max(0, -start) : 0,
            end: controlLeads ? 0 : math.max(0, -end),
            child: control,
          );
    return ExpressivePressable(
      focusNode: focusNode,
      autofocus: autofocus,
      focusTarget: focusTarget,
      style: style,
      // A radio's row is chosen among others, as a list's row is. A row whose
      // checkbox or switch is on is not: the list's colours for what is chosen
      // are not for it.
      componentStyle: bare && rows.side != null
          ? rows.copyWith(side: const WidgetStatePropertyAll(BorderSide.none))
          : rows,
      // ListItemShapes.shapeForInteraction, as ExpressiveListTile: no
      // selected shape (a checked control is not a selected item).
      shapes: expressiveListItemPressShapes(t.shapes),
      motion: ExpressiveListItemBehavior.shapeMotion,
      // A list item's ring, inside the row (ExpressiveListTile).
      focusInward: true,
      color: _clear,
      contentColor: c.onSurface,
      role: role,
      selected: selected,
      onPressed: enabled ? onPressed : null,
      child: Builder(
        builder: (context) {
          final scope = ExpressiveStyleScope.maybeOf(context)!;
          // A row with supporting text is a two-line list item: 72dp, with
          // the list's 10dp above and below its words, so larger text
          // grows the row with room round it, not packed into the 56.
          final twoLine = supportingText != null;
          return ExpressiveStyledContent(
            minimumSize: Size(
              0,
              twoLine
                  ? ExpressiveListTokens.itemTwoLineContainerHeight
                  : ExpressiveListTokens.itemOneLineContainerHeight,
            ),
            padding: EdgeInsetsDirectional.only(
              start: math.max(0, start),
              end: math.max(0, end),
              top: twoLine ? ExpressiveListTokens.itemTopSpace : 0,
              bottom: twoLine ? ExpressiveListTokens.itemBottomSpace : 0,
            ),
            center: false,
            keylineSides: true,
            child: Row(
              spacing: ExpressiveSpacing.s16,
              children: [
                if (controlLeads) hung,
                if (leading case final leading?)
                  ExcludeSemantics(child: leading),
                Expanded(child: text(scope)),
                if (!controlLeads) hung,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The [theme] for a row that is on, without its style for
/// [WidgetState.selected].
ExpressiveComponentThemeData _notChosen(ExpressiveComponentThemeData theme) {
  if (theme.isEmpty) return theme;
  WidgetStateProperty<T?>? rest<T>(WidgetStateProperty<T?>? slot) =>
      slot == null
      ? null
      : WidgetStateProperty.resolveWith(
          (states) => slot.resolve(states.difference({WidgetState.selected})),
        );
  return theme.copyWith(
    backgroundColor: rest(theme.backgroundColor),
    foregroundColor: rest(theme.foregroundColor),
    outline: rest(theme.outline),
    overlayColor: rest(theme.overlayColor),
    side: rest(theme.side),
    shape: rest(theme.shape),
    corners: rest(theme.corners),
    textStyle: rest(theme.textStyle),
    iconSize: rest(theme.iconSize),
    iconColor: rest(theme.iconColor),
    borderRadius: rest(theme.borderRadius),
    elevation: rest(theme.elevation),
    shadows: rest(theme.shadows),
  );
}

/// A checkbox with a label. The whole row can be pressed.
///
/// ```dart
/// ExpressiveCheckboxRow(label: const Text('Email me receipts'), value: receipts, onChanged: (v) => setState(() => receipts = v))
/// ```
class ExpressiveCheckboxRow extends StatelessWidget {
  /// A checkbox with [label].
  const ExpressiveCheckboxRow({
    required this.label,
    required this.value,
    this.onChanged,
    this.supportingText,
    this.tristate = false,
    this.enabled = true,
    this.isError = false,
    this.contentPadding,
    this.style,
    super.key,
    this.focusNode,
    this.autofocus = false,
  });

  /// The style of the row, over [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`. For the box use
  /// [ExpressiveThemeData.checkboxTheme].
  final ExpressiveComponentThemeData? style;

  /// The space at the start and the end; when null, that of a list.
  ///
  /// Use [EdgeInsets.zero] in a column that has its own space.
  final EdgeInsetsGeometry? contentPadding;

  /// The label.
  final Widget label;

  /// A text below the label.
  final Widget? supportingText;

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether [value] can be null.
  final bool tristate;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it shows an error.
  final bool isError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => _ControlRow(
    focusNode: focusNode,
    autofocus: autofocus,
    style: style,
    label: label,
    supportingText: supportingText,
    role: ExpressivePressRole.checkbox,
    selected: value == true,
    enabled: enabled && onChanged != null,
    contentPadding: contentPadding,
    controlInset: context.expressiveTheme.density
        .padding(const EdgeInsets.all(ExpressiveCheckboxBehavior.boxPadding))
        .left,
    onPressed: onChanged == null ? null : () => onChanged!(value != true),
    control: ExpressiveCheckbox.mark(
      value: value,
      tristate: tristate,
      enabled: enabled && onChanged != null,
      isError: isError,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<Widget>(
          'supportingText',
          supportingText,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool?>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A radio button with a label. The whole row can be pressed.
///
/// For several of them use an [ExpressiveRadioGroup].
///
/// ```dart
/// ExpressiveRadioRow(label: const Text('Monthly'), selected: plan == 'monthly', onPressed: () => setState(() => plan = 'monthly'))
/// ```
class ExpressiveRadioRow extends StatelessWidget {
  /// A radio button with [label], on when [selected].
  const ExpressiveRadioRow({
    required this.label,
    required this.selected,
    this.onPressed,
    this.supportingText,
    this.leading,
    this.enabled = true,
    this.contentPadding,
    this.style,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _focusTarget = null;

  // A row of an [ExpressiveRadioGroup]: [focusTarget], the group's radio,
  // takes the focus over the row.
  const ExpressiveRadioRow._inGroup({
    required this.label,
    required this.selected,
    required Widget this._focusTarget,
    this.onPressed,
    this.supportingText,
    this.leading,
    this.enabled = true,
    this.contentPadding,
    this.style,
  }) : focusNode = null,
       autofocus = false;

  final Widget? _focusTarget;

  /// The style of the row, over [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`. For the radio button use
  /// [ExpressiveThemeData.radioRowTheme].
  final ExpressiveComponentThemeData? style;

  /// The space at the start and the end; when null, that of a list.
  ///
  /// Use [EdgeInsets.zero] in a column that has its own space.
  final EdgeInsetsGeometry? contentPadding;

  /// The label.
  final Widget label;

  /// A text below the label.
  final Widget? supportingText;

  /// Whether it is selected.
  final bool selected;

  /// Something between the radio button and the label, such as a sample of a
  /// colour. A screen reader doesn't read it.
  final Widget? leading;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => _ControlRow(
    focusNode: focusNode,
    autofocus: autofocus,
    focusTarget: _focusTarget,
    style: style,
    label: label,
    supportingText: supportingText,
    leading: leading,
    role: ExpressivePressRole.radio,
    selected: selected,
    enabled: enabled && onPressed != null,
    contentPadding: contentPadding,
    controlInset: context.expressiveTheme.density
        .padding(const EdgeInsets.all(ExpressiveRadioButtonBehavior.padding))
        .left,
    onPressed: onPressed,
    control: ExpressiveRadio.mark(
      style: context.expressiveTheme.radioRowTheme,
      selected: selected,
      enabled: enabled && onPressed != null,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<Widget>(
          'supportingText',
          supportingText,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A label with a switch at its end, for a setting. The whole row can be
/// pressed.
///
/// ```dart
/// ExpressiveSwitchRow(label: const Text('Wi-Fi calling'), value: calling, onChanged: (v) => setState(() => calling = v))
/// ```
class ExpressiveSwitchRow extends StatelessWidget {
  /// A switch with [label].
  const ExpressiveSwitchRow({
    required this.label,
    required this.value,
    this.onChanged,
    this.supportingText,
    this.enabled = true,
    this.checkedIcon,
    this.uncheckedIcon,
    this.contentPadding,
    this.style,
    super.key,
    this.focusNode,
    this.autofocus = false,
  });

  /// The style of the row, over [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`. For the switch use
  /// [ExpressiveThemeData.switchTheme].
  final ExpressiveComponentThemeData? style;

  /// The space at the start and the end; when null, that of a list.
  ///
  /// Use [EdgeInsets.zero] in a column that has its own space.
  final EdgeInsetsGeometry? contentPadding;

  /// The label.
  final Widget label;

  /// A text below the label.
  final Widget? supportingText;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// An icon on the handle while it is on.
  final Widget? checkedIcon;

  /// An icon on the handle while it is off.
  final Widget? uncheckedIcon;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: _ControlRow(
        focusNode: focusNode,
        autofocus: autofocus,
        style: style,
        label: label,
        supportingText: supportingText,
        role: ExpressivePressRole.none,
        selected: value,
        enabled: enabled && onChanged != null,
        controlLeads: false,
        contentPadding: contentPadding,
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        control: ExpressiveSwitch.mark(
          value: value,
          onChanged: onChanged,
          enabled: enabled && onChanged != null,
          checkedIcon: checkedIcon,
          uncheckedIcon: uncheckedIcon,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<Widget>(
          'supportingText',
          supportingText,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// How much the border of a disabled checkbox fades.
const double _boxFade =
    ExpressiveCheckboxTokens.unselectedDisabledContainerOpacity;

/// How much the border of a disabled radio button fades.
const double _ringFade =
    ExpressiveRadioButtonTokens.disabledUnselectedIconOpacity;
