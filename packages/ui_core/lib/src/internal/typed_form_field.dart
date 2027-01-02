/// What the form fields for a phone number and for an amount share. Inside
/// ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

import '../form_field.dart'
    show RawFormField, RawFormFieldDetails, RawFormFieldDetailsBuilder;

/// A [RawFormField] that keeps the text and the focus of a field which reads a
/// value from a text.
class TypedFormField<T extends Object> extends StatefulWidget {
  /// A field whose value and text [check] judges.
  const TypedFormField({
    super.key,
    required this.initialValue,
    required this.check,
    required this.onSaved,
    required this.onChanged,
    required this.autovalidateMode,
    required this.enabled,
    required this.focusNode,
    required this.builder,
  });

  /// The first value.
  final T? initialValue;

  /// What is wrong with the value and the text it was read from.
  final String? Function(T? value, String text) check;

  /// Called when the form is submitted.
  final FormFieldSetter<T>? onSaved;

  /// Called as the value changes.
  final ValueChanged<T?>? onChanged;

  /// When it checks itself.
  final AutovalidateMode autovalidateMode;

  /// Whether it can be changed.
  final bool enabled;

  /// The app's focus node, or null.
  final FocusNode? focusNode;

  /// Builds the field.
  final RawFormFieldDetailsBuilder<T> builder;

  @override
  State<TypedFormField<T>> createState() => _TypedFormFieldState<T>();
}

class _TypedFormFieldState<T extends Object> extends State<TypedFormField<T>> {
  final TextEditingController _text = TextEditingController();
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: '$T form field'));

  @override
  void dispose() {
    _text.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawFormField<T>(
    initialValue: widget.initialValue,
    focusNode: _focus,
    validator: (value) => widget.check(value, _text.text),
    // A text that can't be read has the value of an empty field.
    onReset: () {
      if (widget.initialValue == null) _text.clear();
    },
    onSaved: widget.onSaved,
    autovalidateMode: widget.autovalidateMode,
    enabled: widget.enabled,
    builder: (field) => widget.builder(
      field.context,
      RawFormFieldDetails<T>(
        value: field.value,
        onChanged: widget.enabled
            ? (value) {
                field.didChange(value);
                widget.onChanged?.call(value);
              }
            : null,
        errorText: field.errorText,
        controller: _text,
        focusNode: _focus,
      ),
    ),
  );
}
