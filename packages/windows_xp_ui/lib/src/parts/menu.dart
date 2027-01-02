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
import 'looks.dart';
import 'title_bar.dart';
import 'unroll.dart';

/// How long the mouse rests on a row before its submenu opens, and on another one
/// before that closes.
const Duration winXpSubmenuDelay = Duration(milliseconds: 400);

/// A row of a menu: a command, a submenu or a line.
///
/// ```dart
/// WinXpMenuEntry(label: '&Undo', shortcut: 'Ctrl+Z', onPressed: undo)
/// ```
///
/// A command that is `checked` has a tick, and with `isRadio` a dot, for the one
/// that is chosen among several. An [icon] takes the place of both.
///
/// {@category Menus}
@immutable
class WinXpMenuEntry extends RawMenuEntry {
  /// A command with [label], or a submenu with [children]. A command without
  /// [onPressed] is switched off.
  ///
  /// Put an `&` before the letter that chooses it from the keyboard, as in a
  /// [WinXpAccessText].
  const WinXpMenuEntry({
    required super.label,
    Widget? icon,
    super.shortcut,
    this.detail,
    super.checked,
    super.isRadio,
    super.children,
    super.onPressed,
  }) : _divider = false,
       super(leading: icon);

  /// A line between two groups of commands.
  const WinXpMenuEntry.divider()
    : detail = null,
      _divider = true,
      super(label: '');

  /// A short note at the end of the row, such as how many there are; null for
  /// none.
  final String? detail;

  final bool _divider;

  /// The picture before the label, 16 pixels large; null for none.
  Widget? get icon => leading;

  @override
  bool get divider => _divider;

  // The label as it was given, with the `&`.
  String get _text => super.label;

  /// The label without its `&`, and the [detail] after it, as a screen reader
  /// reads them.
  @override
  String get label => switch (detail) {
    final detail? => '${WinXpAccessText(_text).label}, $detail',
    null => WinXpAccessText(_text).label,
  };

  @override
  String? get accessKey => WinXpAccessText(_text).accessKey;
}

