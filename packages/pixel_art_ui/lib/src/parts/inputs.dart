import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus.dart';
import 'text_field.dart';

// The glyph keys inside a well are a line of words high, so the well keeps
// its height: fourteen art pixels square.
const int _glyphKey = 14;

/// A glyph key's face in [states]: the glyph alone, a dither of the well's
/// band under it when hovered (denser when held), the corner brackets round
/// it when focused.
class _GlyphKeyFace extends StatelessWidget {
  const _GlyphKeyFace({
    required this.icon,
    required this.states,
    required this.layers,
  });

  final Widget icon;
  final Set<WidgetState> states;
  final List<PixelStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    final look = PixelStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final selected = states.contains(WidgetState.selected);
    final ink = disabled
        ? c.textFaint
        : look.glyph(hovered || pressed || selected ? c.text : c.textMuted);
    final under = look.overlayColor?.resolve(states) ?? c.well.band;
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      child: PixelPaint(
        size: (_glyphKey, _glyphKey),
        painter: (canvas) {
          if (disabled || !(hovered || pressed)) return;
          canvas.ditherShape(
            PixelShape.box(_glyphKey, _glyphKey, PixelCorners.small),
            under,
            pressed ? 16 : 8,
          );
        },
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: icon,
          ),
        ),
      ),
    );
  }
}

/// A glyph key inside a field's well: a search's clear key, a password's
/// eye, an app's own. The glyph alone, a dither under it when hovered or
/// held, the corner brackets round it when focused; a line of words high,
/// so the well keeps its height. Put it in [PixelTextField.trailing] (or
/// `leading`).
///
/// ```dart
/// PixelTextField(labelText: 'Link', trailing: PixelFieldButton(icon: const PixelIcon(PixelIcons.link), semanticLabel: 'Copy', onPressed: copy))
/// ```
///
/// {@category Forms}
class PixelFieldButton extends StatelessWidget {
  /// A key showing [icon].
  const PixelFieldButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.style,
  });

  /// Its glyph: usually a [PixelIcon].
  final Widget icon;

  /// Called on a tap, Enter or Space; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether it is a toggle and on: its glyph inked; null, not a toggle.
  final bool? selected;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, for each state: the glyph (`iconColor`, `foregroundColor`),
  /// the dither under it (`overlayColor`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `foregroundColor`, `iconColor`, `overlayColor` and
  /// `mouseCursor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    semanticLabel: semanticLabel,
    selected: selected ?? false,
    semanticSelected: selected,
    mouseCursor: pixelPressCursor([style]),
    builder: (context, states, _) =>
        _GlyphKeyFace(icon: icon, states: states, layers: [style]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool?>('selected', selected, defaultValue: null),
      );
  }
}

/// A search field: a text field with the magnifier at its start and, while
/// it holds words, a clear key at its end. Enter searches.
///
/// ```dart
/// PixelSearchField(hintText: 'Title or author', onChanged: (q) => setState(() => query = q))
/// ```
///
/// {@category Forms}
class PixelSearchField extends StatefulWidget {
  /// A search field.
  const PixelSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The words; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words over the well.
  final String? labelText;

  /// The words in an empty well.
  final String? hintText;

  /// Its name for a screen reader when there is no [labelText]; the
  /// localized "Search" when both are null.
  final String? semanticLabel;

  /// Called as the words change (and with an empty string when cleared).
  final ValueChanged<String>? onChanged;

  /// Called when the reader searches.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.textFieldStyle], as
  /// [PixelTextField.style] reads them; the magnifier and the clear key take
  /// its `iconColor`.
  final PixelStyle? style;

  @override
  State<PixelSearchField> createState() => _PixelSearchFieldState();
}

class _PixelSearchFieldState extends State<PixelSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(PixelSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return PixelTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      hintText: widget.hintText,
      semanticLabel:
          widget.semanticLabel ??
          (widget.labelText == null ? words.searchFieldLabel : null),
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      style: widget.style,
      leading: const PixelIcon(PixelIcons.search),
      trailing: _controller.text.isEmpty || !widget.enabled
          ? null
          : PixelFieldButton(
              icon: const PixelIcon(PixelIcons.close),
              semanticLabel: words.clearButtonTooltip,
              style: widget.style,
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            ),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}

/// A password field: the words hidden as dots, an eye at its end that
/// shows them (and hides them again).
///
/// ```dart
/// PixelPasswordField(labelText: 'Password', controller: password)
/// ```
///
/// {@category Forms}
class PixelPasswordField extends StatelessWidget {
  /// A password field.
  const PixelPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.required = false,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.style,
  });

  /// The words; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words over the well.
  final String? labelText;

  /// The words in an empty well.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// Called as the words change.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Checks the words in a `RawForm`, as [PixelTextField.validator].
  final FormFieldValidator<String>? validator;

  /// Called with the words when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Whether an answer is required.
  final bool required;

  /// Whether it takes input.
  final bool enabled;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// Overrides, over [PixelThemeData.textFieldStyle], as
  /// [PixelTextField.style] reads them; the eye takes its `iconColor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => PixelTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator,
      onSaved: onSaved,
      required: required,
      enabled: enabled,
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      style: style,
      trailing: PixelFieldButton(
        icon: PixelIcon(
          password.obscured ? PixelIcons.reveal : PixelIcons.conceal,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        style: style,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );
}

/// A one-time code: a row of small wells, a figure each. The well the next
/// figure goes in carries the corner brackets and the caret; a hidden code
/// shows a block for each figure. Pasting a whole code fills every well.
///
/// ```dart
/// PixelOtpField(labelText: 'Code from the app', onCompleted: verify)
/// ```
///
/// {@category Forms}
class PixelOtpField extends StatelessWidget {
  /// A code of [length] figures.
  const PixelOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.labelText,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// How many figures.
  final int length;

