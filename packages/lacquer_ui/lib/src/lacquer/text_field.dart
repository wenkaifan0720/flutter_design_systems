/// The text field, the select, and what fields are made of.
library;

import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'border.dart';
import 'corners.dart';
import 'entry_well.dart';
import 'text_field_frame.dart';
import 'keep_in_view.dart';
import 'menu_frame.dart';
import 'paint.dart';
import 'spring_value.dart';
import 'type_ahead.dart';
import 'ornaments.dart';
import 'parts/field_rows.dart';
import 'plate.dart';
import 'theme.dart';

/// The label above a field. Art Deco's fields already have one.
///
/// ```dart
/// const LacquerFieldLabel(Text('Title'))
/// ```
class LacquerFieldLabel extends StatelessWidget {
  /// A label with [child].
  const LacquerFieldLabel(
    this.child, {
    super.key,
    this.enabled = true,
    this.error = false,
    this.style,
  });

  /// The label. A [Text] is written in capitals.
  final Widget child;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the field has an error.
  final bool error;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf(
      [style],
      {if (!enabled) WidgetState.disabled, if (error) WidgetState.error},
    );
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: LacquerSpacing.small),
      child: lacquerText(
        child,
        caps: true,
        style: theme.textTheme.label
            .copyWith(
              color:
                  look.foregroundColor ??
                  (!enabled
                      ? c.textDisabled
                      : error
                      ? c.danger
                      : c.textMuted),
            )
            .merge(look.textStyle),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A label, a help text and an error text for a control that has none, such as
/// a slider or one of your own.
///
/// With an [errorText], the control in it has the colour of errors too.
///
/// ```dart
/// LacquerField(labelText: 'Shelf', child: picker)
/// ```
class LacquerField extends StatelessWidget {
  /// [child] with a label, a help text and an error text.
  const LacquerField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.style,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]. With one the field has an error.
  final Widget? error;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control, so that a press on the label gives it the
  /// focus.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label, the control and the help text as
  /// one; when null, the control decides.
  final bool? mergeSemantics;

  /// Its style. The theme has none for it.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius` and
  /// `corners`. Also uses `iconColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    // A widget's words, when it is a Text; an error widget with no words
    // still marks the field wrong.
    final wrong =
        errorText ?? (error == null ? null : lacquerTextOf(error) ?? '');
    return RawInputDecorator(
      labelText: labelText ?? lacquerTextOf(label),
      helperText: helperText ?? lacquerTextOf(helper),
      errorText: wrong == '' ? null : wrong,
      isError: wrong == '',
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: mergeSemantics,
      builder: (context, parts) {
        final theme = LacquerTheme.of(context);
        final c = theme.colors;
        final secondary = theme.textTheme.secondary;
        final line = (secondary.fontSize ?? 14) * (secondary.height ?? 1);
        final words = parts.labelText;
        final shown =
            label ??
            (words == null ? null : Text(parts.required ? '$words *' : words));
        final said = error ?? parts.error;
        final help = helper ?? parts.helper;
        final look = RawStyleOf([style], const {});
        // The room between the control and the words under it.
        final under =
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(top: LacquerSpacing.small);
        return lacquerSized(
          look,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (shown != null)
                // A screen reader hears the label with the control. Under the
                // exclusion the annotation adds nothing it hears; it marks the
                // words as naming a control that is off, as the control's own
                // semantics say, for a check that reads them on screen.
                ExcludeSemantics(
                  child: Semantics(
                    enabled: parts.enabled ? null : false,
                    child: LacquerFieldLabel(
                      label != null && parts.required
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: lacquerCaps(shown)),
                                const Text(' *'),
                              ],
                            )
                          : shown,
                      enabled: parts.enabled,
                      error: said != null || parts.isError,
                      style: style,
                    ),
                  ),
                ),
              parts.control,
              if (said != null)
                Padding(
                  padding: under,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: line,
                        child: Center(
                          child: lacquerGlyph(
                            context,
                            LacquerGlyph.invalid,
                            size: look.iconSize ?? 15,
                            color:
                                RawStyleOf(
                                  [style],
                                  {WidgetState.error},
                                ).iconColor ??
                                c.danger,
                          ),
                        ),
                      ),
                      const SizedBox(width: LacquerSpacing.small),
                      Expanded(
                        child: DefaultTextStyle(
                          style: secondary.copyWith(color: c.danger),
                          child: said,
                        ),
                      ),
                    ],
                  ),
                )
              else if (help != null && !parts.isError)
                Padding(
                  padding: under,
                  child: DefaultTextStyle(style: secondary, child: help),
                ),
            ],
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// The box that fields and selects are drawn in.
class LacquerWell extends StatelessWidget {
  /// A box round [child].
  const LacquerWell({
    super.key,
    required this.child,
    this.focus = 0,
    this.hover = 0,
    this.error = false,
    this.enabled = true,
    this.fill,
    this.minHeight = 48,
    this.corners,
    this.shape,
    this.borderRadius,
    this.side,
  });

