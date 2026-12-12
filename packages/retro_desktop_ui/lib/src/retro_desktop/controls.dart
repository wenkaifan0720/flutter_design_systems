// Controls, each drawn on the device's grid: buttons, fields, checkboxes, chips, progress, tabs and group boxes. Jersey
// chrome and reading text sit in square or pixel-bevelled faces.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'fields_more.dart' show RetroDesktopFormField;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'acts.dart' show RetroDesktopButtonSize;
import 'press.dart';
import 'editing.dart';
import 'behavior.dart';
import 'localizations.dart';
import 'component_themes.dart';
import 'parts/face.dart';
import 'parts/modal.dart' show retroDesktopRouteStiffness;
import 'shapes.dart';

import 'glyphs.dart';

import 'parts/layout.dart';
import 'pixels.dart';
import 'theme.dart';
import 'parts/caps.dart';
import 'parts/field_hooks.dart';
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/words.dart';
import 'parts/face_bounds.dart';
import 'parts/common.dart';
import 'state_bleed.dart';

/// A button with one icon, or a [triangle], in the family's control shape, and a [semanticLabel] for a screen reader.
///
/// ```dart
/// RetroDesktopIconButton(Icon(RetroDesktopGlyphs.tag), semanticLabel: 'Tag', onPressed: () {})
/// ```
class RetroDesktopIconButton extends StatelessWidget {
  /// Creates a [RetroDesktopIconButton].
  const RetroDesktopIconButton(
    this.icon, {
    super.key,
    required this.semanticLabel,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.badgeLabel,
    this.style,
    this.size = RetroDesktopButtonSize.medium,
  }) : triangle = null;

  /// The direction of the triangular glyph.
  const RetroDesktopIconButton.triangle(
    AxisDirection this.triangle, {
    super.key,
    required this.semanticLabel,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.badgeLabel,
    this.style,
    this.size = RetroDesktopButtonSize.small,
  }) : icon = null;

  /// The glyph shown with the content.
  final Widget? icon;

  /// The direction of the triangular glyph.
  final AxisDirection? triangle;

  /// The visible or accessible name of this part.
  final String semanticLabel;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// The size of the visible surface; minimum interactive reach is retained.
  final RetroDesktopButtonSize size;

  /// Whether the part represents the current selection.
  final bool? selected;

