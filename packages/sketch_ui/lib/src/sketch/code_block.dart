import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/fonts.dart';
import 'parts/hand_clip.dart';
import 'pencil.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, such as a command or a file, with a name and a button to copy it. [SketchCodeBlock.lines]
/// shows a change, with a plus before added lines and a minus before removed ones.
///
/// The copy leaves out the line numbers, the signs and the removed lines. For colours in the code, set
/// [RawCodeLine.span]. The font is Fantasque Sans Mono, which comes with Sketch; [style] can set another.
///
/// ```dart
/// SketchCodeBlock('flutter pub add sketch_ui', label: 'Terminal')
/// ```
///
/// {@category Lists and data}
class SketchCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  SketchCodeBlock(
    String code, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  }) : lines = RawCodeLine.of(code);

  /// A block with [lines], for a change to a file or for coloured code.
  const SketchCodeBlock.lines(
    this.lines, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  });

  /// The lines, in order.
  final List<RawCodeLine> lines;

  /// What the code is, such as its language or the name of its file.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether long lines wrap instead of scrolling.
  final bool wrap;

  /// The direction of the lines. Null is from left to right, as for code. For other text, give the direction of its
  /// language.
  final TextDirection? textDirection;

  /// Whether it has a button to copy the code.
  final bool copyable;

  /// Called when the code has been copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses a text in the user's language.
  final String? copyLabel;

  /// The label of the copy button just after copying; null uses a text in the user's language.
  final String? copiedLabel;

  /// The style; it overrides [SketchThemeData.codeBlockStyle]. `backgroundColor`, `side` and `borderRadius` are for the
  /// box, and `textStyle` is for the code.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius` and `textStyle`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final radii =
        own.borderRadius ??
        theme.radiiFor(
          const RawCorners.all(RawCorner.medium),
          const Size(320, 160),
        );
    final code = TextStyle(
      fontFamily: sketchRegisteredFamily(sketchCodeFamily),
      fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
      fontSize: 15,
      height: 22 / 15,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.w400,
      color: c.text,
    ).merge(own.textStyle);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: code,
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: SketchSpacing.medium,
        vertical: 11,
      ),
      rowColor: (change) =>
          (change == RawLineChange.added ? c.success : c.danger).withValues(
            alpha: 0.2,
          ),
      signColor: (change) => c.text,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || copyable)
            Padding(
              padding: const EdgeInsets.only(bottom: SketchSpacing.tight),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label ?? '', style: theme.textTheme.label),
                  ),
                  if (copyable)
                    SketchButton.text(
                      onPressed: details.copy,
                      icon: SketchSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Icon(copied ? SketchIcons.check : SketchIcons.copy),
                      ),
                      child: SketchSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Text(copied ? copiedWord : copyWord),
                      ),
                    ),
                ],
              ),
            ),
          SketchFrame(
            seed: 0x636f,
            decoration: SketchDecoration(
              fill: own.backgroundColor ?? c.surface,
              edge: details.isFocused
                  ? c.accent
                  : own.side?.color ?? own.sideColor ?? c.pencil,
              emphasis: details.isFocused ? 1 : 0,
              stroke: own.side?.width ?? 1.5,
              radii: radii,
            ),
            child: SketchHandClip(
              seed: 0x636f,
              radii: radii,
              inset: 1,
              child: CustomPaint(
                painter: _SquaredPaper(
                  c.hairline.withValues(alpha: c.hairline.a * 0.45),
                  MediaQuery.textScalerOf(context).scale(11),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'numbered'))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wraps'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('copyable', value: copyable, ifFalse: 'no copy'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// A pad's printed squares, two to a line of the code: printed, so ruled and not drawn.
class _SquaredPaper extends CustomPainter {
  const _SquaredPaper(this.color, this.square);

  final Color color;
  final double square;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (var y = square; y < size.height; y += square) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    for (var x = square; x < size.width; x += square) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SquaredPaper old) =>
      old.color != color || old.square != square;
}
