// A shortcut written out, as Fluent's menus and tooltips write one.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../../styled.dart';

/// The keys of a shortcut written out, as Fluent's menus and tooltips write
/// one: the [keys] joined by "+" ("Ctrl+K") in caption1 and the third text colour,
/// with no caps round them. Read as the keys joined by "plus".
/// [Fluent2Kbd.shortcut] takes the keys from an app's shortcut instead.
///
/// ```dart
/// Fluent2Kbd(const ['Ctrl', 'K'])
/// ```
class Fluent2Kbd extends StatelessWidget {
  /// The shortcut of [keys], in press order.
  const Fluent2Kbd(this.keys, {this.style, super.key}) : shortcut = null;

  /// The keys of [shortcut] (a `SingleActivator` or a `CharacterActivator`)
  /// as ui_core's `rawShortcutLabel` writes them: in the platform's order
  /// and the reader's words, "Ctrl+Shift+N", or Apple's symbols on macOS and
  /// iOS ("⇧ ⌘ N"). A screen reader hears the keys in words.
  ///
  /// ```dart
  /// Fluent2Kbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyK, control: true))
  /// ```
  const Fluent2Kbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    this.style,
    super.key,
  }) : keys = const [];

  /// Each key's name; empty when [shortcut] names them.
  final List<String> keys;

  /// The shortcut whose keys it writes, in place of [keys].
  final MenuSerializableShortcut? shortcut;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.kbd]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.kbd],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final shortcut = this.shortcut;
    return Semantics(
      label: shortcut == null
          ? keys.join(' plus ')
          : rawShortcutLabel(context, shortcut, appleSymbols: false),
      excludeSemantics: true,
      child: Text(
        shortcut == null ? keys.join('+') : rawShortcutLabel(context, shortcut),
        maxLines: 1,
        style: t.caption1.c(t.colors.neutralForeground3),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
