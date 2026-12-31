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
import 'field_rows.dart';
import 'focus.dart';
import 'select.dart';
import 'text_field.dart';

// The glyph keys inside a well are a line of words high, so the well keeps
// its height: fourteen art pixels square.
const int _glyphKey = 14;

/// A small button in a field: only an icon, with a background when hovered or
/// pressed.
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

/// A small button at the start or the end of a field, such as one that clears
/// it.
///
/// Give it to [PixelTextField.leading] or [PixelTextField.trailing].
///
/// ```dart
/// PixelTextField(labelText: 'Link', trailing: PixelFieldButton(icon: const PixelIcon(PixelIcons.link), semanticLabel: 'Copy', onPressed: copy))
/// ```
///
/// {@category Forms}
class PixelFieldButton extends StatelessWidget {
  /// A button with [icon].
  const PixelFieldButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.style,
  });

  /// The icon, such as a [PixelIcon].
  final Widget icon;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is on, for a button that switches something on and off; null
  /// for any other.
  final bool? selected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style.
  ///
  /// Uses only `foregroundColor`, `iconColor`, `overlayColor` and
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
    builder: (context, states, _) => RawTapTargetPadding(
      child: _GlyphKeyFace(icon: icon, states: states, layers: [style]),
    ),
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

/// A search field, with a button that clears it once it has text.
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

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader; "Search" when this and [labelText] are null.
  final String? semanticLabel;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, as in [PixelTextField.style]. The `iconColor` is also that of
  /// its icon and its clear button.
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
    return RawEscapeClears(
      child: PixelTextField(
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
      ),
    );
  }
}

/// A text field for a password, with a button to show it.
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

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Its style, as in [PixelTextField.style]. The `iconColor` is also that of
  /// its button.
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

/// A field for a one-time code, with a box for each digit. Pasting fills them
/// all.
///
/// ```dart
/// PixelOtpField(labelText: 'Code from the app', onCompleted: verify)
/// ```
///
/// {@category Forms}
class PixelOtpField extends StatelessWidget {
  /// A field for a code of [length] digits.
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

  /// How many digits the code has.
  final int length;

  /// The controller; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the digits typed so far.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether the digits are hidden.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader, when there is no [labelText]; "One-time
  /// code" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.otpFieldStyle], then
  /// [PixelThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `minimumSize`, `textStyle` and `slots`.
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
    final shown = slot.character;
    return PixelFocusMark(
      shown: here,
      child: PixelPaint(
        minSize: look.artMinimumSize(grid) ?? (14, 20),
        painter: (canvas) {
          canvas.well(
            colors: c,
            effects: look.relief(theme.relief),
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
        // Every well as large as a wide letter in its type (an unseen W
        // under the figure), so empty and filled wells match at any size.
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: grid.art(3),
            vertical: grid.art(3),
          ),
          child: pixelLabel(
            Stack(
              alignment: Alignment.center,
              children: [
                const Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text('W'),
                ),
                if (shown.isNotEmpty && !slot.obscured) Text(shown),
              ],
            ),
            style: words,
            color: ink,
            alignment: AlignmentDirectional.center,
          ),
        ),
      ),
    );
  }
}

/// A text field for a number, with buttons for less and more.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// PixelNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: (v) => setState(() => copies = v))
/// ```
///
/// {@category Forms}
class PixelNumberField extends StatelessWidget {
  /// A number field with [value].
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

  /// The number; null for none.
  final double? value;

  /// Called with the new number, or with null when the field is cleared; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number; no limit when null.
  final double? min;

  /// The highest number; no limit when null.
  final double? max;

  /// How much a button or an arrow key changes the number.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// How many decimals a typed number keeps; as many as [step] has when null.
  final int? fractionDigits;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "3 copies"; null reads only
  /// the number.
  final String Function(double value)? semanticFormatterCallback;

