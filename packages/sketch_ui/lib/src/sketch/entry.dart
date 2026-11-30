/// Sketch's other fields: search, a password with a reveal key, words with
/// add-ons, a one-time code, a number with steps, a select, a combobox,
/// tags and a file box. Each draws Sketch's field box: paper pressed in, a
/// pencil line round it, in the ink with focus and twice after a key.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'pencil.dart';
import 'text_field.dart';
import 'theme.dart';

/// A search field: a magnifier at its start, a key that clears the words
/// at its end once there are some. Built on [SketchTextField].
///
/// ```dart
/// SketchSearchField(hintText: 'Search your shelf', onChanged: search)
/// ```
///
/// {@category Forms}
class SketchSearchField extends StatefulWidget {
  /// A search field.
  const SketchSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  /// The words; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words in an empty field.
  final String? hintText;

  /// The words over the field.
  final String? labelText;

  /// Its name for a screen reader when there is no [labelText]; the
  /// localized "Search" when both are null.
  final String? semanticLabel;

  /// Called as the words change (and with an empty string when cleared).
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  @override
  State<SketchSearchField> createState() => _SketchSearchFieldState();
}

class _SketchSearchFieldState extends State<SketchSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(SketchSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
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
    return SketchTextField(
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
      leading: const SketchIcon(LucideIcons.search),
      trailing: _controller.text.isEmpty || !widget.enabled
          ? null
          : SketchIconButton(
              icon: const SketchIcon(LucideIcons.x),
              semanticLabel: words.clearButtonTooltip,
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

/// A password field: the words hidden as dots, an eye at its end that shows
/// them (and hides them again). Built on [SketchTextField] and ui_core's
/// `RawPasswordReveal`.
///
/// ```dart
/// SketchPasswordField(labelText: 'Password', controller: password)
/// ```
///
/// {@category Forms}
class SketchPasswordField extends StatelessWidget {
  /// A password field.
  const SketchPasswordField({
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
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
  });

  /// The words; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words over the field.
  final String? labelText;

  /// The words in an empty field.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Called as the words change.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Checks the words in a `RawForm`.
  final FormFieldValidator<String>? validator;

  /// Whether it takes input.
  final bool enabled;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => SketchTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator,
      enabled: enabled,
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      trailing: SketchIconButton(
        icon: SketchIcon(
          password.obscured ? LucideIcons.eye : LucideIcons.eyeOff,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );
}

/// Words with add-ons: a [prefixText] and a [suffixText] in cells of their
/// own inside the field's box, a pencil rule between ("https://", ".com",
/// "kg"). The box takes the focus of the words inside it.
///
/// ```dart
/// SketchInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number, onChanged: setWeight)
/// ```
///
/// {@category Forms}
class SketchInputGroup extends StatefulWidget {
  /// Words with add-ons.
  const SketchInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
  });

  /// The words; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words over the field.
  final String? labelText;

  /// The words in an empty field.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The add-on before the words.
  final String? prefixText;

  /// The add-on after the words.
  final String? suffixText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what may be entered.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the words change.
  final ValueChanged<String>? onChanged;

  /// Whether it takes input.
  final bool enabled;

  @override
  State<SketchInputGroup> createState() => _SketchInputGroupState();
}

/// How wide an add-on of [words] stands beside the field, with its padding
/// and its rule: 0 when there is none.
double _addOnWidth(BuildContext context, TextStyle style, String? words) {
  if (words == null) return 0;
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width + 2 * SketchSpacing.medium + 1;
}

class _SketchInputGroupState extends State<SketchInputGroup> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SketchInputGroup'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final wrong = widget.errorText != null;
    final style = theme.textTheme.body.copyWith(
      color: widget.enabled ? c.inkMuted : c.inkDisabled,
    );
    Widget addOn(String words) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: SketchSpacing.medium),
      child: Center(widthFactor: 1, child: Text(words, style: style)),
    );
    Widget rule() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SketchRule(
        color: c.pencil,
        width: 1,
        side: AxisDirection.left,
        seed: 0x6164,
        child: const SizedBox(width: 1),
      ),
    );
    return SketchField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawInputGroup(
            focusNode: _focus,
            enabled: widget.enabled,
            isError: wrong,
            builder: (context, states, child) => SketchFieldBox(
              enabled: widget.enabled,
              focused: focused,
              focusShown: shown,
              hovered: states.contains(WidgetState.hovered),
              isError: wrong,
              seed: sketchSeed('group${widget.labelText}'),
              padding: EdgeInsets.zero,
              child: LayoutBuilder(
                builder: (context, box) {
                  final field = Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(child: child),
                  );
                  // Add-ons that would leave the words under 120 wide (long
                  // add-ons, twice the text on a phone) stand over and under
                  // the field instead of beside it.
                  if (box.hasBoundedWidth &&
                      _addOnWidth(context, style, widget.prefixText) +
                              _addOnWidth(context, style, widget.suffixText) +
                              120 >
                          box.maxWidth) {
                    Widget line(String words) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SketchSpacing.medium,
                        vertical: SketchSpacing.small,
                      ),
                      child: Text(words, style: style),
                    );
                    final across = Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: SketchRule(
                        color: c.pencil,
                        width: 1,
                        seed: 0x6163,
                        child: const SizedBox(height: 1),
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.prefixText != null) ...[
                          line(widget.prefixText!),
                          across,
                        ],
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: theme.controlHeight,
                          ),
                          child: field,
                        ),
                        if (widget.suffixText != null) ...[
                          across,
                          line(widget.suffixText!),
                        ],
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.prefixText != null) ...[
                          addOn(widget.prefixText!),
                          rule(),
                        ],
                        Expanded(child: field),
                        if (widget.suffixText != null) ...[
                          rule(),
                          addOn(widget.suffixText!),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            child: Semantics(
              label: widget.labelText,
              child: SketchEditable(
                controller: _text,
                focusNode: _focus,
                hintText: widget.hintText,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                onChanged: widget.onChanged,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-time code: one pencil box per figure, side by side, the box the
/// next figure goes in drawn in the ink (twice after a key). Typing fills
/// them in turn; a paste fills them all. With [errorText] every box is
/// drawn in the danger ink and the words stand under them, as under every
/// Sketch field.
///
/// ```dart
/// SketchOtpField(length: 6, onCompleted: verify)
/// ```
///
/// {@category Forms}
class SketchOtpField extends StatelessWidget {
  /// A code of [length] figures.
  const SketchOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// How many figures.
  final int length;

  /// Holds the figures; the field keeps its own when null.
  final RawOtpController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Called as the figures change.
  final ValueChanged<String>? onChanged;

  /// Called once every box holds a figure.
  final ValueChanged<String>? onCompleted;

  /// What is wrong with the code, under the boxes, each drawn in the
  /// danger ink; null: nothing.
  final String? errorText;

  /// Whether the figures show as dots.
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader calls it; null reads
  /// [RawWidgetsLocalizations.oneTimeCodeLabel], "One-time code" in English,
  /// in the app's language.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final field = RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      isError: errorText != null,
      obscureText: obscureText,
      enabled: enabled,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, slots) => Wrap(
        spacing: SketchSpacing.small,
        runSpacing: SketchSpacing.small,
        children: slots,
      ),
      slotBuilder: (context, slot) => SizedBox(
        width: 44,
        child: SketchFieldBox(
          minHeight: 52,
          enabled: slot.enabled,
          focused: slot.active && slot.focused,
          focusShown: slot.active && slot.focused,
          isError: slot.isError,
          seed: sketchSeed('otp${slot.index}'),
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(
                slot.character.isEmpty
                    ? ''
                    : slot.obscured
                    ? '•'
                    : slot.character,
                style: theme.textTheme.figure.copyWith(
                  fontSize: 22,
                  color: slot.enabled ? c.ink : c.inkDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return SketchField(errorText: errorText, enabled: enabled, child: field);
  }
}

/// A number with steps: the figure typed in a pencil box, a minus key at
/// its start and a plus at its end. Up and Down step it; holding a key
/// repeats; it stays within [min] and [max].
///
/// ```dart
/// SketchNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: setCopies)
/// ```
///
/// {@category Forms}
class SketchNumberField extends StatefulWidget {
  /// A number field at [value].
  const SketchNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.focusNode,
  });

  /// The number; null is empty.
  final double? value;

  /// Called with the new number; null turns it off.
  final ValueChanged<double?>? onChanged;

  /// The least it may be.
  final double? min;

  /// The most it may be.
  final double? max;

  /// How far a key steps it.
  final double step;

  /// How many figures after the point it shows.
  final int? fractionDigits;

  /// The words over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  @override
  State<SketchNumberField> createState() => _SketchNumberFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

class _SketchNumberFieldState extends State<SketchNumberField> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchNumberField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final wrong = widget.errorText != null;
    return SketchField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawNumberField(
            value: widget.value,
            onChanged: widget.onChanged,
            min: widget.min,
            max: widget.max,
            step: widget.step,
            fractionDigits: widget.fractionDigits,
            focusNode: _focus,
            semanticLabel: widget.semanticLabel ?? widget.labelText,
            fieldBuilder: (context, field) => SketchEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              keyboardType: field.keyboardType,
              inputFormatters: field.inputFormatters,
              onEditingComplete: field.onEditingComplete,
              textAlign: TextAlign.center,
              enabled: enabled,
            ),
            buttonBuilder: (context, button) {
              final off = button.states.contains(WidgetState.disabled);
              final wash = off
                  ? null
                  : button.states.contains(WidgetState.pressed)
                  ? c.pressWash
                  : button.states.contains(WidgetState.hovered)
                  ? c.hoverWash
                  : null;
              return SizedBox.square(
                dimension: 40,
                child: ColoredBox(
                  color: wash ?? const Color(0x00000000),
                  child: Center(
                    child: SketchScribble(
                      shown: button.states.contains(WidgetState.focused),
                      seed: button.isIncrement ? 0x2b : 0x2d,
                      child: SketchIcon(
                        button.isIncrement
                            ? LucideIcons.plus
                            : LucideIcons.minus,
                        size: 18,
                        color: off ? c.inkDisabled : c.ink,
                      ),
                    ),
                  ),
                ),
              );
            },
            layoutBuilder: (context, field, decrement, increment) =>
                SketchFieldBox(
                  enabled: enabled,
                  focused: focused,
                  focusShown: shown,
                  isError: wrong,
                  seed: sketchSeed('number${widget.labelText}'),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      decrement,
                      Expanded(child: field),
                      increment,
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// One choice of a [SketchSelect].
///
/// {@category Forms}
@immutable
class SketchSelectItem<T> {
  /// A choice standing for [value], reading [label].
  const SketchSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// Its words.
  final String label;

  /// Whether it may be chosen.
  final bool enabled;
}

/// A select: a field showing the chosen item, a chevron at its end; a press
/// (or Down) opens its items on a sheet of paper under it, the chosen one
/// ticked. The arrows walk them; Enter chooses; Escape closes.
///
/// ```dart
/// SketchSelect<String>(labelText: 'Shelf', items: const [SketchSelectItem(value: 'home', label: 'Home'), SketchSelectItem(value: 'work', label: 'Work')], value: shelf, onChanged: setShelf)
/// ```
///
/// {@category Forms}
class SketchSelect<T> extends StatelessWidget {
  /// A select at [value].
  const SketchSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
  });

  /// Its choices.
  final List<SketchSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The words over it.
  final String? labelText;

  /// Words shown while nothing is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name for a screen reader when there is no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final change = onChanged;
    return SketchField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      child: SketchOwnFocus(
        child: RawPopover(
          arrowKeyNavigation: true,
          semanticLabel: labelText ?? semanticLabel,
          placement: const RawPopoverPlacement(
            gap: SketchSpacing.tight,
            margin: SketchSpacing.small,
            maxWidth: 480,
          ),
          dampingRatio: SketchMotion.panel.dampingRatio,
          stiffness: SketchMotion.panel.stiffness,
          anchorBuilder: (context, anchor) => Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent ||
                  event.logicalKey != LogicalKeyboardKey.arrowDown ||
                  anchor.isOpen ||
                  change == null) {
                return KeyEventResult.ignored;
              }
              anchor.open();
              return KeyEventResult.handled;
            },
            child: SketchPickerBox(
              onPressed: change == null ? null : anchor.toggle,
              icon: LucideIcons.chevronDown,
              text: chosen?.label,
              hint: hintText,
              isError: errorText != null,
              open: anchor.isOpen,
              // The field's own label names it; this only when it has none.
              semanticLabel: labelText == null ? semanticLabel : null,
            ),
          ),
          overlayBuilder: (context, info) => SketchPanelReveal(
            animation: info.animation,
            below: info.side != RawPopoverSide.above,
            child: SketchPanel(
              maxHeight: info.maxSize.height.clamp(120.0, 360.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in items)
                    RawButton(
                      onPressed: !item.enabled
                          ? null
                          : () {
                              info.close();
                              change?.call(item.value);
                            },
                      autofocus: chosen == null
                          ? identical(
                              item,
                              items.firstWhere(
                                (i) => i.enabled,
                                orElse: () => item,
                              ),
                            )
                          : item.value == value,
                      selected: item.value == value,
                      semanticSelected: item.value == value,
                      semanticLabel: item.label,
                      excludeSemantics: true,
                      builder: (context, states, _) => SketchMenuRow(
                        label: item.label,
                        enabled: item.enabled,
                        selected: item.value == value,
                        focused: states.contains(WidgetState.focused),
                        lit:
                            states.contains(WidgetState.focused) ||
                            states.contains(WidgetState.hovered) ||
                            states.contains(WidgetState.pressed),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length));
  }
}

/// A combobox: words typed in a pencil box narrow its [options] on a sheet
/// of paper under it; the arrows walk them, Enter takes one. With
/// [requireSelection] the words must end as one of them.
///
/// ```dart
/// SketchCombobox<String>(labelText: 'Author', options: authors, onSelected: setAuthor)
/// ```
///
/// {@category Forms}
class SketchCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options].
  const SketchCombobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = _defaultLabel,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.requireSelection = false,
    this.enabled = true,
    this.focusNode,
  });

  static String _defaultLabel(Object option) => option.toString();

  /// What it offers.
  final Iterable<T> options;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The option taken; its words fill the box.
  final T? value;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// The words over it.
  final String? labelText;

  /// Words shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether the words must end as one of [options].
  final bool requireSelection;

  /// Whether it takes input.
  final bool enabled;

  /// Its focus node.
  final FocusNode? focusNode;

  @override
  State<SketchCombobox<T>> createState() => _SketchComboboxState<T>();
}

