import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'kit.dart';
import 'swap.dart';

/// A line of a [NothingCodeBlock]: its text, its number, and whether it was
/// added or removed.
///
/// {@category Display}
typedef NothingCodeLine = RawCodeLine;

/// Whether a [NothingCodeLine] was added, removed or neither.
///
/// {@category Display}
typedef NothingLineChange = RawLineChange;

/// Code with a copy button, such as a command, a key or a file. For a change to
/// a file, use [NothingCodeBlock.lines].
///
/// Long lines scroll sideways, or [wrap]. Copying leaves out line numbers and
/// removed lines. To colour the code, give [NothingCodeLine.span]. The font is
/// Geist Mono; another one goes into [style].
///
/// ```dart
/// NothingCodeBlock('flutter pub add nothing_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class NothingCodeBlock extends StatelessWidget {
  /// A block with [code].
  NothingCodeBlock(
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
  const NothingCodeBlock.lines(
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

  /// The lines in their order.
  final List<NothingCodeLine> lines;

  /// What the code is, such as its language or the name of a file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether a long line wraps, in place of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. Set it for a text
  /// that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a copy button.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null takes
  /// [RawWidgetsLocalizations.copyButtonLabel], in the app's language.
  final String? copyLabel;

  /// The label of the copy button for a moment after copying; null takes
  /// [RawWidgetsLocalizations.copiedLabel].
  final String? copiedLabel;

  /// Its style, over [NothingThemeData.codeBlockStyle].
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] are for the block,
  /// [RawStyle.textStyle] and [RawStyle.foregroundColor] for the code, and
  /// [RawStyle.padding] for the space around it.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      NothingFace(fill: c.card, radius: math.min(16, part.corners.card)),
    );
    final padding = part.padding(const EdgeInsets.all(14));
    final label = this.label;
    // A node of its own, so that what is copied changes nothing round it.
    return Semantics(
      container: true,
      child: RawCodeBlock(
        lines: lines,
        lineNumbers: lineNumbers,
        wrap: wrap,
        textDirection: textDirection,
        onCopy: onCopy,
        copiedLabel: copiedWord,
        textStyle: part.text(
          const TextStyle(
            fontFamily: 'packages/$nothingFontPackage/$nothingCodeFontFamily',
            fontFamilyFallback: ['monospace', 'Menlo', 'Consolas'],
            fontSize: 13,
            height: 20 / 13,
            leadingDistribution: TextLeadingDistribution.even,
            letterSpacing: 0,
          ),
          part.ink(c.ink),
        ),
        numberStyle: TextStyle(color: c.inkMuted),
        padding: padding,
        rowColor: (change) =>
            (change == RawLineChange.added ? c.success : c.danger).withValues(
              alpha: 0.1,
            ),
        signColor: (change) => _toneOf(c, change),
        builder: (context, details, child) => part.surface(
          face.copyWith(focus: details.isFocused ? 1 : 0),
          // Inside the hairline, so that a tinted line ends at it.
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(math.max(0, face.radius - 1)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (label != null || copyable) ...[
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: part.direction == TextDirection.ltr
                            ? padding.left
                            : padding.right,
                        end: 5,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 40),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label ?? '',
                                style: part.type.secondary,
                              ),
                            ),
                            if (copyable)
                              _copy(part, details, copyWord, copiedWord),
                          ],
                        ),
                      ),
                    ),
                    const NothingDivider(),
                  ],
                  NothingEdgeFade(enabled: !wrap, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    NothingPart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => NothingButton.text(
    onPressed: details.copy,
    style: NothingStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ),
      textStyle: WidgetStatePropertyAll(part.type.secondary),
    ),
    icon: NothingSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          NothingIcon(copied ? NothingIcons.check : NothingIcons.copy),
    ),
    child: NothingSwap<bool>(
      value: details.copied,
      builder: (context, copied) => Text(copied ? copiedWord : copyWord),
    ),
  );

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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

Color _toneOf(NothingColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.dangerText;