  /// The style of its two buttons, over [PixelThemeData.numberFieldStyle], as
  /// in [PixelFieldButton.style]. The field itself has
  /// [PixelThemeData.textFieldStyle].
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
              // The well's end room, in art pixels; level with the figure.
              end: grid.art(4),
              top: 0,
              bottom: 0,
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

/// A text field with a list of matching options, which opens while typing.
/// Enter takes the highlighted option.
///
/// ```dart
/// PixelCombobox<String>(labelText: 'Author', options: authors, onSelected: (a) => setState(() => author = a))
/// ```
///
/// {@category Forms}
class PixelCombobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options].
  const PixelCombobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = _words,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.requireSelection = false,
    this.enabled = true,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  static String _words(Object option) => option.toString();

  /// The options it suggests.
  final Iterable<T> options;

  /// Called with the option that is selected.
  final ValueChanged<T>? onSelected;

  /// The selected option.
  final T? value;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether only an option can stay in the field. When it loses the focus, any
  /// other text goes back to the selected option.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as in [PixelTextField.style]. The `iconColor` is
  /// also that of the arrow.
  final PixelStyle? style;

  /// The style of the list of options, over [PixelThemeData.menuStyle].
  final PixelStyle? menuStyle;

  @override
  State<PixelCombobox<T>> createState() => _PixelComboboxState<T>();
}

