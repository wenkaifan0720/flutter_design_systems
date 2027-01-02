import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'blink.dart';
import 'common.dart';
import 'held_mouse.dart';
import 'menu_surface.dart';

// How long the mouse rests on a row before its submenu opens, and on another one
// before that closes.
const Duration _submenuDelay = Duration(milliseconds: 180);

/// A row of a menu: a command, a submenu or the gap between two groups.
///
/// ```dart
/// MacOsXMenuEntry(label: 'Undo', shortcut: '⌘Z', onPressed: undo)
/// ```
///
/// {@category Menus}
@immutable
class MacOsXMenuEntry extends RawMenuEntry {
  /// A command with [label], or a submenu with [children]. A command without
  /// [onPressed] is switched off.
  const MacOsXMenuEntry({
    required super.label,
    Widget? icon,
    super.shortcut,
    super.checked,
    super.isRadio,
    super.children,
    super.onPressed,
    this.isAppMenu = false,
  }) : super(leading: icon);

  /// The gap between two groups of commands.
  const MacOsXMenuEntry.divider() : isAppMenu = false, super.divider();

  /// Whether it is the menu in a bar that has the app's name. It is bold.
  final bool isAppMenu;

  /// The picture before the label, 16 pixels large; null for none.
  Widget? get icon => leading;
}