class _SketchComboboxState<T extends Object> extends State<SketchCombobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return SketchField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: RawCombobox<T>(
          options: widget.options,
          value: widget.value,
          onSelected: widget.onSelected,
          displayStringForOption: widget.displayStringForOption,
          requireSelection: widget.requireSelection,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => SketchFocusShown(
            node: field.focusNode,
            builder: (context, focused, shown) => SketchFieldBox(
              enabled: widget.enabled,
              focused: focused,
              focusShown: shown,
              isError: widget.errorText != null,
              seed: sketchSeed('combo${widget.labelText}'),
              padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SketchEditable(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      hintText: widget.hintText,
                      enabled: widget.enabled,
                      onEditingComplete: field.submit,
                    ),
                  ),
                  SketchIcon(
                    LucideIcons.chevronsUpDown,
                    size: 18,
                    color: widget.enabled ? c.inkMuted : c.inkDisabled,
                  ),
                ],
              ),
            ),
          ),
          optionBuilder: (context, option, states) => SketchMenuRow(
            label: widget.displayStringForOption(option),
            enabled: !states.contains(WidgetState.disabled),
            selected: option == widget.value,
            lit:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.selected),
          ),
          surfaceBuilder: (context, list) => SketchPanel(child: list),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(SketchSpacing.medium),
            child: Text(
              RawWidgetsLocalizations.of(context).noResultsLabel,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tags typed in one pencil box: each value a small drawn tag with a key
/// that removes it, the words after them narrowing [options] on a sheet of
/// paper (or, with [onCreate], making a tag of their own on Enter or a
/// comma). Backspace in an empty box takes the last tag.
///
/// ```dart
/// SketchTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Fiction', 'Poetry'], onCreate: (text) => text, onChanged: setShelves)
/// ```
///
/// {@category Forms}
class SketchTagInput<T extends Object> extends StatefulWidget {
  /// Tags at [values].
  const SketchTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.onCreate,
    this.displayStringForOption = _defaultLabel,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.maxTags,
    this.focusNode,
  });

  static String _defaultLabel(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// What it offers.
  final Iterable<T> options;

  /// Makes a tag of typed words; null takes options only.
  final T? Function(String text)? onCreate;

  /// A tag's words.
  final String Function(T value) displayStringForOption;

  /// The words over it.
  final String? labelText;

  /// Words shown while no words are typed.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The most tags it takes.
  final int? maxTags;

  /// Its focus node.
  final FocusNode? focusNode;

  @override
  State<SketchTagInput<T>> createState() => _SketchTagInputState<T>();
}

