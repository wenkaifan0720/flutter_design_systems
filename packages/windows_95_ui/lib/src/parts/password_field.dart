import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import 'field_button.dart';
import 'text_field.dart';

/// A field for a password, with a button that shows it.
///
/// ```dart
/// Win95PasswordField(
///   labelText: 'Password:',
///   controller: password,
///   onSubmitted: (_) => signIn(),
/// )
/// ```
///
/// {@category Forms}
class Win95PasswordField extends StatefulWidget {
  /// A field whose text is hidden.
  const Win95PasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = true,
    this.style,
  });

  /// The text; null lets the field keep it.
  final TextEditingController? controller;

  /// The focus node of the field.
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// What the empty field shows.
  final String? hintText;

  /// What helps to fill in the field, in small letters under it.
  final String? helperText;

  /// What is wrong with the password, in red under the field.
  final String? errorText;

  /// The name for screen readers, if there is no [labelText].
  final String? semanticLabel;

  /// Called with the text after each change.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Return.
  final ValueChanged<String>? onSubmitted;

  /// The key for Return on a keyboard on the screen.
  final TextInputAction? textInputAction;

  /// What a password manager fills in here. For a new password give
  /// [AutofillHints.newPassword].
  final Iterable<String> autofillHints;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the field takes the focus when it appears.
  final bool autofocus;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// Its style, over [Win95ThemeData.textFieldStyle].
  final Win95Style? style;

  @override
  State<Win95PasswordField> createState() => _Win95PasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _Win95PasswordFieldState extends State<Win95PasswordField> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'Win95PasswordField'));

  static final Win95Bitmap _eye = Win95Bitmap(const [
    '...#####...',
    '..#.....#..',
    '.#..###..#.',
    '#...###...#',
    '.#..###..#.',
    '..#.....#..',
    '...#####...',
  ]);

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => Win95TextField(
      controller: widget.controller,
      focusNode: _focus,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      semanticLabel: widget.semanticLabel,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      style: widget.style,
      trailing: Win95AtFieldEdge(
        child: Win95FieldButton(
          picture: _eye,
          semanticLabel: password.toggleLabel,
          isSelected: !password.obscured,
          onPressed: widget.enabled ? password.toggle : null,
        ),
      ),
    ),
  );
}
