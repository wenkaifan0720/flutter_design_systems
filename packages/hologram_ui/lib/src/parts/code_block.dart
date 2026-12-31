import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, or a change to code.
///
/// An added line has a tint and a "+", and a removed one a "−"; a screen reader
/// says so too. Long lines scroll, or [wrap]. The copy leaves out the line
/// numbers, the signs and the removed lines.
///
/// The font is Azeret Mono, which comes with the package. For colours in the
/// code, give each [RawCodeLine] a `span`.
///
/// ```dart
/// HologramCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class HologramCodeBlock extends StatelessWidget {
  /// The [code] as it is.
  HologramCodeBlock(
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

  /// The [lines] one by one, for a change or for colours.
  const HologramCodeBlock.lines(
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

  /// The name above the code, such as the language or a file.
  final String? label;

  /// Whether there are line numbers.
  final bool lineNumbers;

  /// Whether long lines wrap instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right, as for code. Set
  /// it for a text in another direction.
  final TextDirection? textDirection;

  /// Whether there is a button to copy the code.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses "Copy" in the user's language.
  final String? copyLabel;

  /// The label of the copy button after a copy; null uses "Copied" in the
  /// user's language.
  final String? copiedLabel;

  /// Its style, over [HologramThemeData.codeBlockStyle].
  ///
  /// Uses `sideColor` for the bright corners, `borderRadius`, and
  /// `foregroundColor` and `textStyle` for the code.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final own = hologramOwnEffects(theme, [style, theme.codeBlockStyle], build);
    if (own != null) return own;
    final pane = RawStyleOf([
      style,
      theme.codeBlockStyle,
      theme.cardStyle,
    ], const {});
    final corner = hologramRadiusOf(pane, theme.panelRadius);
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
        // By its registered name: with `package:` an app's own family would be
        // looked for in this package too.
        fontFamily: 'packages/$hologramFontPackage/$hologramCodeFontFamily',
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 13.5,
        height: 22 / 13.5,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.inkMuted),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      rowColor: (change) => toneOf(change).withValues(alpha: .18),
      signColor: (change) => c.ink,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    ),
                    if (copyable)
                      HologramButton(
                        onPressed: details.copy,
                        child: HologramSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return Stack(
          children: [
            HologramSurface(
              kind: HologramSurfaceKind.plane,
              states: {if (details.isFocused) WidgetState.focused},
              color: pane.sideColor,
              effects: pane.effects,
              radius: corner,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?head,
                  // A long line ends inside the frame's.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: child,
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: HologramLightPaint(
                  painter: (canvas, rect, pen) => _lightCorners(
                    canvas,
                    rect,
                    pen,
                    layered.sideColor ?? c.light,
                    corner,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

// The pane's four corners, lit.
void _lightCorners(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  Color light,
  double radius,
) {
  final r = math.min(radius, rect.shortestSide / 2);
  const arm = 9.0;
  final marks = Path();
  for (final (corner, dx, dy) in [
    (rect.topLeft, 1.0, 1.0),
    (rect.topRight, -1.0, 1.0),
    (rect.bottomRight, -1.0, -1.0),
    (rect.bottomLeft, 1.0, -1.0),
  ]) {
    marks
      ..moveTo(corner.dx, corner.dy + dy * (r + arm))
      ..lineTo(corner.dx, corner.dy + dy * r)
      ..arcToPoint(
        Offset(corner.dx + dx * r, corner.dy),
        radius: Radius.circular(r),
        clockwise: dx == dy,
      )
      ..lineTo(corner.dx + dx * (r + arm), corner.dy);
  }
  pen.line(canvas, marks, light, width: 2);
}
