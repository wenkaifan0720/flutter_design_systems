/// Lacquer's fields: a sunk lacquer well with a hairline border. Focus lays a
/// polished brass band inside it, brightest at its start; an error sets a
/// vermilion seal at its end. The select opens a lacquer menu on its value.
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
import 'paint.dart';
import 'spring_value.dart';
import 'type_ahead.dart';
import 'ornaments.dart';
import 'plate.dart';
import 'theme.dart';

/// A field's label: tracked capitals over it, vermilion when it is wrong.
///
/// ```dart
/// const LacquerFieldLabel(Text('Title'))
/// ```
class LacquerFieldLabel extends StatelessWidget {
  /// A label showing [child].
  const LacquerFieldLabel(
    this.child, {
    super.key,
    this.enabled = true,
    this.error = false,
    this.style,
  });

  /// Its text: a [Text] of a string is set in capitals; any other widget
  /// is laid out as given, in the label's text.
  final Widget child;

  /// Whether the field it names is on.
  final bool enabled;

  /// Whether the field is wrong.
  final bool error;

  /// Overrides at its states (disabled, error): `foreground` the text and
  /// `textStyle` over their typeface.
  ///
  /// Also `padding` the space inside it.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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

/// A control with its label over it and its help or error under it, on
/// ui_core's `RawInputDecorator` (a screen reader hears the control named
/// by the label, its help and its error).
///
/// ```dart
/// LacquerField(labelText: 'Shelf', child: picker)
/// ```
class LacquerField extends StatelessWidget {
  /// [child] with its label, help and error.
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

  /// What the control is.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label, any widget, in place of [labelText]; a screen reader hears
  /// its [Text]'s text.
  final Widget? label;

  /// Help under it, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong under it, any widget, in place of [errorText].
  final Widget? error;

  /// Whether an answer is required.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node named by the label.
  final bool? mergeSemantics;

  /// Overrides for the text round the control: `foreground` and `textStyle`
  /// the label at its states (disabled, error), `iconColor` the error's seal.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `foreground`, `iconColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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

/// The well a field and a select stand in: sunk lacquer, a hairline border,
/// the polished band of focus inside it ([focus], 0 to 1, brightest at
/// the reading start) and the seal at its end when [error].
class LacquerWell extends StatelessWidget {
  /// A well round [child].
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

  /// What stands in it.
  final Widget child;

  /// How far the focus band has come up.
  final double focus;

  /// How far a hover has lifted it.
  final double hover;

  /// Whether to set the seal at its end.
  final bool error;

  /// Whether it takes input.
  final bool enabled;

  /// Its fill, over the look's sunk lacquer.
  final Color? fill;

  /// Its least height.
  final double minHeight;

  /// The step each corner takes over the well's own (a field's style's
  /// `corners`).
  final RawCorners? corners;

  /// Its outline as given (a field's style's `shape`), over [borderRadius]
  /// and [corners]. The bracket pins sit on a rounded rectangle's corners
  /// only; any other outline goes without them.
  final OutlinedBorder? shape;

  /// Each corner's radius (a field's style's `borderRadius`), over
  /// [corners].
  final BorderRadiusGeometry? borderRadius;

  /// Its border (a field's style's `side`): colour and width, at every state;
  /// a side of no width or [BorderStyle.none] leaves none. Null: the look's
  /// hairline.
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

/// A text field: its label in tracked capitals over a sunk lacquer well.
/// Focus lays a polished brass band inside the well, brightest at its
/// start; an error sets a vermilion seal at its end and its text under
/// it. In a `RawForm` give it a [validator].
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
    this.leading,
    this.trailing,
    this.style,
  });

  /// Its text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it; the seal stands at its end.
  final String? errorText;

  /// The label, any widget, in place of [labelText]; a screen reader hears
  /// its [Text]'s text.
  final Widget? label;

  /// Shown while it is empty, any widget, in place of [hintText].
  final Widget? hint;

  /// Help under it, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong under it, any widget, in place of [errorText]; the seal
  /// stands at its end.
  final Widget? error;

  /// Its name to a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// Whether its text is hidden (a password).
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// What its input passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as its text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing ends.
  final VoidCallback? onEditingComplete;

  /// In a `RawForm`: what is wrong with its text, or null.
  final FormFieldValidator<String>? validator;

  /// In a `RawForm`: called with its text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// In a `RawForm`: when it checks itself.
  final AutovalidateMode? autovalidateMode;

  /// Its most lines; null grows without end.
  final int? maxLines;

  /// Its fewest lines.
  final int? minLines;

  /// A glyph at its start.
  final Widget? leading;

  /// A glyph or a button at its end.
  final Widget? trailing;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` its well, `side`
  /// its border, its `shape` (as given), else `borderRadius`, else `corners` (each
  /// corner's step in the theme's scale) its outline, `minimumSize` its least
  /// height, `foreground` the text entered and `textStyle` over their typeface.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
        leading: widget.leading,
        trailing: widget.trailing,
      ),
    );
  }
}

/// One choice in a [LacquerSelect].
///
/// ```dart
/// const LacquerSelectItem(value: 'fiction', label: Text('Fiction'))
/// ```
@immutable
class LacquerSelectItem<T> {
  /// A choice.
  const LacquerSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What choosing it gives.
  final T value;

  /// Its text.
  final Widget label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a lacquer well showing the chosen [value]'s text, a chevron
/// at its end. Pressed (or Down, Up, Space or Enter on it) it opens a
/// lacquer menu over the page on the chosen row. Keyboard focus lays the
/// field's polished band in it.
///
/// ```dart
/// LacquerSelect<String>(labelText: 'Shelf', value: shelf, items: shelves, onChanged: setShelf)
/// ```
class LacquerSelect<T> extends StatefulWidget {
  /// A select over [items].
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

