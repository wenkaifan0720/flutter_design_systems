import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'blink.dart';
import 'common.dart';
import 'held_mouse.dart';
import 'menu_surface.dart';

// How long the mouse rests on a row before its submenu opens, and on another one
// before that closes.
const Duration _submenuDelay = Duration(milliseconds: 150);

/// A row of a menu: a command, a submenu or a line.
///
/// ```dart
/// MacOs9MenuEntry(label: 'Undo', shortcut: '⌘Z', onPressed: undo)
/// ```
///
/// {@category Menus}
@immutable
class MacOs9MenuEntry extends RawMenuEntry {
  /// A command with [label], or a submenu with [children]. A command without
  /// [onPressed] is switched off.
  ///
  /// The [shortcut] is only shown: `⌘` and the other signs of the keys are in
  /// the package's typefaces. One that is `checked` has a tick.
  const MacOs9MenuEntry({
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
  const MacOs9MenuEntry.divider()
    : detail = null,
      _divider = true,
      super(label: '');

  /// A short note at the end of the row, such as how many there are; null for
  /// none.
  final String? detail;

  final bool _divider;

  /// The picture before the label, 16 pixels large; null for none.
  ///
  /// In the bar it stands instead of the label, such as the sign of the app for
  /// its own menu.
  Widget? get icon => leading;

  @override
  bool get divider => _divider;
}

// A row that knows its place in the menus and how wide the keys of its menu are,
// and blinks before its command runs.
class _Placed extends RawMenuEntry {
  _Placed(
    RawMenuEntry entry,
    this.place, {
    this.keyWidth = 0,
    super.onPressed,
    super.children,
  }) : text = entry.label,
       detail = entry is MacOs9MenuEntry ? entry.detail : null,
       _divider = entry.divider,
       super(
         // A screen reader reads the note, too.
         label: switch (entry) {
           MacOs9MenuEntry(:final detail?) => '${entry.label}, $detail',
           _ => entry.label,
         },
         leading: entry.leading,
         shortcut: entry.shortcut,
         checked: entry.checked,
         isRadio: entry.isRadio,
         data: entry.data,
         isDestructiveAction: entry.isDestructiveAction,
       );

  final String place;
  final String text;
  final String? detail;
  final int keyWidth;
  final bool _divider;

  @override
  bool get divider => _divider;

  // [entries] at [place], whose commands blink in [blink] first.
  static List<_Placed> all(
    BuildContext context,
    List<RawMenuEntry> entries, {
    required MacOs9Blink blink,
    required MacOs9Style? style,
    String place = '',
    VoidCallback? close,
  }) {
    final keyWidth = macOs9KeyWidthOf(context, [
      for (final entry in entries) ?entry.shortcut,
    ], style);
    return [
      for (final (index, entry) in entries.indexed)
        _Placed(
          entry,
          '$place$index',
          keyWidth: keyWidth,
          onPressed: entry.onPressed == null
              ? null
              : () {
                  if (close == null) {
                    return blink.choose(
                      context,
                      '$place$index',
                      entry.onPressed!,
                    );
                  }
                  // The menu is open until its command has run.
                  if (blink.isOn) return;
                  blink.choose(context, '$place$index', () {
                    entry.onPressed!();
                    close();
                  });
                },
          children: entry.children == null
              ? null
              : all(
                  context,
                  entry.children!,
                  blink: blink,
                  style: style,
                  place: '$place$index.',
                  close: close,
                ),
        ),
    ];
  }

  // Its row in a menu.
  Widget row(MacOs9Blink blink, Set<WidgetState> states, MacOs9Style? style) =>
      MetaData(
        metaData: MacOs9HeldRow(onPressed),
        child: ListenableBuilder(
          listenable: blink,
          builder: (context, _) => MacOs9MenuRow(
            label: text,
            icon: leading,
            shortcut: shortcut,
            detail: detail,
            keyWidth: keyWidth,
            isChecked: checked ?? false,
            hasSubmenu: isSubmenu,
            isLit: blink.shows(place),
            states: states,
            style: style,
          ),
        ),
      );
}

// The surface of a menu that opens as [info] says.
Widget _surface(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> rows, {
  required MacOs9Blink blink,
  required MacOs9Style? style,
}) {
  final surface = MacOs9BlinkingSurface(
    blink: blink,
    animation: info.animation,
    child: MacOs9MenuSurface(
      maxSize: info.maxSize,
      style: style,
      // A single row scrolls, too.
      rows: rows.length == 1
          ? [SingleChildScrollView(child: rows.single)]
          : rows,
    ),
  );
  // A submenu lies over the edge of its menu, its first row beside the one that
  // opened it.
  final to = Directionality.of(context) == TextDirection.rtl ? 5 : -5;
  // The pointer can be between two pixels.
  if (info.position case final position?) {
    return Transform.translate(
      offset: MacOs9Grid.of(context).snap(info.anchorRect.topLeft + position),
      child: surface,
    );
  }
  return switch (info.side) {
    RawPopoverSide.end => macOs9Shift(context, to, -1, surface),
    RawPopoverSide.start => macOs9Shift(context, -to, -1, surface),
    _ => surface,
  };
}

/// The bar with the menus of an app, such as File and Edit, along the top of the
/// window.
///
/// A menu opens as soon as the mouse is pressed. Let go at once, it stays open;
/// held, the mouse chooses the row it is let go on. A command that was chosen
/// blinks before it runs.
///
/// ```dart
/// MacOs9MenuBar(
///   menus: [
///     MacOs9MenuEntry(
///       label: 'File',
///       children: [
///         MacOs9MenuEntry(label: 'New Task…', shortcut: '⌘N', onPressed: add),
///         const MacOs9MenuEntry.divider(),
///         MacOs9MenuEntry(label: 'Close Window', shortcut: '⌘W', onPressed: close),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Menus}
class MacOs9MenuBar extends StatelessWidget {
  /// A bar with [menus], each with `children`.
  const MacOs9MenuBar({
    super.key,
    required this.menus,
    this.trailing,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<MacOs9MenuEntry> menus;

  /// What stands at the end of the bar, usually a [Text] with the time.
  final Widget? trailing;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the bar and its menus, over [MacOs9ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) => MacOs9MenuFocus(
    child: MacOs9Blinking(
      builder: (context, blink) => RawMenuBar(
        menus: _Placed.all(context, menus, blink: blink, style: style),
        usesAccessKeys: false,
        openOnPress: true,
        consumeOutsideTaps: true,
        submenuDelay: _submenuDelay,
        semanticLabel: semanticLabel,
        motion: RawMotion.none,
        closeMotion: MacOs9Blinking.closeMotionOf(context),
        placement: const RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        mouseCursor: SystemMouseCursors.basic,
        barBuilder: (context, items) => _Bar(
          trailing: trailing,
          style: style,
          child: RawWrap(children: items),
        ),
        itemBuilder: (context, entry, level, states) {
          final placed = entry as _Placed;
          return level == RawMenuLevel.bar
              ? ListenableBuilder(
                  listenable: blink,
                  builder: (context, _) => _MenuTitle(
                    label: placed.text,
                    icon: entry.leading,
                    isLit: blink.shows(placed.place),
                    states: states,
                    style: style,
                  ),
                )
              : placed.row(blink, states, style);
        },
        dividerBuilder: (context) => const MacOs9MenuLine(),
        surfaceBuilder: (context, info, items) =>
            _surface(context, info, items, blink: blink, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('menus', menus.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// The bar itself, with its lines.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.trailing,
    required this.style,
    required this.child,
  });

  final Widget? trailing;
  final MacOs9Style? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final look = MacOs9StyleOf([style, theme.menuStyle], const {});
    final words = look.text(theme.textTheme.body);
    final touched = MacOs9Theme.isTouched(context);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
          ..rect(0, 0, w, 1, s[15])
          ..rect(0, 0, 1, h - 1, s[15])
          ..rect(1, h - 2, w - 1, 1, s[9])
          ..rect(0, h - 1, w, 1, s[0]);
      },
      // Its names stand below the status bar and beside the notch.
      child: SafeArea(
        bottom: false,
        child: macOs9Padding(
          context,
          MacOs9Row(
            children: [
              Expanded(child: child),
              if (trailing case final trailing?)
                macOs9Padding(
                  context,
                  macOs9Label(
                    trailing,
                    style: words,
                    color: look.foregroundColor ?? c.text,
                  ),
                  start: 12,
                  top: 1,
                  end: 15,
                ),
            ],
          ),
          start: touched ? 4 : 9,
          bottom: 1,
        ),
      ),
    );
  }
}

// The name of a menu in the bar.
class _MenuTitle extends StatelessWidget {
  const _MenuTitle({
    required this.label,
    required this.icon,
    required this.isLit,
    required this.states,
    required this.style,
  });

  final String label;
  final Widget? icon;
  final bool? isLit;
  final Set<WidgetState> states;
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        isLit ??
        states.contains(WidgetState.selected) ||
            states.contains(WidgetState.focused);
    final look = MacOs9StyleOf(
      [style, theme.menuStyle],
      {if (disabled) WidgetState.disabled, if (lit) WidgetState.hovered},
    );
    final words = look.text(theme.textTheme.body);
    final line = macOs9LineOf(context, words);
    final height = macOs9RowHeight(context, line + 3);
    final above = (height - line + 1) ~/ 2;
    final side = MacOs9Theme.isTouched(context) ? 11 : 6;
    final picture = 16 * macOs9TimesOf(context, words);
    return MacOs9Paint(
      minSize: (0, height),
      painter: (canvas) {
        if (!lit) return;
        final w = canvas.width, h = canvas.height;
        if (look.backgroundColor case final color?) {
          canvas.rect(0, 0, w, h, color);
          return;
        }
        canvas
          ..rect(0, 0, w, 1, c.accent.dark)
          ..rect(0, 1, w, h - 2, c.highlight)
          ..rect(0, h - 1, w, 1, c.accent.deeper);
      },
      child: macOs9Padding(
        context,
        icon == null
            ? macOs9Label(
                Text(label),
                style: words,
                color: disabled
                    ? c.disabledText
                    : look.foregroundColor ?? (lit ? c.onPressed : c.text),
              )
            : Semantics(
                label: label,
                excludeSemantics: true,
                child: SizedBox.square(
                  dimension: MacOs9Grid.of(context).size(picture),
                  child: icon,
                ),
              ),
        start: side,
        top: icon == null ? above : (height - picture) ~/ 2,
        end: icon == null ? side + 1 : side,
        bottom: icon == null
            ? height - line - above
            : height - picture - (height - picture) ~/ 2,
      ),
    );
  }
}

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its commands in another place too.
///
/// ```dart
/// MacOs9ContextMenu(
///   entries: [MacOs9MenuEntry(label: 'Move to Trash', onPressed: delete)],
///   child: row,
/// )
/// ```
///
/// {@category Menus}
class MacOs9ContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const MacOs9ContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.regionLabel,
    this.style,
    required this.child,
  });

