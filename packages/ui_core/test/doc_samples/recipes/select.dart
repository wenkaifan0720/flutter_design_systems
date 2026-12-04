// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A labelled select in a form: its options in a popover under it, and an
/// error from the form's check or from the server.
class NotesSelect extends StatefulWidget {
  const NotesSelect({
    super.key,
    required this.label,
    required this.options,
    this.initialValue,
    this.onChanged,
    this.serverError,
    this.validator,
  });

  final String label;
  final List<String> options;
  final String? initialValue;
  final ValueChanged<String>? onChanged;

  /// What the server said of the value (a folder that is full): the field's
  /// error while it is set.
  final String? serverError;
  final FormFieldValidator<String>? validator;

  @override
  State<NotesSelect> createState() => _NotesSelectState();
}

class _NotesSelectState extends State<NotesSelect> {
  // One node for the field: the select's field takes it, the label's tap
  // and a failed submit move focus to it, and the list gives it back.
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
      initialValue: widget.initialValue,
      forceErrorText: widget.serverError,
      validator: widget.validator,
      builder: (field) => RawInputDecorator(
        labelText: widget.label,
        errorText: field.errorText,
        focusNode: _focus,
        builder: (context, parts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [?parts.label, parts.control, ?parts.error],
        ),
        child: RawSelect<String>(
          options: widget.options,
          value: field.value,
          focusNode: _focus,
          onChanged: (value) {
            field.didChange(value);
            widget.onChanged?.call(value);
          },
          fieldBuilder: (context, select) => RawButton(
            focusNode: select.focusNode,
            onPressed: select.toggle,
            expanded: select.isOpen,
            semanticValue: select.label,
            builder: (context, states, _) => Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: field.hasError
                      ? const Color(0xFFB91C1C)
                      : states.contains(WidgetState.focused) || select.isOpen
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF94A3B8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      select.label ?? 'Choose',
                      style: TextStyle(
                        color: select.label == null
                            ? const Color(0xFF64748B)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Text(select.isOpen ? '▴' : '▾'),
                ],
              ),
            ),
          ),
          presentation: RawSelectPresentation.popover(
            surfaceBuilder: (context, info, menu) => Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: menu.buildList(context),
            ),
          ),
          optionBuilder: (context, option, states) => Container(
            constraints: const BoxConstraints(minHeight: 36),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color:
                states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.hovered)
                ? const Color(0xFFE2E8F0)
                : null,
            child: Text(
              option,
              style: TextStyle(
                color: states.contains(WidgetState.disabled)
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF0F172A),
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
