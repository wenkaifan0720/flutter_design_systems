import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'kit.dart';
import 'swap.dart';

/// A line of a [OneCodeBlock]: its text, its number, and whether it was added
/// or removed.
///
/// {@category Display}
typedef OneCodeLine = RawCodeLine;

/// Whether a [OneCodeLine] was added, removed or neither.
///
/// {@category Display}
typedef OneLineChange = RawLineChange;

/// Code with a copy button, such as a command, a key or a file. For a change to
/// a file, use [OneCodeBlock.lines].
///
/// Long lines scroll sideways, or [wrap]. Copying leaves out line numbers and
/// removed lines. To colour the code, give [OneCodeLine.span]. The font is
/// Geist Mono; another one goes into [style].
///
/// ```dart
/// OneCodeBlock('flutter pub add one_design_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class OneCodeBlock extends StatelessWidget {
  /// A block with [code].
  OneCodeBlock(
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
  const OneCodeBlock.lines(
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
  final List<OneCodeLine> lines;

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

  /// Its style, over [OneThemeData.codeBlockStyle]. [RawStyle.backgroundColor]
  /// and [RawStyle.borderRadius] are for the block, [RawStyle.textStyle] and
  /// [RawStyle.foregroundColor] for the code, and [RawStyle.padding] for the
  /// space around it.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      OneFace(
        fill: part.ground.isPage ? c.card : part.ground.fillColor(c),
        radius: 16,
      ),
    );
    final padding = part.padding(const EdgeInsets.all(16));
    final label = this.label;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: part.text(
        const TextStyle(
          fontFamily: 'packages/$oneFontPackage/$oneCodeFontFamily',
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
      rowColor: (change) => _toneOf(c, change).withValues(alpha: 0.1),
      signColor: (change) => _toneOf(c, change),
      builder: (context, details, child) => part.surface(
        face.copyWith(line: details.isFocused ? 1 : 0),
        washes: false,
        // A tinted line ends at the corner.
        child: ClipRRect(
          borderRadius: BorderRadius.circular(face.radius),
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
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label ?? '',
                            style: part.theme.textTheme.secondary,
                          ),
                        ),
                        if (copyable)
                          OneTight(
                            child: _copy(part, details, copyWord, copiedWord),
                          ),
                      ],
                    ),
                  ),
                ),
                const OneDivider(),
              ],
              OneEdgeFade(enabled: !wrap, child: child),
            ],
          ),
        ),
      ),
    );
  }

  Widget _copy(
    OnePart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => OneButton.text(
    onPressed: details.copy,
    style: part.feel.asStyle().copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ),
      textStyle: WidgetStatePropertyAll(part.theme.textTheme.secondary),
    ),
    icon: OneSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          OneIcon(copied ? OneIcons.check : OneIcons.copy),
    ),
    child: OneSwap<bool>(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

Color _toneOf(OneColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.danger;
