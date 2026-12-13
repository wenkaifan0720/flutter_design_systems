import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// A small round key inside a field's pane: clear, show the password, step
/// a number. It keeps to the height of the pane's text line, so the field
/// does not grow when it appears.
///
/// {@category Inputs}
class PolariscopeFieldButton extends StatelessWidget {
  /// A key showing [icon], heard as [semanticLabel].
  const PolariscopeFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
  });

  /// The icon.
  final Widget icon;

  /// What a screen reader hears.
  final String semanticLabel;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// For a toggle (show the password): whether it is on. Null: not a
  /// toggle.
  final bool? selected;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: selected,
    selected: selected ?? false,
    builder: (context, states, _) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final off = disabledIn(states);
      const d = 30.0;
      // The pane's line is 22 high: the key overhangs it into the pane's
      // own padding, never past the pane.
      return SizedBox(
        width: d,
        height: 22,
        child: OverflowBox(
          maxHeight: d,
          minHeight: d,
          child: Moulding(
            mould: Mould(
              ground: groundOf(context),
              radius: d / 2,
              residual: 0,
              annealed: off,
            ),
            pressed: pressedIn(states),
            focused: focusedIn(states),
            enabled: !off,
            core: 8,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(
                  color: off
                      ? c.annealedInk
                      : (selected ?? false)
                      ? c.ink
                      : c.inkSoft,
                  size: 18,
                ),
                child: icon,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A search field: a text field with a lens before the words and, once
/// there are words, a key that clears them.
///
/// ```dart
/// PolariscopeSearchField(hintText: 'Search tasks', onChanged: filter)
/// ```
///
/// {@category Inputs}
class PolariscopeSearchField extends StatefulWidget {
  /// A search field editing [controller]'s text.
  const PolariscopeSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Its name, above it.
  final String? label;

  /// What shows while it is empty.
  final String? hintText;

  /// What a screen reader calls it; "Search" when there is no [label].
  final String? semanticLabel;

  /// Called as the text changes (with '' when cleared).
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  @override
  State<PolariscopeSearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<PolariscopeSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());
  bool _empty = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _empty = _controller.text.isEmpty;
  }

  @override
  void didUpdateWidget(PolariscopeSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
      _empty = _controller.text.isEmpty;
    }
  }

  void _changed() {
    final empty = _controller.text.isEmpty;
    if (empty != _empty) setState(() => _empty = empty);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final name =
        widget.semanticLabel ??
        (widget.label == null ? words.searchFieldLabel : null);
    Widget field = PolariscopeTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      label: widget.label,
      hintText: widget.hintText,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      leading: theme.glyphs.build(context, RawGlyph.search),
      trailing: _empty || !widget.enabled
          ? null
          : PolariscopeFieldButton(
              icon: theme.glyphs.build(context, RawGlyph.clear),
              semanticLabel: words.clearButtonTooltip,
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            ),
    );
    if (name != null) {
      field = Semantics(label: name, textField: true, child: field);
    }
    return field;
  }
}

/// A password field: what is typed shows as dots until the eye key shows
/// it; with [hideOnBlur], it hides again when focus leaves.
///
/// ```dart
/// PolariscopePasswordField(label: 'Password', onSubmitted: signIn)
/// ```
///
/// {@category Inputs}
class PolariscopePasswordField extends StatefulWidget {
  /// A password field editing [controller]'s text.
  const PolariscopePasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = true,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Its name, above it.
  final String? label;

  /// What shows while it is empty.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, under it; puts it in error.
  final String? errorText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Whether a shown password hides when focus leaves the field.
  final bool hideOnBlur;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What autofill may put in it ([AutofillHints.newPassword] for a new
  /// one).
  final Iterable<String> autofillHints;

  @override
  State<PolariscopePasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PolariscopePasswordField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawPasswordReveal(
      focusNode: _focus,
      hideOnBlur: widget.hideOnBlur,
      builder: (context, password) => PolariscopeTextField(
        controller: widget.controller,
        focusNode: _focus,
        label: widget.label,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        obscureText: password.obscured,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        trailing: PolariscopeFieldButton(
          icon: theme.glyphs.build(
            context,
            password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
          ),
          semanticLabel: password.toggleLabel,
          selected: !password.obscured,
          onPressed: widget.enabled ? password.toggle : null,
        ),
      ),
    );
  }
}

/// A combobox: a text field whose words filter a plate of options under
/// it; choosing one fills the field. With [requireSelection], the field
/// keeps only an option's words.
///
/// ```dart
/// PolariscopeCombobox<String>(
///   label: 'Client',
///   options: clients,
///   displayStringForOption: (c) => c,
///   onSelected: (c) => setState(() => client = c),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeCombobox<T extends Object> extends StatelessWidget {
  /// A combobox over [options].
  const PolariscopeCombobox({
    super.key,
    required this.options,
    required this.displayStringForOption,
    required this.onSelected,
    this.value,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.controller,
    this.focusNode,
  });

  /// The options, filtered by what is typed.
  final Iterable<T> options;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// Called with the option chosen.
  final ValueChanged<T>? onSelected;

  /// The option chosen, marked in the list.
  final T? value;

  /// Its name, above it.
  final String? label;

  /// What shows while it is empty.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the field keeps only an option's words when focus leaves.
  final bool requireSelection;

  /// Whether an option can be chosen.
  final bool Function(T option)? isOptionEnabled;

  /// The field's text; the combobox keeps its own when null.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: label,
      fieldBuilder: (context, field) => PolariscopeTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        label: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        enabled: enabled,
        onSubmitted: (_) => field.submit(),
        trailing: IconTheme.merge(
          data: IconThemeData(
            color: enabled ? c.inkSoft : c.annealedInk,
            size: 20,
          ),
          child: theme.glyphs.build(
            context,
            field.isOpen ? RawGlyph.collapse : RawGlyph.expand,
          ),
        ),
      ),
      optionBuilder: (context, option, states) => PolariscopeMenuItem(
        label: displayStringForOption(option),
        states: states,
        chosen: option == value,
      ),
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: PolariscopeMenuSurface(
          child: Padding(padding: const EdgeInsets.all(6), child: list),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: theme.textTheme.small.copyWith(color: c.inkSoft),
        ),
      ),
    );
  }
}
