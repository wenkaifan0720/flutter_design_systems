import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../fonts.dart';
import '../../glyphs.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pressable/pressable.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// A block of code with a button to copy it, and perhaps a [label] above it.
/// [FrostedCodeBlock.lines] shows a change to code.
///
/// Long lines scroll sideways, also with the arrow keys, or [wrap]. A line that
/// a change adds or removes has a colour and a sign, and a screen reader reads
/// which. The copy has no line numbers and no removed lines.
///
/// It uses the typeface DM Mono, which the package includes. It doesn't colour
/// the code: do that with [RawCodeLine.span].
///
/// ```dart
/// FrostedCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class FrostedCodeBlock extends StatelessWidget {
  /// A block with [code].
  FrostedCodeBlock(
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

  /// A block with [lines], for a change or for coloured code.
  const FrostedCodeBlock.lines(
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

  /// The lines.
  final List<RawCodeLine> lines;

  /// What the code is, as its language or the name of a file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether long lines wrap instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. For text that
  /// isn't code use the reader's.
  final TextDirection? textDirection;

  /// Whether it has a button to copy the code.
  final bool copyable;

  /// Called after the code is copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses
  /// `RawWidgetsLocalizations.copyButtonLabel`.
  final String? copyLabel;

  /// The label of the copy button just after a copy; null uses
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// Its style, over [FrostedComponentThemes.codeBlock].
  ///
  /// Uses only `backgroundColor` and `textStyle`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final colors = t.colorScheme;
    final own = RawStyleOf([
      style,
      context.frostedTheme.components.codeBlock,
    ], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final corner = t.corner(RawCorner.medium, FrostedCorners.r14);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: frostedFontFamily(frostedCodeFamily),
        fontFamilyFallback: t.textTheme.mono.fontFamilyFallback,
        fontSize: 13,
        height: 20 / 13,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: colors.textTertiary),
      padding: const EdgeInsets.all(FrostedSpacing.s14),
      rowColor: (change) => change == RawLineChange.added
          ? colors.successSubtle
          : colors.dangerSubtle,
      signColor: (change) =>
          change == RawLineChange.added ? colors.success : colors.danger,
      builder: (context, details, child) => FrostedFocusRing(
        shown: details.isFocused,
        radius: corner,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(corner),
          color: own.backgroundColor ?? t.glass.well,
          edge: colors.border,
          edges: const EdgeInsets.all(FrostedStrokes.hairline),
          clipChild: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null || copyable)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: colors.border,
                        width: FrostedStrokes.hairline,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: FrostedSpacing.s14,
                      end: FrostedSpacing.s4,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: t.textTheme.bodySmall,
                            ),
                          ),
                          if (copyable)
                            FrostedButton.quiet(
                              size: FrostedButtonSize.small,
                              onPressed: details.copy,
                              icon: FrostedSwap<bool>(
                                value: details.copied,
                                builder: (context, copied) => Icon(
                                  copied
                                      ? FrostedGlyphs.check
                                      : LucideIcons.copy,
                                ),
                              ),
                              child: FrostedSwap<bool>(
                                value: details.copied,
                                builder: (context, copied) =>
                                    Text(copied ? copiedWord : copyWord),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              child,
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
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
