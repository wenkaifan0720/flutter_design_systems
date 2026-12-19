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
import 'select.dart';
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
    final shown = slot.character;
    return PixelFocusMark(
      shown: here,
      child: PixelPaint(
        minSize: look.artMinimumSize(grid) ?? (14, 20),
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

/// A combobox: a well to type in, with a down arrow, that suggests the
/// [options] matching what is typed in a menu window under it. Arrows move
/// through the suggestions, Enter takes one, Escape closes them. With
/// [requireSelection] the words go back to the chosen option when the
/// field is left on words that match none.
///
/// ```dart
/// PixelCombobox<String>(labelText: 'Author', options: authors, onSelected: (a) => setState(() => author = a))
/// ```
///
/// {@category Forms}
class PixelCombobox<T extends Object> extends StatefulWidget {
  /// A combobox suggesting [options].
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

  /// What it suggests.
  final Iterable<T> options;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The chosen option; its words fill the well.
  final T? value;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// The words over the well.
  final String? labelText;

  /// The words in an empty well.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// Whether only an option may stand in the well.
  final bool requireSelection;

  /// Whether it takes input.
  final bool enabled;

  /// The well's focus node.
  final FocusNode? focusNode;

  /// Overrides, over [PixelThemeData.textFieldStyle], for the well, as
  /// [PixelTextField.style] reads them; the arrow takes its `iconColor`.
  final PixelStyle? style;

  /// Overrides, over [PixelThemeData.menuStyle], for the suggestions'
  /// window and rows, as [PixelMenuWindow.style] and [PixelMenuRow.style]
  /// read them.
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
        // Two art pixels under the well, clear of its focus brackets.
        surfaceBuilder: (context, list) => Padding(
          padding: EdgeInsets.only(top: grid.art(2)),
          child: PixelMenuWindow(
            style: widget.menuStyle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              child: list,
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

/// A file box: a dotted box with the upload glyph and [buttonLabel], itself
/// the key that opens the app's own file chooser ([onPressed]: the picking
/// is the app's, through `file_selector` or the like). A pointer over it
/// dithers it; the keyboard's focus puts the corner brackets round it. The
/// chosen [files] sit under it by name, each in a small well with a key
/// that takes it away. An app that takes drops sets [dragging] while a file
/// is over the box, and it dithers as under a pointer.
///
/// ```dart
/// PixelFileUpload(buttonLabel: const Text('Choose a cover'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class PixelFileUpload extends StatelessWidget {
  /// A file box holding [files].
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

  /// Opens the app's file chooser; null turns the box off.
  final VoidCallback? onPressed;

  /// The box's words ("Choose a file", "Drop files here or choose
  /// them"): what the app's chooser does.
  final Widget buttonLabel;

  /// The files chosen, by name.
  final List<String> files;

  /// Called with the index of a file to take away; null shows no keys.
  final ValueChanged<int>? onRemoved;

  /// The words over it.
  final String? labelText;

  /// What to attach, and how big, over the box; null for none.
  final Widget? message;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether a dragged file is over the box: it dithers, as under a
  /// pointer, until the file leaves or is let go. A box that is off stays
  /// as it is.
  final bool dragging;

  /// Overrides, over [PixelThemeData.fileUploadStyle], for the box in each
  /// state: its face (`backgroundColor`), its dotted line (`sideColor`; an
  /// error keeps the danger colour), its words and glyph
  /// (`foregroundColor`), its room (`padding`, 8 art pixels a side of its
  /// own), its least size (`minimumSize`, 44 art pixels high of its own)
  /// and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `padding`, `minimumSize` and `mouseCursor`.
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
                effects: theme.effects,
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