/// The menu bar of a window, such as File, Edit and Help.
///
/// A menu opens as soon as the mouse is pressed, and letting go over a command
/// chooses it. Alt with the underlined letter opens a menu, too, and Alt alone
/// or F10 goes to the bar.
///
/// ```dart
/// WinXpMenuBar(
///   menus: [
///     WinXpMenuEntry(
///       label: '&File',
///       children: [
///         WinXpMenuEntry(label: '&New', shortcut: 'Ctrl+N', onPressed: add),
///         const WinXpMenuEntry.divider(),
///         WinXpMenuEntry(label: 'E&xit', onPressed: close),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Menus}
class WinXpMenuBar extends StatelessWidget {
  /// A bar with [menus], each with `children`.
  const WinXpMenuBar({
    super.key,
    required this.menus,
    this.usesAccessKeys,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<WinXpMenuEntry> menus;

  /// Whether the underlined letters work on the keyboard; null does so in an app
  /// on Windows and Linux. On a Mac, Alt types other characters, and in a browser
  /// it opens the browser's own menu.
  final bool? usesAccessKeys;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the bar and its menus, over [WinXpThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final columns = _columnsOf(context, style, [
      for (final menu in menus) ?menu.children,
    ]);
    return WinXpMenuFocus(
      child: RawMenuBar(
        menus: menus,
        usesAccessKeys: usesAccessKeys ?? (kIsWeb ? false : null),
        openOnPress: true,
        submenuDelay: winXpSubmenuDelay,
        semanticLabel: semanticLabel,
        motion: winXpMotionOf(context),
        closeMotion: RawMotion.none,
        placement: const RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        mouseCursor: SystemMouseCursors.basic,
        barBuilder: (context, items) => _Bar(style: style, names: items),
        itemBuilder: (context, entry, level, states) =>
            level == RawMenuLevel.bar
            ? _MenuName(entry: entry, states: states, style: style)
            : _MenuRow(
                entry: entry,
                column: columns[entry],
                states: states,
                style: style,
              ),
        dividerBuilder: (context) => const _MenuLine(),
        surfaceBuilder: (context, info, items) =>
            _MenuSurface(info: info, style: style, rows: items),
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its commands in another place too.
///
/// ```dart
/// WinXpContextMenu(
///   entries: [WinXpMenuEntry(label: '&Delete', onPressed: delete)],
///   child: row,
/// )
/// ```
///
/// {@category Menus}
class WinXpContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const WinXpContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The rows, in order.
  final List<WinXpMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final WinXpStyle? style;

  /// The widget that the menu is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final columns = _columnsOf(context, style, [entries]);
    return WinXpMenuFocus(
      child: RawContextMenu(
        menuChildren: entries,
        semanticLabel: semanticLabel,
        submenuDelay: winXpSubmenuDelay,
        motion: winXpMotionOf(context),
        closeMotion: RawMotion.none,
        placement: const RawPopoverPlacement(gap: 0, margin: 0),
        mouseCursor: SystemMouseCursors.basic,
        itemBuilder: (context, entry, level, states) => _MenuRow(
          entry: entry,
          column: columns[entry],
          states: states,
          style: style,
        ),
        dividerBuilder: (context) => const _MenuLine(),
        surfaceBuilder: (context, info, items) =>
            _MenuSurface(info: info, style: style, rows: items),
        child: WinXpMenuFocus.page(child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu that a button opens. The button stays pressed until the menu closes.
///
/// ```dart
/// WinXpMenu(
///   entries: [
///     WinXpMenuEntry(label: '&Rename', onPressed: rename),
///     WinXpMenuEntry(label: '&Delete', onPressed: delete),
///   ],
///   builder: (context, anchor) =>
///       WinXpButton(onPressed: anchor.toggle, child: const Text('More')),
/// )
/// ```
///
/// {@category Menus}
class WinXpMenu extends StatelessWidget {
  /// A menu with [entries].
  const WinXpMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<WinXpMenuEntry> entries;

  /// Builds the button, usually a [WinXpButton] or a [WinXpToolButton]. Open the
  /// menu with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final touched = WinXpTheme.isTouched(context);
    return WinXpMenuFocus(
      child: RawPopover(
        motion: winXpMotionOf(context),
        closeMotion: RawMotion.none,
        arrowKeyNavigation: true,
        semanticLabel: semanticLabel,
        onOpenChanged: onOpenChanged,
        placement: RawPopoverPlacement(
          align: RawPopoverAlign.start,
          gap: 0,
          margin: touched ? WinXpGrid.of(context).size(8) : 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        anchorBuilder: (context, anchor) => WinXpOpened(
          isOpen: anchor.isOpen,
          child: WinXpMenuFocus.page(
            child: Builder(builder: (context) => builder(context, anchor)),
          ),
        ),
        overlayBuilder: (context, info) {
          // A command in a submenu closes this menu, too.
          final rows = [for (final entry in entries) winXpClosing(entry, info)];
          final columns = _columnsOf(context, style, [rows]);
          Widget row(RawMenuEntry entry, Set<WidgetState> states) => _MenuRow(
            entry: entry,
            column: columns[entry],
            states: states,
            style: style,
          );
          return WinXpMenuLetters(
            entries: rows,
            builder: (context, submenus) => _MenuSurface(
              info: info,
              style: style,
              rows: [
                for (final (index, entry) in rows.indexed)
                  if (entry.divider)
                    const _MenuLine()
                  else if (entry.isSubmenu)
                    winXpSubmenuRow(
                      context,
                      entry: entry,
                      focusNode: submenus.nodeOf(index),
                      style: style,
                      onOpenChanged: (isOpen) =>
                          submenus.setOpen(index, isOpen),
                      itemBuilder: (states) => row(entry, states),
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
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// [entry], whose command closes the menu of [info] first, as do all in its
/// submenus.
WinXpMenuEntry winXpClosing(WinXpMenuEntry entry, RawPopoverInfo info) {
  if (entry.divider) return entry;
  final onPressed = entry.onPressed;
  return WinXpMenuEntry(
    label: entry._text,
    icon: entry.icon,
    shortcut: entry.shortcut,
    detail: entry.detail,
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
              child is WinXpMenuEntry ? winXpClosing(child, info) : child,
          ],
  );
}

/// The row of [entry] in an open menu, which opens its submenu. [itemBuilder]
/// builds the row itself, and [onOpenChanged] hears when the submenu opens and
/// closes.
Widget winXpSubmenuRow(
  BuildContext context, {
  required RawMenuEntry entry,
  required FocusNode focusNode,
  required WinXpStyle? style,
  required ValueChanged<bool> onOpenChanged,
  required Widget Function(Set<WidgetState> states) itemBuilder,
}) {
  final columns = _columnsOf(context, style, [?entry.children]);
  return RawSubmenuRow(
    entry: entry,
    focusNode: focusNode,
    submenuDelay: winXpSubmenuDelay,
    margin: 0,
    motion: winXpMotionOf(context),
    closeMotion: RawMotion.none,
    mouseCursor: SystemMouseCursors.basic,
    itemBuilder: (context, item, _, states) {
      if (!identical(item, entry)) {
        return _MenuRow(
          entry: item,
          column: columns[item],
          states: states,
          style: style,
        );
      }
      onOpenChanged(states.contains(WidgetState.selected));
      return itemBuilder(states);
    },
    dividerBuilder: (context) => const _MenuLine(),
    surfaceBuilder: (context, info, items) =>
        _MenuSurface(info: info, style: style, rows: items),
  );
}

/// Chooses a command of an open menu by its underlined letter, wherever the focus
/// is in it.
class WinXpMenuLetters extends StatefulWidget {
  /// Hears the letters of [entries].
  const WinXpMenuLetters({
    super.key,
    required this.entries,
    required this.builder,
  });

  /// The rows of the menu.
  final List<RawMenuEntry> entries;

  /// Builds the menu. A row with a submenu takes its focus node from `submenus`
  /// and tells it when the submenu opens and closes.
  final Widget Function(BuildContext context, WinXpMenuLettersState submenus)
  builder;

  @override
  State<WinXpMenuLetters> createState() => WinXpMenuLettersState();
}

/// The focus of the rows of a menu, and which of them have their submenu open.
class WinXpMenuLettersState extends State<WinXpMenuLetters> {
  final Map<int, FocusNode> _nodes = {};
  final Set<int> _open = {};

  /// The focus of the row at [index].
  FocusNode nodeOf(int index) => _nodes[index] ??= FocusNode();

  /// Says whether the submenu of the row at [index] is open.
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
  WinXpStyle? style,
  Iterable<List<RawMenuEntry>> menus,
) {
  final theme = WinXpTheme.of(context);
  final words = WinXpStyleOf([
    style,
    theme.menuStyle,
  ], const {}).text(theme.textTheme.body);
  final columns = Map<RawMenuEntry, int>.identity();
  void walk(List<RawMenuEntry> menu) {
    var widest = 0;
    for (final entry in menu) {
      if (entry.shortcut case final shortcut?) {
        widest = math.max(widest, winXpWidthOf(context, shortcut, words));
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

/// The label of [entry], with the line under its letter.
Widget winXpEntryWords(RawMenuEntry entry) =>
    WinXpAccessText(entry is WinXpMenuEntry ? entry._text : entry.label);

// The ground of a menu bar with the [names] on it.
class _Bar extends StatelessWidget {
  const _Bar({required this.style, required this.names});

  final WinXpStyle? style;
  final List<Widget> names;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final ground = WinXpStyleOf([
      style,
      theme.menuStyle,
    ], const {}).backgroundColor;
    return WinXpPaint(
      painter: (canvas) => ground == null
          ? canvas.surface(winXpMenuBarLook(theme.colors))
          : canvas.rect(0, 0, canvas.width, canvas.height, ground),
      child: winXpPadding(
        context,
        RawWrap(children: names),
        start: 1,
        top: 1,
        end: 1,
        bottom: 3,
      ),
    );
  }
}

// The name of a menu in the bar.
class _MenuName extends StatelessWidget {
  const _MenuName({
    required this.entry,
    required this.states,
    required this.style,
  });

  final RawMenuEntry entry;
  final Set<WidgetState> states;
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.menuStyle], const {});
    final words = look.text(theme.textTheme.body);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        !disabled &&
        (states.contains(WidgetState.selected) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered));
    final line = winXpLineOf(context, words);
    final height = winXpRowHeight(context, 7 + line);
    final above = (height - line) ~/ 2;
    return WinXpPaint(
      painter: (canvas) {
        if (!lit) return;
        canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
      },
      child: winXpPadding(
        context,
        winXpLabel(
          context,
          winXpEntryWords(entry),
          style: words,
          color: disabled || !lit && !WinXpActiveWindow.of(context)
              ? c.disabledText
              : lit
              ? c.onSelection
              : look.foregroundColor ?? c.text,
        ),
        start: 8,
        top: above,
        end: 8,
        bottom: height - line - above,
      ),
    );
  }
}

// A command or a submenu in a menu.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.entry,
    required this.column,
    required this.states,
    required this.style,
  });

  final RawMenuEntry entry;

  // How wide the shortcuts of its menu are, in pixels; null when it has none.
  final int? column;
  final Set<WidgetState> states;
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected);
    final look = WinXpStyleOf([style, theme.menuStyle], states);
    final words = look.text(theme.textTheme.body);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.text);
    final grid = WinXpGrid.of(context);
    final times = winXpTimesOf(context, words);
    final line = winXpLineOf(context, words);
    final icon = entry.leading;
    final height = winXpRowHeight(
      context,
      math.max(icon == null ? 0 : 20 * times, 4 + line),
    );
    final above = (height - line - (icon == null ? 1 : 0)) ~/ 2;
    final column = this.column;
    final detail = switch (entry) {
      final WinXpMenuEntry entry => entry.detail,
      _ => null,
    };
    return WinXpPaint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) {
          canvas.rect(0, 0, w, h, look.backgroundColor ?? c.selection);
        }
        if (icon == null && (entry.checked ?? false)) {
          final size = entry.isRadio ? 6 : 13;
          canvas.surface(
            entry.isRadio ? winXpMenuDot(ink) : winXpTickSign(ink),
            area: (
              x: (entry.isRadio ? 7 : 3) * times,
              y: (h - size * times) ~/ 2,
              w: size,
              h: size,
            ),
            times: times,
            directional: false,
          );
        }
        if (entry.isSubmenu) {
          canvas.surface(
            winXpSubmenuSign(ink),
            area: (x: w - 10 * times, y: (h - 7 * times) ~/ 2, w: 4, h: 7),
            times: times,
          );
        }
      },
      child: Stack(
        children: [
          winXpPadding(
            context,
            Row(
              children: [
                Expanded(
                  child: winXpLabel(
                    context,
                    winXpEntryWords(entry),
                    style: words,
                    color: ink,
                  ),
                ),
                if (column != null)
                  winXpPadding(
                    context,
                    SizedBox(
                      width: grid.size(column),
                      height: grid.size(line),
                      child: winXpLabel(
                        context,
                        Text(entry.shortcut ?? ''),
                        style: words,
                        color: ink,
                      ),
                    ),
                    start: 8 * times,
                  ),
                if (detail != null)
                  winXpPadding(
                    context,
                    winXpLabel(
                      context,
                      Text(detail),
                      style: words,
                      color: disabled || lit ? ink : c.secondaryText,
                    ),
                    start: 12 * times,
                  ),
              ],
            ),
            start: 21 * times,
            top: above,
            end: 19 * times,
            bottom: height - above - line,
          ),
          if (icon != null)
            PositionedDirectional(
              start: grid.size(2 * times),
              top: grid.size((height - 16 * times) ~/ 2),
              child: ExcludeSemantics(
                child: winXpIcon(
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
  const _MenuLine();

  @override
  Widget build(BuildContext context) {
    final c = WinXpTheme.of(context).colors;
    return WinXpPaint(
      minSize: const (0, 9),
      painter: (canvas) => canvas.rect(1, 4, canvas.width - 2, 1, c.line),
    );
  }
}

// The surface of a menu that opens as [info] says.
class _MenuSurface extends StatelessWidget {
  const _MenuSurface({
    required this.info,
    required this.style,
    required this.rows,
  });

  final RawPopoverInfo info;
  final WinXpStyle? style;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final opening = WinXpFadeIn(
      animation: info.animation,
      child: winXpShaded(
        _MenuPanel(style: style, maxSize: info.maxSize, rows: rows),
      ),
    );
    // A submenu lies over the edge of its menu, its first row beside the one
    // that opened it.
    final rtl = direction == TextDirection.rtl;
    const over = 3;
    return switch (info.side) {
      RawPopoverSide.end => winXpShift(
        context,
        rtl ? over : -over,
        -3,
        opening,
      ),
      RawPopoverSide.start => winXpShift(
        context,
        rtl ? -over : over,
        -3,
        opening,
      ),
      _ => opening,
    };
  }
}

/// Lays the shadow of [child], a menu or a tooltip, on the page.
Widget winXpShaded(Widget child) => WinXpPaint(
  painter: (canvas) => canvas.surface(
    winXpMenuShadow(),
    area: (
      x: 0,
      y: 0,
      w: canvas.width + winXpShadowReach,
      h: canvas.height + winXpShadowReach,
    ),
  ),
  child: child,
);

// The white panel of a menu in its line.
class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.style,
    this.maxSize = Size.infinite,
    required this.rows,
  });

  final WinXpStyle? style;
  final Size maxSize;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.menuStyle], const {});
    final grid = WinXpGrid.of(context);
    final list = SingleChildScrollView(
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    return WinXpPaint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.field,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.line),
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(maxSize),
        child: Padding(padding: EdgeInsets.all(grid.size(3)), child: list),
      ),
    );
  }
}

/// The menu of a text field on a desktop, with [entries], at the pointer.
class WinXpFieldMenu extends StatefulWidget {
  /// A menu with [entries].
  const WinXpFieldMenu({super.key, required this.entries, this.style});

  /// The rows, in order. None has a submenu.
  final List<WinXpMenuEntry> entries;

  /// Its style, over [WinXpThemeData.menuStyle].
  final WinXpStyle? style;

  @override
  State<WinXpFieldMenu> createState() => _WinXpFieldMenuState();
}

class _WinXpFieldMenuState extends State<WinXpFieldMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opening = AnimationController(
    vsync: this,
    duration: winXpSlideTime,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!winXpSlides(context)) {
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
  Widget build(BuildContext context) => WinXpMenuLetters(
    entries: widget.entries,
    builder: (context, _) => WinXpFadeIn(
      animation: _opening,
      child: winXpShaded(
        _MenuPanel(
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
                      builder: (context, states, _) => _MenuRow(
                        entry: entry,
                        column: null,
                        states: states,
                        style: widget.style,
                      ),
                    ),
          ],
        ),
      ),
    ),
  );
}
