import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'corners.dart';
import 'fonts.dart';
import 'plate.dart';
import 'swap.dart';
import 'theme.dart';
import 'wide_focus.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a file, or a change to one, with an
/// optional [label] and a copy button.
///
/// An added line is marked with a `+`, a removed one with a `−`. To colour
/// keywords, give a line a [RawCodeLine.span].
///
/// ```dart
/// LacquerCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class LacquerCodeBlock extends StatelessWidget {
  /// A block with [code].
  LacquerCodeBlock(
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

  /// A block with [lines], such as the changes to a file or lines with colours.
  const LacquerCodeBlock.lines(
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

  /// A title, such as the language or the name of the file.
  final String? label;

  /// Whether the lines have numbers. They aren't copied.
  final bool lineNumbers;

  /// Whether long lines wrap; when false, they scroll sideways.
  final bool wrap;

  /// The direction of the lines; left to right when null. Set the app's
  /// direction for a text that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a button that copies the code. Removed lines aren't copied.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label for a moment after copying; "Copied" in the app's language when
  /// null.
  final String? copiedLabel;

  /// Its style, over [LacquerThemeData.codeBlockStyle].
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final shape = lacquerOutline(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final fill = layered.backgroundColor ?? c.sunk;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: lacquerRegisteredFamily(lacquerCodeFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 15,
        height: 22 / 15,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.text,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: LacquerSpacing.regular,
        vertical: LacquerSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .16),
      signColor: toneOf,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: LacquerSpacing.tight),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.text),
                      ),
                    ),
                    if (copyable)
                      LacquerButton.text(
                        onPressed: details.copy,
                        child: LacquerSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?head,
            LacquerWideFocusLines(
              focused: details.isFocused,
              child: CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: shape,
                    colors: c,
                    fill: fill,
                    edge: layered.sideColor ?? c.lineStrong,
                    side: layered.side,
                    stroke: theme.stroke,
                    inlay: c.line,
                    inlayInset: theme.metrics.inlayInset,
                  ),
                  Directionality.of(context),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.of(context),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(
                      theme.metrics.inlayInset + theme.stroke,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