  /// The content.
  final Widget child;

  /// How much of the focus shows, from 0 to 1.
  final double focus;

  /// How much of the pointer over it shows, from 0 to 1.
  final double hover;

  /// Whether it has a red mark at its end.
  final bool error;

  /// Whether it can be used.
  final bool enabled;

  /// The background colour; null uses the theme's.
  final Color? fill;

  /// The least height.
  final double minHeight;

  /// The step for each corner.
  final RawCorners? corners;

  /// The outline, in place of [borderRadius] and [corners]. The trim is only
  /// drawn on a rectangle with round corners.
  final OutlinedBorder? shape;

  /// The radius of each corner, in place of [corners].
  final BorderRadiusGeometry? borderRadius;

  /// The border; null uses the theme's. One without a width draws none.
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final outline = lacquerShape(
      theme,
      RawCorner.small,
      corners: corners,
      shape: shape,
      borderRadius: borderRadius,
    );
    final given = side;
    final bare =
        given != null && (given.style == BorderStyle.none || given.width <= 0);
    final rectLike = switch (outline) {
      RoundedRectangleBorder() || StadiumBorder() => true,
      final RawCornerBorder b =>
        b.style == RawCornerStyle.round && b.styles == null,
      _ => false,
    };
    return CustomPaint(
      painter: _WellPainter(
        shape: outline,
        fill: fill ?? (enabled ? c.sunk : c.disabled),
        rim: bare
            ? const Color(0x00000000)
            : given?.color ??
                  (enabled
                      ? c.lineStrong
                      : Color.lerp(c.background, c.text, 0.14)!),
        rimWidth: bare ? 0 : given?.width ?? theme.stroke,
        lift: c.text.withValues(alpha: 0.05 * hover),
        wash: c.focusOverlay,
        focus: focus,
        stroke: theme.stroke,
        direction: dir,
        floor: theme.shapeScheme.corners.small,
        trim: rectLike ? theme.trim : LacquerTrim.none,
        pins: enabled ? c.metal : Color.lerp(c.background, c.text, 0.22)!,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Row(
          children: [
            Expanded(child: child),
            if (error && enabled)
              const Padding(
                padding: EdgeInsetsDirectional.only(end: 12),
                child: LacquerSeal(),
              ),
          ],
        ),
      ),
    );
  }
}

class _WellPainter extends CustomPainter {
  const _WellPainter({
    required this.shape,
    required this.fill,
    required this.rim,
    required this.rimWidth,
    required this.lift,
    required this.wash,
    required this.focus,
    required this.stroke,
    required this.direction,
    required this.floor,
    required this.trim,
    required this.pins,
  });

