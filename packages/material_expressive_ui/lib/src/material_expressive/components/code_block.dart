import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../fonts.dart';
import '../icons.dart';
import '../parts/part_style.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a file, or a change to one, with an
/// optional [label] and a copy button.
///
/// An added line is marked with a `+`, a removed one with a `−`. To colour
/// keywords, give a line a [RawCodeLine.span].
///
/// ```dart
/// ExpressiveCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ExpressiveCodeBlock extends StatelessWidget {
  /// A block with [code].
  ExpressiveCodeBlock(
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
  const ExpressiveCodeBlock.lines(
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

  /// The reading direction; left to right when null. Set the app's direction
  /// for a text that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a button that copies the code. Removed lines aren't copied.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label for a moment after copying; "Copied" in the app's language when
  /// null.
  final String? copiedLabel;

  /// Its style, over [ExpressiveThemeData.codeBlockTheme].
  ///
  /// Uses only `backgroundColor`, `side` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(
      context.expressiveTheme.codeBlockTheme,
      style,
    );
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
        fontFamily: expressiveFontFamily(expressiveCodeFamily),
        fontFamilyFallback: t.type.bodyMedium.fontFamilyFallback,
        fontSize: 14,
        height: 20 / 14,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: c.onSurfaceVariant),
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      rowColor: (change) =>
          change == RawLineChange.added ? c.primaryContainer : c.errorContainer,
      signColor: (change) => change == RawLineChange.added
          ? c.onPrimaryContainer
          : c.onErrorContainer,
      builder: (context, details, child) => ExpressiveFocusRingBox(
        focused: details.isFocused,
        shape: t.shapes.large,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: own.background ?? c.surfaceContainerHigh,
            shape: t.shapes.large.copyWith(side: own.side ?? BorderSide.none),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: t.shapes.large,
              textDirection: Directionality.of(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveSpacing.s16,
                      end: ExpressiveSpacing.s8,
                      top: ExpressiveSpacing.s8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label ?? '',
                            style: t.type.titleSmall.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (copyable)
                          ExpressiveTextButton(
                            size: ExpressiveButtonSize.extraSmall,
                            icon: ExpressiveSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) => ExpressiveIcon(
                                copied
                                    ? ExpressiveSymbols.check
                                    : ExpressiveSymbols.contentCopy,
                              ),
                            ),
                            onPressed: details.copy,
                            child: ExpressiveSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) =>
                                  Text(copied ? copiedWord : copyWord),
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
