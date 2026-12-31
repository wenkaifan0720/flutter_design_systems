import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'check_mark.dart';
import 'glass.dart';
import 'nav.dart' show PlainPress;
import 'ring.dart';
import 'sizes.dart';
import 'swap.dart';
import 'tones.dart';
import 'squircle.dart';

// The ground: the system's tertiary fill, as Apple lays under what is set apart on a page.
const _ground = Tones(
  Color(0x1F767680),
  Color(0x3D767680),
  Color(0x33767680),
  Color(0x52767680),
);
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
// The system's green and red, for the signs of a change; under its lines a seventh of them, a fifth in the dark.
const _green = Tones(
  Color(0xFF008932),
  Color(0xFF30D158),
  Color(0xFF006B27),
  Color(0xFF4AD968),
);
const _red = Tones(
  Color(0xFFE9152D),
  Color(0xFFFF6165),
  Color(0xFFB80F22),
  Color(0xFFFF8A8D),
);

/// Code to read and to copy, or a change to one to look through ([GlassCodeBlock.lines]): a command, a file, what an assistant wrote.
///
/// ```dart
/// GlassCodeBlock('flutter pub add liquid_glass_design_ui', label: 'Terminal')
/// ```
///
/// It lies on the page on a grey ground, its name and a key that copies it over it. Long lines scroll sideways together, with the
/// arrow keys too once Tab is on them, or [wrap]. A line that is
/// new or taken away stands on green or red behind a + or a −, and a screen reader hears which; a copy leaves out the numbers, the signs and
/// the lines taken away. Colouring a language is the app's, through [RawCodeLine.span]. It has no glass, being content. Code reads from left
/// to right in every language; a change to words can take their [textDirection].
///
/// The words are in the system's fixed-width font on an iPhone, an iPad and a Mac. A browser has none of its own to give: name one the
/// app ships in [style].
class GlassCodeBlock extends StatelessWidget {
  /// Shows [code] as it stands.
  GlassCodeBlock(
    String code, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.style,
    this.brightness,
  }) : lines = RawCodeLine.of(code);

  /// Shows [lines] one by one: a change, or lines in colours of their own.
  const GlassCodeBlock.lines(
    this.lines, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.style,
    this.brightness,
  });

  /// The lines, in order.
  final List<RawCodeLine> lines;

  /// What the code is: its language, a file's name.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line goes on under itself rather than scroll.
  final bool wrap;

  /// Which way the lines run; from left to right, as code does, when null. For a change to words of the reader's language, give theirs.
  final TextDirection? textDirection;

  /// Whether there is a key that copies it.
  final bool copyable;

  /// Called once it has been copied.
  final VoidCallback? onCopy;

  /// The style of the code, over the part's own: a font of the app's.
  final TextStyle? style;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // Apple's Footnote, on a phone too: some forty characters a line.
  static const _size = 13.0;

  // Apple's fixed-width font by the name its systems give it, then those other systems have.
  static const _font = '.AppleSystemUIFontMonospaced',
      _others = [
        'SF Mono',
        'Menlo',
        'Roboto Mono',
        'Cascadia Mono',
        'Consolas',
        'DejaVu Sans Mono',
        'monospace',
      ];

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        words = RawWidgetsLocalizations.of(context),
        label = this.label,
        mac = GlassSizes.isDesktopOf(context),
        room = mac ? 12.0 : 16.0,
        round = mac ? 10.0 : 16.0;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final second = _second.at(dark, strong),
            ink = pageInk(context).at(dark, strong),
            note = TextStyle(fontSize: sizes.note, color: second);
        Color of(RawLineChange change) =>
            (change == RawLineChange.added ? _green : _red).at(dark, strong);
        return RawCodeBlock(
          lines: lines,
          lineNumbers: lineNumbers,
          wrap: wrap,
          textDirection: textDirection,
          onCopy: onCopy,
          // In a browser with a font for ⌘ and its like, as the page's own text (see GlassHost).
          textStyle: const RawTypeface().apply(
            TextStyle(
              fontFamily: _font,
              fontFamilyFallback: _others,
              fontSize: _size,
              height: 1.4,
              leadingDistribution: TextLeadingDistribution.even,
              letterSpacing: 0,
              color: ink,
            ).merge(style),
          ),
          // With more contrast the numbers and signs are told from the tints under them by the ink.
          numberStyle: TextStyle(color: Color.lerp(second, ink, .35 * strong)),
          padding: EdgeInsets.fromLTRB(
            room,
            label == null && !copyable ? room : 4,
            room,
            room,
          ),
          rowColor: (change) => of(change).withValues(alpha: .14 + .06 * dark),
          signColor: (change) => Color.lerp(of(change), ink, strong)!,
          builder: (context, details, child) => Ring(
            shown: details.isFocused,
            shape: GlassShape.rounded(round),
            child: GlassClipRSuperellipse(
              borderRadius: BorderRadius.circular(round),
              child: ColoredBox(
                color: _ground.at(dark, strong),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (label != null || copyable)
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          room,
                          mac ? 4 : 6,
                          room - 8,
                          0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: note,
                              ),
                            ),
                            if (copyable)
                              PlainPress(
                                onPressed: details.copy,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 5,
                                  children: [
                                    GlassSwap<bool>.symbol(
                                      value: details.copied,
                                      builder: (context, copied) =>
                                          _CopySign(copied, sizes.note, second),
                                    ),
                                    DefaultTextStyle.merge(
                                      style: note,
                                      child: GlassSwap<bool>(
                                        value: details.copied,
                                        builder: (context, copied) => Text(
                                          copied
                                              ? words.copiedLabel
                                              : words.copyButtonLabel,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    child,
                  ],
                ),
              ),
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
      ..add(EnumProperty('textDirection', textDirection, defaultValue: null))
      ..add(FlagProperty('copyable', value: copyable, ifFalse: 'no copy'))
      ..add(ObjectFlagProperty.has('onCopy', onCopy))
      ..add(DiagnosticsProperty('style', style, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }
}

// Two sheets, one behind the other, or the checkmark once it is copied, beside words of [words] points.
class _CopySign extends StatelessWidget {
  const _CopySign(this.copied, this.words, this.color);

  final bool copied;
  final double words;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(words);
    return CustomPaint(
      size: Size.square(size * 1.15),
      painter: copied
          ? CheckMarkPainter(color, size)
          : _SheetsPainter(color, size),
    );
  }
}

class _SheetsPainter extends CustomPainter {
  const _SheetsPainter(this.color, this.words);

  final Color color;
  final double words;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        pen = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = .089 * words
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
        round = Radius.circular(.14 * s);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(.08 * s, .3 * s, .64 * s, .94 * s),
          round,
        ),
        pen,
      )
      // The one behind shows round the other's upper corner.
      ..drawPath(
        Path()
          ..moveTo(.36 * s, .1 * s)
          ..lineTo(.78 * s, .1 * s)
          ..arcToPoint(Offset(.92 * s, .24 * s), radius: round)
          ..lineTo(.92 * s, .6 * s)
          ..arcToPoint(Offset(.8 * s, .74 * s), radius: round),
        pen,
      );
  }

  @override
  bool shouldRepaint(_SheetsPainter old) =>
      old.color != color || old.words != words;
}
