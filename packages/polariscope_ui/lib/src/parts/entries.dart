import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'kit.dart';

/// A small button inside a text field, such as one that clears it.
///
/// {@category Inputs}
class PolariscopeFieldButton extends StatelessWidget {
  /// A button with [icon].
  const PolariscopeFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that switches something on and off; null
  /// for any other.
  final bool? selected;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: selected,
    selected: selected ?? false,
    builder: (context, states, _) => RawTapTargetPadding(
      child: FieldKey(icon: icon, states: states, selected: selected ?? false),
    ),
  );
}

/// A search field, with a button that clears it once it has text.
///
/// ```dart
/// PolariscopeSearchField(hintText: 'Search tasks', onChanged: filter)
/// ```
///
/// {@category Inputs}
class PolariscopeSearchField extends StatefulWidget {
  /// A search field for the text of [controller].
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
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader; [label] when null, or "Search" in the app's
  /// language without one.
  final String? semanticLabel;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PolariscopeThemeData.textFieldStyle], as in
  /// [PolariscopeTextField.style].
  final PolariscopeStyle? style;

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
    // The name joins the entry's own node: a node round the field saying it
    // is a text field would be a second one, and on the web, with no enabled
    // state, a disabled input over the field.
    return RawEscapeClears(
      child: PolariscopeTextField(
        style: widget.style,
        semanticLabel: name,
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
      ),
    );
  }
}

/// A text field for a password, with a button to show it.
///
/// ```dart
/// PolariscopePasswordField(label: 'Password', onSubmitted: signIn)
/// ```
///
/// {@category Inputs}
class PolariscopePasswordField extends StatefulWidget {
  /// A password field for the text of [controller].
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
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// What a password manager can fill in. Use [AutofillHints.newPassword] when
  /// an account is created.
  final Iterable<String> autofillHints;

  /// Its style, over [PolariscopeThemeData.textFieldStyle], as in
  /// [PolariscopeTextField.style].
  final PolariscopeStyle? style;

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
        style: widget.style,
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

/// A text field with a list of matching options, which opens while the user
/// types.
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
  /// A combobox with [options].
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
    this.style,
    this.menuStyle,
  });

  /// The options. The list shows those that match the text.
  final Iterable<T> options;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the field must have the text of an option when it loses the focus.
  final bool requireSelection;

  /// Whether an option can be chosen; null for all.
  final bool Function(T option)? isOptionEnabled;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.textFieldStyle], as in
  /// [PolariscopeTextField.style].
  final PolariscopeStyle? style;

  /// The style of its list, over [PolariscopeThemeData.menuStyle].
  final PolariscopeStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    return RawCombobox<T>(
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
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
        style: style,
        controller: field.controller,
        focusNode: field.focusNode,
        label: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        enabled: enabled,
        onEditingComplete: field.submit,
        trailing: ListArrow(
          RawGlyph.expand,
          up: field.isOpen,
          enabled: enabled,
        ),
      ),
      optionBuilder: (context, option, states) => PolariscopeMenuItem(
        label: displayStringForOption(option),
        states: states,
        chosen: option == value,
        selected: option == value,
      ),
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      surfaceBuilder: (context, list) => Padding(
        // On both sides: the list may open upwards.
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: PolariscopeMenuSurface(
          animation: RawCombobox.animationOf(context),
          style: menuStyle,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: PolariscopeFieldRows(child: list),
          ),
        ),
      ),
      emptyBuilder: (context) {
        final menu = PolariscopeTheme.of(context);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text(
            RawWidgetsLocalizations.of(context).noResultsLabel,
            style: menu.textTheme.small.copyWith(color: menu.colors.inkSoft),
          ),
        );
      },
    );
  }
}