  /// An optional count or status announced with the action.
  final String? badgeLabel;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopOwnSize(
      child: RetroDesktopPressable(
        tapTargetSize: style?.tapTargetSize ?? t.iconButtonTheme.tapTargetSize,
        onPressed: onPressed,
        label: semanticLabel,
        value: badgeLabel,
        selected: selected,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, states) => retroDesktopSurface(
          states: states,
          scale: RetroDesktopSurfaceScale.button,
          // Beside a button it shows a button's height, square, its glyph
          // on the face's middle (a letter or a small icon sat in the face's
          // top corner).
          component: t.iconButtonTheme.over(
            RetroDesktopStyle(
              alignment: Alignment.center,
              // A button's height, square, unless an app's sizes say otherwise.
              minimumSize: size == RetroDesktopButtonSize.small
                  ? null
                  : WidgetStatePropertyAll(
                      retroDesktopStyleBox(
                        [style, t.iconButtonTheme],
                        states,
                        Size.square(retroDesktopButtonSurfaceHeight(context)),
                      ),
                    ),
            ),
          ),
          style: style,
          padding: EdgeInsets.all(
            size == RetroDesktopButtonSize.small
                ? RetroDesktopSpacing.s4
                : RetroDesktopSpacing.s6,
          ),
          child: triangle == null
              ? retroDesktopGlyph(icon)
              : RetroDesktopTriangleMark(triangle!, size: 10),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<AxisDirection>('triangle', triangle, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<RetroDesktopButtonSize>(
          'size',
          size,
          defaultValue: RetroDesktopButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(StringProperty('badgeLabel', badgeLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The look's small triangle: a tree's disclosure, a popup's arrows, a scroll bar's.
///
/// ```dart
/// RetroDesktopTriangleMark(AxisDirection.right)
/// ```
class RetroDesktopTriangleMark extends StatelessWidget {
  /// Creates a [RetroDesktopTriangleMark].
  const RetroDesktopTriangleMark(this.direction, {super.key, this.size = 12});

  /// The direction in which the triangular mark points.
  final AxisDirection direction;

  /// The size of the visible surface; minimum interactive reach is retained.
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = RetroDesktopTheme.of(context).colors;
    // On the middle of whatever room it is given, as an icon's glyph is: a
    // face's least size handed it a square larger than the mark, and the mark
    // stood in its top corner (the way back's ◂).
    return retroDesktopOwnSize(
      width: size,
      height: size,
      alignment: Alignment.center,
      child: RetroDesktopPixelPaint(painter: _TrianglePainter(c, direction)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AxisDirection>('direction', direction))
      ..add(DoubleProperty('size', size, defaultValue: 12));
  }
}

class _TrianglePainter extends RetroDesktopPixelPainter {
  const _TrianglePainter(this.c, this.direction);
  final RetroDesktopColors c;
  final AxisDirection direction;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    // One solid shape in the words' ink, as the period's menu and popup triangles were: a grey fill in a dark rim
    // read at 8 px as a smudge (the split button's arrow). At night a dark rim would sink into the dark face and
    // leave a speck: the mark is one light shape, whole, in the words' own ink
    // by night too (the secondary grey read as unavailable, the state law).
    final ink = c.text;
    retroDesktopPaintTriangle(px.canvas, s, direction, ink, ink);
  }

  @override
  bool shouldRepaint(_TrianglePainter o) =>
      o.c != c || o.direction != direction;
}

/// A popup button: it shows what is chosen, and its arrows (Platinum's up and down pair, Chisel's one down arrow) say
/// there are others. Press it to open your own list.
///
/// ```dart
/// RetroDesktopPopupButton(Text('Workshop'), icon: Icon(RetroDesktopGlyphs.notebook), onPressed: () {})
/// ```
class RetroDesktopPopupButton extends StatelessWidget {
  /// Creates a [RetroDesktopPopupButton].
  const RetroDesktopPopupButton(
    this.value, {
    super.key,
    this.icon,
    this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The current value to display or edit.
  final Widget value;

  /// The glyph shown with the content.
  final Widget? icon;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopOwnSize(
      child: RetroDesktopPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        label: retroDesktopPlainText(value),
        builder: (context, states) => retroDesktopSurface(
          states: states,
          style: style,
          scale: RetroDesktopSurfaceScale.button,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: states.contains(WidgetState.pressed)
                ? [t.colors.platinum, t.colors.platinumDark]
                : [t.colors.platinumLight, t.colors.platinum],
          ),
          component: t.buttonTheme.over(
            RetroDesktopStyle(
              textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
              // A button's height: beside one it shows the same top and bottom, unless an app's sizes say otherwise.
              minimumSize: WidgetStatePropertyAll(
                retroDesktopStyleBox(
                  [style, t.buttonTheme],
                  states,
                  Size(0, retroDesktopButtonSurfaceHeight(context)),
                ),
              ),
            ),
          ),
          // Its words start where a field's do: one inset in a column of both.
          // As much under them as over them: on a button's height they stand
          // on its middle (a pixel more under stood them half a pixel high).
          padding: const EdgeInsetsDirectional.fromSTEB(
            RetroDesktopSpacing.s8,
            RetroDesktopSpacing.s4,
            RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
            RetroDesktopSpacing.s4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                retroDesktopGlyph(icon),
                const SizedBox(width: RetroDesktopSpacing.s6),
              ],
              Flexible(child: RetroDesktopCaps(RetroDesktopSlotText(value))),
              const SizedBox(width: RetroDesktopSpacing.s8),
              // Chisel's menu button drops down; Platinum's popup opens both
              // ways, so it points both ways.
              if (t.chisel)
                const RetroDesktopTriangleMark(AxisDirection.down, size: 8)
              else
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RetroDesktopTriangleMark(AxisDirection.up, size: 8),
                    RetroDesktopTriangleMark(AxisDirection.down, size: 8),
                  ],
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
      ..add(StringProperty('value', retroDesktopPlainText(value)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A text box: white, sunk into the machine, a 1 lp dark line along its top and its start. [leading] stands at its
/// start (an `Icon` takes the field's icon size and colour), [trailing] a `RetroDesktopKbd` or a small button, [lines]
/// above 1 a box for a note. In a `RawForm` a [validator] checks it as `TextFormField` does in a `Form`: the form's
/// submit shows its error under it and puts the focus on the first wrong field. An error, given or found, draws a
/// heavier edge round the box and the warning sign before its text.
///
/// A `RawForm`'s reset() (`RawFormState.reset`) clears the field's error and takes its text back to what it first
/// showed: with a controller, the controller's text when the field was first built (later text, typed or set in code,
/// is undone); without one, [initialValue]. To empty the field after a save, reset the form and then clear the
/// controller.
///
/// ```dart
/// RetroDesktopTextField(hintText: 'Search 40 notes', leading: const Icon(RetroDesktopGlyphs.search), trailing: const RetroDesktopKbd('/'))
/// ```
class RetroDesktopTextField extends StatefulWidget {
  /// Creates a [RetroDesktopTextField].
  const RetroDesktopTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.hintText,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.leading,
    this.trailing,
    this.lines = 1,
    this.keyboardType,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.onEditingComplete,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.style,
  }) : assert(lines >= 1);

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// {@template retro_desktop.controller}
  /// An optional externally owned controller; the caller disposes it.
  /// {@endtemplate}
  final TextEditingController? controller;

  /// The first text when no controller supplies them (Flutter's `TextFormField.initialValue`).
  final String? initialValue;

  /// Placeholder text shown while the input has no value.
  final String? hintText;

  /// The hint as a widget, drawn in its place; it wins over [hintText].
  final Widget? hint;

  /// {@template retro_desktop.onChanged}
  /// Reports the value selected by the user; null prevents changes.
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the entered text.
  final ValueChanged<String>? onSubmitted;

  /// A widget at the box's start, usually an `Icon`, which takes the field's
  /// icon size and colour.
  final Widget? leading;

  /// Optional content after the main content in reading order.
  final Widget? trailing;

  /// The number of visible text or placeholder lines.
  final int lines;

  /// The platform keyboard requested for this input.
  final TextInputType? keyboardType;

  /// The text above the editor; a label never floats.
  final String? labelText;

  /// The label as a widget, drawn in its place; it wins over [labelText], which stays what a screen reader hears when
  /// given.
  final Widget? label;

  /// The text under the editor.
  final String? helperText;

  /// The helper as a widget, drawn under the box in its place; it wins over [helperText].
  final Widget? helper;

  /// An error to show under the editor, with the box's heavier edge; while it is given it wins over the [validator]'s.
  final String? errorText;

  /// The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over
  /// [errorText].
  final Widget? error;

  /// Whether the editor accepts input.
  final bool enabled;

  /// Optional externally owned editor focus.
  final FocusNode? focusNode;

  /// Requests focus when mounted.
  final bool autofocus;

  /// The platform keyboard's action.
  final TextInputAction? textInputAction;

  /// Autofill hints for the platform.
  final Iterable<String>? autofillHints;

  /// Transformations applied to user edits.
  final List<TextInputFormatter>? inputFormatters;

  /// Hides the typed text, as a password's dots. A password with its eye,
  /// autofill hints and no suggestions is a `RetroDesktopPasswordField`.
  final bool obscureText;

  /// Completes platform editing before the submit callback.
  final VoidCallback? onEditingComplete;

  /// Checks the text in the `RawForm` above: a message says what is wrong, null that it is right. [errorText] wins
  /// while it is given.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the `RawForm` above saves.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs before the form is submitted; null: as the form says.
  final AutovalidateMode? autovalidateMode;

  @override
  State<RetroDesktopTextField> createState() => _TextFieldState();

  /// The widest a field stands, its label and its note with it: about seventy characters of the reading typeface. The
  /// date and select fields, the combobox and an input group keep to it too; a wider space holds them at its start. A
  /// [RetroDesktopSearchField] stands as wide as the list it searches; a [RetroDesktopNumberField] keeps its own width.
  static const double measure = retroDesktopFieldMeasure;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(IntProperty('lines', lines, defaultValue: 1))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>>.has(
          'validator',
          validator,
        ),
      )
      ..add(ObjectFlagProperty<FormFieldSetter<String>>.has('onSaved', onSaved))
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      );
  }
}

class _TextFieldState extends State<RetroDesktopTextField> {
  bool _hovered = false;
  FocusNode? _ownFocus;
  TextEditingController? _ownController;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  // A field in a form reads its text from a controller, its own when the app gives none.
  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));

  @override
  void dispose() {
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final own = _build(context);
    // A form's own field (a search's input, a code's) keeps the measure its form gives it.
    return RetroDesktopFieldHooks.maybeOf(context) == null
        ? retroDesktopMeasured(own)
        : own;
  }

  Widget _build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(
        context,
        widget.controller,
        widget.errorText,
        widget.onChanged,
      );
    }
    // In a RawForm: the form's submit checks it, shows its error under it and puts the focus on the first wrong
    // field; a given errorText wins.
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) => _field(
        context,
        _controller,
        widget.errorText ?? state.errorText,
        (value) {
          state.didChange(value);
          widget.onChanged?.call(value);
        },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    TextEditingController? controller,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    // The words heard (the Strings, else the widgets' words) and the words drawn (the widgets, else the Strings).
    final error = errorText ?? retroDesktopPlainText(widget.error);
    final errorWords = retroDesktopTextOr(widget.error, errorText);
    final failing = errorWords != null;
    // Its own error, or the error of a field round it: the box reads as wrong either way.
    final wrong = failing || RawInputDecorator.isErrorOf(context);
    final initial = widget.initialValue;
    final hint = widget.hintText;
    final onSubmitted = widget.onSubmitted;
    final leading = widget.leading;
    final lines = widget.lines;
    final keyboardType = widget.keyboardType;
    final label = widget.labelText ?? retroDesktopPlainText(widget.label);
    final labelWords = retroDesktopTextOr(widget.label, widget.labelText);
    final helper = widget.helperText ?? retroDesktopPlainText(widget.helper);
    final helperWords = retroDesktopTextOr(widget.helper, widget.helperText);
    final hintWords = widget.hint;
    final enabled = widget.enabled;
    final focusNode = _focus;
    final autofocus = widget.autofocus;
    final textInputAction = widget.textInputAction;
    final autofillHints = widget.autofillHints;
    final inputFormatters = widget.inputFormatters;
    final onEditingComplete = widget.onEditingComplete;
    final hooks = RetroDesktopFieldHooks.maybeOf(context);
    final decorate = hooks?.decorate;
    final failureLine = hooks?.failureLine;
    final nameOnly = hooks?.nameOnly ?? false;
    final obscureText = widget.obscureText;
    // A secret, hidden or shown, takes no corrections or suggestions.
    final secret = obscureText || keyboardType == TextInputType.visiblePassword;
    final trailing = widget.trailing;
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (focusNode.hasFocus) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([widget.style, t.textFieldTheme], get, states);
    final ink = slot((s) => s.foregroundColor) ?? c.text;
    // What a person types is set as the words around it are: the label above and a popup's choice beside it.
    final style = t.textTheme.body
        .merge(slot((s) => s.textStyle))
        .copyWith(color: ink);
    // Under a finger the box is the whole reach. Under a pointer a one-line box is drawn as tall as a popup or a
    // button, its line and 6 above and below, and the reach stands around it: a press there lands in the field. What
    // stands at its end (a password's eye, a search's clear, a key cap) fits in that line: a glyph that presses has
    // its reach only pressed, inside the box.
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
        (style.height ?? 1.3);
    final drawn = lineHeight * lines + (lines > 1 ? 16 : 12);
    final least = RetroDesktopReach.least(context);
    final reaches = lines == 1 && !RetroDesktopReach.padsAcross(context);
    final tall = reaches ? drawn : math.max(drawn, least);
    final pad = lines > 1 ? 9.0 : (tall - lineHeight) / 2;
    // A screen reader hears the hint while the field is empty, as it heard the
    // decoration's, where nothing else names the field.
    final named = label != null || nameOnly || decorate != null;
    final heard = named
        ? null
        : hintWords != null
        ? retroDesktopPlainWords(hintWords)
        : hint;
    final dim = style.copyWith(color: c.textTertiary);
    final Widget? shownHint = hintWords != null
        ? RetroDesktopSlotText(
            hintWords,
            style: dim,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
          )
        : hint != null
        ? Text(
            hint,
            style: dim,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
          )
        : null;
    // The label, the box and the help or error are drawn in the text field's
    // builder: a tap or a long press anywhere on the field reaches it, as on
    // Flutter's text field's decoration.
    return RawTextFormField(
      selectionControls: RetroDesktopTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      contextMenuBuilder: RetroDesktopTextContextMenu.editable,
      magnifierConfiguration: RetroDesktopTextSelectionControls.magnifier(
        context,
      ),
      keyboardAppearance: t.page.brightness,
      enabled: enabled,
      focusNode: focusNode,
      autofocus: autofocus,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      autocorrect: !secret,
      enableSuggestions: !secret,
      controller: controller,
      initialValue: controller == null ? initial : null,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      style: style,
      keyboardType: keyboardType,
      minLines: lines,
      maxLines: lines,
      cursorColor: ink,
      cursorWidth: t.strokes.regular == 0 ? 1 : t.strokes.regular,
      cursorRadius: Radius.zero,
      cursorOpacityAnimates: false,
      hintText: heard,
      builder: (context, details) {
        Widget input = ConstrainedBox(
          // RenderEditable rounds line metrics; keep the whole editor's target
          // minimum even when smaller type rounds a fraction down.
          constraints: BoxConstraints(minHeight: tall),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: pad),
            child: shownHint == null
                ? details.editableText
                : RawTextFieldHint(field: details, hint: shownHint),
          ),
        );
        // One line: its capitals on the box's middle, typed or hinted, the caret
        // and taps with them (ui_core's cap centring), as a button's beside it.
        if (lines == 1) input = RetroDesktopCaps(input);
        // A focused field keeps its paper: focus is the caret and the appearance's
        // own mark (Platinum's ring outside, Chisel's dotted rectangle inside).
        if (decorate != null) {
          input = decorate(input);
        } else if (label != null && !nameOnly) {
          input = Semantics(
            label: label,
            hint: error ?? helper ?? hint,
            child: input,
          );
        }
        // The field is a node of its own wherever it stands, as every control is: a box round it that is a node
        // (an alert, a group an app labels) keeps its words, and the field keeps its own name.
        input = Semantics(container: true, child: input);
        Widget? message;
        if (errorWords != null || helperWords != null) {
          final drawn = retroDesktopFieldNote(
            t,
            errorWords ?? helperWords!,
            error: failing,
          );
          // The error is a node of its own, announced as it shows, as under
          // Material's TextFormField: in the field's builder, a live region
          // that merged up would make the whole field one.
          message = failing
              ? Semantics(
                  container: true,
                  child:
                      failureLine?.call(drawn) ??
                      Semantics(liveRegion: true, child: drawn),
                )
              : ExcludeSemantics(child: drawn);
        }
        final edge = EdgeInsets.only(
          top: lines > 1 ? RetroDesktopSpacing.s8 + RetroDesktopSpacing.px : 0,
        );
        Widget editorRow({bool showTrailing = true}) => Row(
          crossAxisAlignment: lines > 1
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[
              Padding(
                padding: edge,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: slot((s) => s.iconSize) ?? 15,
                    color: ink,
                  ),
                  child: leading,
                ),
              ),
              const SizedBox(width: RetroDesktopSpacing.s8),
            ],
            Expanded(child: input),
            if (showTrailing && trailing != null) ...[
              const SizedBox(width: RetroDesktopSpacing.s8),
              Padding(padding: edge, child: trailing),
            ],
          ],
        );
        final Widget face = retroDesktopSurface(
          states: states,
          component: t.textFieldTheme.over(
            RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(c.paper)),
          ),
          style: widget.style,
          sunken: true,
          padding: const EdgeInsetsDirectional.fromSTEB(
            RetroDesktopSpacing.s8,
            0,
            RetroDesktopSpacing.s6,
            0,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tall),
            child: LayoutBuilder(
              builder: (context, room) =>
                  trailing != null && room.maxWidth < 180
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        editorRow(showTrailing: false),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: RetroDesktopSpacing.s4,
                            ),
                            child: trailing,
                          ),
                        ),
                      ],
                    )
                  : editorRow(),
            ),
          ),
        );
        final field = retroDesktopErrorEdge(
          t,
          t.shapes.styled(
            slot((s) => s.shape),
            t.shapes.small,
            radius: slot((s) => s.borderRadius),
            corners: slot((s) => s.corners),
            textDirection: Directionality.of(context),
          ),
          on: wrong,
          child: face,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (labelWords != null)
              Padding(
                padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
                child: ExcludeSemantics(
                  excluding: label != null,
                  child: RetroDesktopSlotText(
                    labelWords,
                    style: t.textTheme.body,
                  ),
                ),
              ),
            MouseRegion(
              // The hovered state reaches the component theme; by default it draws
              // nothing. The pointer is the text cursor over the whole box.
              cursor: enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic,
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: Focus(
                onFocusChange: (_) => setState(() {}),
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                child: Builder(
                  builder: (context) {
                    final focused = Focus.of(context).hasFocus;
                    // The ring stands outside the field's own outline, concentric.
                    final ringed = RetroDesktopHighlight(
                      shape: t.shapes.styled(
                        slot((s) => s.shape),
                        t.shapes.small,
                        radius: slot((s) => s.borderRadius),
                        corners: slot((s) => s.corners),
                        textDirection: Directionality.of(context),
                      ),
                      focused: focused,
                      child: Opacity(opacity: enabled ? 1 : .5, child: field),
                    );
                    return reaches
                        ? RetroDesktopReach(keepsPoint: true, child: ringed)
                        : ringed;
                  },
                ),
              ),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
                child: message,
              ),
          ],
        );
      },
    );
  }
}

/// A keyboard shortcut cap. Its edge and type share the badge component theme.
///
/// ```dart
/// RetroDesktopKbd('Ctrl+S')
/// ```
class RetroDesktopKbd extends StatelessWidget {
  /// Creates a [RetroDesktopKbd].
  const RetroDesktopKbd(this.keys, {super.key, this.style});

