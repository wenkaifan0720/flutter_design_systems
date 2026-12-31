import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'frames.dart';
import 'helpers/fonts.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, such as a command or a file, with a name and a button
/// to copy it. [NeumorphicCodeBlock.lines] shows a change, with a plus before
/// added lines and a minus before removed ones.
///
/// The copy leaves out the line numbers, the signs and the removed lines. For
/// colours in the code, set [RawCodeLine.span]. The font is Red Hat Mono, which
/// comes with Neumorphism; [style] can set another.
///
/// ```dart
/// NeumorphicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class NeumorphicCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  NeumorphicCodeBlock(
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
  const NeumorphicCodeBlock.lines(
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

  /// The style; it overrides [NeumorphicThemeData.codeBlockStyle]. It is for
  /// the box, and `textStyle` and `foregroundColor` are for the code.
  ///
  /// Doesn't use `padding` and `iconSize`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.pigment : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: neumorphicFontFamily('Red Hat Mono'),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.text,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textTertiary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      rowColor: (change) => toneOf(change).withValues(alpha: .14),
      signColor: (change) =>
          change == RawLineChange.added ? c.pigmentText : c.danger,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label ?? '', style: theme.textTheme.title),
                    ),
                    if (copyable)
                      NeumorphicButton(
                        size: NeumorphicButtonSize.small,
                        onPressed: details.copy,
                        child: NeumorphicSwap<bool>(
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
            NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.well,
              states: {if (details.isFocused) WidgetState.focused},
              style: style,
              themeStyle: theme.codeBlockStyle,
              child: child,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
