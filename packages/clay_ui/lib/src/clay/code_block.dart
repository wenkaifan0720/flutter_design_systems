import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, such as a command or a file, with a name and a button
/// to copy it. [ClayCodeBlock.lines] shows a change, with a plus before added
/// lines and a minus before removed ones.
///
/// The copy leaves out the line numbers, the signs and the removed lines. For
/// colours in the code, set [RawCodeLine.span]. The font is Red Hat Mono, which
/// comes with Claymorphism; [style] can set another.
///
/// ```dart
/// ClayCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ClayCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  ClayCodeBlock(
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
  const ClayCodeBlock.lines(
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

  /// The direction of the lines. Null is from left to right, as for code. For
  /// other text, give the direction of its language.
  final TextDirection? textDirection;

  /// Whether it has a button to copy the code.
  final bool copyable;

  /// Called when the code has been copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses a text in the user's language.
  final String? copyLabel;

  /// The label of the copy button just after copying; null uses a text in the
  /// user's language.
  final String? copiedLabel;

  /// The style; it overrides [ClayThemeData.codeBlockStyle]. Uses only
  /// `backgroundColor`, for the box, and `textStyle`, for the code.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([
      style,
      ClayTheme.of(context).codeBlockStyle,
    ], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: clayRegisteredFamily(clayCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        color: c.text,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.all(ClaySpacing.regular),
      rowColor: (change) =>
          (change == RawLineChange.added ? c.success : c.danger).withValues(
            alpha: 0.18,
          ),
      signColor: (change) =>
          change == RawLineChange.added ? c.text : c.dangerText,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || copyable)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ClaySpacing.tight,
                bottom: ClaySpacing.tight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label ?? '', style: theme.textTheme.label),
                  ),
                  if (copyable)
                    ClayButton.text(
                      onPressed: details.copy,
                      icon: ClaySwap<bool>(
                        value: details.copied,
                        builder: (context, copied) => copied
                            ? clayGlyph(context, RawGlyph.check)
                            : const SizedBox.shrink(),
                      ),
                      child: ClaySwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Text(copied ? copiedWord : copyWord),
                      ),
                    ),
                ],
              ),
            ),
          ClaySurface(
            decoration: ClaySurfaceDecoration.well(
              c,
              color: own.backgroundColor,
              radius: clayCornerBetween(theme, 20),
            ).copyWith(focus: details.isFocused ? 1 : 0),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
