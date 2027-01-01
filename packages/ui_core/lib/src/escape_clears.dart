/// Escape in a search field.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'command_palette.dart' show RawCommandPalette;
import 'internal/cancel_key.dart';
import 'internal/list_open.dart';

/// Clears a search field when Escape is pressed in it.
///
/// The field keeps the focus, and its `onChanged` hears the empty text. When
/// there is nothing to clear, Escape goes on to what is round the field, so that
/// it closes a dialog. On macOS and iOS Command-Period does the same.
///
/// An open list of suggestions closes first. Inside a [RawCommandPalette] it
/// does nothing, as Escape closes the palette.
///
/// ```dart
/// RawEscapeClears(
///   child: RawTextField(
///     hintText: 'Search',
///     textInputAction: TextInputAction.search,
///     onChanged: (words) {},
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawEscapeClears extends StatefulWidget {
  /// Clears the text field in [child] at Escape.
  const RawEscapeClears({super.key, this.onClear, required this.child});

  /// Clears the field in its own way. When this is null, the text is removed as
  /// if the user had deleted it.
  final VoidCallback? onClear;

  /// The text field, with what is round it.
  final Widget child;

  @override
  State<RawEscapeClears> createState() => _RawEscapeClearsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<VoidCallback>.has('onClear', onClear));
  }
}

class _RawEscapeClearsState extends State<RawEscapeClears> {
  // The key that cleared the field, until it is let go: held longer, it must not
  // close what is round the field.
  LogicalKeyboardKey? _held;

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent && event.logicalKey == _held) {
      return KeyEventResult.handled;
    }
    _held = null;
    if (!pressesCancel(event)) return KeyEventResult.ignored;
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (field == null ||
        field.widget.readOnly ||
        ListOpen.isOpen(field.context)) {
      return KeyEventResult.ignored;
    }
    final value = field.widget.controller.value;
    // On a computer the keys belong to the input method until a word is done. A
    // phone's keyboard composes every word.
    final composing =
        value.isComposingRangeValid && !value.composing.isCollapsed;
    final onComputer = switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    if (value.text.isEmpty ||
        composing && onComputer ||
        context.findAncestorWidgetOfExactType<RawCommandPalette>() != null) {
      return KeyEventResult.ignored;
    }
    _held = event.logicalKey;
    if (widget.onClear case final clear?) {
      clear();
    } else {
      field.userUpdateTextEditingValue(
        const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
        SelectionChangedCause.keyboard,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _onKeyEvent,
    child: widget.child,
  );
}