class _SketchTagInputState<T extends Object> extends State<SketchTagInput<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    return SketchField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawTagInput<T>(
            values: widget.values,
            onChanged: widget.onChanged,
            options: widget.options,
            onCreate: widget.onCreate,
            displayStringForOption: widget.displayStringForOption,
            maxTags: widget.maxTags,
            focusNode: _focus,
            semanticLabel: widget.labelText,
            fieldBuilder: (context, field) => SketchEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              onEditingComplete: field.submit,
              minHeight: 32,
            ),
            optionBuilder: (context, option, states) => SketchMenuRow(
              label: widget.displayStringForOption(option),
              enabled: !states.contains(WidgetState.disabled),
              lit:
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.selected),
            ),
            surfaceBuilder: (context, list) => SketchPanel(child: list),
            tagBuilder: (context, value, tag) {
              final label = widget.displayStringForOption(value);
              return SketchFrame(
                seed: sketchSeed('tag$label'),
                ink: SketchInk(
                  fill: SketchColors.mix(c.accent, 0.1, c.surface),
                  edge: c.accent,
                  stroke: 1.2,
                  emphasis: tag.focused ? 1 : 0,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SketchScribble(
                        shown: tag.focused,
                        seed: sketchSeed('tagz$label'),
                        child: Text(
                          label,
                          style: theme.textTheme.bodySmall.copyWith(
                            color: c.ink,
                          ),
                        ),
                      ),
                      RawButton(
                        onPressed: tag.onDeleted,
                        semanticLabel: '${words.deleteButtonTooltip} $label',
                        excludeSemantics: true,
                        builder: (context, states, _) => RawTapTargetPadding(
                          child: SizedBox.square(
                            dimension: 30,
                            child: SketchIcon(
                              LucideIcons.x,
                              size: 14,
                              color: c.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            layoutBuilder: (context, tags, field) => SketchFieldBox(
              focused: focused,
              focusShown: shown,
              isError: widget.errorText != null,
              seed: sketchSeed('tags${widget.labelText}'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Wrap(
                spacing: SketchSpacing.small,
                runSpacing: SketchSpacing.small,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...tags,
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 120,
                      maxWidth: 480,
                    ),
                    child: IntrinsicWidth(child: field),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A box to attach files: a dashed pencil line round a glyph, a line of
/// words and a key that opens the app's own file chooser ([onPressed]: the
/// picking is the app's, through `file_selector` or the like). The chosen
/// [files] stand under it by name, each with a key that takes it away.
///
/// ```dart
/// SketchFileUpload(buttonLabel: 'Choose a file', files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class SketchFileUpload extends StatelessWidget {
  /// A file box holding [files].
  const SketchFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.labelText,
    this.message,
    this.helperText,
    this.errorText,
  });

  /// Opens the app's file chooser; null turns the box off.
  final VoidCallback? onPressed;

  /// The files chosen, by name.
  final List<String> files;

  /// Called with the index of a file to take away; null shows no keys.
  final ValueChanged<int>? onRemoved;

  /// The words over it.
  final String? labelText;

  /// The words in the box over its key (what to attach); null for none.
  final String? message;

  /// The key's words (`Choose a file`): what the app's chooser does, the
  /// app's own, as a button's are.
  final String buttonLabel;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onPressed != null;
    return SketchField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      mergeSemantics: false,
      child: SketchOwnFocus(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              painter: _DashedBox(
                color: errorText != null
                    ? c.danger
                    : enabled
                    ? c.pencil
                    : c.inkFaint,
                stroke: theme.stroke,
                roughness: theme.effects.line,
              ),
              child: Padding(
                padding: const EdgeInsets.all(SketchSpacing.large),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SketchIcon(
                      LucideIcons.upload,
                      size: 24,
                      color: enabled ? c.inkMuted : c.inkDisabled,
                    ),
                    if (message case final message?) ...[
                      const SizedBox(height: SketchSpacing.small),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall.copyWith(
                          color: enabled ? c.inkMuted : c.inkDisabled,
                        ),
                      ),
                    ],
                    const SizedBox(height: SketchSpacing.medium),
                    SketchButton(
                      small: true,
                      onPressed: onPressed,
                      icon: const SketchIcon(LucideIcons.paperclip),
                      child: Text(buttonLabel),
                    ),
                  ],
                ),
              ),
            ),
            for (final (i, name) in files.indexed)
              Padding(
                padding: const EdgeInsets.only(top: SketchSpacing.small),
                child: Row(
                  children: [
                    SketchIcon(LucideIcons.file, size: 18, color: c.inkMuted),
                    const SizedBox(width: SketchSpacing.small),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body,
                      ),
                    ),
                    if (onRemoved != null)
                      SketchIconButton(
                        icon: const SketchIcon(LucideIcons.x),
                        semanticLabel: '${words.deleteButtonTooltip} $name',
                        onPressed: () => onRemoved!(i),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A pencil line drawn in dashes round a box, the box drawn by hand: the
// dashes follow its wander.
class _DashedBox extends CustomPainter {
  const _DashedBox({
    required this.color,
    required this.stroke,
    required this.roughness,
  });

  final Color color;
  final double stroke;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke);
    if (rect.isEmpty) return;
    final wobble =
        math.min(
          SketchMetrics.maxWobble,
          SketchMetrics.wobbleShare * rect.shortestSide,
        ) *
        roughness;
    final outline = Path();
    SketchPencil.box(0x6473, rect, wobble: wobble, overshoot: 0, fill: outline);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final dashes = Path();
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        dashes.addPath(
          metric.extractPath(d, math.min(d + 7, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(dashes, pen);
  }

  @override
  bool shouldRepaint(_DashedBox old) =>
      old.color != color || old.stroke != stroke || old.roughness != roughness;
}