  final LacquerTrim trim;
  final Color pins;
  final ShapeBorder shape;
  final Color fill;
  final Color rim;
  final double rimWidth;
  final Color lift;
  final Color wash;
  final double focus;
  final double stroke;
  final TextDirection direction;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (rim.a > 0) {
      canvas.drawPath(
        shape.getOuterPath(rect, textDirection: direction),
        Paint()..color = rim,
      );
    }
    // The well inside its rim, concentric (the rim as wide round a corner
    // as along a side), its corner never sharper than the field's own.
    final s = shape;
    final round = RawCornerBorder.maybeFrom(s);
    final inner = round != null
        ? round
              .inset(EdgeInsets.all(rimWidth), floor: floor)
              .getOuterPath(rect.deflate(rimWidth), textDirection: direction)
        : s is OutlinedBorder
        ? s
              .copyWith(side: BorderSide(width: rimWidth))
              .getInnerPath(rect, textDirection: direction)
        : s.getOuterPath(rect.deflate(rimWidth), textDirection: direction);
    final radius = lacquerCornerRadii(
      shape,
      rect,
      direction: direction,
    ).topLeft.x;
    canvas.drawPath(inner, Paint()..color = fill);
    if (lift.a > 0) canvas.drawPath(inner, Paint()..color = lift);
    canvas.save();
    canvas.clipPath(inner);
    lacquerPaintOverlay(
      canvas,
      rect.deflate(rimWidth),
      LacquerOverlayShape.band,
      wash,
      focus,
      direction: direction,
      radius: math.max(0, radius - rimWidth),
    );
    canvas.restore();
    lacquerPaintTrim(
      canvas,
      rect,
      trim,
      pins,
      shape: LacquerTrimShape.brackets,
      outline: shape,
      direction: direction,
      stroke: stroke,
    );
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.shape != shape ||
      old.fill != fill ||
      old.rim != rim ||
      old.rimWidth != rimWidth ||
      old.lift != lift ||
      old.wash != wash ||
      old.focus != focus ||
      old.stroke != stroke ||
      old.trim != trim ||
      old.pins != pins ||
      old.floor != floor ||
      old.direction != direction;
}

/// A text field with a label above and a help or error text below. In a
/// `RawForm`, give it a [validator].
///
/// ```dart
/// LacquerTextField(labelText: 'Author', controller: author)
/// ```
class LacquerTextField extends StatefulWidget {
  /// A text field.
  const LacquerTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.maxLines = 1,
    this.minLines,
    this.suggestion,
    this.leading,
    this.trailing,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]. With one the field has an error.
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] checks the text by itself, in a form.
  final AutovalidateMode? autovalidateMode;

  /// The most lines before it scrolls; null has no limit.
  final int? maxLines;

  /// The least number of lines it is high.
  final int? minLines;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret. Tab takes all of it, Alt (Ctrl on
  /// Windows) with the arrow key one word, and Escape hides it. A phone shows a
  /// button.
  final String? suggestion;

  /// Something at the start, such as an icon.
  final Widget? leading;

  /// Something at the end, such as an icon or a button.
  final Widget? trailing;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  State<LacquerTextField> createState() => _LacquerTextFieldState();
}

class _LacquerTextFieldState extends State<LacquerTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'LacquerTextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) =>
          _field(context, widget.errorText ?? state.errorText, (value) {
            state.didChange(value);
            widget.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    // The label and the help are drawn in the entry's text field, round its
    // well: a tap or a long press anywhere on the field reaches the text
    // field, as on Flutter's text field's decoration.
    return LacquerTextFieldFrame(
      focusNode: _focus,
      frame: (well) => LacquerField(
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: errorText,
        label: widget.label,
        helper: widget.helper,
        error: errorText == null ? widget.error : null,
        enabled: widget.enabled,
        focusNode: _focus,
        child: well,
      ),
      child: LacquerEntryWell(
        controller: _controller,
        focusNode: _focus,
        style: widget.style,
        error:
            errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context),
        hintText: widget.hintText,
        hint: widget.hint,
        semanticLabel:
            widget.semanticLabel ??
            widget.labelText ??
            lacquerTextOf(widget.label),
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        obscureText: widget.obscureText,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        suggestion: widget.suggestion,
        leading: widget.leading,
        trailing: widget.trailing,
      ),
    );
  }
}

/// An option of a [LacquerSelect].
///
/// ```dart
/// const LacquerSelectItem(value: 'fiction', label: Text('Fiction'))
/// ```
@immutable
class LacquerSelectItem<T> {
  /// The option [value], labelled [label].
  const LacquerSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final Widget label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list of options, to choose one of them.
///
/// ```dart
/// LacquerSelect<String>(labelText: 'Shelf', value: shelf, items: shelves, onChanged: setShelf)
/// ```
class LacquerSelect<T> extends StatefulWidget {
  /// A select with [items] and [value] chosen.
  const LacquerSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.focusNode,
    this.style,
  });

  /// The options, in order.
  final List<LacquerSelectItem<T>> items;

  /// The value of the chosen option; null when there is none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]. With one the select has an error.
  final Widget? error;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LacquerThemeData.selectStyle]. `foregroundColor` is for
  /// the chosen option.
  final LacquerStyle? style;

  @override
  State<LacquerSelect<T>> createState() => _LacquerSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length));
  }
}