  /// The keyboard shortcuts displayed by this part.
  final String keys;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopOwnSize(
      child: retroDesktopSurface(
        states: const {},
        style: style,
        scale: RetroDesktopSurfaceScale.mark,
        component: t.badgeTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(t.colors.platinumLight),
            foregroundColor: WidgetStatePropertyAll(t.colors.textSecondary),
            textStyle: WidgetStatePropertyAll(
              t.textTheme.mono(12, 16, weight: FontWeight.w600),
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: RetroDesktopSpacing.s6,
          vertical: RetroDesktopSpacing.px,
        ),
        child: Text(keys),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('keys', keys))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A checkbox's surface alone, live and at rest: for a row that takes the press and carries the box's meaning itself.
/// Internal: hidden from the package's exports.
Widget retroDesktopCheckSurface(BuildContext context, bool? value) =>
    _checkFace(context, value, const {}, null);

Widget _checkFace(
  BuildContext context,
  bool? value,
  Set<WidgetState> states,
  RetroDesktopStyle? style,
) {
  final t = RetroDesktopTheme.of(context);
  final ink =
      RetroDesktopStyle.first(
        [style, t.checkboxTheme],
        (s) => s.foregroundColor,
        states,
      ) ??
      t.colors.text;
  // Chisel: a sunken white box, greyed while the pointer holds it. Platinum: a
  // raised, bevelled grey box whose bevel turns over while held. An error rings
  // the box in the look's error ink, as a default button is ringed (the look
  // has no red), outside the face so nothing beside it moves.
  return retroDesktopSurface(
    states: states,
    style: style,
    sunken: t.chisel,
    defaultRing: states.contains(WidgetState.error),
    component: t.checkboxTheme.over(
      RetroDesktopStyle(
        backgroundColor: WidgetStatePropertyAll(
          !t.chisel
              ? t.colors.platinumLight
              : states.contains(WidgetState.pressed)
              ? retroDesktopChiselHeldBox(t.colors)
              : t.colors.controlSurface,
        ),
      ),
    ),
    padding: EdgeInsets.zero,
    child: SizedBox.square(
      dimension: 14,
      child: CustomPaint(
        painter: _CheckMarkPainter(ink, value, t.strokes.heavy),
      ),
    ),
  );
}

class _CheckMarkPainter extends CustomPainter {
  const _CheckMarkPainter(this.ink, this.value, this.width);
  final Color ink;
  final bool? value;
  final double width;
  @override
  void paint(Canvas canvas, Size size) {
    if (value == false) return;
    if (value == null) {
      canvas.drawRect(
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: size.width * .65,
          height: width,
        ),
        Paint()..color = ink,
      );
      return;
    }
    final path = Path()
      ..moveTo(size.width * .15, size.height * .5)
      ..lineTo(size.width * .4, size.height * .8)
      ..lineTo(size.width * .9, size.height * .15);
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_CheckMarkPainter old) =>
      ink != old.ink || value != old.value || width != old.width;
}

/// A tri-state checkbox: false is empty, true is checked and null is mixed.
/// Activation cycles false, true, null, then false; [RetroDesktopCheckRow] is the binary labelled-row form.
///
/// ```dart
/// RetroDesktopCheckbox(value: done, onChanged: (v) => setState(() => done = v), semanticLabel: 'Option')
/// ```
class RetroDesktopCheckbox extends StatelessWidget {
  /// Creates a [RetroDesktopCheckbox].
  const RetroDesktopCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    required this.semanticLabel,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// False is unchecked, true is checked and null draws the mixed mark.
  final bool? value;

  /// Whether the box shows the error state, for a value that needs attention.
  final bool isError;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<bool?>? onChanged;

  /// The visible or accessible name of this part.
  final String semanticLabel;
  @override
  Widget build(BuildContext context) {
    return retroDesktopOwnSize(
      child: RetroDesktopPressable(
        // A bare box stands on its column's start edge; its target grows toward the end.
        alignment: AlignmentDirectional.centerStart,
        checked: value ?? false,
        mixed: value == null,
        isError: isError || RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        label: semanticLabel,
        button: false,
        onPressed: onChanged == null
            ? null
            : () => onChanged!(
                value == false
                    ? true
                    : value == true
                    ? null
                    : false,
              ),
        builder: (context, states) => _checkFace(context, value, states, style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel));
  }
}

/// A setting: a checkbox and its text. The whole row presses, and the text never crush.
///
/// ```dart
/// RetroDesktopCheckRow(label: Text('Sync on start'), subtitle: 'Over any network', value: on, onChanged: (v) => setState(() => on = v))
/// ```
class RetroDesktopCheckRow extends StatelessWidget {
  /// Creates a [RetroDesktopCheckRow].
  const RetroDesktopCheckRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.isError = false,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mixed = false,
  });

  /// Whether the box shows the mixed mark instead of [value], heard as mixed: a "Select all" row over a set some of
  /// whose boxes are checked. A press then hands [onChanged] `!value`.
  final bool mixed;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The visible or accessible name of this part.
  final Widget label;

  /// Supporting text shown with the main content.
  final String? subtitle;

  /// Whether the box is checked.
  final bool value;

  /// Whether the row shows the error state, for a value that needs attention.
  final bool isError;

