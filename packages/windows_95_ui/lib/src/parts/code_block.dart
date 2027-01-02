import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'button.dart';
import 'tone.dart';

/// A line of a [Win95CodeBlock].
///
/// {@category Text}
typedef Win95CodeLine = RawCodeLine;

/// Whether a [Win95CodeLine] came or went.
///
/// {@category Text}
typedef Win95LineChange = RawLineChange;

/// Lines of code in letters of one width, with a button that copies them.
///
/// ```dart
/// Win95CodeBlock("void main() => print('Hello');", label: 'main.dart')
/// ```
///
/// {@category Text}
class Win95CodeBlock extends StatelessWidget {
  /// Shows [code].
  Win95CodeBlock(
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

  /// Shows [lines], each of which can have a colour for its text, a number and
  /// a change.
  const Win95CodeBlock.lines(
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
  final List<Win95CodeLine> lines;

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

  /// How it looks where it differs from [Win95ThemeData.codeBlockStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.codeBlockStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final text = look.text(win95Mono(context, theme.textTheme.body));
    final side = touched ? 12 : 8;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    (Color, Color) tone(RawLineChange change) => win95ToneColors(
      c,
      change == RawLineChange.added ? Win95Tone.positive : Win95Tone.critical,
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
                win95Padding(
                  context,
                  Row(
                    children: [
                      Expanded(
                        child: win95Label(
                          context,
                          Text(label ?? ''),
                          style: theme.textTheme.body,
                          color: c.text,
                        ),
                      ),
                      if (copyable)
                        Win95Button(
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
              Win95Paint(
                painter: (canvas) => win95ListFrame(
                  canvas,
                  c,
                  ground: look.backgroundColor ?? c.field,
                ),
                foregroundPainter: (canvas) {
                  if (details.isFocused) {
                    canvas.dots(
                      2,
                      2,
                      canvas.width - 4,
                      canvas.height - 4,
                      c.fieldText,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