  /// The rows, in order.
  final List<MacOs9MenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name of [child] for a screen reader, such as "Files"; null uses the text
  /// in it.
  final String? regionLabel;

  /// Its style, over [MacOs9ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOs9Style? style;

  /// The widget that the menu is for.
  final Widget child;

  @override
  Widget build(BuildContext context) => MacOs9MenuFocus(
    child: MacOs9Blinking(
      builder: (context, blink) => RawContextMenu(
        menuChildren: _Placed.all(context, entries, blink: blink, style: style),
        semanticLabel: semanticLabel,
        regionLabel: regionLabel,
        submenuDelay: _submenuDelay,
        consumeOutsideTaps: true,
        motion: RawMotion.none,
        closeMotion: MacOs9Blinking.closeMotionOf(context),
        placement: const RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        mouseCursor: SystemMouseCursors.basic,
        itemBuilder: (context, entry, _, states) =>
            (entry as _Placed).row(blink, states, style),
        dividerBuilder: (context) => const MacOs9MenuLine(),
        surfaceBuilder: (context, info, items) =>
            _surface(context, info, items, blink: blink, style: style),
        child: MacOs9MenuFocus.page(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// A menu that a button opens, as it is pressed.
///
/// ```dart
/// MacOs9Menu(
///   entries: [
///     MacOs9MenuEntry(label: 'Rename…', onPressed: rename),
///     MacOs9MenuEntry(label: 'Move to Trash', onPressed: delete),
///   ],
///   builder: (context, anchor) =>
///       MacOs9BevelButton(onPressed: anchor.toggle, child: const Text('More')),
/// )
/// ```
///
/// {@category Menus}
class MacOs9Menu extends StatelessWidget {
  /// A menu with [entries].
  const MacOs9Menu({
    super.key,
    required this.entries,
    required this.builder,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<MacOs9MenuEntry> entries;

  /// Builds the button, usually a [MacOs9BevelButton]. Open the menu with
  /// `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) => MacOs9MenuFocus(
    child: MacOs9Blinking(
      builder: (context, blink) => RawPopover(
        consumeOutsideTaps: true,
        motion: RawMotion.none,
        closeMotion: RawMotion.none,
        arrowKeyNavigation: true,
        semanticLabel: semanticLabel,
        onOpenChanged: onOpenChanged,
        placement: const RawPopoverPlacement(
          gap: 0,
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        anchorBuilder: (context, anchor) => MacOs9MenuFocus.page(
          child: MacOs9HeldMouse(
            isOpen: anchor.isOpen,
            toggle: anchor.toggle,
            builder: (context, toggle) => RawOpener(
              isOpen: anchor.isOpen,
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
        overlayBuilder: (context, info) {
          // A command in a submenu closes this menu, too.
          final rows = _Placed.all(
            context,
            entries,
            blink: blink,
            style: style,
            close: () => info.closeFor(RawOpenChangeReason.itemPress),
          );
          return _surface(
            context,
            info,
            [
              for (final entry in rows)
                if (entry.divider)
                  const MacOs9MenuLine()
                else if (entry.isSubmenu)
                  RawSubmenuRow(
                    entry: entry,
                    submenuDelay: _submenuDelay,
                    margin: 0,
                    motion: RawMotion.none,
                    closeMotion: MacOs9Blinking.closeMotionOf(context),
                    mouseCursor: SystemMouseCursors.basic,
                    itemBuilder: (context, item, _, states) =>
                        (item as _Placed).row(blink, states, style),
                    dividerBuilder: (context) => const MacOs9MenuLine(),
                    surfaceBuilder: (context, info, items) => _surface(
                      context,
                      info,
                      items,
                      blink: blink,
                      style: style,
                    ),
                  )
                else
                  RawMenuRow(
                    onPressed: entry.onPressed,
                    checked: entry.checked,
                    isRadio: entry.isRadio,
                    semanticLabel: entry.label,
                    semanticHint: entry.shortcut,
                    mouseCursor: SystemMouseCursors.basic,
                    builder: (context, states) =>
                        entry.row(blink, states, style),
                  ),
            ],
            blink: blink,
            style: style,
          );
        },
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
