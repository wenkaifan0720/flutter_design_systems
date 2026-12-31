import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/effects.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'card.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a file, or a change to one. It stands
/// on a card with an optional [label] and a copy button. A line that a change
/// adds is tinted behind a `+`, a removed one behind a `−`.
///
/// It uses Courier Prime, which comes with the package, unless its [style] or
/// the theme's sets another typeface. Long lines scroll sideways together, also
/// with the arrow keys, or [wrap]. A screen reader says which lines are added
/// and removed. The copy leaves out the numbers, the signs and the removed
/// lines. To colour the syntax, give each line a [RawCodeLine.span].
///
/// ```dart
/// StreamlineCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class StreamlineCodeBlock extends StatelessWidget {
  /// Shows [code] as it is.
  StreamlineCodeBlock(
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

  /// Shows [lines], for a change or for coloured syntax.
  const StreamlineCodeBlock.lines(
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

  /// What the code is, as its language or the name of a file.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line wraps instead of scrolling.
  final bool wrap;

  /// The direction of the lines. Null is from left to right, as code runs; set
  /// it for text that isn't code.
  final TextDirection? textDirection;

  /// Whether there is a copy button.
  final bool copyable;

  /// Called after the code is copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses
  /// `RawWidgetsLocalizations.copyButtonLabel`, in the user's language.
  final String? copyLabel;

  /// The label of the copy button for a moment after copying; null uses
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// Its style, over [StreamlineThemeData.codeBlockStyle]. Uses
  /// `foregroundColor` and `textStyle` for the code, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).codeBlockStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.teal : c.error;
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
        fontFamily: 'packages/$streamlineFontPackage/$streamlineCodeFontFamily',
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.inkSoft),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      rowColor: (change) => toneOf(change).withValues(alpha: .16),
      signColor: (change) => c.ink,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 0),
                child: Row(
                  children: [
                    if (label != null && theme.effects.ornament)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 10),
                        child: _SpeedLines(),
                      ),
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    ),
                    if (copyable)
                      StreamlineButton(
                        small: true,
                        onPressed: details.copy,
                        child: StreamlineSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return _PlateLamp(
          focused: details.isFocused,
          child: StreamlineCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?head,
                // A long line ends inside the rim.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: child,
                ),
              ],
            ),
          ),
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The lamp behind the plate while the keys are on its lines: it spills past the
// foot and lights the rim from below, as on every framed part.
class _PlateLamp extends StatelessWidget {
  const _PlateLamp({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: focused ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, focus, child) => StreamlinePaint(
        painter: _PlateLampPainter(m, focus, behind: true),
        foregroundPainter: _PlateLampPainter(m, focus, behind: false),
        child: child,
      ),
      child: child,
    );
  }
}

class _PlateLampPainter extends CustomPainter {
  const _PlateLampPainter(this.m, this.focus, {required this.behind});

  final Metal m;
  final double focus;
  final bool behind;

  @override
  void paint(Canvas c, Size s) {
    if (focus <= 0) return;
    final rim = rr(Offset.zero & s, m.theme.shapes.card);
    if (behind) {
      m.footLamp(c, rim, focus);
    } else {
      m.rimLamp(c, rim, rim.deflate(m.theme.shapes.bezel), focus, from: .3);
    }
  }

  @override
  bool shouldRepaint(_PlateLampPainter old) => old.m != m || old.focus != focus;
}

// Three chrome speed lines before the plate's name.
class _SpeedLines extends StatelessWidget {
  const _SpeedLines();

  @override
  Widget build(BuildContext context) => StreamlinePaint(
    size: const Size(22, 11),
    painter: _SpeedLinesPainter(Metal.of(context)),
  );
}

class _SpeedLinesPainter extends CustomPainter {
  const _SpeedLinesPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.speedLines(c, Offset.zero & s);

  @override
  bool shouldRepaint(_SpeedLinesPainter old) => old.m != m;
}
