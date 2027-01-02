import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'dim.dart';
import 'held_mouse.dart';
import 'title_bar.dart';
import 'unroll.dart';

final Win95Bitmap _dot = Win95Bitmap(const [
  '.####.',
  '######',
  '######',
  '######',
  '######',
  '.####.',
]);

// How long the mouse rests on a row before its submenu opens, and on another one
// before that closes.
const Duration _submenuDelay = Duration(milliseconds: 400);

/// A row of a menu: a command, a submenu or a line.
///
/// ```dart
/// Win95MenuEntry(label: '&Undo', shortcut: 'Ctrl+Z', onPressed: undo)
/// ```
///
/// A command that is `checked` has a tick, and with `isRadio` a dot, for the one
/// that is chosen among several. An [icon] takes the place of both.
///
/// {@category Menus}
@immutable
class Win95MenuEntry extends RawMenuEntry {
  /// A command with [label], or a submenu with [children]. A command without
  /// [onPressed] is switched off.
  ///
  /// Put an `&` before the letter that chooses it from the keyboard, as in a
  /// [Win95AccessText].
  const Win95MenuEntry({
    required super.label,
    Widget? icon,
    super.shortcut,
    super.checked,
    super.isRadio,
    super.children,
    super.onPressed,
  }) : _divider = false,
       super(leading: icon);

  /// A line between two groups of commands.
  const Win95MenuEntry.divider() : _divider = true, super(label: '');

  final bool _divider;

  /// The picture before the label, 16 pixels large; null for none.
  Widget? get icon => leading;

  @override
  bool get divider => _divider;

  // The label as it was given, with the `&`.
  String get _text => super.label;

  @override
  String get label => Win95AccessText(_text).label;

  @override
  String? get accessKey => Win95AccessText(_text).accessKey;
}

