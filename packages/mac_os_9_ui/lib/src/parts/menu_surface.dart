import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'avatar.dart';
import 'common.dart';

/// The tick of what is chosen now.
final MacOs9Picture macOs9Tick = MacOs9Picture(const [
  '........I',
  '.......II',
  '......II.',
  '.....II..',
  'II..II...',
  'IIIII....',
  '.III.....',
  '..I......',
]);
final MacOs9Picture _beside = MacOs9Picture(const [
  'I.....',
  'II....',
  'III...',
  'IIII..',
  'IIIII.',
  'IIIIII',
  'IIIII.',
  'IIII..',
  'III...',
  'II....',
  'I.....',
]);

// The signs of the keys that are held with another one.
const String _held = '⌃⌥⇧⌘';

/// A shortcut in the two parts that a menu shows: the signs of the keys that are
/// held, such as `⇧⌘`, and the key pressed with them.
(String, String) macOs9ShortcutParts(String shortcut) {
  final compact = shortcut.replaceAll(' ', '');
  var at = 0;
  while (at < compact.length - 1 && _held.contains(compact[at])) {
    at++;
  }
  // Words, such as `Ctrl+S`, are one part, with their spaces.
  return at == 0
      ? ('', shortcut)
      : (compact.substring(0, at), compact.substring(at));
}

/// A row of a menu: a command, one with a submenu, or an option to choose.
class MacOs9MenuRow extends StatelessWidget {
  /// A row with [label].
  const MacOs9MenuRow({
    super.key,
    required this.label,
    this.icon,
    this.shortcut,
    this.detail,
    this.keyWidth = 0,
    this.isChecked = false,
    this.hasSubmenu = false,
    this.isLit,
    required this.states,
    this.style,
  });

  /// The text.
  final String label;

  /// The picture before it, 16 pixels wide and high; null for none.
  final Widget? icon;

  /// The shortcut at its end; null for none.
  final String? shortcut;

  /// A note in small letters at its end; null for none.
  final String? detail;

  /// How wide the widest key of the menu's shortcuts is, in pixels, as
  /// [macOs9KeyWidthOf] says.
  final int keyWidth;

  /// Whether it has a tick.
  final bool isChecked;

  /// Whether it has an arrow at its end.
  final bool hasSubmenu;

  /// Whether it is dark while something in the menu blinks; null lets [states]
  /// say so.
  final bool? isLit;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Its style, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? style;

