import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

/// The keys that are written as a symbol, each with its icon and its name. They
/// are icons because the typefaces of Frosted don't have them.
const Map<String, (IconData, String Function(RawWidgetsLocalizations))>
_modifiers = {
  '⌘': (FrostedGlyphs.command, _command),
  '⇧': (FrostedGlyphs.shift, _shift),
  '⌥': (FrostedGlyphs.option, _option),
  '⌃': (FrostedGlyphs.control, _control),
};

String _command(RawWidgetsLocalizations words) => words.keyboardKeyMetaMacOs;
String _shift(RawWidgetsLocalizations words) => words.keyboardKeyShift;
String _option(RawWidgetsLocalizations words) => words.keyboardKeyOption;
String _control(RawWidgetsLocalizations words) => words.keyboardKeyControl;

/// The [keys] as a screen reader reads them, with the names of the symbols from
/// [words], as "Shift Command Z" for "⇧⌘Z".
String frostedKeysSpoken(String keys, RawWidgetsLocalizations words) {
  final said = <String>[];
  final run = StringBuffer();
  for (final char in keys.characters.toList()) {
    final modifier = _modifiers[char];
    if (modifier == null) {
      run.write(char);
      continue;
    }
    if (run.isNotEmpty) said.add(run.toString());
    run.clear();
    said.add(modifier.$2(words));
  }
  if (run.isNotEmpty) said.add(run.toString());
  return said.join(' ');
}

/// A keyboard shortcut, as "⌘K" or "Ctrl+K", with icons for the symbols. A
/// screen reader reads their names. For Frosted's own components.
class FrostedKeys extends StatelessWidget {
  /// The shortcut [keys].
  const FrostedKeys(this.keys, {this.style, super.key});

  /// The shortcut as text.
  final String keys;

  /// The text style, over that of the line.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
    // Figures, codes and marks read left to right in any language.
    textDirection: TextDirection.ltr,
    child: Builder(builder: _ltrBuild),
  );

  Widget _ltrBuild(BuildContext context) {
    final type = DefaultTextStyle.of(context).style.merge(style);
    final size = type.fontSize ?? 14;
    final spans = <InlineSpan>[];
    final run = StringBuffer();
    void flush() {
      if (run.isEmpty) return;
      spans.add(TextSpan(text: run.toString()));
      run.clear();
    }

    for (final char in keys.characters.toList()) {
      final modifier = _modifiers[char];
      if (modifier == null) {
        run.write(char);
        continue;
      }
      flush();
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Icon(modifier.$1, size: size * 0.9, color: type.color),
        ),
      );
    }
    flush();
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      semanticsLabel: frostedKeysSpoken(
        keys,
        RawWidgetsLocalizations.of(context),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('keys', keys))
      ..add(DiagnosticsProperty<TextStyle>('style', style));
  }
}