  /// The choices.
  final List<LacquerSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with a new choice; null turns the select off.
  final ValueChanged<T>? onChanged;

  /// The text over the select.
  final String? labelText;

  /// The select's name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The text shown while nothing is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The label, any widget, in place of [labelText]; a screen reader hears
  /// its [Text]'s text.
  final Widget? label;

  /// Shown while nothing is chosen, any widget, in place of [hintText].
  final Widget? hint;

  /// Help under it, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong under it, any widget, in place of [errorText].
  final Widget? error;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Overrides, over [LacquerThemeData.selectStyle].
  ///
  /// Its `shape` (as given), else `borderRadius`, else `corners` (each
  /// corner's step in the theme's scale) is its outline; `side` its border.
  ///
  /// Also `padding` the space inside it; `textStyle` over its text; `iconSize`
  /// its glyphs; and `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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
    // The well's height: 48, taller as its words grow, or the style's size.
    final height = lacquerConstraints(
      look,
      minHeight: lacquerGrownHeight(context, 48),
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
            final words = !enabled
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
                      minHeight: height,
                      corners: look.corners,
                      shape: look.shape,
                      borderRadius: look.borderRadius,
                      side: lacquerStateSide(
                        look.at({...states, if (wrong) WidgetState.error}),
                        theme,
                      ),
                      child: Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            const EdgeInsetsDirectional.only(
                              start: 14,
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
                            lacquerGlyph(
                              context,
                              RawGlyph.dropdown,
                              size: look.iconSize ?? 18,
                              color: enabled ? c.textMuted : c.textDisabled,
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

/// How an open menu arrives: it fades in and settles the last few pixels
/// toward its field; it leaves the same way.
///
/// ```dart
/// LacquerMenuReveal(animation: info.animation, child: menu)
/// ```
class LacquerMenuReveal extends StatelessWidget {
  /// Reveals [child] as [animation] runs.
  const LacquerMenuReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// From 0 (gone) to 1 (open).
  final Animation<double> animation;

  /// Whether it opens below its field.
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

/// The lacquer panel a menu's rows stand on: raised lacquer, a brass
/// hairline border, a soft shadow.
///
/// ```dart
/// LacquerMenuPanel(child: Column(children: rows))
/// ```
class LacquerMenuPanel extends StatelessWidget {
  /// A panel round [child].
  const LacquerMenuPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.style,
    this.menu = true,
  });

  /// The rows.
  final Widget child;

  /// The tallest it stands before its rows scroll.
  final double? maxHeight;

  /// Its part's style, over [LacquerThemeData.menuStyle] when [menu]: `fill`
  /// the panel, `side` its border, `shape` (as given; the corner trim goes with
  /// it), `borderRadius` or `corners` its outline and `shadows` its depth.
  ///
  /// Also `padding` the space inside it; `depth` its shadow (1 the design, 0
  /// none); and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final LacquerStyle? style;

  /// Whether it is a menu's panel (false: a popover's or a hover card's).
  final bool menu;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, if (menu) theme.menuStyle], const {});
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(
        color: Color.lerp(c.line, c.metal, 0.45)!,
        width: theme.stroke,
      ),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
      child: lacquerSized(
        layered,
        DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.backgroundColor ?? c.raised,
            shape: shape,
            shadows: lacquerShadows(layered, [
              BoxShadow(
                color: const Color(0xFF000000).withValues(
                  alpha: c.brightness == Brightness.dark ? 0.55 : 0.2,
                ),
                blurRadius: c.brightness == Brightness.dark ? 18 : 10,
                offset: Offset(0, c.brightness == Brightness.dark ? 8 : 4),
              ),
            ]),
          ),
          child: CustomPaint(
            foregroundPainter: LacquerTrimPainter(
              layered.shape == null ? theme.trim : LacquerTrim.none,
              c.metal,
              outline: shape,
              direction: Directionality.of(context),
              stroke: theme.stroke,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxHeight ?? double.infinity,
              ),
              child: SingleChildScrollView(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(LacquerSpacing.tight),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a menu: its text on the panel, the highlighted row lifted, the
/// chosen one with a brass check at its end. Where the keys light one row
/// and the pointer rests on another (a command palette's), the pointer's row
/// is [hovered]: the polish alone, so one row reads as the highlighted one.
///
/// ```dart
/// const LacquerMenuRow(label: Text('Fiction'), chosen: true)
/// ```
class LacquerMenuRow extends StatelessWidget {
  /// A row reading [label].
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

  /// Its text.
  final Widget label;

  /// Whether it is the chosen one.
  final bool chosen;

  /// Whether it is the highlighted row.
  final bool highlighted;

  /// Whether the pointer rests on it while the keys light another row: the
  /// highlighted row's faint polish without its brass lines.
  final bool hovered;

  /// Whether it can be chosen.
  final bool enabled;

  /// A glyph before the text.
  final Widget? leading;

  /// What follows the text in the quieter text colour: an item's keys (⌘D).
  final Widget? trailing;

  /// Whether choosing it destroys something.
  final bool isDestructiveAction;

  /// Its menu's style, over [LacquerThemeData.menuStyle], at the row's states
  /// (disabled, focused when highlighted, hovered, selected when chosen): `foreground`
  /// the text, `iconColor` the glyph, `textStyle` over the text's typeface,
  /// `padding` round them and `minimumSize` the least row.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `iconSize` its glyphs; and `fixedSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `iconColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
            // The panel's inset (4) and this (10) put a row's words on the
            // field's words (14 in from its edge).
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
    );
  }
}
