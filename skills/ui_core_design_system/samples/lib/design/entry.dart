import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The design's line of typing: Flutter's [EditableText] (the IME, the caret,
/// a tap's place, a long press's word, autofill, a screen reader's text
/// field) in the design's type and colours, with no Material above it. A
/// field draws its box round it: [TendTextField], and the combobox's line.
///
/// ```dart
/// TendEntry(controller: controller, focusNode: focusNode)
/// ```
class TendEntry extends StatelessWidget {
  /// A line of typing on [controller], focused through [focusNode].
  const TendEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onEditingComplete,
  });

  /// The text. The caller's, who disposes it.
  final TextEditingController controller;

  /// The entry's focus. The caller's, who disposes it; the field's label and
  /// face move focus to it.
  final FocusNode focusNode;

  /// Whether it takes input: off, it is read only and takes neither the
  /// focus nor the pointer.
  final bool enabled;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits the line (the keyboard's done key).
  final VoidCallback? onEditingComplete;

  /// The typed words' style: the body's, on a line 1.2 tall. A field's hint
  /// takes it too, in the muted ink.
  static TextStyle styleOf(TendThemeData theme) =>
      theme.body.copyWith(height: 1.2);

  @override
  Widget build(BuildContext context) {
    final theme = TendTheme.of(context);
    final c = theme.colors;
    final entry = EditableText(
      controller: controller,
      focusNode: focusNode,
      readOnly: !enabled,
      style: styleOf(theme),
      cursorColor: c.accent,
      backgroundCursorColor: c.mutedInk,
      // The selection in the design's colours.
      selectionColor: c.accent.withValues(alpha: .24),
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
    );
    if (enabled) return entry;
    return IgnorePointer(child: ExcludeFocus(child: entry));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: enabled, ifFalse: 'disabled'),
    );
  }
}