  /// Holds the figures; the field keeps its own when null.
  final RawOtpController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Called as the figures change.
  final ValueChanged<String>? onChanged;

  /// Called once every well holds a figure.
  final ValueChanged<String>? onCompleted;

  /// The words over the wells.
  final String? labelText;

  /// Help under the wells.
  final String? helperText;

  /// What is wrong with the code, under the wells.
  final String? errorText;

  /// Whether the figures show as blocks.
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader calls it when there is no [labelText]; null reads
  /// the localized "One-time code".
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.otpFieldStyle] (then
  /// [PixelThemeData.textFieldStyle]), for each well's state (the one the
  /// next figure goes in focused): its face (`backgroundColor`), outline
  /// (`sideColor`), figure (`foregroundColor`, `textStyle`) and size
  /// (`minimumSize`, 14 by 20 art pixels of its own).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `minimumSize` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final layers = [style, theme.otpFieldStyle, theme.textFieldStyle];
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      // The wells sit at the start, as a field's words do.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawOtpField(
          length: length,
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          onCompleted: onCompleted,
          isError: enabled && errorText != null,
          obscureText: obscureText,
          enabled: enabled,
          autofocus: autofocus,
          semanticLabel: semanticLabel,
          layoutBuilder: (context, slots) => Wrap(
            spacing: grid.art(3),
            runSpacing: grid.art(3),
            children: slots,
          ),
          slotBuilder: (context, slot) => _OtpWell(slot: slot, layers: layers),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

class _OtpWell extends StatelessWidget {
  const _OtpWell({required this.slot, required this.layers});

  final RawOtpSlot slot;
  final List<PixelStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final here = slot.active && slot.focused;
    final look = PixelStyleOf(layers, {
      if (!slot.enabled) WidgetState.disabled,
      if (here) WidgetState.focused,
      if (slot.isError) WidgetState.error,
    });
    final words = look.text(theme.textTheme.body);
    final ink = slot.enabled ? look.words(c.text) : c.textFaint;
    final (w, h) = look.artMinimumSize(grid) ?? (14, 20);
    // Large text widens the wells with the figures.
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final width = math.max(w, (w * scale).ceil());
    final shown = slot.character;
    return PixelFocusMark(
      shown: here,
      child: PixelPaint(
        minSize: (width, h),
        painter: (canvas) {
          canvas.well(
            colors: c,
            effects: theme.effects,
            corner: PixelCorners.small,
            disabled: !slot.enabled,
            error: slot.isError,
            fill: slot.enabled ? look.backgroundColor : null,
            edge: look.sideColor,
          );
          final mx = canvas.width ~/ 2;
          final my = canvas.height ~/ 2;
          if (shown.isNotEmpty && slot.obscured) {
            canvas.rect(mx - 2, my - 2, 4, 4, ink);
          } else if (shown.isEmpty && here) {
            // The caret: one art pixel wide, steady.
            canvas.rect(mx, my - 5, 1, 10, ink);
          }
        },
        child: shown.isEmpty || slot.obscured
            ? null
            : Padding(
                padding: EdgeInsets.symmetric(vertical: grid.art(3)),
                child: pixelLabel(
                  Text(shown),
                  style: words,
                  color: ink,
                  alignment: AlignmentDirectional.center,
                ),
              ),
      ),
    );
  }
}

/// A number with steps: the figure typed in a well, a minus and a plus key
/// at its end. Up and Down step it, Page Up and Page Down by ten steps,
/// Home and End go to [min] and [max]; holding a key repeats.
///
/// ```dart
/// PixelNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: (v) => setState(() => copies = v))
/// ```
///
/// {@category Forms}
class PixelNumberField extends StatelessWidget {
  /// A number field showing [value].
  const PixelNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The number shown; null, empty.
  final double? value;

  /// Called with the number as it is taken, or null when cleared; null
  /// turns the field off.
  final ValueChanged<double?>? onChanged;

  /// The least value; null, none.
  final double? min;

  /// The greatest value; null, none.
  final double? max;

  /// What a step moves by.
  final double step;

  /// What Page Up and Page Down move by; null, ten steps.
  final double? pageStep;

  /// The decimals a typed number keeps; null, as many as [step] has.
  final int? fractionDigits;

  /// The words the well edits; null, its own.
  final TextEditingController? controller;

  /// The well's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// The words over the well.
  final String? labelText;

  /// The words in an empty well.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// How a screen reader says a value ("3 copies"); null, the figure.
  final String Function(double value)? semanticFormatterCallback;

  /// Overrides, over [PixelThemeData.numberFieldStyle], for the minus and
  /// plus keys in each state, as [PixelFieldButton.style] reads them. The
  /// well is a text field's, under [PixelThemeData.textFieldStyle].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final layers = [style, theme.numberFieldStyle];
    final enabled = onChanged != null;
    // The keys sit inside the well's end: room is kept for them there.
    final keys = 2 * _glyphKey + 3;
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        mouseCursor: pixelPressCursor(layers),
        fieldBuilder: (context, field) => PixelTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
          trailing: SizedBox(width: grid.art(keys)),
        ),
        buttonBuilder: (context, button) => _GlyphKeyFace(
          icon: PixelIcon(
            button.isIncrement ? PixelIcons.add : PixelIcons.remove,
          ),
          states: button.states,
          layers: layers,
        ),
        layoutBuilder: (context, field, decrement, increment) => Stack(
          children: [
            field,
            PositionedDirectional(
              // The well's end room (4) and its top room (3), in art pixels.
              end: grid.art(4),
              top: grid.art(3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [decrement, const PixelGapX(3), increment],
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}