class _LacquerSelectState<T> extends State<LacquerSelect<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'LacquerSelect'));

  bool _byPointer = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final chosen = widget.items
        .where((i) => i.value == widget.value)
        .firstOrNull;
    final look = RawStyleOf([widget.style, theme.selectStyle], const {});
    // The well's height: a control's, taller as its words grow, or the style's
    // size.
    final height = lacquerConstraints(
      look,
      minHeight: lacquerGrownHeight(context, theme.metrics.controlHeight),
    ).minHeight;
    // Its own error, or the error of a field round it.
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);

    Widget well(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return Listener(
        onPointerDown: (_) => _byPointer = true,
        child: RawButton(
          onPressed: anchor == null
              ? null
              : () {
                  if (anchor.isOpen || _focus.hasPrimaryFocus) {
                    anchor.toggle();
                    return;
                  }
                  _focus.requestFocus();
                  scheduleMicrotask(anchor.open);
                },
          onKeyEvent: anchor == null
              ? null
              : (node, event) {
                  if (event is KeyDownEvent) _byPointer = false;
                  final arrow =
                      event.logicalKey == LogicalKeyboardKey.arrowDown ||
                      event.logicalKey == LogicalKeyboardKey.arrowUp;
                  if (event is! KeyDownEvent || !arrow || anchor.isOpen) {
                    return KeyEventResult.ignored;
                  }
                  anchor.open();
                  return KeyEventResult.handled;
                },
          focusNode: _focus,
          expanded: anchor?.isOpen,
          semanticLabel: widget.semanticLabel,
          semanticValue: lacquerTextOf(chosen?.label),
          excludeSemantics: true,
          isError: wrong,
          builder: (context, states, _) {
            final focus = states.contains(WidgetState.focused) || open;
            // Held, it shows the brass wash a pointer brings, as a button
            // does on a touch screen.
            final hover =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed);
            final now = look.at({...states, if (wrong) WidgetState.error});
            final words = chosen != null && now.foregroundColor != null
                ? now.foregroundColor
                : !enabled
                ? c.textDisabled
                : chosen == null
                ? c.textMuted
                : c.text;
            return RawTapTargetPadding(
              child: LacquerSpringValue(
                value: focus ? 1 : 0,
                spring: LacquerMotion.of(context).focusSpring,
                spatial: false,
                builder: (context, f, _) => LacquerSpringValue(
                  value: hover && !focus ? 1 : 0,
                  spring: LacquerMotion.of(context).hoverSpring,
                  spatial: false,
                  builder: (context, h, _) => lacquerSized(
                    look,
                    LacquerWell(
                      focus: f,
                      hover: h,
                      error: wrong,
                      enabled: enabled,
                      fill: now.backgroundColor,
                      minHeight: height,
                      corners: look.corners,
                      shape: look.shape,
                      borderRadius: look.borderRadius,
                      side: lacquerStateSide(now, theme),
                      child: Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            EdgeInsetsDirectional.only(
                              start: 14 + theme.density.paddingDelta / 2,
                              end: 12,
                            ),
                        child: Row(
                          children: [
                            Expanded(
                              child: RawCapCenter(
                                capHeightFactor: lacquerCapHeightFactor,
                                child: lacquerText(
                                  chosen?.label ??
                                      widget.hint ??
                                      Text(widget.hintText ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.body
                                      .copyWith(color: words)
                                      .merge(look.textStyle),
                                ),
                              ),
                            ),
                            const SizedBox(width: LacquerSpacing.small),
                            LacquerListArrow(
                              open: open,
                              child: lacquerGlyph(
                                context,
                                RawGlyph.dropdown,
                                size: look.iconSize ?? 18,
                                color: enabled ? c.textMuted : c.textDisabled,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    final Widget box = !enabled
        ? well(null)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
              stiffness: LacquerMotion.of(context).panelSpring.stiffness,
            ),
            arrowKeyNavigation: true,
            semanticLabel:
                widget.semanticLabel ??
                widget.labelText ??
                lacquerTextOf(widget.label),
            placement: const RawPopoverPlacement(
              gap: LacquerSpacing.tight + 2,
              margin: LacquerSpacing.small,
            ),
            anchorBuilder: (context, anchor) => well(anchor),
            overlayBuilder: (context, info) => LacquerMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: _SelectList<T>(
                items: widget.items,
                value: widget.value,
                lightChosen: !_byPointer,
                maxHeight: info.maxSize.height,
                onChosen: (v) {
                  info.close();
                  widget.onChanged!(v);
                },
              ),
            ),
          );
    return LacquerField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: enabled,
      focusNode: _focus,
      child: box,
    );
  }
}

/// The arrow of a field that opens a list. It points up while the list is
/// [open].
class LacquerListArrow extends StatelessWidget {
  /// An arrow that shows [child], which points down.
  const LacquerListArrow({super.key, required this.open, required this.child});

  /// Whether the list is open.
  final bool open;

  /// The icon, which points down.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: open ? .5 : 0,
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    child: child,
  );
}

/// Shows an open menu with [animation], for a menu of your own.
///
/// ```dart
/// LacquerMenuReveal(animation: info.animation, child: menu)
/// ```
class LacquerMenuReveal extends StatelessWidget {
  /// [child], shown with [animation].
  const LacquerMenuReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// From 0, closed, to 1, open.
  final Animation<double> animation;

  /// Whether the menu opens below its button.
  final bool below;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * (below ? -6 : 6)),
          child: child,
        ),
      );
    },
  );
}

/// The panel of a menu.
///
/// ```dart
/// LacquerMenuPanel(child: Column(children: rows))
/// ```
class LacquerMenuPanel extends StatelessWidget {
  /// A panel with [child].
  const LacquerMenuPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.style,
    this.menu = true,
  });

  /// The rows.
  final Widget child;

  /// The largest height, from which on the rows scroll; null has no limit.
  final double? maxHeight;

  /// Its style, over [LacquerThemeData.menuStyle].
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `iconSize`. Also uses
  /// `depth` and `shadows`.
  final LacquerStyle? style;

  /// Whether it has the style of menus; false for a popover or a hover card.
  final bool menu;

  @override
  Widget build(BuildContext context) => lacquerMenuFrame(
    context,
    style: style,
    menu: menu,
    inside: (padding) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
      child: SingleChildScrollView(padding: padding, child: child),
    ),
  );
}