  /// The height of a row in a menu with [style], in pixels.
  static int heightOf(
    BuildContext context,
    MacOs9Style? style, {
    required bool hasIcon,
  }) {
    final theme = MacOs9Theme.of(context);
    final words = MacOs9StyleOf([
      style,
      theme.menuStyle,
    ], const {}).text(theme.textTheme.body);
    return macOs9RowHeight(
      context,
      math.max(
        macOs9LineOf(context, words),
        hasIcon ? 18 * macOs9TimesOf(context, words) : 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        isLit ??
        !disabled &&
            (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.selected));
    final look = MacOs9StyleOf(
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
    final words = look.text(theme.textTheme.body);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onPressed : c.text);
    final times = macOs9TimesOf(context, words);
    final line = macOs9LineOf(context, words);
    final icon = this.icon;
    final picture = macOs9IconSizeOf(context, icon, times);
    final height = heightOf(context, style, hasIcon: icon != null);
    final above = (height - line) ~/ 2;
    final (held, key) = macOs9ShortcutParts(shortcut ?? '');
    Widget text(String words_) =>
        macOs9Label(Text(words_), style: words, color: ink);
    return MacOs9Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) {
          if (look.backgroundColor case final color?) {
            canvas.rect(0, 0, w, h, color);
          } else {
            canvas
              ..rect(1, 0, w - 2, h, c.highlight)
              ..rect(0, 0, 1, h, c.accent.dark)
              ..rect(w - 1, 0, 1, h, c.accent.deeper);
          }
        }
        if (isChecked) {
          canvas.picture(
            macOs9Tick,
            3 * times,
            (h - macOs9Tick.height * times) ~/ 2,
            c,
            color: ink,
            times: times,
          );
        }
        if (hasSubmenu) {
          canvas.picture(
            _beside,
            w - 12 * times,
            (h - _beside.height * times) ~/ 2,
            c,
            color: ink,
            times: times,
            directional: true,
          );
        }
      },
      child: Stack(
        children: [
          macOs9Padding(
            context,
            MacOs9Row(
              children: [
                Expanded(child: text(label)),
                if (detail case final detail?) ...[
                  SizedBox(width: grid.size(11 * times)),
                  macOs9Label(
                    Text(detail),
                    style: theme.textTheme.caption,
                    color: disabled || lit ? ink : c.secondaryText,
                  ),
                ],
                if (shortcut != null) ...[
                  SizedBox(width: grid.size(11 * times)),
                  text(held),
                  SizedBox(width: grid.size(keyWidth), child: text(key)),
                ],
              ],
            ),
            start: icon == null ? 20 * times : picture + 23 * times,
            top: above,
            end: (hasSubmenu ? 32 : 11) * times,
            bottom: height - above - line,
          ),
          if (icon != null)
            PositionedDirectional(
              start: grid.size(18 * times),
              top: grid.size((height - picture) ~/ 2),
              width: grid.size(picture),
              height: grid.size(picture),
              child: ExcludeSemantics(
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: grid.size(picture)),
                  // A sign grows with the letters; the picture of a person has
                  // its size.
                  child: picture == 16 * times
                      ? macOs9Icon(context, icon, times: times)
                      : icon,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// How wide the widest key of [shortcuts] is in a menu with [style], in pixels.
int macOs9KeyWidthOf(
  BuildContext context,
  Iterable<String> shortcuts,
  MacOs9Style? style,
) {
  final theme = MacOs9Theme.of(context);
  final words = MacOs9StyleOf([
    style,
    theme.menuStyle,
  ], const {}).text(theme.textTheme.body);
  return shortcuts.fold(
    12 * macOs9TimesOf(context, words),
    (width, shortcut) => math.max(
      width,
      macOs9WidthOf(context, macOs9ShortcutParts(shortcut).$2, words),
    ),
  );
}

/// A line between two groups of rows.
class MacOs9MenuLine extends StatelessWidget {
  /// A line across the menu.
  const MacOs9MenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MacOs9Theme.of(context).colors.shades;
    final touched = MacOs9Theme.isTouched(context);
    return MacOs9Paint(
      minSize: (0, touched ? 12 : 6),
      painter: (canvas) => canvas
        ..rect(0, canvas.height ~/ 2 - 1, canvas.width, 1, s[8])
        ..rect(0, canvas.height ~/ 2, canvas.width, 1, s[15]),
    );
  }
}

/// The surface of a menu, with its shadow beside it.
class MacOs9MenuSurface extends StatelessWidget {
  /// A surface round [rows].
  const MacOs9MenuSurface({
    super.key,
    required this.rows,
    this.maxSize = Size.infinite,
    this.minWidth = 0,
    this.hugs = true,
    this.style,
  });

  /// The rows, or one list of them that scrolls.
  final List<Widget> rows;

  /// The room there is for it.
  final Size maxSize;

  /// Its least width, in pixels.
  final int minWidth;

  /// Whether it is as wide as its widest row; false fills the width it is given.
  final bool hugs;

  /// Its style, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.menuStyle], const {});
    final list = rows.length == 1
        ? rows.single
        : SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          );
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(2, h, w - 1, 1, s[2])
          ..rect(w, 2, 1, h - 2, s[2])
          ..rect(0, 0, w, h, s[0])
          ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? c.face)
          ..rect(1, 1, w - 3, 1, s[15])
          ..rect(1, 1, 1, h - 3, s[15])
          ..rect(w - 2, 2, 1, h - 3, s[9])
          ..rect(2, h - 2, w - 3, 1, s[9]);
      },
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(maxSize),
        child: Padding(
          padding: EdgeInsets.all(grid.unit),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: math.max(0, grid.size(minWidth - 2)),
            ),
            child: hugs ? IntrinsicWidth(child: list) : list,
          ),
        ),
      ),
    );
  }
}