/// The menu bar of an app.
///
/// Its first menu usually has the app's name and is the
/// [MacOsXMenuEntry.isAppMenu]. A menu opens as soon as the mouse is pressed,
/// and letting go over a command chooses it: the command blinks once, and the menu
/// fades.
///
/// ```dart
/// MacOsXMenuBar(
///   menus: [
///     MacOsXMenuEntry(
///       label: 'Notes',
///       isAppMenu: true,
///       children: [MacOsXMenuEntry(label: 'About Notes', onPressed: about)],
///     ),
///     MacOsXMenuEntry(
///       label: 'File',
///       children: [
///         MacOsXMenuEntry(label: 'New', shortcut: '⌘N', onPressed: add),
///         const MacOsXMenuEntry.divider(),
///         MacOsXMenuEntry(label: 'Close', shortcut: '⌘W', onPressed: close),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Menus}
class MacOsXMenuBar extends StatelessWidget {
  /// A bar with [menus], each with `children`.
  const MacOsXMenuBar({
    super.key,
    required this.menus,
    this.trailing,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<MacOsXMenuEntry> menus;

  /// What stands at the end of the bar, such as a clock; null for nothing.
  final Widget? trailing;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the bar and its menus, over [MacOsXThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOsXStyle? style;

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .8, down: -.2, soft: 4, radius: 0),
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final words = MacOsXMenuRow.wordsOf(context, style);
    final trailing = this.trailing;
    return MacOsXPaint(
      painter: (canvas) =>
          canvas.shadow(0, 0, canvas.size.width, canvas.size.height, _shadow),
      foregroundPainter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        canvas.rect(0, height - 1, width, 1, c.barLine);
      },
      child: MacOsXStripes(
        colors: c.bar,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 10, end: 18),
          child: Row(
            children: [
              Expanded(
                child: MacOsXBlinking(
                  builder: (context, blink) => RawMenuBar(
                    menus: _placed(context, blink, menus, style),
                    usesAccessKeys: false,
                    openOnPress: true,
                    consumeOutsideTaps: true,
                    submenuDelay: _submenuDelay,
                    semanticLabel: semanticLabel,
                    motion: RawMotion.none,
                    closeMotion: MacOsXBlinking.closeMotionOf(context),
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
                        ? _MenuName(
                            blink: blink,
                            entry: entry,
                            states: states,
                            style: style,
                          )
                        : _Row(
                            blink: blink,
                            entry: entry,
                            states: states,
                            style: style,
                          ),
                    dividerBuilder: (context) => _Gap(style: style),
                    surfaceBuilder: (context, info, rows) => _Surface(
                      blink: blink,
                      info: info,
                      style: style,
                      rows: rows,
                    ),
                  ),
                ),
              ),
              if (trailing != null)
                macOsXLabel(trailing, style: words, color: c.text),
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
      ..add(IntProperty('menus', menus.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child] that opens with a right click, a click with Control on a
/// Mac, a long press or the menu key.
///
/// Not everybody finds it, so put its commands in another place too.
///
/// ```dart
/// MacOsXContextMenu(
///   entries: [MacOsXMenuEntry(label: 'Move to Trash', onPressed: delete)],
///   child: row,
/// )
/// ```
///
/// {@category Menus}
class MacOsXContextMenu extends StatefulWidget {
  /// A menu with [entries] for [child].
  const MacOsXContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The rows, in order.
  final List<MacOsXMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOsXStyle? style;

  /// The widget that the menu is for.
  final Widget child;

  @override
  State<MacOsXContextMenu> createState() => _MacOsXContextMenuState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _MacOsXContextMenuState extends State<MacOsXContextMenu> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) => MacOsXBlinking(
    builder: (context, blink) => RawContextMenu(
      controller: _controller,
      menuChildren: _placed(
        context,
        blink,
        widget.entries,
        widget.style,
        close: _controller.close,
      ),
      semanticLabel: widget.semanticLabel,
      submenuDelay: _submenuDelay,
      consumeOutsideTaps: true,
      motion: RawMotion.none,
      closeMotion: MacOsXBlinking.closeMotionOf(context),
      placement: const RawPopoverPlacement(gap: 0, margin: 0),
      mouseCursor: SystemMouseCursors.basic,
      itemBuilder: (context, entry, level, states) => MetaData(
        // Let go over the row of a submenu, the mouse leaves the menu open.
        metaData: MacOsXHeldRow(entry.isSubmenu ? () {} : entry.onPressed),
        child: _Row(
          blink: blink,
          entry: entry,
          states: states,
          style: widget.style,
        ),
      ),
      dividerBuilder: (context) => _Gap(style: widget.style),
      surfaceBuilder: (context, info, rows) =>
          _Surface(blink: blink, info: info, style: widget.style, rows: rows),
      child: MacOsXHeldContext(controller: _controller, child: widget.child),
    ),
  );
}

/// A menu that a button opens as the mouse is pressed.
///
/// ```dart
/// MacOsXMenu(
///   entries: [
///     MacOsXMenuEntry(label: 'Rename', onPressed: rename),
///     MacOsXMenuEntry(label: 'Move to Trash', onPressed: delete),
///   ],
///   builder: (context, anchor) =>
///       MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
/// )
/// ```
///
/// {@category Menus}
class MacOsXMenu extends StatelessWidget {
  /// A menu with [entries].
  const MacOsXMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<MacOsXMenuEntry> entries;

  /// Builds the button, usually a [MacOsXButton]. Open the menu with
  /// `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a row under the pointer.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) => MacOsXBlinking(
    builder: (context, blink) => RawPopover(
      motion: RawMotion.none,
      closeMotion: MacOsXBlinking.closeMotionOf(context),
      arrowKeyNavigation: true,
      consumeOutsideTaps: true,
      semanticLabel: semanticLabel,
      onOpenChanged: onOpenChanged,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        gap: 2,
        margin: 0,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      anchorBuilder: (context, anchor) => MacOsXHeldMouse(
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
      overlayBuilder: (context, info) => _Surface(
        blink: blink,
        info: info,
        style: style,
        rows: [
          for (final entry in _placed(
            context,
            blink,
            entries,
            style,
            // A command in a submenu closes this menu, too.
            close: () => info.closeFor(RawOpenChangeReason.itemPress),
          ))
            if (entry.divider)
              _Gap(style: style)
            else if (entry.isSubmenu)
              // Let go over it, the mouse leaves the menu open.
              MetaData(
                metaData: MacOsXHeldRow(() {}),
                child: RawSubmenuRow(
                  entry: entry,
                  submenuDelay: _submenuDelay,
                  margin: 0,
                  motion: RawMotion.none,
                  closeMotion: MacOsXBlinking.closeMotionOf(context),
                  mouseCursor: SystemMouseCursors.basic,
                  itemBuilder: (context, item, _, states) {
                    final row = _Row(
                      blink: blink,
                      entry: item,
                      states: states,
                      style: style,
                    );
                    return identical(item, entry)
                        ? row
                        : MetaData(
                            metaData: MacOsXHeldRow(item.onPressed),
                            child: row,
                          );
                  },
                  dividerBuilder: (context) => _Gap(style: style),
                  surfaceBuilder: (context, info, rows) => _Surface(
                    blink: blink,
                    info: info,
                    style: style,
                    rows: rows,
                  ),
                ),
              )
            else
              MetaData(
                metaData: MacOsXHeldRow(entry.onPressed),
                child: RawMenuRow(
                  onPressed: entry.onPressed,
                  checked: entry.checked,
                  semanticLabel: entry.label,
                  mouseCursor: SystemMouseCursors.basic,
                  builder: (context, states) => _Row(
                    blink: blink,
                    entry: entry,
                    states: states,
                    style: style,
                  ),
                ),
              ),
        ],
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
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

// What a row knows about its menu.
@immutable
class _Place {
  const _Place(
    this.name, {
    required this.keyWidth,
    required this.hasEnd,
    required this.isAppMenu,
  });

  // As a MacOsXBlink names it.
  final String name;

  // How wide the widest key of a shortcut in its menu is.
  final double keyWidth;

  // Whether any row of its menu has something at its end.
  final bool hasEnd;

  // Whether it is the menu with the app's name.
  final bool isAppMenu;
}

// The rows of [menu], each with its place in it, and with a command that blinks
// before it runs. [close] closes the menu first, where nothing else does.
List<RawMenuEntry> _placed(
  BuildContext context,
  MacOsXBlink blink,
  List<RawMenuEntry> menu,
  MacOsXStyle? style, {
  VoidCallback? close,
  String above = '',
}) {
  final words = MacOsXMenuRow.wordsOf(context, style);
  var keyWidth = 0.0;
  for (final entry in menu) {
    if (entry.shortcut case final shortcut?) {
      final (_, key) = MacOsXMenuRow.keysOf(shortcut);
      keyWidth = math.max(keyWidth, macOsXWidthOf(context, key, words));
    }
  }
  final hasEnd = menu.any((entry) => entry.shortcut != null || entry.isSubmenu);
  return [
    for (final (index, entry) in menu.indexed)
      if (entry.divider)
        entry
      else
        RawMenuEntry(
          label: entry.label,
          leading: entry.leading,
          shortcut: entry.shortcut,
          checked: entry.checked,
          isRadio: entry.isRadio,
          data: _Place(
            '$above$index',
            keyWidth: keyWidth,
            hasEnd: hasEnd,
            isAppMenu: entry is MacOsXMenuEntry && entry.isAppMenu,
          ),
          onPressed: switch (entry.onPressed) {
            null => null,
            final run => () {
              blink.choose(context, '$above$index', run);
              close?.call();
            },
          },
          children: switch (entry.children) {
            null => null,
            final children => _placed(
              context,
              blink,
              children,
              style,
              close: close,
              above: '$above$index.',
            ),
          },
        ),
  ];
}

// The name of a menu in the bar. It is blue until the menu is gone.
class _MenuName extends StatelessWidget {
  const _MenuName({
    required this.blink,
    required this.entry,
    required this.states,
    required this.style,
  });

  final MacOsXBlink blink;
  final RawMenuEntry entry;
  final Set<WidgetState> states;
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: blink, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final place = entry.data! as _Place;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        !disabled &&
        (states.contains(WidgetState.selected) ||
            states.contains(WidgetState.focused) ||
            (blink.shows(place.name) ?? false));
    final look = RawStyleOf(
      [style, theme.menuStyle],
      {if (lit) WidgetState.hovered, if (disabled) WidgetState.disabled},
    );
    final words = theme.textTheme.menu.merge(look.textStyle);
    final scale = MacOsXMenuRow.scaleOf(context, style);
    final name = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(
          (22 * scale).roundToDouble(),
          RawTapTargets.of(context).sizeOn().height,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(10 * scale, 0, 10 * scale, 0),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: macOsXLabel(
            Text(entry.label),
            style: place.isAppMenu
                ? words.copyWith(fontWeight: FontWeight.w700)
                : words,
            color: macOsXInk(
              look.foregroundColor ?? (lit ? c.onHighlight : c.text),
              disabled: disabled,
            ),
          ),
        ),
      ),
    );
    return lit
        ? MacOsXStripes(
            colors: look.backgroundColor == null
                ? c.highlight
                : [look.backgroundColor!],
            child: name,
          )
        : name;
  }
}

// A row in the looks that [blink] and its place say.
class _Row extends StatelessWidget {
  const _Row({
    required this.blink,
    required this.entry,
    required this.states,
    required this.style,
  });

  final MacOsXBlink blink;
  final RawMenuEntry entry;
  final Set<WidgetState> states;
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final place = entry.data! as _Place;
    return ListenableBuilder(
      listenable: blink,
      builder: (context, _) => MacOsXMenuRow(
        label: entry.label,
        icon: entry.leading,
        shortcut: entry.shortcut,
        keyWidth: place.keyWidth,
        isSubmenu: entry.isSubmenu,
        end: place.hasEnd ? 33 : 20,
        isChecked: entry.checked ?? false,
        isLit: blink.shows(place.name),
        states: states,
        style: style,
      ),
    );
  }
}

// Between two groups of commands.
class _Gap extends StatelessWidget {
  const _Gap({required this.style});

  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: (12 * MacOsXMenuRow.scaleOf(context, style)).roundToDouble(),
  );
}

// The surface of a menu that opens as [info] says.
class _Surface extends StatelessWidget {
  const _Surface({
    required this.blink,
    required this.info,
    required this.style,
    required this.rows,
  });

  final MacOsXBlink blink;
  final RawPopoverInfo info;
  final MacOsXStyle? style;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final isSubmenu =
        info.side == RawPopoverSide.start || info.side == RawPopoverSide.end;
    final surface = MacOsXBlinkingSurface(
      blink: blink,
      animation: info.animation,
      isSubmenu: isSubmenu,
      child: MacOsXMenuSurface(
        maxSize: info.maxSize,
        style: style,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
    // The first row of a submenu is beside the one that opened it.
    return isSubmenu
        ? Transform.translate(
            offset: const Offset(0, -MacOsXMenuSurface.edge),
            child: surface,
          )
        : surface;
  }
}