/// A row of a menu.
///
/// ```dart
/// const LacquerMenuRow(label: Text('Fiction'), chosen: true)
/// ```
class LacquerMenuRow extends StatelessWidget {
  /// A row with [label].
  const LacquerMenuRow({
    super.key,
    required this.label,
    this.chosen = false,
    this.highlighted = false,
    this.hovered = false,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Whether it has a check mark.
  final bool chosen;

  /// Whether it is the row that Enter chooses.
  final bool highlighted;

  /// Whether the pointer is over it while another row is [highlighted].
  final bool hovered;

  /// Whether it can be chosen.
  final bool enabled;

  /// An icon before the label.
  final Widget? leading;

  /// Something at the end, such as the keyboard shortcut.
  final Widget? trailing;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  /// Its style, over [LacquerThemeData.menuStyle].
  ///
  /// Doesn't use `backgroundColor`. Also uses `iconColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.menuStyle],
      {
        if (!enabled) WidgetState.disabled,
        if (highlighted) WidgetState.focused,
        if (hovered) WidgetState.hovered,
        if (chosen) WidgetState.selected,
      },
    );
    final words =
        layered.foregroundColor ??
        (!enabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.danger
            : c.text);
    final side = lacquerStateSide(layered, theme);
    // The lit row's polish: Lacquer's, or in the style's outline and side.
    final outline =
        layered.shape != null ||
            layered.borderRadius != null ||
            layered.corners != null ||
            side != null
        ? lacquerShape(
            theme,
            RawCorner.small,
            styleSide: side,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          )
        : null;
    return lacquerTarget(
      layered,
      ConstrainedBox(
        constraints: lacquerConstraints(layered, minHeight: 44),
        child: LacquerSpringValue(
          value: highlighted && enabled ? 1 : 0,
          spring: LacquerMotion.of(context).hoverSpring,
          spatial: false,
          // The lit row (the keyboard's, or in a menu the pointer's) takes a
          // faint polish and the brass end lines inside its ends, never red; a
          // hovered row takes the polish alone.
          builder: (context, t, child) => CustomPaint(
            foregroundPainter: _MenuRowLines(c.accent, t),
            child: LacquerSpringValue(
              value: (highlighted || hovered) && enabled ? 1 : 0,
              spring: LacquerMotion.of(context).hoverSpring,
              spatial: false,
              builder: (context, polish, child) => DecoratedBox(
                decoration: outline == null
                    ? BoxDecoration(
                        color: c.text.withValues(alpha: 0.08 * polish),
                        borderRadius: BorderRadius.circular(
                          math.max(0, theme.shapeScheme.corners.small - 2),
                        ),
                      )
                    : ShapeDecoration(
                        color: c.text.withValues(alpha: 0.08 * polish),
                        shape: outline,
                      ),
                child: child,
              ),
              child: child,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                EdgeInsets.symmetric(
                  horizontal: LacquerFieldRows.insetOf(context, menu: 10),
                  vertical: 8,
                ),
            child: Row(
              children: [
                if (leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 18,
                      color: layered.iconColor ?? words,
                    ),
                    child: leading!,
                  ),
                  const SizedBox(width: LacquerSpacing.medium),
                ],
                Expanded(
                  child: lacquerText(
                    label,
                    style: theme.textTheme.body
                        .copyWith(
                          color: words,
                          fontWeight: chosen
                              ? FontWeight.w500
                              : FontWeight.w400,
                        )
                        .merge(layered.textStyle),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: LacquerSpacing.regular),
                  DefaultTextStyle(
                    style: theme.textTheme.secondary.copyWith(
                      color: enabled ? c.textMuted : c.textDisabled,
                    ),
                    child: trailing!,
                  ),
                ],
                if (chosen) ...[
                  const SizedBox(width: LacquerSpacing.medium),
                  lacquerGlyph(
                    context,
                    RawGlyph.check,
                    size: layered.iconSize ?? 18,
                    color: c.accent,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRowLines extends CustomPainter {
  const _MenuRowLines(this.color, this.t);

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintEndLines(canvas, Offset.zero & size, color, t, inset: 4);

  @override
  bool shouldRepaint(_MenuRowLines old) => old.color != color || old.t != t;
}

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.lightChosen,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<LacquerSelectItem<T>> items;
  final T? value;
  final bool lightChosen;
  final double maxHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items)
      FocusNode(debugLabel: lacquerTextOf(item.label)),
  ];

  late final int _first = () {
    final items = widget.items;
    final at = items.indexWhere((i) => i.enabled && i.value == widget.value);
    return at >= 0 ? at : items.indexWhere((i) => i.enabled);
  }();

  late int? _lit = widget.lightChosen && _first >= 0 ? _first : null;

  late bool _quiet = _first >= 0;

  @override
  void initState() {
    super.initState();
    lacquerKeepInView(_nodes);
    for (final (i, node) in _nodes.indexed) {
      node.addListener(() {
        if (!node.hasPrimaryFocus) return;
        if (_quiet) {
          _quiet = false;
          if (i == _first) return;
        }
        if (_lit != i) setState(() => _lit = i);
      });
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return LacquerMenuPanel(
      maxHeight: widget.maxHeight,
      child: LacquerTypeAhead(
        labels: [for (final item in items) lacquerTextOf(item.label) ?? ''],
        nodes: [
          for (final (i, item) in items.indexed)
            item.enabled ? _nodes[i] : null,
        ],
        child: LacquerFieldRows(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed)
                MouseRegion(
                  onEnter: item.enabled
                      ? (_) {
                          if (_lit != i) setState(() => _lit = i);
                          _nodes[i].requestFocus();
                        }
                      : null,
                  child: RawButton(
                    onPressed: item.enabled
                        ? () => widget.onChosen(item.value)
                        : null,
                    focusNode: _nodes[i],
                    autofocus: i == _first,
                    selected: item.value == widget.value,
                    semanticSelected: item.value == widget.value,
                    semanticLabel: lacquerTextOf(item.label),
                    excludeSemantics: lacquerTextOf(item.label) != null,
                    builder: (context, states, _) => LacquerMenuRow(
                      label: item.label,
                      enabled: item.enabled,
                      chosen: item.value == widget.value,
                      highlighted:
                          item.enabled &&
                          (_lit == i || states.contains(WidgetState.pressed)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
