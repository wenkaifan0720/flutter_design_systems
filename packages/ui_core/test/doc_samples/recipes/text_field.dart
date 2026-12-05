// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A one-line text field: the label over a framed entry, the help or the
/// error under it, validated by a RawForm round the form.
class NotesTextField extends StatefulWidget {
  const NotesTextField({
    super.key,
    required this.label,
    required this.controller,
    this.helper,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;
  final FormFieldValidator<String>? validator;

  @override
  State<NotesTextField> createState() => _NotesTextFieldState();
}

class _NotesTextFieldState extends State<NotesTextField> {
  // One node for the field: the entry takes it, the label's tap and a
  // failed submit move focus to it.
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: widget.controller.text,
      validator: widget.validator,
      builder: (field) => RawInputDecorator(
        labelText: widget.label,
        helperText: widget.helper,
        errorText: field.errorText,
        focusNode: _focus,
        builder: (context, parts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            ?parts.label,
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: parts.isError
                      ? const Color(0xFFB91C1C)
                      : parts.focused
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF94A3B8),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: parts.control,
              ),
            ),
            ?(parts.error ?? parts.helper),
          ],
        ),
        child: RawCapCenter(
          // The typeface's cap height over its em: SF Pro's. The table on
          // RawCapCenter.capHeightFactor has the common typefaces.
          capHeightFactor: 0.705,
          child: RawTextEntryBox(
            minHeight: 40,
            controller: widget.controller,
            child: EditableText(
              controller: widget.controller,
              focusNode: _focus,
              style: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
              cursorColor: const Color(0xFF2563EB),
              backgroundCursorColor: const Color(0xFF94A3B8),
              onChanged: field.didChange,
            ),
          ),
        ),
      ),
    );
  }
}
