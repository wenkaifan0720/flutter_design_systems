import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A row of a menu: an option to choose.
class MacOsXMenuRow extends StatelessWidget {
  /// A row with [label].
  const MacOsXMenuRow({
    super.key,
    required this.label,
    this.icon,
    this.shortcut,
    this.keyWidth = 0,
    this.isSubmenu = false,
    this.end = 12,
    this.isChecked = false,
    this.isLit,
    required this.states,
    this.style,
  });

  /// The text.
  final String label;

  /// The picture before it, 16 pixels wide and high; null for none.
  final Widget? icon;

  /// The keys that do the same, at the end; null for none.
  final String? shortcut;

  /// How wide the last key of any row in the menu is, so that these stand in one
  /// column.
  final double keyWidth;

  /// Whether it has an arrow at the end, for the menu that it opens.
  final bool isSubmenu;

  /// The room after the label when there is no [shortcut].
  final double end;

  /// Whether it has a tick.
  final bool isChecked;

  /// Whether it is blue while something in the menu blinks; null lets [states]
  /// say so.
  final bool? isLit;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Its style, over [MacOsXThemeData.menuStyle].
  final MacOsXStyle? style;

  // The signs for the keys that are held, and the key itself.
  static final RegExp _held = RegExp('^[⌃⌥⇧⌘]+');

  /// [shortcut] in the keys that are held and the one that is pressed.
  static (String, String) keysOf(String shortcut) {
    final held = _held.stringMatch(shortcut) ?? '';
    return (held, shortcut.substring(held.length).trim());
  }

  /// How much larger than with a mouse the rows of a menu with [style] are.
  static double scaleOf(BuildContext context, MacOsXStyle? style) =>
      macOsXLineOf(context, wordsOf(context, style)) / 17;

  /// The text style of a menu with [style].
  static TextStyle wordsOf(BuildContext context, MacOsXStyle? style) {
    final theme = MacOsXTheme.of(context);
    return theme.textTheme.menu.merge(
      RawStyleOf([style, theme.menuStyle], const {}).textStyle,
    );
  }

  /// Where the label of a row begins in a menu with [style].
  static double startOf(BuildContext context, MacOsXStyle? style) =>
      21 * scaleOf(context, style);

  /// The height of a row in a menu with [style].
  static double heightOf(BuildContext context, MacOsXStyle? style) => math.max(
    macOsXLineOf(context, wordsOf(context, style)) + 2,
    MacOsXTheme.isTouched(context)
        ? 44
        : RawTapTargets.of(context).sizeOn().height,
  );

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        isLit ??
        !disabled &&
            (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.selected));
    final look = RawStyleOf(
      [style, theme.menuStyle],
      {
        ...states.difference(const {
          WidgetState.focused,
          WidgetState.hovered,
          WidgetState.pressed,
          WidgetState.selected,
        }),
        if (lit) WidgetState.hovered,
      },
    );
    final words = theme.textTheme.menu.merge(look.textStyle);
    final ink = macOsXInk(
      look.foregroundColor ?? (lit ? c.onHighlight : c.text),
      disabled: disabled,
    );
    final scale = macOsXLineOf(context, words) / 17;
    final touched = MacOsXTheme.isTouched(context);
    final shortcut = this.shortcut;
    final (held, key) = shortcut == null ? ('', '') : keysOf(shortcut);
    Widget letters(String text) =>
        macOsXLabel(Text(text), style: words, color: ink);
    final row = MacOsXPaint(
      minSize: Size(0, heightOf(context, style)),
      painter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        final middle = height / 2;
        final mark = lit ? ink : ink.withValues(alpha: ink.a * .67);
        if (isSubmenu) {
          final x = width - 19 * scale, y = middle - .5 * scale;
          canvas.fill(
            Path()
              ..moveTo(x, y - 5 * scale)
              ..lineTo(x + 8.4 * scale, y)
              ..lineTo(x, y + 5 * scale)
              ..close(),
            mark,
          );
        }
        if (!isChecked) return;
        canvas.upright(5 * scale, middle - 5 * scale, 11 * scale, () {
          canvas.fill(
            macOsXStroke([
              Offset(2.1 * scale, 4.6 * scale),
              Offset(4.5 * scale, 8.8 * scale),
              Offset(9.8 * scale, .4 * scale),
            ], 2 * scale),
            mark,
          );
        });
      },
      child: Padding(
        // The words stand a little above the middle.
        padding: EdgeInsetsDirectional.only(
          start: 21 * scale,
          end: (shortcut == null ? end : 8) * scale,
          bottom: 2 * scale,
        ),
        child: Row(
          children: [
            if (icon case final icon?) ...[
              SizedBox.square(
                dimension: (touched ? 20.4 : 16) * scale,
                child: ExcludeSemantics(child: FittedBox(child: icon)),
              ),
              SizedBox(width: touched ? 10 : 6),
            ],
            Expanded(child: letters(label)),
            if (shortcut != null) ...[
              SizedBox(width: touched ? 14 : 20 * scale),
              letters(held),
              SizedBox(
                width: math.max(14 * scale, keyWidth),
                child: letters(key),
              ),
            ],
          ],
        ),
      ),
    );
    return lit
        ? MacOsXStripes(
            colors: look.backgroundColor == null
                ? c.highlight
                : [look.backgroundColor!],
            child: row,
          )
        : row;
  }
}

/// The surface of a menu with its shadow, a little see-through with a mouse.
class MacOsXMenuSurface extends StatelessWidget {
  /// A surface round [child].
  const MacOsXMenuSurface({
    super.key,
    required this.child,
    this.maxSize = Size.infinite,
    this.minWidth = 0,
    this.style,
  });

  /// The rows.
  final Widget child;

  /// The room there is for it.
  final Size maxSize;

  /// Its least width.
  final double minWidth;

  /// Its style, over [MacOsXThemeData.menuStyle].
  final MacOsXStyle? style;

  /// Over the first row and under the last one.
  static const double edge = 4;

  /// The shadow of a menu, and of all else that floats for a moment.
  static const MacOsXShadow shadow = MacOsXShadow([
    (alpha: .436, down: 8.2, soft: 3.44, radius: 10.3),
    // A thin line over its top.
    (alpha: .24, down: -1.2, soft: .36, radius: 0),
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.menuStyle], const {});
    final color = look.backgroundColor;
    return MacOsXPaint(
      painter: (canvas) =>
          canvas.shadow(0, 0, canvas.size.width, canvas.size.height, shadow),
      foregroundPainter: c.isDark ? macOsXEdge : null,
      child: MacOsXStripes(
        colors: color != null
            ? [color]
            : MacOsXTheme.isTouched(context)
            // On a phone a menu covers much that would shine through it.
            ? [for (final line in c.menu) line.withValues(alpha: 1)]
            : c.menu,
        child: ConstrainedBox(
          constraints: BoxConstraints.loose(maxSize),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: edge),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: minWidth),
              // On a whole pixel, where a submenu begins.
              child: IntrinsicWidth(stepWidth: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
