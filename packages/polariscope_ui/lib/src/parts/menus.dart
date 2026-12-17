import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import '../material/merge.dart';

/// One item of a menu: a [PolariscopeMenuBar]'s, a [PolariscopeMenu]'s or a
/// [PolariscopeContextMenu]'s.
///
/// {@category Overlays}
@immutable
class PolariscopeMenuEntry {
  /// An item reading [label]: a command with [onPressed], or a submenu with
  /// [children].
  const PolariscopeMenuEntry({
    required this.label,
    this.onPressed,
    this.children,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  }) : divider = false;

  /// A line between groups of items.
  const PolariscopeMenuEntry.divider()
    : label = '',
      onPressed = null,
      children = null,
      icon = null,
      shortcut = null,
      isDestructiveAction = false,
      divider = true;

  /// Its words.
  final String label;

  /// What it does; null with no [children] disables it.
  final VoidCallback? onPressed;

  /// Its submenu.
  final List<PolariscopeMenuEntry>? children;

  /// An icon before the words.
  final Widget? icon;

  /// The keys that do it too, as words (`Ctrl+S`).
  final String? shortcut;

  /// Whether it destroys something.
  final bool isDestructiveAction;

  /// Whether it is a line between groups.
  final bool divider;

  RawMenuEntry _entry() => divider
      ? const RawMenuEntry.divider()
      : RawMenuEntry(
          label: label,
          leading: icon,
          onPressed: onPressed,
          shortcut: shortcut,
          isDestructiveAction: isDestructiveAction,
          children: children?.map((e) => e._entry()).toList(),
        );
}

/// A desktop app's menus in a row: each opens a menu plate under it; arrows
/// move along the bar and through the menus.
///
/// ```dart
/// PolariscopeMenuBar(
///   menus: [
///     PolariscopeMenuEntry(
///       label: 'File',
///       children: [
///         PolariscopeMenuEntry(label: 'New task', onPressed: () {}),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const PolariscopeMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.merge,
  });

  /// The menus, in order.
  final List<PolariscopeMenuEntry> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [for (final m in menus) m._entry()],
      barBuilder: (context, items) => Moulding(
        kind: PolariscopeMenuBar,
        merge: merge,
        mould: Mould(ground: c.plate, radius: theme.shapes.control),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.bar) {
          // An entry is plastic of its own on the bar: loaded under the
          // pointer, tinted for the keyboard, printed while its menu is open.
          final off = disabledIn(states);
          final open = states.contains(WidgetState.selected) && !off;
          final face = open
              ? c.key
              : focusedIn(states) && !off
              ? polariscopeTintedFace(c.plate, opticsOf(context), 1)
              : c.plate;
          return MouldedItem(
            states: states,
            selected: open,
            inset: 0,
            child: Relief(
              ground: face,
              printed: open,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: ReliefText(
                  entry.label,
                  style: theme.textTheme.label.copyWith(
                    color: off
                        ? c.inkFaint
                        : open
                        ? c.onKey
                        : c.ink,
                  ),
                ),
              ),
            ),
          );
        }
        return _row(entry, states);
      },
      dividerBuilder: (context) => const _MenuRule(),
      surfaceBuilder: (context, info, items) =>
          _MenuPlate(info: info, items: items),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A menu's row for [entry] in [states].
Widget _row(RawMenuEntry entry, Set<WidgetState> states) => PolariscopeMenuItem(
  label: entry.label,
  states: {
    ...states,
    if (entry.onPressed == null && entry.children == null) WidgetState.disabled,
  },
  chosen: entry.checked ?? false,
  icon: entry.leading,
  shortcut: entry.shortcut,
  submenu: entry.children != null,
  destructive: entry.isDestructiveAction,
);

/// A menu's plate holding [items], as tall as the room [info] gives.
class _MenuPlate extends StatelessWidget {
  const _MenuPlate({required this.info, required this.items});

  final RawPopoverInfo info;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => PolariscopeMenuSurface(
    animation: info.animation,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 320,
        maxHeight: info.maxSize.height,
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  );
}

/// A menu that opens from a key: [builder] builds the key from the menu's
/// anchor (call its `toggle`); the menu plate drops under it. Arrows move
/// through the items; Escape closes it.
///
/// ```dart
/// PolariscopeMenu(
///   entries: [
///     PolariscopeMenuEntry(label: 'Rename', onPressed: () {}),
///     PolariscopeMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: () {},
///     ),
///   ],
///   builder: (context, anchor) => PolariscopeIconButton(
///     icon: const PolariscopeIcon(PolariscopeIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeMenu extends StatelessWidget {
  /// A menu of [entries] opened by [builder]'s key.
  const PolariscopeMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
  });

  /// The items. A menu opened from a key has no submenus.
  final List<PolariscopeMenuEntry> entries;

  /// Builds the key that opens the menu.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((e) => e.children == null),
      'A PolariscopeMenu opens no submenus: give them to a '
      'PolariscopeContextMenu or a PolariscopeMenuBar.',
    );
    return RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      role: SemanticsRole.menu,
      placement: const RawPopoverPlacement(
        gap: 6,
        margin: 12,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => _MenuPlate(
        info: info,
        items: [
          for (final entry in entries)
            if (entry.divider)
              const _MenuRule()
            else
              RawButton(
                onPressed: switch (entry.onPressed) {
                  final run? => () {
                    info.closeFor(RawOpenChangeReason.itemPress);
                    run();
                  },
                  null => null,
                },
                role: RawButtonRole.menuItem,
                semanticLabel: entry.label,
                excludeSemantics: true,
                builder: (context, states, _) => _row(entry._entry(), states),
              ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A menu at the pointer: a right-click or a long press on [child] opens
/// [entries] there, submenus and all.
///
/// ```dart
/// PolariscopeContextMenu(
///   entries: [
///     PolariscopeMenuEntry(label: 'Copy', shortcut: 'Ctrl+C', onPressed: () {}),
///   ],
///   child: const PolariscopeCard(child: Text('Field guide')),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeContextMenu extends StatelessWidget {
  /// [child], opening [entries] at the pointer.
  const PolariscopeContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The items.
  final List<PolariscopeMenuEntry> entries;

  /// What opens the menu.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    menuChildren: [for (final e in entries) e._entry()],
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) => _row(entry, states),
    dividerBuilder: (context) => const _MenuRule(),
    surfaceBuilder: (context, info, items) =>
        _MenuPlate(info: info, items: items),
    child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A line between groups of menu items.
class _MenuRule extends StatelessWidget {
  const _MenuRule();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: PolariscopeTheme.of(context).colors.rule),
    ),
  );
}
