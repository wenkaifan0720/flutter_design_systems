import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code with its name and a copy button. [GlossCodeBlock.lines] shows a change,
/// with + and − for the lines added and taken away. Long lines scroll sideways,
/// or wrap with [wrap].
///
/// Copying leaves out line numbers, signs and removed lines. For coloured code
/// give the spans yourself, in [RawCodeLine.span].
///
/// ```dart
/// GlossCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class GlossCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  GlossCodeBlock(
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

  /// Code line by line, for a change or for colours.
  const GlossCodeBlock.lines(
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

  /// The code's name: its language or a file name.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether long lines wrap.
  final bool wrap;

  /// The direction of the lines, left to right when null. Set it for text that
  /// isn't code.
  final TextDirection? textDirection;

  /// Whether there is a copy button.
  final bool copyable;

  /// Called after copying.
  final VoidCallback? onCopy;

  /// The label of the copy button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label of the copy button just after copying; "Copied" in the app's
  /// language when null.
  final String? copiedLabel;

  /// Its style, over [GlossThemeData.codeBlockStyle]: `textStyle` is the
  /// code's.
  ///
  /// Doesn't use `iconColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final direction = Directionality.of(context);
    final radius = theme.shapeScheme.corners.radius(RawCorner.medium);
    final well = glossStyledDecoration(
      GlossSurfaceDecoration.well(c, radius: radius),
      theme,
      layered,
      direction,
      step: RawCorner.medium,
    );
    final ink = layered.foregroundColor ?? c.text;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.jadeText : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: glossRegisteredFamily(glossCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.symmetric(
        horizontal: GlossSpacing.regular,
        vertical: GlossSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .14),
      signColor: toneOf,
      builder: (context, details, child) => GlossSurface(
        decoration: well.copyWith(
          focus: glossFocusOf(c, focused: details.isFocused),
        ),
        child: GlossGroundScope(
          ground: GlossGround.well,
          child: ClipRRect(
            borderRadius: well.corners ?? BorderRadius.circular(radius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.hairline)),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: GlossSpacing.regular,
                        end: GlossSpacing.small,
                      ),
                      child: Row(
                        spacing: GlossSpacing.small,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: GlossSpacing.small,
                              ),
                              child: Text(
                                label ?? '',
                                style: theme.textTheme.secondary,
                              ),
                            ),
                          ),
                          if (copyable)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: GlossSpacing.tight,
                              ),
                              child: GlossButton.text(
                                onPressed: details.copy,
                                style: const GlossStyle(
                                  padding: WidgetStatePropertyAll(
                                    EdgeInsets.symmetric(
                                      horizontal: GlossSpacing.small,
                                    ),
                                  ),
                                ),
                                child: GlossSwap<bool>(
                                  value: details.copied,
                                  builder: (context, copied) =>
                                      Text(copied ? copiedWord : copyWord),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                child,
              ],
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
