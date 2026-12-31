import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_rows.dart';
import 'menu.dart';
import 'text_field.dart';

// A glyph key inside a field: a line of words high, so the field keeps its
// height; lit under a pointer, a press or the keyboard's focus.
class _GlyphKeyFace extends StatelessWidget {
  const _GlyphKeyFace({
    required this.icon,
    required this.states,
    required this.layers,
  });

  final Widget icon;
  final Set<WidgetState> states;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final c = HologramTheme.of(context).colors;
    final look = RawStyleOf(layers, states);
    final off = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected);
    // A line of words high: a field keeps its height with a key in it.
    final side = hologramGlyphSize(context, 18) + 4;
    return HologramSurface(
      kind: HologramSurfaceKind.quiet,
      states: states,
      color: look.sideColor,
      effects: look.effects,
      radius: hologramCorner(HologramTheme.of(context), 6),
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(
              color: off
                  ? c.inkFaint
                  : (look.iconColor ?? (lit ? c.ink : c.inkMuted)),
              size: hologramGlyphSize(context, 18),
            ),
            child: icon,
          ),
        ),
      ),
    );
  }
}

/// A small button in a text field, as to clear it.
///
/// {@category Inputs}
class HologramFieldButton extends StatelessWidget {
  /// A button with an [icon].
  const HologramFieldButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// Whether it is on, for a button that switches something; null for all
  /// others.
  final bool? selected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style: `sideColor` for the surface, `iconColor` and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    child: RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      selected: selected ?? false,
      semanticSelected: selected,
      mouseCursor: hologramCursor([style]),
      builder: (context, states, _) =>
          _GlyphKeyFace(icon: icon, states: states, layers: [style]),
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

/// A search field, with a search icon, a button to clear it, and the keyboard's
/// Search key.
///
/// {@category Inputs}
class HologramSearchField extends StatefulWidget {
  /// A search field.
  const HologramSearchField({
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

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader; null uses the label, or "Search" in the
  /// user's language.
  final String? semanticLabel;

  /// Called when the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses the keyboard's Search key.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, as [HologramTextField.style].
  final RawStyle? style;

  @override
  State<HologramSearchField> createState() => _HologramSearchFieldState();
}

class _HologramSearchFieldState extends State<HologramSearchField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(HologramSearchField oldWidget) {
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
      child: HologramTextField(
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
        leading: HologramTheme.glyph(context, RawGlyph.search),
        trailing: _controller.text.isEmpty || !widget.enabled
            ? null
            : HologramFieldButton(
                icon: HologramTheme.glyph(context, RawGlyph.clear),
                semanticLabel: words.clearButtonTooltip,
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

/// A password field, with a button that shows the password, and with autofill.
///
/// {@category Inputs}
class HologramPasswordField extends StatelessWidget {
  /// A password field.
  const HologramPasswordField({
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

  /// The text; null creates a controller.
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

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a form.
  final FormFieldValidator<String>? validator;

  /// Saves the text in a form.
  final FormFieldSetter<String>? onSaved;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can fill in.
  final Iterable<String> autofillHints;

  /// Its style, as [HologramTextField.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => HologramTextField(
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
      trailing: HologramFieldButton(
        icon: HologramTheme.glyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );
}

/// A field for a code, with a box for each digit.
///
/// A pasted code fills all boxes.
///
/// {@category Inputs}
class HologramOtpField extends StatelessWidget {
  /// A code of [length] digits.
  const HologramOtpField({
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

  /// The number of digits.
  final int length;

  /// The controller for the code; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when all boxes are filled.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether dots are shown instead of the digits.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.otpFieldStyle] and then
  /// [HologramThemeData.textFieldStyle].
  ///
  /// Uses `sideColor` for the boxes, `foregroundColor` and `textStyle` for the
  /// digits, and `minimumSize` for the size of a box.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.otpFieldStyle, theme.textFieldStyle];
    return HologramField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      // The cells sit at the start, as a field's words do.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        // A pointer over the cells lights them all, as it lights a field:
        // a press anywhere on them takes the code.
        child: HologramPointed(
          builder: (context, pointed) => RawOtpField(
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
            // One code stands on one line: in a narrow room or at large
            // text the cells shrink together rather than wrap into what
            // reads as two codes.
            layoutBuilder: (context, slots) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: slots,
              ),
            ),
            slotBuilder: (context, slot) =>
                _OtpCell(slot: slot, layers: layers, pointed: pointed),
          ),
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

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.slot,
    required this.layers,
    required this.pointed,
  });

  final RawOtpSlot slot;
  final List<RawStyle?> layers;
  final bool pointed;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final here = slot.active && slot.focused;
    final states = {
      if (!slot.enabled) WidgetState.disabled,
      if (pointed && slot.enabled) WidgetState.hovered,
      if (here) WidgetState.focused,
      if (slot.isError) WidgetState.error,
    };
    final look = RawStyleOf(layers, states);
    final words = theme.textTheme.figure.merge(look.textStyle);
    final ink = slot.enabled ? (look.foregroundColor ?? c.ink) : c.inkFaint;
    final shown = slot.character;
    final min = look.minimumSize;
    return HologramSurface(
      kind: HologramSurfaceKind.control,
      states: states,
      color: look.sideColor,
      effects: look.effects,
      radius: theme.controlRadius,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: min?.width ?? 0,
          minHeight:
              min?.height ?? theme.density.height(theme.controlHeight + 4),
        ),
        // Every cell as large as a wide figure in its type (an unseen 0
        // under the figure), so empty and full cells match at any size.
        child: Padding(
          padding: theme.density.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: DefaultTextStyle(
            style: words.copyWith(color: ink),
            textAlign: TextAlign.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text(
                    RawWidgetsLocalizations.of(context).formatDecimal(0),
                  ),
                ),
                if (shown.isNotEmpty && slot.obscured)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                  )
                else if (shown.isNotEmpty)
                  Text(shown)
                else if (here)
                  // The caret: steady, in the light.
                  Container(width: 2, height: 22, color: c.light),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a number, with buttons for less and more.
///
/// The arrow keys, Page Up and Page Down change it too, and so can a screen
/// reader.
///
/// {@category Inputs}
class HologramNumberField extends StatelessWidget {
  /// A field with the number [value].
  const HologramNumberField({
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

  /// The number; null when the field is empty.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The smallest number.
  final double? min;

  /// The largest number.
  final double? max;

  /// How much the buttons and the arrow keys change it.
  final double step;

  /// How much Page Up and Page Down change it.
  final double? pageStep;

  /// The number of decimal places.
  final int? fractionDigits;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for a number.
  final String Function(double value)? semanticFormatterCallback;

  /// The style of the buttons, over [HologramThemeData.numberFieldStyle].
  ///
  /// Uses `sideColor`, `iconColor` and `mouseCursor`. The field itself uses
  /// [HologramThemeData.textFieldStyle].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.numberFieldStyle];
    final enabled = onChanged != null;
    final key = hologramGlyphSize(context, 18) + 4;
    return HologramField(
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
        mouseCursor: hologramCursor(layers),
        fieldBuilder: (context, field) => HologramTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
          // The keys stand inside the field's end: room is kept there.
          trailing: SizedBox(width: 2 * key + 2),
        ),
        buttonBuilder: (context, button) => _GlyphKeyFace(
          icon: HologramTheme.glyph(
            context,
            button.isIncrement ? RawGlyph.add : RawGlyph.remove,
          ),
          states: button.states,
          layers: layers,
        ),
        layoutBuilder: (context, field, decrement, increment) => Stack(
          children: [
            field,
            PositionedDirectional(
              end: 8,
              top: 0,
              bottom: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [decrement, const SizedBox(width: 2), increment],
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

/// A text field with a list of the options that match.
///
/// The arrow keys move through the list, and Enter chooses.
///
/// {@category Inputs}
class HologramCombobox<T extends Object> extends StatefulWidget {
  /// A field for [options].
  const HologramCombobox({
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

  /// The options.
  final Iterable<T> options;

  /// Called with the chosen option.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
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

  /// Whether a text that matches no option changes back to the chosen one when
  /// the field loses the focus.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as [HologramTextField.style].
  final RawStyle? style;

  /// The style of the list and its rows, as [HologramMenu.style].
  final RawStyle? menuStyle;

  @override
  State<HologramCombobox<T>> createState() => _HologramComboboxState<T>();
}

class _HologramComboboxState<T extends Object>
    extends State<HologramCombobox<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'HologramCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return HologramField(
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
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        focusNode: _focus,
        semanticLabel: widget.labelText,
        fieldBuilder: (context, field) => HologramTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: widget.hintText,
          enabled: widget.enabled,
          onEditingComplete: field.submit,
          style: widget.style,
          trailing: HologramTheme.glyph(
            context,
            field.isOpen ? RawGlyph.collapse : RawGlyph.expand,
          ),
        ),
        optionBuilder: (context, option, states) => HologramMenuRow(
          label: Text(widget.displayStringForOption(option)),
          states: states,
          chosen: option == widget.value,
          style: widget.menuStyle,
        ),
        motion: HologramTheme.of(context).motion.materialize,
        surfaceBuilder: (context, list) => Padding(
          // On both sides: the list may open upwards.
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: HologramPanel(
            animation: RawCombobox.animationOf(context),
            buildDown: RawCombobox.sideOf(context) != RawPopoverSide.above,
            style: widget.menuStyle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: HologramFieldRows(child: list),
            ),
          ),
        ),
        emptyBuilder: (context) => Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            RawWidgetsLocalizations.of(context).noResultsLabel,
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// A frame to add files, with a list of the files below it.
///
/// The app opens the platform's file picker in [onPressed]. In an app that
/// takes dropped files, set [dragging] while a file is over the frame.
///
/// {@category Inputs}
class HologramFileUpload extends StatelessWidget {
  /// A frame to add files.
  const HologramFileUpload({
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

  /// Called to choose files; null disables it.
  final VoidCallback? onPressed;

  /// The label of the frame, such as "Choose files".
  final Widget buttonLabel;

  /// The names of the files.
  final List<String> files;

  /// Called with the index of a file to remove; without it there are no buttons
  /// for that.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? labelText;

  /// A text above the frame, as about the files that it takes.
  final Widget? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether a file is dragged over the frame, which lights up then, unless it
  /// is disabled.
  final bool dragging;

  /// Its style, over [HologramThemeData.fileUploadStyle].
  ///
  /// Uses `sideColor` for the frame, `foregroundColor` for the label,
  /// `padding`, `minimumSize` for the height, and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onPressed != null;
    final wrong = errorText != null;
    final layers = [style, theme.fileUploadStyle];
    final remove = onRemoved;
    return HologramField(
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
            DefaultTextStyle(
              style: theme.textTheme.body.copyWith(
                color: enabled ? c.inkMuted : c.inkFaint,
              ),
              child: message,
            ),
            const SizedBox(height: 8),
          ],
          RawButton(
            onPressed: onPressed,
            semanticLabel: switch (buttonLabel) {
              final Text t => t.data ?? t.textSpan?.toPlainText(),
              _ => null,
            },
            isError: wrong && enabled,
            mouseCursor: hologramCursor(layers),
            builder: (context, states, _) {
              final all = {
                ...states,
                if (wrong) WidgetState.error,
                // A dragged file over it lights it as a pointer does.
                if (dragging && enabled) WidgetState.hovered,
              };
              final look = RawStyleOf(layers, all);
              final ink = !enabled
                  ? c.inkFaint
                  : (look.foregroundColor ?? c.light);
              final min = look.minimumSize;
              final plane = HologramLight.of(
                HologramSurfaceKind.plane,
                all,
                colors: c,
                effects: look.effects ?? theme.effects,
                radius: math.max(0, theme.panelRadius - 4),
              );
              return HologramSurface(
                // The dashes are the zone's one outline: the plane's own
                // edge would draw a second line round them.
                light: plane.copyWith(
                  light: wrong ? null : look.sideColor,
                  edge: 0,
                ),
                states: all,
                radius: math.max(0, theme.panelRadius - 4),
                child: CustomPaint(
                  // The dashes are the zone's edge: a pointer or a press
                  // brings them up, as it does a field's edge.
                  foregroundPainter: _Dashes(
                    color: (wrong ? c.danger : (look.sideColor ?? c.light))
                        .withValues(
                          alpha: !enabled
                              ? 0.3
                              : all.contains(WidgetState.hovered) ||
                                    all.contains(WidgetState.pressed) ||
                                    all.contains(WidgetState.focused)
                              ? 1
                              : 0.7,
                        ),
                    width:
                        all.contains(WidgetState.hovered) ||
                            all.contains(WidgetState.pressed)
                        ? 2
                        : 1.5,
                    radius: math.max(0, theme.panelRadius - 4),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: min?.height ?? 96),
                    child: Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconTheme.merge(
                            data: IconThemeData(
                              color: ink,
                              size: hologramGlyphSize(context, 22),
                            ),
                            child: HologramTheme.glyph(
                              context,
                              RawGlyph.upload,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DefaultTextStyle(
                            style: theme.textTheme.label.copyWith(color: ink),
                            textAlign: TextAlign.center,
                            child: buttonLabel,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          for (final (i, name) in files.indexed) ...[
            const SizedBox(height: 8),
            HologramSurface(
              kind: HologramSurfaceKind.control,
              effects: RawStyleOf(layers, const {}).effects,
              radius: theme.controlRadius,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: theme.density.height(theme.controlHeight - 12),
                  ),
                  child: Row(
                    children: [
                      IconTheme.merge(
                        data: IconThemeData(
                          color: c.inkMuted,
                          size: hologramGlyphSize(context, 18),
                        ),
                        child: const Icon(LucideIcons.file),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body.copyWith(color: c.ink),
                        ),
                      ),
                      if (remove != null)
                        HologramFieldButton(
                          icon: HologramTheme.glyph(context, RawGlyph.close),
                          semanticLabel: '${words.deleteButtonTooltip} $name',
                          onPressed: () => remove(i),
                        ),
                    ],
                  ),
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

// A dashed line round a rounded box: the frame of a place to drop.
class _Dashes extends CustomPainter {
  const _Dashes({required this.color, required this.radius, this.width = 1.5});

  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(5),
          Radius.circular((radius - 5).clamp(0, double.infinity)),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 4.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) =>
      old.color != color || old.radius != radius || old.width != width;
}