  /// The text under the label when the setting needs attention, after the
  /// warning sign as a field's are; giving them sets [isError].
  final String? errorText;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RetroDesktopPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      label: retroDesktopPlainText(label),
      checked: value && !mixed,
      mixed: mixed,
      button: false,
      isError:
          isError || errorText != null || RawInputDecorator.isErrorOf(context),
      hint: errorText ?? subtitle,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states) {
        final words = t.textTheme.body
            .merge(
              RetroDesktopStyle.first(
                [style, t.checkboxTheme],
                (s) => s.textStyle,
                states,
              ),
            )
            .copyWith(
              color: RetroDesktopStyle.first(
                [style, t.checkboxTheme],
                (s) => s.foregroundColor,
                states,
              ),
            );
        return Padding(
          padding: t.density.apply(
            const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s6),
            Directionality.of(context),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // On the label's first line at any text size (a fixed 3 from the top stood above the words at twice the
              // size).
              RetroDesktopOnCaps(
                style: words,
                child: ExcludeSemantics(
                  child: _checkFace(
                    context,
                    mixed ? null : value,
                    states,
                    style,
                  ),
                ),
              ),
              const SizedBox(width: RetroDesktopSpacing.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RetroDesktopSlotText(label, style: words),
                    if (subtitle != null)
                      Text(subtitle!, style: t.textTheme.meta),
                    if (errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: RetroDesktopSpacing.s4,
                        ),
                        child: ExcludeSemantics(
                          child: retroDesktopFieldNote(
                            t,
                            Text(errorText!),
                            error: true,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged));
  }
}

/// A short chip: a tag, a filter, a due date. As wide as its word. [leading] stands right before the text on their
/// line (a tag's `#`), [RetroDesktopChip.outlined] is the outlined one that adds, [selected] takes the highlight.
///
/// ```dart
/// RetroDesktopChip(Text('walnut'), leading: const Text('#'), onPressed: () {})
/// ```
class RetroDesktopChip extends StatelessWidget {
  /// Creates a chip with a raised surface.
  const RetroDesktopChip(
    this.label, {
    super.key,
    this.onPressed,
    this.selected = false,
    this.leading,
    this.icon,
    this.size = RetroDesktopButtonSize.medium,
    this.isEnabled = true,
    this.filter = false,
    this.onDeleted,
    this.deleteLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : _outlined = false;

  /// Creates the chip that adds: no surface, a plain outline.
  const RetroDesktopChip.outlined(
    this.label, {
    super.key,
    this.onPressed,
    this.selected = false,
    this.leading,
    this.icon,
    this.size = RetroDesktopButtonSize.medium,
    this.isEnabled = true,
    this.filter = false,
    this.onDeleted,
    this.deleteLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : _outlined = true;

  /// Whether the part accepts user interaction.
  final bool isEnabled;

  /// Whether the chip represents a filter choice.
  final bool filter;

  /// Called when the chip's remove action is activated.
  final VoidCallback? onDeleted;

  /// Overrides the accessible name of the remove action.
  final String? deleteLabel;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The visible or accessible name of this part.
  final Widget label;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// Whether the part represents the current selection.
  final bool selected;

  /// Stands right before the text, on their line: a tag's `#`. A [Text] takes the text's style and cap line.
  final Widget? leading;

  /// The size of the visible surface; minimum interactive reach is retained.
  final RetroDesktopButtonSize size;

  final bool _outlined;

  /// The glyph shown with the content.
  final Widget? icon;
  // As wide as its words, in any column: a stretched button is a bar.
  @override
  Widget build(BuildContext context) => retroDesktopOwnSize(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: _draw(context)),
        if (onDeleted != null)
          RetroDesktopIconButton(
            const RetroDesktopGlyph(RawGlyph.close),
            semanticLabel:
                deleteLabel ??
                RawWidgetsLocalizations.of(context).deleteButtonTooltip,
            onPressed: isEnabled ? onDeleted : null,
          ),
      ],
    ),
  );

  Widget _draw(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final small = size == RetroDesktopButtonSize.small;
    // A chip is a small button in the appearance's outline; Chisel sinks a
    // chosen one, as a toggled button on the PC.
    Widget face(Set<WidgetState> states) => retroDesktopSurface(
      states: states,
      scale: RetroDesktopSurfaceScale.button,
      // An outlined chip's line is solid: a dotted line is the look's focus mark.
      bevel: !_outlined,
      sunken: t.chisel && selected && !_outlined,
      component: t.chipTheme.over(
        RetroDesktopStyle(
          backgroundColor: _outlined
              ? const WidgetStatePropertyAll(Color(0x00000000))
              : null,
          textStyle: WidgetStatePropertyAll(
            t.textTheme.text(small ? 12 : 13, 16, weight: FontWeight.w600),
          ),
          iconSize: WidgetStatePropertyAll(small ? 12 : 14),
        ),
      ),
      style: style,
      // An outlined chip draws no bevel: its padding takes the bevel's place, so it
      // stands as tall as a chip beside it.
      padding: EdgeInsets.symmetric(
        horizontal: (small ? 6 : 8) + (_outlined ? t.strokes.hairline : 0),
        vertical: (small ? 2 : 4) + (_outlined ? t.strokes.hairline : 0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            // The glyph grows with the words beside it.
            IconTheme.merge(
              data: const IconThemeData(applyTextScaling: true),
              child: retroDesktopGlyph(icon),
            ),
            const SizedBox(width: RetroDesktopSpacing.s4),
          ],
          // One line: a capsule's round ends never meet a wrapped line. A
          // tag's mark leads its words on that line, so the two share one
          // box and one centre (a mark of its own stood a line of its own
          // height: a tag stood a fraction taller than the chips beside it).
          if (leading case final Text mark)
            RetroDesktopCaps(mark)
          else
            ?leading,
          Flexible(
            child: RetroDesktopCaps(
              RetroDesktopSlotText(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
    if (onPressed == null && !filter) {
      return Semantics(
        label: retroDesktopPlainText(label),
        selected: selected,
        excludeSemantics: true,
        child: face({
          if (selected) WidgetState.selected,
          if (!isEnabled) WidgetState.disabled,
        }),
      );
    }
    return RetroDesktopPressable(
      onPressed: isEnabled ? onPressed : null,
      label: retroDesktopPlainText(label),
      selected: selected,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states) => face(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isEnabled', value: isEnabled, ifFalse: 'disabled'))
      ..add(FlagProperty('filter', value: filter, ifTrue: 'filter'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        EnumProperty<RetroDesktopButtonSize>(
          'size',
          size,
          defaultValue: RetroDesktopButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null));
  }
}

/// An inverted chip for what can't wait: late, overdue, warned. Black on white in light mode, white on black in dark mode, and
/// never a colour: this look keeps colour for now and the act.
///
/// ```dart
/// RetroDesktopFlag(Text('2 days late'))
/// ```
///
/// ```dart
/// RetroDesktopFlag(Text('Overdue'), icon: Icon(RetroDesktopGlyphs.clock))
/// ```
class RetroDesktopFlag extends StatelessWidget {
  /// Creates a [RetroDesktopFlag].
  const RetroDesktopFlag(this.label, {super.key, this.icon, this.style});

  /// The visible or accessible name of this part.
  final Widget label;

  /// A glyph before the text, usually an `Icon`, in their colour and growing with them.
  final Widget? icon;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopOwnSize(
      child: retroDesktopSurface(
        states: const {},
        scale: RetroDesktopSurfaceScale.mark,
        // Paper, ringed in the words' ink: a flag is a label, and an inverted slab reads as chosen (the state law),
        // by night as the brightest thing on the page.
        component: t.tagTheme
            .over(t.badgeTheme)
            .over(
              RetroDesktopStyle(
                backgroundColor: WidgetStatePropertyAll(t.colors.paper),
                foregroundColor: WidgetStatePropertyAll(t.colors.text),
                sideColor: WidgetStatePropertyAll(t.colors.text),
                textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
              ),
            ),
        style: style,
        padding: const EdgeInsets.symmetric(
          horizontal: RetroDesktopSpacing.s6,
          vertical: RetroDesktopSpacing.px,
        ),
        // One line: a capsule's round ends never meet a wrapped line.
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              retroDesktopGlyph(
                icon,
                size: MediaQuery.textScalerOf(context).scale(12),
              ),
              const SizedBox(width: RetroDesktopSpacing.s4),
            ],
            Flexible(
              child: RetroDesktopSlotText(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _PriorityPainter extends RetroDesktopPixelPainter {
  const _PriorityPainter(this.c, this.level);
  final RetroDesktopColors c;
  final int level;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    const heights = [5.0, 8.0, 12.0];
    for (var i = 0; i < 3; i++) {
      final bar = Rect.fromLTWH(i * 4.0, s.height - heights[i], 3, heights[i]);
      if (i < 4 - level) {
        px.fill(bar, c.text);
      } else {
        px.frame(
          bar,
          c.brightness == Brightness.dark ? c.textTertiary : c.bevelDarker,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PriorityPainter o) => o.c != c || o.level != level;
}

/// Three rising bars: a priority, 1 is all three solid, 3 is one. Bars, not colour, so it reads in every preset.
///
/// ```dart
/// RetroDesktopPriority(1)
/// ```
class RetroDesktopPriority extends StatelessWidget {
  /// Creates a [RetroDesktopPriority].
  const RetroDesktopPriority(this.level, {super.key});

  /// 1 to 3. A level past either end draws as the nearest (a task row passes its own priority through, whatever it
  /// is).
  final int level;
  @override
  Widget build(BuildContext context) => Semantics(
    label: RetroDesktopLocalizations.of(context).priorityLabel(level),
    child: retroDesktopOwnSize(
      width: 11,
      height: 12,
      child: RetroDesktopPixelPaint(
        painter: _PriorityPainter(
          RetroDesktopTheme.of(context).colors,
          level.clamp(1, 3),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('level', level));
  }
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter(this.theme, this.value, this.style, this.direction);
  final RetroDesktopThemeData theme;
  final double? value;
  final RetroDesktopStyle? style;
  final TextDirection direction;
  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    const states = <WidgetState>{};
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, theme.progressTheme], get, states);
    final rect = Offset.zero & size;
    if (rect.isEmpty) return;
    final ink = slot((s) => s.foregroundColor) ?? c.highlight;
    final rtl = direction == TextDirection.rtl;
    if (theme.chisel && slot((s) => s.shape) == null) {
      // The PC's: a sunken trough on the machine's grey, filling with blocks.
      final outer = theme.strokes.regular, inner = theme.strokes.hairline;
      canvas.drawRect(
        rect,
        Paint()..color = slot((s) => s.backgroundColor) ?? c.platinum,
      );
      retroDesktopPaintChiselRect(
        canvas,
        rect,
        retroDesktopChiselEdge(c, sunken: true),
        outer: outer,
        inner: inner,
        litFromRight: rtl,
      );
      final room = rect.deflate(outer + inner + 1);
      if (room.isEmpty) return;
      final block = math.max(4.0, (room.height * .7).roundToDouble());
      const gap = 2.0;
      final paint = Paint()
        ..color = ink
        ..isAntiAlias = false;
      void at(double from, double to) {
        canvas.drawRect(
          rtl
              ? Rect.fromLTRB(
                  room.right - to,
                  room.top,
                  room.right - from,
                  room.bottom,
                )
              : Rect.fromLTRB(
                  room.left + from,
                  room.top,
                  room.left + to,
                  room.bottom,
                ),
          paint,
        );
      }

      final v = value;
      if (v == null) {
        // Busy with no measure: a short run of blocks, as a marquee stands.
        final start = (room.width / 3).roundToDouble();
        for (var i = 0; i < 4; i++) {
          final x = start + i * (block + gap);
          if (x + block > room.width) break;
          at(x, x + block);
        }
        return;
      }
      final reach = room.width * v.clamp(0.0, 1.0);
      for (var x = 0.0; x < reach; x += block + gap) {
        at(x, math.min(x + block, room.width));
      }
      return;
    }
    // Platinum's: a continuous bar in an outlined, bevelled trough; a striped
    // barber pole when there is no measure.
    final outline = theme.shapes
        .styled(
          slot((s) => s.shape),
          theme.shapes.full,
          radius: slot((s) => s.borderRadius),
          corners: slot((s) => s.corners),
          textDirection: direction,
        )
        .copyWith(
          side:
              slot((s) => s.side) ??
              BorderSide(
                color: slot((s) => s.sideColor) ?? c.control,
                width: theme.strokes.regular,
              ),
        );
    canvas.drawPath(
      outline.getOuterPath(rect, textDirection: direction),
      Paint()..color = slot((s) => s.backgroundColor) ?? c.paper,
    );
    final inner = rect.deflate(outline.side.strokeInset);
    canvas.save();
    canvas.clipPath(outline.getInnerPath(rect, textDirection: direction));
    final width = inner.width * (value ?? 1).clamp(0.0, 1.0);
    final fill = Rect.fromLTWH(
      rtl ? inner.right - width : inner.left,
      inner.top,
      width,
      inner.height,
    );
    final fillShape = RetroDesktopShapes.inset(
      outline,
      outline.side.strokeInset,
    );
    canvas.clipPath(fillShape.getOuterPath(fill, textDirection: direction));
    canvas.drawRect(fill, Paint()..color = ink);
    if (value == null) {
      final stripe = Paint()
        ..color = c.highlightDark
        ..strokeWidth = 4;
      for (
        double x = fill.left - fill.height;
        x < fill.right + fill.height;
        x += 8
      ) {
        canvas.drawLine(
          Offset(x, fill.bottom),
          Offset(x + fill.height, fill.top),
          stripe,
        );
      }
    } else {
      // The fill's own light along its top, as Platinum lit a bar.
      canvas.drawRect(
        Rect.fromLTWH(fill.left, fill.top, fill.width, theme.strokes.hairline),
        Paint()..color = c.bevelLight.withValues(alpha: .35),
      );
    }
    final overlay = slot((s) => s.overlayColor);
    if (overlay != null) canvas.drawRect(fill, Paint()..color = overlay);
    canvas.restore();
    outline.paint(canvas, rect, textDirection: direction);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      theme != old.theme ||
      value != old.value ||
      style != old.style ||
      direction != old.direction;
}

/// A progress bar in the appearance's idiom: Chisel's sunken trough filling with
/// blocks, Platinum's continuous bar (a striped barber pole while [value] is
/// null). Reads fill, foreground, edge, side, shape,
/// overlay, padding, minimumSize and textStyle from its style and progress theme.
///
/// ```dart
/// RetroDesktopLinearProgressIndicator(value: .6, label: Text('Uploading files'))
/// ```
class RetroDesktopLinearProgressIndicator extends StatelessWidget {
  /// Creates a [RetroDesktopLinearProgressIndicator].
  const RetroDesktopLinearProgressIndicator({
    super.key,
    this.value,
    required this.label,
    this.quiet = false,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// The current value to display or edit.
  final double? value;

  /// The visible or accessible name of this part.
  final Widget label;

  /// Whether the part uses its quieter presentation.
  final bool quiet;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.progressTheme], get, const {});
    // 14 high, or a style's sizes (as a button's: at least, at most, fixed).
    final sizes = retroDesktopStyleSizes(
      [style, t.progressTheme],
      const {},
      least: const Size(0, 14),
    );
    final bar = ConstrainedBox(
      constraints: sizes,
      child: SizedBox(
        height: sizes.minHeight,
        child: CustomPaint(
          painter: _ProgressPainter(
            t,
            value,
            style,
            Directionality.of(context),
          ),
        ),
      ),
    );
    return Semantics(
      label: retroDesktopPlainText(label),
      value: value == null
          ? null
          : RetroDesktopLocalizations.of(context).formatPercent(value!),
      child: ExcludeSemantics(
        child: Padding(
          padding: slot((s) => s.padding) ?? EdgeInsets.zero,
          child: quiet
              ? bar
              : RetroDesktopFitRow(
                  fill: 0,
                  gap: 10 * t.density.horizontal,
                  fillMin: 60,
                  children: [
                    bar,
                    RetroDesktopSlotText(
                      label,
                      style: t.textTheme.caption
                          .merge(slot((s) => s.textStyle))
                          .copyWith(color: slot((s) => s.foregroundColor)),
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
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A disclosure: a triangle, a name, a small line; it opens what it holds in place, at once, as the machine did. A
/// screen reader hears the name expanded or collapsed and the open content as a region named by it; in a
/// [RetroDesktopAccordion] its [value] makes it one of the accordion's sections. Built on ui_core's RawDisclosure.
///
/// ```dart
/// RetroDesktopDisclosure(subtitle: Text('18 parts'), title: Text('Cut list'), child: table)
/// ```
class RetroDesktopDisclosure extends StatefulWidget {
  /// Creates a [RetroDesktopDisclosure].
  const RetroDesktopDisclosure({
    required this.title,
    super.key,
    this.subtitle,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.style,
    this.enabled = true,
    this.value,
    this.headingLevel,
  });

  /// Which section of a [RetroDesktopAccordion] it is: the accordion keeps its open state by this value. Null: it keeps
  /// its own, and still joins the accordion's arrow keys.
  final Object? value;

  /// The heading's level (1 to 6), as the page's outline places it; a [RetroDesktopAccordion]'s sections take the
  /// accordion's. Given, or in an accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// The heading displayed above the content.
  final Widget title;

  /// Supporting text shown with the main content.
  final Widget? subtitle;

  /// The widget displayed inside this part.
  final Widget child;

  /// Whether the disclosure starts expanded when uncontrolled.
  final bool initiallyExpanded;

  /// The controlled disclosure state, or null to manage it internally.
  final bool? expanded;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// Reports a request to expand or collapse the disclosure.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether the part accepts user interaction.
  final bool enabled;
  @override
  State<RetroDesktopDisclosure> createState() => _DisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _DisclosureState extends State<RetroDesktopDisclosure> {
  static const double _headBleed = 3;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final section = _RetroDesktopAccordionScope.maybeOf(context);
    final words = retroDesktopPlainText(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      enabled: widget.enabled,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // The machine opened a branch at once.
      motion: RawMotion.none,
      layoutBuilder: (context, head, body) =>
          RetroDesktopColumn(gap: 10, children: [head, ?body]),
      headerBuilder: (context, details) {
        final open = details.isExpanded;
        // The triangle stays on the column's keyline; the focus rectangle
        // stands as far off it as off the capitals above and below (the
        // line's 3 px over its capitals).
        return StateBleed(
          by: _headBleed,
          child: RetroDesktopPressable(
            onPressed: details.toggle,
            label: words,
            builder: (context, states) => retroDesktopSurface(
              states: states,
              style: widget.style,
              component: t.disclosureTheme.over(
                RetroDesktopStyle(
                  backgroundColor: const WidgetStatePropertyAll(
                    Color(0x00000000),
                  ),
                  side: const WidgetStatePropertyAll(BorderSide.none),
                  textStyle: WidgetStatePropertyAll(
                    t.textTheme.pixel(
                      18,
                      18,
                      color: open ? t.colors.text : t.colors.textSecondary,
                    ),
                  ),
                ),
              ),
              bevel: false,
              padding: EdgeInsets.zero,
              // The room the surface bleeds by, kept off the theme's density:
              // the triangle stays on the keyline at every density.
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _headBleed),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The triangle's ink, not its 12 px box, stands on the keyline:
                    // drawn closed it is 3 in from its box's start, open 1. Its words
                    // stay put as it turns. It stands on their first line's capitals
                    // at any text size (3 from the top floated it above them at twice
                    // the size).
                    RetroDesktopOnCaps(
                      style: t.textTheme.pixel(18, 18),
                      child: SizedBox(
                        width: 9,
                        height: 12,
                        child: OverflowBox(
                          alignment: AlignmentDirectional.centerStart,
                          minWidth: 12,
                          maxWidth: 12,
                          child: Transform.translate(
                            offset: Offset((rtl ? 1 : -1) * (open ? 1 : 3), 0),
                            child: RetroDesktopTriangleMark(
                              open
                                  ? AxisDirection.down
                                  : (rtl
                                        ? AxisDirection.left
                                        : AxisDirection.right),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: RetroDesktopSpacing.s8),
                    Flexible(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: RetroDesktopSpacing.s12,
                        children: [
                          RetroDesktopSlotText(widget.title),
                          if (widget.subtitle != null)
                            RetroDesktopSlotText(
                              widget.subtitle!,
                              style: t.textTheme.caption.copyWith(
                                color: t.colors.textTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      bodyBuilder: (context, details) => widget.child,
    );
  }
}

/// Branches one under another, each a [RetroDesktopDisclosure]: a help file's questions, a settings window's groups.
/// Several may be open at once ([multiple], the default) or one ([multiple] false), the open one closing on its own
/// press unless [collapsible] is false.
///
/// Give each disclosure a `value`: the accordion keeps which are open, from [initiallyExpanded], or the page does with
/// [expanded] and [onExpansionChanged]. Each heading is a tab stop; with one focused, Up and Down move to the previous
/// and next heading, Home and End to the first and last, wrapping at the ends. A screen reader hears each as a heading
/// (at [headingLevel]), expanded or collapsed. Built on ui_core's RawAccordion.
///
/// ```dart
/// RetroDesktopAccordion<String>(multiple: false, children: const [RetroDesktopDisclosure(value: 'cut', title: Text('Cut list'), child: Text('18 parts')), RetroDesktopDisclosure(value: 'tools', title: Text('Tools'), child: Text('Saw, square'))])
/// ```
class RetroDesktopAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [RetroDesktopDisclosure]s.
  const RetroDesktopAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false) closes on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own `headingLevel` wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _RetroDesktopAccordionScope(
      headingLevel: headingLevel,
      child: RetroDesktopColumn(gap: 10, children: children),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a RetroDesktopDisclosure it is a section of a RetroDesktopAccordion: a heading, at the accordion's level.
class _RetroDesktopAccordionScope extends InheritedWidget {
  const _RetroDesktopAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _RetroDesktopAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RetroDesktopAccordionScope>();

  @override
  bool updateShouldNotify(_RetroDesktopAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// The shared box of every option: raised, or pressed in and lit when [selected], with everything in it reading on the
/// highlight by itself: `t.colors.text` and `t.type` answer for the surface.
///
/// ```dart
/// RetroDesktopChoiceBox(onPressed: () {}, selected: true, child: Text('Today'))
/// ```
class RetroDesktopChoiceBox extends StatelessWidget {
  /// Creates a [RetroDesktopChoiceBox].
  const RetroDesktopChoiceBox({
    super.key,
    required this.child,
    this.selected = false,
    this.padding = EdgeInsets.zero,
    this.onPressed,
    this.semanticLabel,
    this.hint,
    this.many = false,
    this.inGroup = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The widget displayed inside this part.
  final Widget child;

  /// Whether the part represents the current selection.
  final bool selected;

  /// Insets around the content.
  final EdgeInsetsGeometry padding;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// The visible or accessible name of this part.
  final String? semanticLabel;

  /// Placeholder text shown while the input has no value.
  final String? hint;

  /// Whether the chip represents multiple items.
  final bool many;

  /// Whether the part shares its frame with adjacent group members.
  final bool inGroup;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RetroDesktopPressable(
      onPressed: onPressed,
      label: semanticLabel,
      // One of a group reads as a radio (checked, one of a group), as ui_core's RawSegmentedButton says a single
      // choice; one of many as a box that is checked or not; one alone as a button that is selected or not.
      selected: many || inGroup ? null : selected,
      checked: many || inGroup ? selected : null,
      inGroup: inGroup,
      button: !many,
      hint: hint,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states) => _FillTiles.fill(
        context,
        retroDesktopSurface(
          states: states,
          component: t.optionTheme,
          style: style,
          padding: padding,
          child: selected ? RetroDesktopOnHighlight(child: child) : child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(FlagProperty('many', value: many, ifTrue: 'many'))
      ..add(FlagProperty('inGroup', value: inGroup, ifTrue: 'inGroup'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// Marks a RetroDesktopChoices' tiles: each choice box's face fills the height
// its row gives it, rather than its own height centred in the row.
class _FillTiles extends InheritedWidget {
  const _FillTiles({required super.child});
  static Widget fill(BuildContext context, Widget face) =>
      context.dependOnInheritedWidgetOfExactType<_FillTiles>() == null
      ? face
      : _FillHeight(child: face);
  @override
  bool updateShouldNotify(_FillTiles old) => false;
}

/// [child] laid out at the full height it is given, when that is bounded: a
/// tile in a row of tiles (a choice, a folder, a file) fills its row's height
/// rather than standing its own height centred in it. Not exported.
Widget retroDesktopFillHeight(Widget child) => _FillHeight(child: child);

// Lays its child out at the full height it is given, when that is bounded.
class _FillHeight extends SingleChildRenderObjectWidget {
  const _FillHeight({required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillHeight();
}

class _RenderFillHeight extends RenderProxyBox {
  BoxConstraints _filled(BoxConstraints c) =>
      c.hasBoundedHeight ? c.tighten(height: c.maxHeight) : c;
  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(_filled(constraints)) ?? constraints.smallest;
  @override
  void performLayout() {
    final kid = child;
    if (kid == null) {
      size = constraints.smallest;
      return;
    }
    kid.layout(_filled(constraints), parentUsesSize: true);
    size = kid.size;
  }
}

/// One choice in a [RetroDesktopChoices]: its text, an optional small line, and the value it stands for (its text if
/// left out).
class RetroDesktopChoice {
  /// Creates a [RetroDesktopChoice].
  const RetroDesktopChoice(this.label, {this.subtitle, String? value})
    : value = value ?? label;

  /// The visible or accessible name of this part.
  final String label;

  /// The current value to display or edit.
  final String value;

  /// Supporting text shown with the main content.
  final String? subtitle;
}

/// One choice from a few, as tiles: a filter, a grade, a size, a kind. Give it the text: it puts as many on a row as
/// hold their longest word, and the rest on the next rows, so no tile crushes. Never write this as a `Row` of
/// `Expanded` boxes. The chosen tile is pressed in and lit.
///
/// ```dart
/// RetroDesktopChoices(options: const [RetroDesktopChoice('All'), RetroDesktopChoice('Near mint', subtitle: 'Sharp corners')], onChanged: (v) {}, value: 'All')
/// ```
class RetroDesktopChoices extends StatelessWidget {
  /// Creates a [RetroDesktopChoices].
  const RetroDesktopChoices({
    super.key,
    required this.options,
    this.optionBuilder,
    this.value,
    this.onChanged,
  });

  /// The selectable options in reading order.
  final List<RetroDesktopChoice> options;

  /// A tile's text as a widget, drawn in the tile in its label and subtitle's place, in the tile's type; the
  /// option's label stays what the tiles' widths and a screen reader read.
  final Widget Function(BuildContext context, RetroDesktopChoice option)?
  optionBuilder;

  /// The value of the value option; none, if null.
  final String? value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final words = t.textTheme.chrome;
    final notes = options.any((o) => o.subtitle != null);
    return LayoutBuilder(
      builder: (context, box) {
        const pad = 10.0, gap = 6.0;
        var need = notes ? 104.0 : 56.0;
        for (final o in options) {
          // A short label stays on one line; a long one may wrap, between its words.
          final scaler = MediaQuery.textScalerOf(context);
          final holds = o.label.length <= 16
              ? _wholeWidth(o.label, words, scaler)
              : retroDesktopWidestWord(o.label, words, textScaler: scaler);
          need = math.max(need, holds + 2 * pad + 4);
        }
        final w = box.hasBoundedWidth ? box.maxWidth : 390.0;
        var columns = math.max(
          1,
          math.min(options.length, ((w + gap) / (need + gap)).floor()),
        );
        // One left alone on its row reads worse than a row one shorter.
        if (columns > 2 && options.length % columns == 1) columns -= 1;
        // Each tile's face fills its row's height: a row of tiles shows one
        // top and one bottom however its notes wrap.
        final grid = _FillTiles(
          child: RetroDesktopGridOf(
            columns: columns,
            gap: gap,
            runGap: gap,
            children: [
              for (final o in options)
                RetroDesktopChoiceBox(
                  selected: o.value == value,
                  inGroup: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: pad,
                    vertical: 7,
                  ),
                  semanticLabel: o.label,
                  onPressed: onChanged == null
                      ? null
                      : () => onChanged!(o.value),
                  child: Builder(
                    builder: (context) {
                      final tt = RetroDesktopTheme.of(context);
                      if (optionBuilder case final build?) {
                        return SizedBox(
                          width: double.infinity,
                          child: DefaultTextStyle.merge(
                            style: tt.textTheme.chrome,
                            child: build(context, o),
                          ),
                        );
                      }
                      return SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: notes
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              o.label,
                              style: tt.textTheme.chrome,
                              textAlign: notes
                                  ? TextAlign.start
                                  : TextAlign.center,
                            ),
                            if (o.subtitle != null) ...[
                              const SizedBox(height: RetroDesktopSpacing.s2),
                              Text(o.subtitle!, style: tt.textTheme.meta),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
        if (!box.hasBoundedWidth || !retroDesktopHugs(context)) return grid;
        // From 600 up the tiles keep to the widest one's width, at the
        // column's start, not spread across it.
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: math.min(w, columns * need + (columns - 1) * gap),
            child: grid,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopChoice>('options', options))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
  }
}

/// A number stepper: a small button each side of a sunk value and its unit, and a note under it. ui_core's
/// [RawNumberField] carries it: the value types as well as steps, Up and Down step it and Page Up and Page Down ten
/// steps, a held button repeats, a number typed is kept within [min] and [max], and a screen reader hears one field it
/// can step, with its unit.
///
/// ```dart
/// RetroDesktopNumberField(value: 2, unit: 'coats', onChanged: (_) { (() {})(); })
/// ```
class RetroDesktopNumberField extends StatefulWidget {
  /// Creates a [RetroDesktopNumberField].
  const RetroDesktopNumberField({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.unit = '',
    this.labelText,
    this.helperText,
    this.helper,
    this.style,
    this.errorText,
  }) : assert(min <= max),
       assert(value >= min && value <= max),
       assert(step > 0);

  /// What is wrong, said under the stepper as a field says it, the warning sign leading the words; the stepper's box
  /// takes the heavier edge, and a screen reader hears it as invalid, the words as its hint. Inside a
  /// [RetroDesktopFormField], leave it null and give the field the error.
  final String? errorText;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The current value to display or edit.
  final int value;

  /// The lower bound of the supported range.
  final int min;

  /// The upper bound of the supported range.
  final int max;

  /// The amount added or subtracted by one step.
  final int step;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<int>? onChanged;

  /// The unit shown beside the value.
  final String unit;

  /// The visible or accessible name of this part.
  final String? labelText;

  /// Supporting text shown with the main content.
  final String? helperText;

  /// The helper as a widget, drawn under the box in its place; it wins over [helperText].
  final Widget? helper;

  @override
  State<RetroDesktopNumberField> createState() => _NumberFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('value', value))
      ..add(IntProperty('min', min, defaultValue: 0))
      ..add(IntProperty('max', max, defaultValue: 100))
      ..add(IntProperty('step', step, defaultValue: 1))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('unit', unit, defaultValue: ''))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null));
  }
}

class _NumberFieldState extends State<RetroDesktopNumberField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // A number taken. Cleared, the box shows the value again: a stepper always holds one.
  void _changed(double? taken) {
    if (taken == null) {
      _text.text = RawWidgetsLocalizations.of(context)
          .formatDecimal(widget.value.toDouble());
      return;
    }
    widget.onChanged?.call(taken.round());
  }

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the warning sign leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return RetroDesktopFormField(
      errorText: errorText,
      enabled: widget.onChanged != null,
      mergeSemantics: false,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  Widget _built(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final w = widget;
    final digits = RawWidgetsLocalizations.of(context);
    // One row, one height: the two buttons and the value between them all show a button's face height, the buttons
    // square, so the stepper stands level with a button or a field beside it.
    final faceHeight = retroDesktopButtonSurfaceHeight(context);
    final field = RawNumberField(
      value: w.value.toDouble(),
      onChanged: w.onChanged == null ? null : _changed,
      min: w.min.toDouble(),
      max: w.max.toDouble(),
      step: w.step.toDouble(),
      fractionDigits: 0,
      controller: _text,
      semanticLabel: w.labelText,
      semanticFormatterCallback: digits.formatDecimal,
      // The keys stand on the stepper's two ends; where a target is wider than its key it grows toward the value.
      buttonBuilder: (context, button) {
        final off = button.states.contains(WidgetState.disabled);
        return RetroDesktopReach(
          alignment: button.isIncrement
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: MouseRegion(
            cursor: off ? SystemMouseCursors.basic : SystemMouseCursors.click,
            child: AnimatedOpacity(
              duration: RetroDesktopMotion.of(context).state,
              curve: RetroDesktopMotion.of(context).stateCurve,
              opacity: off ? .5 : 1,
              child: retroDesktopSurface(
                states: button.states,
                component: t.stepperTheme.over(
                  RetroDesktopStyle(
                    minimumSize: WidgetStatePropertyAll(
                      retroDesktopStyleBox(
                        [w.style, t.stepperTheme],
                        button.states,
                        Size.square(faceHeight),
                      ),
                    ),
                  ),
                ),
                style: w.style,
                padding: const EdgeInsets.all(RetroDesktopSpacing.s6),
                child: RetroDesktopGlyph(
                  button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                ),
              ),
            ),
          ),
        );
      },
      fieldBuilder: (context, input) => _box(context, t, input, faceHeight),
      // The stepper's node says the number it steps, as the text reads while it is typed; the value's entry stands in
      // a node of its own under it (_NumberInput), so a tap through the semantics tree on a step button lands on no
      // node that takes it in the button's place.
      layoutBuilder: (context, value, decrement, increment) =>
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _text,
            builder: (context, text, row) =>
                Semantics(value: text.text, child: row),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                decrement,
                Flexible(child: value),
                increment,
              ],
            ),
          ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        if (retroDesktopTextOr(w.helper, w.helperText) case final helper?)
          Padding(
            padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
            child: RetroDesktopSlotText(helper, style: t.textTheme.note),
          ),
      ],
    );
  }

  // The sunk box with the value and its unit, ringed while the keys are in it: inside its outline, as rows flush in a
  // group are, since the buttons stand flush on both sides and one drawn after would cover a ring outside. As wide as
  // its value needs, whatever room it is given: it holds the widest value the range allows, so it stays put as it
  // counts. A finger or a pointer anywhere on it, its unit or its reach puts the keys in it, as on a text field.
  Widget _box(
    BuildContext context,
    RetroDesktopThemeData t,
    RawNumberFieldDetails input,
    double faceHeight,
  ) {
    final c = t.colors;
    final w = widget;
    final digits = RawWidgetsLocalizations.of(context);
    final enabled = !input.states.contains(WidgetState.disabled);
    final style = t.textTheme.small.copyWith(color: c.text);
    return _NumberInput(
      input: input,
      enabled: enabled,
      style: style,
      // While the value is wrong (its own error, or a field's round it) the box takes the heavier edge, as a text field's
      // does.
      box: (editable) => retroDesktopErrorEdge(
        t,
        t.shapes.small,
        on: input.states.contains(WidgetState.error),
        child: retroDesktopJoinedRing(
          shape: t.shapes.small,
          focused: input.states.contains(WidgetState.focused),
          // Inside the box's outline and bevel, which it shares with the keys.
          outlineWidth: retroDesktopEdgeWidth(t),
          // Disabled, the value and its box dim with the buttons.
          child: AnimatedOpacity(
            duration: RetroDesktopMotion.of(context).state,
            curve: RetroDesktopMotion.of(context).stateCurve,
            opacity: enabled ? 1 : .5,
            child: retroDesktopSurface(
              states: {if (!enabled) WidgetState.disabled},
              component: t.stepperTheme.over(
                RetroDesktopStyle(
                  backgroundColor: WidgetStatePropertyAll(c.paper),
                  minimumSize: WidgetStatePropertyAll(
                    retroDesktopStyleBox(
                      [w.style, t.stepperTheme],
                      {if (!enabled) WidgetState.disabled},
                      Size(0, faceHeight),
                    ),
                  ),
                ),
              ),
              style: w.style,
              sunken: true,
              padding: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RetroDesktopSpacing.s8,
                ),
                // A one-digit value still gets a box about as wide as the buttons beside it, its figures on its middle;
                // the box as wide as they need, not the row's room.
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 24),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: RetroDesktopSpacing.s6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // The longest value the range allows, in its widest figures, whatever the face's digits.
                            for (final end in {w.min, w.max})
                              for (final figure in ['0', '8'])
                                Visibility.maintain(
                                  visible: false,
                                  child: ExcludeSemantics(
                                    child: Text(
                                      digits
                                          .formatDecimal(end.toDouble())
                                          .replaceAll(RegExp('[0-9]'), figure),
                                      style: t.textTheme.small,
                                    ),
                                  ),
                                ),
                            Positioned.fill(child: editable),
                          ],
                        ),
                        if (w.unit.isNotEmpty)
                          Text(w.unit, style: t.textTheme.note),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The number's own text input: an EditableText with the platform's selection gestures, as a text field's, in a node
// of its own under the number field's, which says the value and steps it. Joined to the stepper's node, the entry's
// tap took a tap through the semantics tree on either step button and put the keys in the box.
class _NumberInput extends StatefulWidget {
  const _NumberInput({
    required this.input,
    required this.enabled,
    required this.style,
    required this.box,
  });

  final RawNumberFieldDetails input;
  final bool enabled;
  final TextStyle style;

  /// The box drawn round the input, given the input: the gestures take the whole box and its reach.
  final Widget Function(Widget editable) box;

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final input = widget.input;
    final platform = RawPlatformScope.of(context);
    return _gestures.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        // A screen reader's tap puts the keys in it, to type. Its node is the entry's reach, as a text field's: the box
        // a press reaches and a screen reader outlines.
        child: Semantics(
          container: true,
          onTap: widget.enabled ? input.focusNode.requestFocus : null,
          // The look's own reach, as a text field's: a press past the box puts the caret at its nearest point.
          child: RetroDesktopReach(
            keepsPoint: true,
            child: widget.box(
              EditableText(
                key: editableTextKey,
                controller: input.controller,
                focusNode: input.focusNode,
                // Disabled, it reads but takes no typing (ui_core keeps the focus out).
                readOnly: !widget.enabled,
                keyboardType: input.keyboardType,
                inputFormatters: input.inputFormatters,
                // Enter takes the number and keeps the focus (not onSubmitted, which restarts the text input in a
                // browser).
                onEditingComplete: input.onEditingComplete,
                style: widget.style,
                textAlign: TextAlign.center,
                selectionColor: c.highlightContainer,
                selectionControls: RetroDesktopTextSelectionControls.of(
                  platform,
                ),
                contextMenuBuilder: RetroDesktopTextContextMenu.editable,
                rendererIgnoresPointer: true,
                cursorColor: c.text,
                backgroundCursorColor: c.textTertiary,
                cursorWidth: t.strokes.regular == 0 ? 1 : t.strokes.regular,
                cursorRadius: Radius.zero,
                cursorOpacityAnimates: false,
                mouseCursor: widget.enabled
                    ? SystemMouseCursors.text
                    : SystemMouseCursors.basic,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupPainter extends RetroDesktopPixelPainter {
  const _GroupPainter(
    this.c,
    this.gapFrom,
    this.gapTo,
    this.shape,
    this.fill,
    this.top,
  );
  final RetroDesktopColors c;
  final double gapFrom, gapTo, top;
  final OutlinedBorder shape;
  final Color? fill;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    // A group box: 1 lp of shade, 1 of light inside it and outside it, broken where its name stands, on any ground.
    final r = px.snap(Rect.fromLTRB(0, top, s.width, s.height));
    if (fill != null) {
      px.canvas.drawPath(shape.getOuterPath(r), Paint()..color = fill!);
    }
    final ordinary =
        shape is RetroDesktopBorder &&
        (shape as RetroDesktopBorder).cut == 0 &&
        shape.side == BorderSide(color: c.bevelDark);
    if (!ordinary) {
      px.canvas.save();
      px.canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Rect.fromLTRB(-4, -4, s.width + 4, s.height + 4))
          ..addRect(
            Rect.fromLTRB(
              gapFrom,
              r.top - 4,
              gapTo,
              r.top + shape.side.width + 2,
            ),
          ),
      );
      shape.paint(px.canvas, r);
      px.canvas.restore();
      return;
    }
    final w = px.hairX, h = px.hair;
    // An etched line, its light a step from its shade away from the light (down and toward the end). Right to left
    // the whole frame is drawn mirrored, its name's gap with it.
    final mirrored = px.litFromRight;
    final gapA = mirrored ? r.left + r.right - gapTo : gapFrom;
    final gapB = mirrored ? r.left + r.right - gapFrom : gapTo;
    void across(double y, Color color, double inL, double inR) {
      final a = px.x(gapA), b = px.x(gapB);
      if (inL < a) px.fillExact(inL, y, a, y + h, color);
      if (b < inR) px.fillExact(b, y, inR, y + h, color);
    }

    px.lit(r, () => _etch(px, r, w, h, across));
  }

  void _etch(
    RetroDesktopPixelGrid px,
    Rect r,
    double w,
    double h,
    void Function(double y, Color color, double inL, double inR) across,
  ) {
    across(r.top, c.bevelDark, r.left, r.right);
    across(r.top + h, c.bevelLight, r.left + w, r.right - w);
    px.fillExact(r.left, r.top + h, r.left + w, r.bottom, c.bevelDark);
    px.fillExact(r.right - w, r.top + h, r.right, r.bottom, c.bevelDark);
    px.fillExact(r.left, r.bottom - h, r.right, r.bottom, c.bevelDark);
    px.fillExact(
      r.left + w,
      r.top + 2 * h,
      r.left + 2 * w,
      r.bottom - h,
      c.bevelLight,
    );
    px.fillExact(r.right, r.top + h, r.right + w, r.bottom + h, c.bevelLight);
    px.fillExact(r.left + w, r.bottom, r.right + w, r.bottom + h, c.bevelLight);
  }

  @override
  bool shouldRepaint(_GroupPainter o) =>
      o.c != c ||
      o.gapFrom != gapFrom ||
      o.gapTo != gapTo ||
      o.shape != shape ||
      o.fill != fill ||
      o.top != top;
}

class _GroupLayout extends MultiChildRenderObjectWidget {
  const _GroupLayout({
    required this.c,
    required this.padding,
    required super.children,
  });
  final RetroDesktopColors c;
  final EdgeInsets padding;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGroup(c, Directionality.of(context), padding);
  @override
  void updateRenderObject(BuildContext context, _RenderGroup o) {
    o
      ..c = c
      ..direction = Directionality.of(context)
      ..padding = padding
      ..markNeedsLayout();
  }
}

class _GroupData extends ContainerBoxParentData<RenderBox> {}

/// A group box's frame stops where its name stands, so it needs no background colour behind the name.
class _RenderGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GroupData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GroupData> {
  _RenderGroup(this.c, this.direction, this.padding);
  RetroDesktopColors c;
  TextDirection direction;
  double _gapFrom = 0, _gapTo = 0, rimTop = 10;
  EdgeInsets padding;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GroupData) child.parentData = _GroupData();
  }

  @override
  void performLayout() {
    final label = firstChild!;
    final body = childAfter(label)!;
    final w = constraints.maxWidth;
    label.layout(
      BoxConstraints(maxWidth: math.max(0, w - padding.horizontal - 4)),
      parentUsesSize: true,
    );
    final top = math.max(padding.top, label.size.height + padding.top - 18);
    rimTop = label.size.height / 2 + 1;
    final room = constraints.hasBoundedHeight
        ? math.max(0.0, constraints.maxHeight - top - padding.bottom)
        : double.infinity;
    body.layout(
      BoxConstraints(
        minWidth: math.max(0, w - padding.horizontal),
        maxWidth: math.max(0, w - padding.horizontal),
        minHeight: constraints.hasTightHeight ? room : 0,
        maxHeight: room,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(w, top + body.size.height + padding.bottom),
    );
    final rtl = direction == TextDirection.rtl;
    // The name stands on its rows' keyline.
    final labelX = rtl ? w - padding.right - label.size.width : padding.left;
    (label.parentData as _GroupData).offset = Offset(labelX, 1);
    (body.parentData as _GroupData).offset = Offset(padding.left, top);
    _gapFrom = labelX - 6;
    _gapTo = labelX + label.size.width + 6;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final d = child.parentData! as _GroupData;
    transform.translateByDouble(d.offset.dx, d.offset.dy, 0, 1);
  }

  double get gapFrom => _gapFrom;
  double get gapTo => _gapTo;
}

/// A named group inside a window: an etched frame, its name standing in the line. It takes no background colour, so it
/// stands on the machine and on paper alike.
///
/// ```dart
/// RetroDesktopGroupBox(title: Text('Checklist'), icon: Icon(RetroDesktopGlyphs.listChecks), count: Text('6 of 10'), child: list)
/// ```
class RetroDesktopGroupBox extends StatelessWidget {
  /// Creates a [RetroDesktopGroupBox].
  const RetroDesktopGroupBox({
    super.key,
    this.style,
    required this.title,
    required this.child,
    this.icon,
    this.count,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;

  /// The heading displayed above the content.
  final Widget title;

  /// The glyph shown with the content.
  final Widget? icon;

  /// After the name, in the highlight.
  final Widget? count;

  /// The widget displayed inside this part.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first(
          [style, t.groupBoxTheme, t.cardTheme],
          get,
          const {},
        );
    final text = t.textTheme
        .pixel(16, 18)
        .merge(slot((s) => s.textStyle))
        .copyWith(color: slot((s) => s.foregroundColor));
    final side =
        slot((s) => s.side) ??
        BorderSide(
          color: slot((s) => s.sideColor) ?? c.bevelDark,
          width: t.strokes.regular,
        );
    final outline = t.shapes
        .styled(
          slot((s) => s.shape),
          t.shapes.medium,
          radius: slot((s) => s.borderRadius),
          corners: slot((s) => s.corners),
          textDirection: Directionality.of(context),
        )
        .copyWith(side: side);
    final padding = t.density.apply(
      slot((s) => s.padding) ??
          const EdgeInsets.fromLTRB(
            RetroDesktopSpacing.s14 + RetroDesktopSpacing.px,
            RetroDesktopSpacing.s32 + RetroDesktopSpacing.px,
            RetroDesktopSpacing.s14 + RetroDesktopSpacing.px,
            RetroDesktopSpacing.s14 + RetroDesktopSpacing.px,
          ),
      Directionality.of(context),
    );
    // To the window the group is its frame; inside, its name and its rows share keylines (ui_core's alignment.dart).
    return ConstrainedBox(
      constraints: retroDesktopStyleSizes([
        style,
        t.groupBoxTheme,
        t.cardTheme,
      ], const {}),
      child: _GroupFrame(
        c: c,
        shape: outline,
        fill: slot((s) => s.backgroundColor),
        child: _GroupLayout(
          c: c,
          padding: padding,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  retroDesktopGlyph(
                    icon,
                    size: slot((s) => s.iconSize) ?? 16,
                    color: slot((s) => s.foregroundColor) ?? c.text,
                  ),
                  const SizedBox(width: RetroDesktopSpacing.s8),
                ],
                Flexible(
                  child: RetroDesktopSlotText(
                    title,
                    style: text,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: RetroDesktopSpacing.s8),
                  RetroDesktopSlotText(
                    count!,
                    // A count is a fact about the group, not a selection:
                    // quiet ink, the accent kept for what is chosen or now.
                    style: text.copyWith(
                      color: slot((s) => s.foregroundColor) ?? c.textSecondary,
                    ),
                    maxLines: 1,
                  ),
                ],
              ],
            ),
            child,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        StringProperty(
          'count',
          retroDesktopPlainText(count),
          defaultValue: null,
        ),
      );
  }
}

/// Paints the frame from the layout's own numbers, behind it.
class _GroupFrame extends SingleChildRenderObjectWidget {
  const _GroupFrame({
    required this.c,
    required this.shape,
    this.fill,
    required Widget super.child,
  });
  final RetroDesktopColors c;
  final OutlinedBorder shape;
  final Color? fill;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGroupFrame(c, shape, fill)
        ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
  @override
  void updateRenderObject(BuildContext context, _RenderGroupFrame o) {
    o
      ..c = c
      ..shape = shape
      ..fill = fill
      ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..markNeedsPaint();
  }
}

class _RenderGroupFrame extends RenderRetroDesktopPixelPaint {
  _RenderGroupFrame(this.c, this.shape, this.fill)
    : super(_GroupPainter(c, 0, 0, shape, fill, 10), false);
  RetroDesktopColors c;
  OutlinedBorder shape;
  Color? fill;
  @override
  void paint(PaintingContext context, Offset offset) {
    final group = child;
    if (group is _RenderGroup) {
      paintWith(
        _GroupPainter(c, group.gapFrom, group.gapTo, shape, fill, group.rimTop),
      );
    }
    super.paint(context, offset);
  }
}

/// One folder tab: its name and its count.
class RetroDesktopFolderTab {
  /// Creates a [RetroDesktopFolderTab].
  const RetroDesktopFolderTab(this.label, {this.count, this.key});

  /// The visible or accessible name of this part.
  final String label;

  /// The count displayed by this part.
  final String? count;

  /// The stable identity of this item.
  final Key? key;
}

/// Folder tabs over a panel. The open tab stands taller and joins the panel. They keep their widths: if a phone is too
/// narrow for them all they scroll sideways, rather than crush.
///
/// ```dart
/// RetroDesktopTabBar(tabs: const [Text('Today'), Text('Later')], onChanged: (i) {}, selectedIndex: 0, counts: ['6', '5'], child: list)
/// ```
class RetroDesktopTabBar extends StatefulWidget implements RetroDesktopFlush {
  /// Creates a [RetroDesktopTabBar].
  const RetroDesktopTabBar({
    super.key,
    required this.tabs,
    this.child,
    this.selectedIndex = 0,
    this.onChanged,
    this.semanticLabel,
    this.counts = const [],
    this.style,
  }) : assert(selectedIndex >= 0);

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The tabs in reading order: each a [Text], drawn in the tab's capitals, or any widget, laid out as given.
  final List<Widget> tabs;

  /// The index of the currently selected item.
  final int selectedIndex;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<int>? onChanged;

  /// The widget displayed inside this part.
  final Widget? child;

  /// The visible or accessible name of this part.
  final String? semanticLabel;

  /// Each tab's count, shown after its text; null (or a shorter list) shows none.
  final List<String?> counts;
  @override
  State<RetroDesktopTabBar> createState() => _TabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        IterableProperty<String?>('counts', counts, defaultValue: const []),
      );
  }
}

// Clips an overflowing tab strip to its whole tabs.
class _WholeTabs extends CustomClipper<Rect> {
  _WholeTabs(this.clip, Listenable reclip) : super(reclip: reclip);
  final Rect? Function(Size size) clip;

  @override
  Rect getClip(Size size) => clip(size) ?? Offset.zero & size;

  @override
  bool shouldReclip(_WholeTabs oldClipper) => true;
}

// The tabs on ui_core's RawTabBar: one tab stop on the open tab, the arrows along the row (mirrored right to left,
// wrapping), Home and End, a tab chosen as the keys reach it, a screen reader's tab bar of tabs ("Tab 1 of 3"), and
// the open tab brought whole into view. The look paints each folder tab, and keeps its own arrows and its strip of
// whole tabs when they overflow. The bar is controlled: the open tab is [RetroDesktopTabBar.selectedIndex].
class _TabBarState extends State<RetroDesktopTabBar>
    with TickerProviderStateMixin {
  RawTabController? _controller;
  final _metrics = ValueNotifier(0);
  // The strip's room, from its scroll view: no tab stands wider (a longer label ends in an ellipsis).
  final _room = ValueNotifier<double?>(null);
  // The scroller keeps its place when the arrows come and go around it.
  final _scroller = GlobalKey();
  final List<GlobalKey> _tabKeys = [];

  // A change of tab, and the strip brought to it, are at once while the theme's move is zero (the default and Reduce
  // Motion), else on ui_core's spring within it.
  RawTabController _controllerFor(BuildContext context) {
    final length = widget.tabs.length;
    final at = length == 0 ? 0 : widget.selectedIndex.clamp(0, length - 1);
    final current = _controller;
    if (current != null && current.length == length) {
      if (current.index != at) current.index = at;
      return current;
    }
    current?.removeListener(_chosen);
    // Disposed after this frame: the bar still listens until it rebuilds.
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => current.dispose());
    }
    final move = RetroDesktopMotion.of(context).move;
    return _controller = RawTabController(
      motion: RawMotion.spring(
        dampingRatio: 1,
        stiffness: move == Duration.zero
            ? 1e8
            : retroDesktopRouteStiffness(move),
      ),
      length: length,
      initialIndex: at,
      vsync: this,
    )..addListener(_chosen);
  }

  // ui_core chose a tab (a press, the keys): reported, and the bar held at the caller's choice until it changes it.
  void _chosen() {
    final c = _controller!;
    if (c.index == widget.selectedIndex) return;
    widget.onChanged?.call(c.index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _controller != c) return;
      final at = widget.selectedIndex;
      if (c.index != at && at < c.length) c.index = at;
    });
  }

  @override
  void dispose() {
    _controller
      ?..removeListener(_chosen)
      ..dispose();
    _metrics.dispose();
    _room.dispose();
    super.dispose();
  }

  // The strip's scroll, ui_core's bar's own: found from the notes its scroll view sends (after layout, or as it
  // moves), never looked up while the tree builds.
  ScrollPosition? _strip;

  // The bar's own width, arrows included.
  double _wide = 0;
  ScrollPosition? get _position {
    final p = _strip;
    return p != null && p.hasContentDimensions && p.hasPixels ? p : null;
  }

  // Each tab's run along the strip, start edge to end edge, in scroll offsets.
  List<(double, double)> _spans() {
    final view = _scroller.currentContext?.findRenderObject();
    final p = _position;
    if (view is! RenderBox || !view.hasSize || p == null) {
      return const [];
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final w = view.size.width;
    final at = p.pixels;
    final spans = <(double, double)>[];
    for (final key in _tabKeys.take(widget.tabs.length)) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize || !box.attached) continue;
      final left = box.localToGlobal(Offset.zero, ancestor: view).dx;
      final right = left + box.size.width;
      spans.add(
        rtl ? (w - right + at, w - left + at) : (left + at, right + at),
      );
    }
    return spans;
  }

  // An arrow brings the next tab cut at the edge whole into view at the strip's start (or, back, the run of tabs
  // before the first whole one to its end).
  void _step(int by) {
    final p = _position;
    if (p == null) return;
    final spans = _spans();
    final room = p.viewportDimension;
    double to;
    if (spans.isEmpty) {
      to = p.pixels + by * room * .75;
    } else if (by > 0) {
      final cut = spans.where((s) => s.$2 > p.pixels + room + .5);
      to = cut.isEmpty ? p.maxScrollExtent : cut.first.$1;
    } else {
      final first = spans.firstWhere(
        (s) => s.$1 >= p.pixels - .5,
        orElse: () => spans.first,
      );
      to = spans.firstWhere((s) => s.$1 >= first.$1 - room - .5).$1;
    }
    p.jumpTo(to.clamp(0, p.maxScrollExtent));
  }

  // The strip shows whole tabs only: a tab cut at the edge would leave a sliver of one stroke of its words before the
  // arrows, read as broken.
  Rect? _wholeTabs(Size size) {
    final p = _position;
    if (p == null) return null;
    final whole = [
      for (final s in _spans())
        if (s.$1 >= p.pixels - .5 &&
            s.$2 <= p.pixels + p.viewportDimension + .5)
          s,
    ];
    if (whole.isEmpty) return null;
    final from = whole.first.$1 - p.pixels;
    final to = whole.last.$2 - p.pixels;
    return Directionality.of(context) == TextDirection.rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
        : Rect.fromLTRB(from, 0, to, size.height);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabs.isEmpty ||
          (widget.selectedIndex >= 0 &&
              widget.selectedIndex < widget.tabs.length),
    );
    while (_tabKeys.length < widget.tabs.length) {
      _tabKeys.add(GlobalKey());
    }
    final controller = _controllerFor(context);
    final t = RetroDesktopTheme.of(context);
    final words = RetroDesktopLocalizations.of(context);
    final selectedFill =
        RetroDesktopStyle.first<Color>(
          [widget.style, t.tabBarTheme, t.cardTheme],
          (s) => s.backgroundColor,
          {WidgetState.selected},
        ) ??
        (t.chisel ? t.colors.platinum : t.colors.platinumLight);
    // Platinum rounds a tab's top corners as it rounds its buttons; Chisel's
    // folder tabs are square.
    final buttonShape = t.shapes.button;
    final OutlinedBorder? tabShape = t.chisel
        ? null
        : buttonShape is RoundedRectangleBorder
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: buttonShape.borderRadius
                  .resolve(Directionality.of(context))
                  .topLeft,
            ),
          )
        : null;
    final tabSide =
        RetroDesktopStyle.first<BorderSide>(
          [widget.style, t.tabBarTheme],
          (s) => s.side,
          {WidgetState.selected},
        ) ??
        BorderSide(width: t.strokes.regular);
    final panelSide =
        RetroDesktopStyle.first<BorderSide>(
          [t.cardTheme],
          (s) => s.side,
          const {},
        ) ??
        BorderSide(width: t.strokes.regular);
    final join =
        (math.max(tabSide.strokeInset, panelSide.strokeInset) +
                t.strokes.hairline +
                1)
            .ceilToDouble();
    // The panel's rule: a closed tab's foot stands on it (its own bottom
    // outline over the rule, one line, not two), and the open tab's sides stop
    // there.
    final rule = math
        .min(tabSide.strokeInset, panelSide.strokeInset)
        .ceilToDouble();
    String? countOf(int i) =>
        i < widget.counts.length ? widget.counts[i] : null;
    final bar = RawTabBar(
      controller: controller,
      isScrollable: true,
      semanticLabel: widget.semanticLabel ?? words.tabs,
      tabs: [
        for (var i = 0; i < widget.tabs.length; i++)
          RawTab(
            // A screen reader hears the count after the name, as it reads.
            label: countOf(i) == null
                ? retroDesktopPlainText(widget.tabs[i]) ?? ''
                : '${retroDesktopPlainText(widget.tabs[i]) ?? ''} ${countOf(i)}',
            enabled: widget.onChanged != null,
          ),
      ],
      // Every tab stands as tall as the open one: a closed tab's face stands at its foot, on the panel's rule.
      tabBuilder: (context, tab, details) {
        final i = details.index;
        final selected = details.states.contains(WidgetState.selected);
        final count = countOf(i);
        return KeyedSubtree(
          key: _tabKeys[i],
          child: retroDesktopPressChrome(
            context,
            details.states,
            alignment: Alignment.bottomCenter,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: !selected && widget.child != null ? join - rule : 0,
                ),
                // The tab's own face, not the panel's rule that shows
                // under a closed tab, is what its label is centred on.
                child: RetroDesktopFaceBounds(
                  child: retroDesktopJoinedRing(
                    shape: tabShape ?? const RoundedRectangleBorder(),
                    outlineWidth: retroDesktopEdgeWidth(t),
                    child: retroDesktopSurface(
                      openBottom: selected && widget.child != null,
                      openDepth: join - rule,
                      states: details.states,
                      component: t.tabBarTheme.over(
                        RetroDesktopStyle(
                          backgroundColor: WidgetStatePropertyAll(
                            selected ? selectedFill : t.colors.platinumDark,
                          ),
                          shape: tabShape == null
                              ? null
                              : WidgetStatePropertyAll(tabShape),
                          // A closed tab's words in full ink, as the
                          // period's were: grey type means
                          // unavailable (the state law).
                          foregroundColor: WidgetStatePropertyAll(
                            t.colors.text,
                          ),
                          textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
                        ),
                      ),
                      style: widget.style,
                      // The chosen tab stands 4 taller, all of it above
                      // its words: every label keeps one centre line.
                      padding: EdgeInsets.fromLTRB(
                        12,
                        selected ? 10 : 6,
                        12,
                        selected && widget.child != null ? 6 + join : 6,
                      ),
                      // A tab stands no wider than the strip: a label longer than its room ends in an
                      // ellipsis (a screen reader hears it whole, the tab's label), never cut mid-word at the
                      // strip's edge.
                      child: ValueListenableBuilder<double?>(
                        valueListenable: _room,
                        builder: (context, room, row) => ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.max(
                              0,
                              (room ?? MediaQuery.widthOf(context)) - 32,
                            ),
                          ),
                          child: row,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: RetroDesktopCaps(
                                RetroDesktopSlotText(
                                  widget.tabs[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (count != null) ...[
                              const SizedBox(width: RetroDesktopSpacing.s6),
                              RetroDesktopCaps(Text(count)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // Tabs too wide for their room scroll sideways, and then show it: a pair of
    // arrows at the row's end, as a tab control did when its tabs overflowed
    // (a tab cut at the edge, alone, read as broken).
    final tabs = ListenableBuilder(
      listenable: _metrics,
      builder: (context, child) {
        final p = _position;
        // The arrows take some of the room, so the tabs are held against the
        // whole of it: tabs that have come to fit (in a wider window, or in a
        // font that arrived) stand without them again.
        if (p == null ||
            p.maxScrollExtent <= 0 ||
            p.maxScrollExtent + p.viewportDimension <= _wide) {
          return child!;
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: ClipRect(
                clipper: _WholeTabs(_wholeTabs, _metrics),
                child: child!,
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 2,
                bottom: widget.child != null ? join : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: RetroDesktopSpacing.s2,
                children: [
                  RetroDesktopIconButton(
                    const RetroDesktopGlyph(RawGlyph.chevronStart),
                    semanticLabel: words.earlierTabs,
                    size: RetroDesktopButtonSize.small,
                    onPressed: p.pixels > 0 ? () => _step(-1) : null,
                  ),
                  RetroDesktopIconButton(
                    const RetroDesktopGlyph(RawGlyph.chevronEnd),
                    semanticLabel: words.laterTabs,
                    size: RetroDesktopButtonSize.small,
                    onPressed: p.pixels < p.maxScrollExtent
                        ? () => _step(1)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        );
      },
      // The strip's moves and measures, heard from ui_core's scroll view.
      child: NotificationListener<Notification>(
        key: _scroller,
        onNotification: (note) {
          final from = switch (note) {
            ScrollMetricsNotification(:final context) => context,
            ScrollUpdateNotification(:final context?) => context,
            _ => null,
          };
          if (from != null && from.mounted) {
            _strip = Scrollable.maybeOf(from)?.position;
            if (this.context.findRenderObject() case final RenderBox box
                when box.hasSize) {
              _wide = box.size.width;
            }
            _metrics.value++;
            final strip = _strip;
            if (strip != null && strip.hasViewportDimension) {
              _room.value = strip.viewportDimension;
            }
          }
          return false;
        },
        child: bar,
      ),
    );
    // For ui_core's keyline check: the row of tabs is one item to what holds it, and the panel is a section of its own.
    final strip = tabs;
    if (widget.child == null) return strip;
    return _JoinedTabPanel(
      overlap: widget.tabs.isEmpty ? 0 : join,
      header: strip,
      // The panel, its frame included, is the section: its frame stands on
      // the holder's keyline, its contents on the frame's own.
      panel: retroDesktopSurface(
        states: const {},
        component: t.cardTheme,
        style: RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(selectedFill),
        ),
        scale: RetroDesktopSurfaceScale.surface,
        padding: const EdgeInsets.all(
          RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
        ),
        child: widget.child!,
      ),
    );
  }
}

// Paint the panel first so the raised selected tab opens its top rule. The
// shared column supplies measured layout/intrinsics; hit tests follow paint.
class _JoinedTabPanel extends RetroDesktopColumn {
  _JoinedTabPanel({
    required double overlap,
    required Widget header,
    required Widget panel,
  }) : super(gap: -overlap, children: [header, panel]);
  @override
  RenderRetroDesktopColumn createRenderObject(BuildContext context) =>
      _RenderJoinedTabPanel(gap, Directionality.of(context));
}

class _RenderJoinedTabPanel extends RenderRetroDesktopColumn {
  _RenderJoinedTabPanel(double gap, TextDirection direction)
    : super(gap, null, null, direction);
  @override
  void paint(PaintingContext context, Offset offset) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final current = child;
      if (result.addWithPaintOffset(
        offset: (current.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, local) => current.hitTest(result, position: local),
      )) {
        return true;
      }
    }
    return false;
  }
}

double _wholeWidth(String text, TextStyle style, TextScaler scaler) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final width = tp.width;
  tp.dispose();
  return width;
}