/// The menu bar of a window, such as File, Edit and Help.
///
/// A menu opens as soon as the mouse is pressed, and letting go over a command
/// chooses it. Alt with the underlined letter opens a menu, too, and Alt alone
/// or F10 goes to the bar.
///
/// ```dart
/// Win95MenuBar(
///   menus: [
///     Win95MenuEntry(
///       label: '&File',
///       children: [
///         Win95MenuEntry(label: '&New', shortcut: 'Ctrl+N', onPressed: add),
///         const Win95MenuEntry.divider(),
///         Win95MenuEntry(label: 'E&xit', onPressed: close),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Menus}
class Win95MenuBar extends StatelessWidget {
  /// A bar with [menus], each with `children`.
  const Win95MenuBar({
    super.key,
    required this.menus,
    this.usesAccessKeys,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<Win95MenuEntry> menus;

  /// Whether the underlined letters work on the keyboard; null does so in an app
  /// on Windows and Linux. On a Mac, Alt types other characters, and in a browser
  /// it opens the browser's own menu.
  final bool? usesAccessKeys;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the bar and its menus, over [Win95ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final columns = _columnsOf(context, style, [
      for (final menu in menus) ?menu.children,
    ]);
    return Win95MenuFocus(
      child: RawMenuBar(
        menus: menus,
        usesAccessKeys: usesAccessKeys ?? (kIsWeb ? false : null),
        openOnPress: true,
        submenuDelay: _submenuDelay,
        semanticLabel: semanticLabel,
        motion: win95MotionOf(context),
        closeMotion: RawMotion.none,
        placement: const RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        mouseCursor: SystemMouseCursors.basic,
        barBuilder: (context, items) => RawWrap(children: items),
        itemBuilder: (context, entry, level, states) =>
            level == RawMenuLevel.bar
            ? _MenuName(entry: entry, states: states, style: style)
            : Win95MenuRow(
                entry: entry,
                column: columns[entry],
                states: states,
                style: style,
              ),
        dividerBuilder: (context) => const _MenuLine(),
        surfaceBuilder: (context, info, items) =>
            Win95MenuSurface(info: info, style: style, rows: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('menus', menus.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its commands in another place too.
///
/// ```dart
/// Win95ContextMenu(
///   entries: [Win95MenuEntry(label: '&Delete', onPressed: delete)],
///   child: row,
/// )
/// ```
///
/// {@category Menus}
class Win95ContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const Win95ContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.regionLabel,
    this.style,
    required this.child,
  });

  /// The rows, in order.
  final List<Win95MenuEntry> entries;

  /// The name of the menu for a screen reader.
  final String? semanticLabel;

  /// The name of [child] for a screen reader, such as "Files"; null uses the text
  /// in it.
  final String? regionLabel;

  /// Its style, over [Win95ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final Win95Style? style;

  /// The widget that the menu is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final columns = _columnsOf(context, style, [entries]);
    return Win95MenuFocus(
      child: RawContextMenu(
        menuChildren: entries,
        semanticLabel: semanticLabel,
        regionLabel: regionLabel,
        submenuDelay: _submenuDelay,
        motion: win95MotionOf(context),
        closeMotion: RawMotion.none,
        placement: const RawPopoverPlacement(gap: 0, margin: 0),
        mouseCursor: SystemMouseCursors.basic,
        itemBuilder: (context, entry, level, states) => Win95MenuRow(
          entry: entry,
          column: columns[entry],
          states: states,
          style: style,
        ),
        dividerBuilder: (context) => const _MenuLine(),
        surfaceBuilder: (context, info, items) => Win95MenuSurface(
          info: info,
          style: style,
          isAtPointer: true,
          rows: items,
        ),
        child: Win95MenuFocus.page(child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A menu that a button opens, with a mouse as soon as it is pressed. The button stays pressed until the menu closes.
///
/// With a [banner] it is the menu with everything in an app, as above the task
/// bar of a desktop: its rows are large, and with a finger the page behind it is
/// dimmed.
///
/// ```dart
/// Win95Menu(
///   entries: [
///     Win95MenuEntry(label: '&Rename', onPressed: rename),
///     Win95MenuEntry(label: '&Delete', onPressed: delete),
///   ],
///   builder: (context, anchor) =>
///       Win95Button(onPressed: anchor.toggle, child: const Text('More')),
/// )
/// ```
///
/// {@category Menus}
class Win95Menu extends StatelessWidget {
  /// A menu with [entries].
  const Win95Menu({
    super.key,
    required this.entries,
    required this.builder,
    this.banner,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<Win95MenuEntry> entries;

  /// Builds the button, usually a [Win95Button] or a [Win95ToolButton]. Open the
  /// menu with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// A text that runs up along the start side of a menu with large rows, usually
  /// the name of the app; null for an ordinary menu.
  final Widget? banner;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => Win95MenuAnchor(menu: this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// The button of a [Win95Menu] and the menu itself.
class Win95MenuAnchor extends StatelessWidget {
  /// The button and the rows of [menu].
  const Win95MenuAnchor({
    super.key,
    required this.menu,
    this.isAtPointer = false,
  });

  /// What it builds.
  final Win95Menu menu;

  /// Whether a mouse opens it where it is pressed, and not below the button.
  final bool isAtPointer;

  @override
  Widget build(BuildContext context) {
    final Win95Menu(
      :banner,
      :builder,
      :entries,
      :onOpenChanged,
      :semanticLabel,
      :style,
    ) = menu;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final large = banner != null;
    final dims = large && touched;
    return Win95MenuFocus(
      child: RawPopover(
        motion: win95MotionOf(context),
        closeMotion: RawMotion.none,
        arrowKeyNavigation: true,
        semanticLabel: semanticLabel,
        onOpenChanged: onOpenChanged,
        consumeOutsideTaps: dims,
        placement: RawPopoverPlacement(
          align: RawPopoverAlign.start,
          // Above the line of a navigation bar.
          gap: dims ? grid.size(5) : 0,
          margin: touched ? grid.size(large ? 4 : 8) : 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        anchorBuilder: (context, anchor) => Win95HeldMouse(
          isOpen: anchor.isOpen,
          toggle: ([place]) => place != null && isAtPointer && !anchor.isOpen
              ? anchor.controller.open(position: place)
              : anchor.toggle(),
          builder: (context, toggle) => Win95Opened(
            isOpen: anchor.isOpen,
            child: RawOpener(
              isOpen: anchor.isOpen,
              child: Win95MenuFocus.page(
                child: Builder(
                  builder: (context) => builder(
                    context,
                    RawOverlayAnchor(
                      controller: anchor.controller,
                      isOpen: anchor.isOpen,
                      open: anchor.open,
                      close: anchor.close,
                      toggle: toggle!,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        overlayBuilder: (context, info) {
          // A command in a submenu closes this menu, too.
          final rows = [for (final entry in entries) _closing(entry, info)];
          final columns = _columnsOf(context, style, [rows]);
          final narrow = large ? _narrowOf(rows) : const <RawMenuEntry>{};
          Widget row(RawMenuEntry entry, Set<WidgetState> states) => MetaData(
            // Let go over the row of a submenu, the mouse leaves it open.
            metaData: Win95HeldRow(entry.isSubmenu ? () {} : entry.onPressed),
            child: Win95MenuRow(
              entry: entry,
              column: columns[entry],
              states: states,
              style: style,
              isLarge: large && rows.contains(entry),
              isNarrow: narrow.contains(entry),
            ),
          );
          final menu = _MenuLetters(
            entries: rows,
            builder: (context, submenus) => Win95MenuSurface(
              info: info,
              style: style,
              banner: banner,
              hasBanner: large,
              rows: [
                for (final (index, entry) in rows.indexed)
                  if (entry.divider)
                    _MenuLine(inset: large ? 2 : 1, height: large ? 8 : 9)
                  else if (entry.isSubmenu)
                    RawSubmenuRow(
                      entry: entry,
                      focusNode: submenus.nodeOf(index),
                      submenuDelay: _submenuDelay,
                      margin: 0,
                      motion: win95MotionOf(context),
                      closeMotion: RawMotion.none,
                      mouseCursor: SystemMouseCursors.basic,
                      itemBuilder: (context, item, _, states) {
                        if (identical(item, entry)) {
                          submenus.setOpen(
                            index,
                            states.contains(WidgetState.selected),
                          );
                        }
                        return row(item, states);
                      },
                      dividerBuilder: (context) =>
                          _MenuLine(height: large ? 8 : 9),
                      surfaceBuilder: (context, info, items) =>
                          Win95MenuSurface(
                            info: info,
                            style: style,
                            hasBanner: large,
                            rows: items,
                          ),
                    )
                  else
                    RawMenuRow(
                      onPressed: entry.onPressed,
                      checked: entry.checked,
                      semanticLabel: entry.label,
                      mouseCursor: SystemMouseCursors.basic,
                      builder: (context, states) => row(entry, states),
                    ),
              ],
            ),
          );
          if (!dims) return menu;
          final window = MediaQuery.sizeOf(context);
          return Win95Paint(
            repaint: info.surfaceRect,
            painter: (canvas) {
              final at = info.surfaceRect.value;
              if (at == null) return;
              // What opened it stays as it is.
              final page = info.side == RawPopoverSide.above
                  ? Rect.fromLTRB(0, 0, window.width, at.bottom)
                  : Rect.fromLTRB(0, at.top, window.width, window.height);
              win95Dim(
                canvas.canvas,
                page.shift(canvas.origin - at.topLeft),
                canvas.grid.unit,
              );
            },
            child: menu,
          );
        },
      ),
    );
  }
}

// [entry], whose command closes the menu of [info] first, as do all in its
// submenus.
Win95MenuEntry _closing(Win95MenuEntry entry, RawPopoverInfo info) {
  if (entry.divider) return entry;
  final onPressed = entry.onPressed;
  return Win95MenuEntry(
    label: entry._text,
    icon: entry.icon,
    shortcut: entry.shortcut,
    checked: entry.checked,
    isRadio: entry.isRadio,
    onPressed: onPressed == null
        ? null
        : () {
            info.closeFor(RawOpenChangeReason.itemPress);
            onPressed();
          },
    children: entry.children == null
        ? null
        : [
            for (final child in entry.children!)
              child is Win95MenuEntry ? _closing(child, info) : child,
          ],
  );
}

// Chooses a command of an open menu by its underlined letter, wherever the focus
// is in it.
class _MenuLetters extends StatefulWidget {
  const _MenuLetters({required this.entries, required this.builder});

  final List<RawMenuEntry> entries;
  final Widget Function(BuildContext context, _MenuLettersState submenus)
  builder;

  @override
  State<_MenuLetters> createState() => _MenuLettersState();
}

class _MenuLettersState extends State<_MenuLetters> {
  // The focus of each row with a submenu, by its index, and which are open.
  final Map<int, FocusNode> _nodes = {};
  final Set<int> _open = {};

  FocusNode nodeOf(int index) => _nodes[index] ??= FocusNode();

  void setOpen(int index, bool isOpen) =>
      isOpen ? _open.add(index) : _open.remove(index);

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  bool _key(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        // The letters are the submenu's.
        _open.isNotEmpty) {
      return false;
    }
    final letter = event.logicalKey.keyLabel.toUpperCase();
    final index = widget.entries.indexWhere(
      (entry) => entry.enabled && entry.accessKey?.toUpperCase() == letter,
    );
    if (index < 0) return false;
    final entry = widget.entries[index];
    if (!entry.isSubmenu) {
      entry.onPressed?.call();
      return true;
    }
    final node = nodeOf(index)..requestFocus();
    // The focus moves in a microtask queued before this one.
    scheduleMicrotask(() {
      final row = node.context;
      if (mounted && row != null && row.mounted) {
        Actions.maybeInvoke(row, const ActivateIntent());
      }
    });
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}

// How wide the shortcuts of each entry's menu are, in pixels, for the entries of
// [menus] and of the submenus in them. A menu without any isn't in it.
Map<RawMenuEntry, int> _columnsOf(
  BuildContext context,
  Win95Style? style,
  Iterable<List<RawMenuEntry>> menus,
) {
  final theme = Win95Theme.of(context);
  final words = Win95StyleOf([
    style,
    theme.menuStyle,
  ], const {}).text(theme.textTheme.body);
  final columns = Map<RawMenuEntry, int>.identity();
  void walk(List<RawMenuEntry> menu) {
    var widest = 0;
    for (final entry in menu) {
      if (entry.shortcut case final shortcut?) {
        widest = math.max(widest, win95WidthOf(context, shortcut, words));
      }
      if (entry.children case final children?) walk(children);
    }
    if (widest == 0) return;
    for (final entry in menu) {
      columns[entry] = widest;
    }
  }

  menus.forEach(walk);
  return columns;
}

// The entries of the submenus of [menu] that stand in a submenu without another
// one, and so need no room for an arrow.
Set<RawMenuEntry> _narrowOf(List<RawMenuEntry> menu) {
  final narrow = Set<RawMenuEntry>.identity();
  void walk(List<RawMenuEntry> menu) {
    for (final entry in menu) {
      final children = entry.children;
      if (children == null) continue;
      if (!children.any((child) => child.isSubmenu)) narrow.addAll(children);
      walk(children);
    }
  }

  walk(menu);
  return narrow;
}

Widget _labelOf(RawMenuEntry entry) =>
    Win95AccessWords(entry is Win95MenuEntry ? entry._text : entry.label);

// The name of a menu in the bar.
class _MenuName extends StatelessWidget {
  const _MenuName({
    required this.entry,
    required this.states,
    required this.style,
  });

  final RawMenuEntry entry;
  final Set<WidgetState> states;
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.menuStyle], const {});
    final words = look.text(theme.textTheme.body);
    final disabled = states.contains(WidgetState.disabled);
    final open = states.contains(WidgetState.selected);
    final line = win95LineOf(context, words);
    final (above, below) = win95RoomAbout(context, line, 2, 3);
    final late = win95IsLate(context);
    final focused = states.contains(WidgetState.focused);
    // In the earlier year an open menu's name looks as a chosen command does.
    final lit = !late && (open || focused);
    final faint = disabled || late && !Win95ActiveWindow.of(context);
    final label = win95Label(
      context,
      _labelOf(entry),
      style: words,
      color: faint
          ? c.disabledText
          : lit
          ? c.onSelection
          : look.foregroundColor ?? c.text,
    );
    return Win95Paint(
      minSize: (0, above + line + below),
      painter: (canvas) {
        if (lit) {
          canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
        } else if (open ||
            focused ||
            states.contains(WidgetState.hovered) && late && !disabled) {
          canvas.edge(open ? Win95Edge.status : Win95Edge.tool, c);
        }
      },
      child: win95Padding(
        context,
        open && late ? win95Shift(context, 1, 1, label) : label,
        start: 6,
        top: above,
        end: 6,
        bottom: below,
      ),
    );
  }
}

/// A command or a submenu in a menu.
class Win95MenuRow extends StatelessWidget {
  /// The row of [entry].
  const Win95MenuRow({
    super.key,
    required this.entry,
    this.column,
    required this.states,
    required this.style,
    this.isLarge = false,
    this.isNarrow = false,
  });

  /// What it does.
  final RawMenuEntry entry;

  /// How wide the shortcuts of its menu are, in pixels; null when it has none.
  final int? column;

  /// The states it shows.
  final Set<WidgetState> states;

  /// The style of its menu.
  final Win95Style? style;

  /// Whether it is in a menu with a banner.
  final bool isLarge;

  /// Whether it leaves no room for an arrow.
  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected);
    final look = Win95StyleOf([style, theme.menuStyle], states);
    final words = look.text(theme.textTheme.body);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.text);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final times = win95TimesOf(context, words);
    final line = win95LineOf(context, words);
    final icon = entry.leading;
    // How high it is, where its icon and its words begin, and where its arrow is
    // from the end.
    final (least, picture, start, arrow) = switch ((isLarge, icon != null)) {
      (true, _) when touched => (52, 13, 41, 16),
      (true, _) => (36 * times, 13 * times, 39 * times, 8 * times),
      (false, true) => (20 * times, 5 * times, 23 * times, 10 * times),
      (false, false) => (0, 0, 21 * times, 10 * times),
    };
    final height = win95RowHeight(context, math.max(least, 4 + line));
    final above = (height - line + (isLarge || icon != null ? 1 : -1)) ~/ 2;
    final column = this.column;
    // Nobody presses Ctrl on a phone: it says something else there.
    final details = isLarge && touched;
    return Win95Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) {
          canvas.rect(0, 0, w, h, look.backgroundColor ?? c.selection);
        }
        if (icon == null && (entry.checked ?? false)) {
          final mark = entry.isRadio ? _dot : win95Tick;
          canvas.bitmap(
            mark,
            (entry.isRadio ? 7 : 6) * times,
            (h - mark.height * times) ~/ 2,
            ink,
            times: times,
          );
        }
        if (entry.isSubmenu) {
          canvas.bitmap(
            win95ArrowBeside,
            w - arrow,
            (h - (isLarge ? 7 : 9) * times) ~/ 2,
            ink,
            times: times,
            directional: true,
          );
        }
      },
      child: Stack(
        children: [
          win95Padding(
            context,
            Row(
              children: [
                Expanded(
                  child: win95Label(
                    context,
                    _labelOf(entry),
                    style: words,
                    color: ink,
                  ),
                ),
                if (column != null)
                  win95Padding(
                    context,
                    SizedBox(
                      width: grid.size(column),
                      height: grid.size(line),
                      child: win95Label(
                        context,
                        Text(entry.shortcut ?? ''),
                        style: details ? theme.textTheme.caption : words,
                        color: details && !lit && !disabled
                            ? c.secondaryText
                            : ink,
                        alignment: details
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                      ),
                    ),
                    start: 8 * times,
                  ),
              ],
            ),
            start: start,
            top: above,
            end: switch (touched) {
              true when isLarge => 8,
              false when isLarge => 20 * times,
              false when isNarrow => 3 * times,
              _ => (column == null && icon == null ? 21 : 19) * times,
            },
            bottom: height - above - line,
          ),
          if (icon != null)
            PositionedDirectional(
              start: grid.size(picture),
              top: grid.size((height - 16 * times) ~/ 2),
              child: ExcludeSemantics(
                child: win95Icon(
                  context,
                  icon,
                  times: times,
                  disabled: disabled,
                  color: ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// A line between two groups of commands.
class _MenuLine extends StatelessWidget {
  const _MenuLine({this.inset = 1, this.height = 9});

  // How far it is from the sides, in pixels.
  final int inset;

  final int height;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      minSize: (0, height),
      painter: (canvas) => canvas
        ..rect(inset, 3, canvas.width - 2 * inset, 1, c.shadow)
        ..rect(inset, 4, canvas.width - 2 * inset, 1, c.light),
    );
  }
}

/// The surface of a menu that opens as [info] says.
class Win95MenuSurface extends StatelessWidget {
  /// A surface round [rows].
  const Win95MenuSurface({
    super.key,
    required this.info,
    required this.style,
    this.banner,
    this.hasBanner = false,
    this.isAtPointer = false,
    required this.rows,
  });

  /// Where it opens.
  final RawPopoverInfo info;

  /// The style of the menu.
  final Win95Style? style;

  /// The text along its start side.
  final Widget? banner;

  /// Whether this is a menu with a banner or a submenu of one: these lie a pixel
  /// further apart and have a free one below their rows.
  final bool hasBanner;

  /// Whether it is a context menu or a submenu of one.
  final bool isAtPointer;

  /// The rows.
  final List<Widget> rows;

  // A menu slides out of its button, a submenu out of its menu and a context
  // menu out of the pointer.
  Alignment _from(TextDirection direction) {
    final start = direction == TextDirection.ltr ? -1.0 : 1.0;
    final edge = win95EdgeAt(info.side);
    switch (info.side) {
      case RawPopoverSide.start:
        return Alignment(-start, 0);
      case RawPopoverSide.end:
        return Alignment(start, 0);
      case RawPopoverSide.above || RawPopoverSide.below when !isAtPointer:
        return edge;
      case RawPopoverSide.above || RawPopoverSide.below:
        final surface = info.surfaceRect.value, position = info.position;
        if (surface == null || position == null) {
          return Alignment(start, edge.y);
        }
        final pointer = info.anchorRect.left + position.dx;
        return Alignment(surface.center.dx < pointer ? 1 : -1, edge.y);
    }
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final opening = Win95Unroll(
      animation: info.animation,
      from: () => _from(direction),
      child: _MenuPanel(
        style: style,
        banner: banner,
        hasBanner: hasBanner,
        maxSize: info.maxSize,
        rows: rows,
      ),
    );
    // A submenu lies over the edge of its menu, its first row beside the one
    // that opened it.
    final rtl = direction == TextDirection.rtl;
    final over = hasBanner ? 2 : 3;
    return switch (info.side) {
      RawPopoverSide.end => win95Shift(
        context,
        rtl ? over : -over,
        -3,
        opening,
      ),
      RawPopoverSide.start => win95Shift(
        context,
        rtl ? -over : over,
        -3,
        opening,
      ),
      _ => opening,
    };
  }
}

// The raised panel of a menu.
class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.style,
    this.banner,
    this.hasBanner = false,
    this.maxSize = Size.infinite,
    required this.rows,
  });

  final Win95Style? style;
  final Widget? banner;
  final bool hasBanner;
  final Size maxSize;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.menuStyle], const {});
    final grid = Win95Grid.of(context);
    final list = SingleChildScrollView(
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.face,
        )
        ..edge(Win95Edge.window, c),
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(maxSize),
        child: Padding(
          padding: EdgeInsets.all(grid.size(3))
              .copyWith(bottom: grid.size(hasBanner ? 4 : 3)),
          child: banner == null ? list : _Banner(text: banner!, child: list),
        ),
      ),
    );
  }
}

/// The menu of a text field on a desktop, with [entries], at the pointer.
class Win95FieldMenu extends StatefulWidget {
  /// A menu with [entries].
  const Win95FieldMenu({super.key, required this.entries, this.style});

  /// The rows, in order. None has a submenu.
  final List<Win95MenuEntry> entries;

  /// Its style, over [Win95ThemeData.menuStyle].
  final Win95Style? style;

  @override
  State<Win95FieldMenu> createState() => _Win95FieldMenuState();
}

class _Win95FieldMenuState extends State<Win95FieldMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opening = AnimationController(
    vsync: this,
    duration: win95SlideTime,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!win95Slides(context)) {
      _opening.value = 1;
    } else if (_opening.isDismissed) {
      unawaited(_opening.forward());
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _MenuLetters(
    entries: widget.entries,
    builder: (context, _) => Win95Unroll(
      animation: _opening,
      from: () => Alignment.topLeft,
      child: _MenuPanel(
        style: widget.style,
        rows: [
          for (final entry in widget.entries)
            entry.divider
                ? const _MenuLine()
                : RawButton(
                    onPressed: entry.onPressed,
                    mouseCursor: SystemMouseCursors.basic,
                    semanticLabel: entry.label,
                    excludeSemantics: true,
                    builder: (context, states, _) => Win95MenuRow(
                      entry: entry,
                      column: null,
                      states: states,
                      style: widget.style,
                    ),
                  ),
        ],
      ),
    ),
  );
}

// A strip at the start side of the rows in [child] with [text] running up in it.
class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.child});

  final Widget text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    // Larger than any other text, as a picture would be.
    final heading = theme.textTheme.heading;
    final words = touched ? heading : win95Largest(context, heading);
    final line = win95LineOf(context, words);
    final width = touched ? line + 12 : line - 1;
    final late = win95IsLate(context);
    return Stack(
      children: [
        win95Padding(context, child, start: width),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          start: 0,
          width: grid.size(width),
          child: ClipRect(
            // From the bottom to the top, whichever way the text runs elsewhere.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: RotatedBox(
                quarterTurns: 3,
                child: Win95Paint(
                  painter: (canvas) => late
                      ? win95TitleGround(
                          canvas,
                          c.title,
                          c.titleEnd,
                          canvas.width,
                        )
                      : canvas.rect(
                          0,
                          0,
                          canvas.width,
                          canvas.height,
                          c.shadow,
                        ),
                  child: win95Padding(
                    context,
                    win95Label(context, text, style: words, color: c.onTitle),
                    start: touched ? 14 : 8,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
