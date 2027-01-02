import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'list.dart';
import 'tone.dart';

/// A line of a [MacOs9CodeBlock].
///
/// {@category Text}
typedef MacOs9CodeLine = RawCodeLine;

/// Whether a [MacOs9CodeLine] came or went.
///
/// {@category Text}
typedef MacOs9LineChange = RawLineChange;

/// Lines of code in letters of one width, with a button that copies them.
///
/// ```dart
/// MacOs9CodeBlock("void main() => print('Hello');", label: 'main.dart')
/// ```
///
/// {@category Text}
class MacOs9CodeBlock extends StatelessWidget {
  /// Shows [code].
  MacOs9CodeBlock(
    String code, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.style,
  }) : lines = RawCodeLine.of(code);

  /// Shows [lines], each of which can have coloured text, a number and a
  /// change.
  const MacOs9CodeBlock.lines(
    this.lines, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.style,
  });

  /// The lines.
  final List<MacOs9CodeLine> lines;

  /// What the code is, such as the name of its file.
  final String? label;

  /// Whether each line has its number.
  final bool lineNumbers;

  /// Whether long lines go on below instead of scrolling.
  final bool wrap;

  /// The direction of the code; from left to right without it.
  final TextDirection? textDirection;

  /// Whether a button copies the lines.
  final bool copyable;

  /// Copies them in a way of the app's own.
  final VoidCallback? onCopy;

  /// How it looks where it differs from [MacOs9ThemeData.codeBlockStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.codeBlockStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final (letters, times) = MacOs9TextTheme.lettersNear(
      macOs9MonoFontFamily,
      theme.textTheme.caption.fontSize! / grid.unit,
    );
    final text = look.text(
      macOs9LettersAt(context, macOs9MonoFontFamily, letters, times),
    );
    final side = touched ? 12 : 8;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    (Color, Color) tone(RawLineChange change) => macOs9ToneColors(
      c,
      change == RawLineChange.added ? MacOs9Tone.positive : MacOs9Tone.critical,
    );
    return Semantics(
      container: true,
      child: MediaQuery.withNoTextScaling(
        child: RawCodeBlock(
          lines: lines,
          lineNumbers: lineNumbers,
          wrap: wrap,
          textDirection: textDirection,
          onCopy: onCopy,
          copiedLabel: words.copiedLabel,
          textStyle: text.copyWith(color: look.foregroundColor ?? c.fieldText),
          numberStyle: TextStyle(color: c.secondaryText),
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left),
            grid.size(room.top),
            grid.size(room.right),
            grid.size(room.bottom),
          ),
          rowColor: (change) => tone(change).$1,
          signColor: (change) => tone(change).$2,
          builder: (context, details, child) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null || copyable)
                macOs9Padding(
                  context,
                  MacOs9Row(
                    children: [
                      Expanded(
                        child: macOs9Label(
                          Text(label ?? ''),
                          style: theme.textTheme.list,
                          color: c.text,
                        ),
                      ),
                      if (copyable)
                        MacOs9BevelButton(
                          onPressed: details.copy,
                          child: Text(
                            details.copied
                                ? words.copiedLabel
                                : words.copyButtonLabel,
                          ),
                        ),
                    ],
                  ),
                  bottom: 4,
                ),
              MacOs9Paint(
                painter: (canvas) => macOs9ListFrame(
                  canvas,
                  c,
                  ground: look.backgroundColor ?? c.field,
                ),
                foregroundPainter: (canvas) {
                  if (details.isFocused) {
                    macOs9FocusLines(
                      canvas,
                      0,
                      0,
                      canvas.width,
                      canvas.height,
                      c.focus,
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.all(grid.size(2)),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'line numbers'),
      )
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wraps'))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