class _PixelComboboxState<T extends Object> extends State<PixelCombobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'PixelCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawCombobox<T>(
        options: widget.options,
        value: widget.value,
        onSelected: widget.onSelected,
        displayStringForOption: widget.displayStringForOption,
        requireSelection: widget.requireSelection,
        // One row is lit, the pointer's or the keys'; none as it opens.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        focusNode: _focus,
        semanticLabel: widget.labelText,
        fieldBuilder: (context, field) => PixelTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: widget.hintText,
          enabled: widget.enabled,
          onEditingComplete: field.submit,
          style: widget.style,
          trailing: PixelIcon(
            field.isOpen ? PixelIcons.collapse : PixelIcons.expand,
          ),
        ),
        optionBuilder: (context, option, states) => PixelMenuRow(
          label: Text(widget.displayStringForOption(option)),
          states: states,
          chosen: option == widget.value,
          style: widget.menuStyle,
        ),
        // Two art pixels off the well, clear of its focus brackets.
        motion: theme.motion.travel(3),
        surfaceBuilder: (context, list) => Padding(
          padding: EdgeInsets.symmetric(vertical: grid.art(2)),
          child: PixelMenuWindow(
            animation: RawCombobox.animationOf(context),
            style: widget.menuStyle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              child: PixelFieldRows(child: list),
            ),
          ),
        ),
        emptyBuilder: (context) => Padding(
          padding: EdgeInsets.all(grid.art(5)),
          child: pixelLabel(
            Text(RawWidgetsLocalizations.of(context).noResultsLabel),
            style: theme.textTheme.caption,
            color: theme.colors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// A place to press and choose files, with a list of [files] below.
///
/// It doesn't open a file chooser and doesn't take a drop by itself. Open the
/// chooser in [onPressed]; for a drop, use a package and set [dragging].
///
/// ```dart
/// PixelFileUpload(buttonLabel: const Text('Choose a cover'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class PixelFileUpload extends StatelessWidget {
  /// A place for files, with [files] below it.
  const PixelFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.labelText,
    this.message,
    this.helperText,
    this.errorText,
    this.dragging = false,
    this.style,
  });

  /// Called when pressed, to open a file chooser; null disables it.
  final VoidCallback? onPressed;

  /// The label of the button.
  final Widget buttonLabel;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file to remove; null leaves the buttons out.
  final ValueChanged<int>? onRemoved;

  /// The label.
  final String? labelText;

  /// A text above the box, such as what to attach and how large it can be.
  final Widget? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// Its style, over [PixelThemeData.fileUploadStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
  /// `minimumSize`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onPressed != null;
    final wrong = errorText != null;
    final layers = [style, theme.fileUploadStyle];
    final remove = onRemoved;
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      mergeSemantics: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message case final message?) ...[
            pixelLabel(
              message,
              style: theme.textTheme.body,
              color: enabled ? c.textMuted : c.textFaint,
              maxLines: null,
            ),
            const PixelGapY(4),
          ],
          RawButton(
            onPressed: onPressed,
            semanticLabel: switch (buttonLabel) {
              final Text t => t.data ?? t.textSpan?.toPlainText(),
              _ => null,
            },
            isError: wrong && enabled,
            mouseCursor: pixelPressCursor(layers),
            builder: (context, states, _) {
              final look = PixelStyleOf(layers, {
                ...states,
                if (wrong) WidgetState.error,
              });
              // A dragged file over it dithers it as a pointer does, and its
              // dotted line goes solid in the key's ink: the box is ready.
              final over = dragging && enabled;
              final hovered = states.contains(WidgetState.hovered) || over;
              final pressed = states.contains(WidgetState.pressed);
              final ink = !enabled
                  ? c.textFaint
                  : look.words(pressed ? c.text : c.linkText);
              final line = !enabled
                  ? c.textFaint
                  : wrong
                  ? c.danger.face
                  : over
                  ? look.words(c.linkText)
                  : look.outline(c.well.edge);
              final room =
                  look.artPadding(grid, Directionality.of(context)) ??
                  (left: 8, top: 8, right: 8, bottom: 8);
              return PixelFocusMark(
                shown: states.contains(WidgetState.focused),
                child: PixelPaint(
                  minSize: look.artMinimumSize(grid) ?? (0, 44),
                  painter: (canvas) {
                    final w = canvas.width;
                    final h = canvas.height;
                    final face = look.backgroundColor;
                    if (face != null) canvas.rect(0, 0, w, h, face);
                    if (enabled && (hovered || pressed)) {
                      canvas.dither(
                        1,
                        1,
                        w - 2,
                        h - 2,
                        pressed ? c.well.band : c.well.light,
                        pressed ? 16 : 8,
                      );
                    }
                    // The dotted line: every other art pixel round it; solid
                    // while a file is over it.
                    final step = over ? 1 : 2;
                    for (var x = 0; x < w; x += step) {
                      canvas
                        ..rect(x, 0, 1, 1, line)
                        ..rect(x, h - 1, 1, 1, line);
                    }
                    for (var y = step; y < h - 1; y += step) {
                      canvas
                        ..rect(0, y, 1, 1, line)
                        ..rect(w - 1, y, 1, 1, line);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      grid.art(room.left),
                      grid.art(room.top),
                      grid.art(room.right),
                      grid.art(room.bottom),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PixelIcon(PixelIcons.upload, color: ink),
                        const PixelGapY(3),
                        pixelLabel(
                          DefaultTextStyle.merge(
                            textAlign: TextAlign.center,
                            child: buttonLabel,
                          ),
                          style: theme.textTheme.label,
                          color: ink,
                          maxLines: null,
                          alignment: AlignmentDirectional.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          for (final (i, name) in files.indexed) ...[
            const PixelGapY(3),
            PixelPaint(
              minSize: (0, 20),
              painter: (canvas) => canvas.well(
                colors: c,
                effects: PixelStyleOf(layers, const {}).relief(theme.relief),
                corner: PixelCorners.small,
              ),
              // The room above and below is the name's: the row is 20 high
              // and its key reaches Pixel's floor inside it.
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: grid.art(5),
                  end: grid.art(4),
                ),
                child: Row(
                  children: [
                    PixelIcon(PixelIcons.file, color: c.textMuted),
                    const PixelGapX(3),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: grid.art(3)),
                        child: pixelLabel(
                          Text(name),
                          style: theme.textTheme.body,
                          color: c.text,
                        ),
                      ),
                    ),
                    if (remove != null)
                      PixelFieldButton(
                        icon: const PixelIcon(PixelIcons.close),
                        semanticLabel: '${words.deleteButtonTooltip} $name',
                        onPressed: () => remove(i),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<String>('files', files));
  }
}
