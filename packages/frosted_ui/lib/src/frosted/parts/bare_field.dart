import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../theme.dart';
import 'cap.dart';
import 'field_text.dart';
import 'hit_slop.dart';
import 'words.dart';

/// A line of text with no well of its own: the field's type (400 16 in the
/// text colour, the hint in the tertiary text colour), the look's selection handles and
/// menu. The parts that draw their own frame round a field (an input
/// group, a tag input) stand it inside. Plumbing of the components.
class FrostedBareField extends StatelessWidget {
  /// A bare field on [controller] and [focusNode].
  const FrostedBareField({
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.labelText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.ownNode = true,
    super.key,
  });

  /// The field's text.
  final TextEditingController controller;

  /// The field's focus.
  final FocusNode focusNode;

  /// The placeholder.
  final String? hintText;

  /// The placeholder as a widget of the app's own, in place of [hintText].
  final Widget? hint;

  /// What a screen reader calls the field.
  final String? labelText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Return; the field then lets the focus go.
  final ValueChanged<String>? onSubmitted;

  /// Takes Return in place of [onSubmitted] and keeps the focus: a field
  /// that stays focused after Return (a tag input's, a palette's search)
  /// must not also have [onSubmitted], or in a browser typing after Return
  /// goes nowhere (Flutter restarts the text input of a submitted field that
  /// still holds the focus).
  final VoidCallback? onEditingComplete;

  /// Whether the text is hidden.
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus on its first frame.
  final bool autofocus;

  /// The keyboard to raise.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// Rules the text is held to.
  final List<TextInputFormatter>? inputFormatters;

  /// Where the text stands.
  final TextAlign textAlign;

  /// Whether the field's line makes its node ([FrostedFieldTarget.ownNode]);
  /// false inside a field that names it.
  final bool ownNode;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final style = t.textTheme.bodyLarge.line(19.2).c(t.colorScheme.textPrimary);
    return FrostedFieldTarget(
      label: labelText,
      ownNode: ownNode,
      child: frostedOpenEntry(
        context,
        DefaultTextStyle(
          style: frostedMaterialBodyStyle(t),
          child: frostedCapCentredEntry(
            style,
            RawTextField(
              contextMenuBuilder: FrostedTextContextMenu.editable,
              selectionControls: FrostedTextSelectionControls.of(
                Theme.of(context).platform,
              ),
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              enabled: enabled,
              obscureText: obscureText,
              autofillHints: autofillHints,
              inputFormatters: inputFormatters,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textAlign: textAlign,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onEditingComplete: onEditingComplete,
              style: frostedFieldBaseStyle(t).merge(style),
              cursorColor: t.colorScheme.textPrimary,
              selectionColor: t.colorScheme.accent.withValues(alpha: 0.3),
              keyboardAppearance: t.brightness,
              magnifierConfiguration: FrostedTextMagnifier.configuration,
              hintText: hint == null ? hintText : frostedPlainText(hint),
              builder: frostedFieldHint(
                t,
                hintText: hintText,
                hint: hint,
                style: style,
                hintStyle: style.c(t.colorScheme.textTertiary),
                textAlign: textAlign,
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
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(StringProperty('hintText', hintText))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(DiagnosticsProperty<bool>('obscureText', obscureText))
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus))
      ..add(DiagnosticsProperty<TextInputType>('keyboardType', keyboardType))
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
        ),
      )
      ..add(IterableProperty<String>('autofillHints', autofillHints))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
        ),
      )
      ..add(DiagnosticsProperty<TextAlign>('textAlign', textAlign))
      ..add(DiagnosticsProperty<bool>('ownNode', ownNode));
  }
}

/// Whether the list a text entry opens stands open, for the entry under it
/// to say on its own node (expanded, or collapsed): a combobox's or a tag
/// input's field builder sets it from its field's `isOpen`. Outside one an
/// entry says neither. Plumbing of the components.
class FrostedEntryOpen extends InheritedWidget {
  /// Marks the entry under [child] as opening a list that is [open].
  const FrostedEntryOpen({required this.open, required super.child, super.key});

  /// Whether the entry's list stands open.
  final bool open;

  /// Whether the list of the entry at [context] stands open; null where
  /// the entry opens none.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedEntryOpen>()?.open;

  @override
  bool updateShouldNotify(FrostedEntryOpen oldWidget) => open != oldWidget.open;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('open', open));
  }
}

/// Wraps [entry] so its node says whether its list stands open
/// ([FrostedEntryOpen]); [entry] as it is outside one. Plumbing of the
/// components.
Widget frostedOpenEntry(BuildContext context, Widget entry) {
  final open = FrostedEntryOpen.maybeOf(context);
  return open == null ? entry : Semantics(expanded: open, child: entry);
}
