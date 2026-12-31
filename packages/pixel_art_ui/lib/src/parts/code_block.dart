import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'containers.dart';
import 'focus.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a file, or a change to one.
///
/// A line that a change adds has a `+` and a removed one a `−`. What is copied
/// leaves out the signs, the numbers and the removed lines.
///
/// For coloured code, give lines with a [RawCodeLine.span].
///
/// ```dart
/// PixelCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class PixelCodeBlock extends StatelessWidget {
  /// A block with [code].
  PixelCodeBlock(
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
  const PixelCodeBlock.lines(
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

  /// The direction of the lines. Null is from left to right, as code runs; set
  /// it for text that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a button that copies the code. Removed lines aren't copied.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label of the copy button just after copying; "Copied" in the app's
  /// language when null.
  final String? copiedLabel;

  /// Its style, over [PixelThemeData.codeBlockStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle` for the code, and
  /// `backgroundColor`, `sideColor`, `corners`, `padding`, `depth` and `slots`
  /// for the box.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.codeBlockStyle], const {});
    final grid = PixelGrid.of(context);
    final media = MediaQuery.of(context);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    // The letters at the whole multiple of their pixels nearest the reader's text size.
    final times = math.max(1, PixelTheme.textScaleOf(context).round());
    final code = TextStyle(
      fontFamily: pixelRegisteredFamily(pixelCodeFontFamily),
      fontFamilyFallback: PixelFace.ten.fallback,
      fontSize: PixelFace.ten.em * times * grid.unit,
      height: PixelFace.ten.line / PixelFace.ten.em,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: look.words(c.text),
    ).merge(look.textStyle);
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success.face : c.danger.face;
    // The code is measured and drawn in device pixels, the window round it as every part is.
    final unit = grid.inDevicePixels.unit;
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(grid.devicePixelRatio),
      ),
      child: RawCodeBlock(
        lines: lines,
        lineNumbers: lineNumbers,
        wrap: wrap,
        textDirection: textDirection,
        onCopy: onCopy,
        copiedLabel: copiedWord,
        textStyle: code,
        numberStyle: TextStyle(color: c.textMuted),
        padding: EdgeInsets.symmetric(horizontal: 7 * unit, vertical: 6 * unit),
        rowColor: (change) => toneOf(change).withValues(alpha: .2),
        signColor: (change) => look.words(c.text),
        builder: (context, details, child) => MediaQuery(
          data: media,
          child: PixelFocusMark(
            shown: details.isFocused,
            child: PixelCard(
              padding: 1,
              style: RawStyle.layered([style, theme.codeBlockStyle]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (label != null || copyable)
                    PixelPaint(
                      painter: (canvas) => canvas
                        ..shape(
                          PixelShape.box(
                            canvas.width,
                            canvas.height + 4,
                            PixelCorners.medium,
                          ).rows(0, canvas.height),
                          c.key.face,
                        )
                        ..rect(
                          0,
                          canvas.height - 1,
                          canvas.width,
                          1,
                          look.outline(c.edge),
                        ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          6 * grid.unit,
                          3 * grid.unit,
                          3 * grid.unit,
                          4 * grid.unit,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: pixelLabel(
                                Text(label ?? ''),
                                style: theme.textTheme.label,
                                color: c.key.onFace,
                              ),
                            ),
                            if (copyable)
                              PixelButton(
                                onPressed: details.copy,
                                child: PixelSwap<bool>(
                                  value: details.copied,
                                  builder: (context, copied) =>
                                      Text(copied ? copiedWord : copyWord),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  PixelDeviceBox(style: code, child: child),
                ],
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
