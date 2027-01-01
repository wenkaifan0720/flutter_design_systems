/// A menu on a right click: [Fluent2ContextMenu].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/menu_surface.dart';
import '../../theme.dart';
import 'menu.dart' show Fluent2MenuRowSurface;

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu for [child] that opens at the pointer on a right click or a long press, and with Shift+F10 or the Menu key.
/// For a menu that a button opens, use [Fluent2Menu.show].
///
/// ```dart
/// Fluent2ContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class Fluent2ContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const Fluent2ContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The entries, in order; [RawMenuEntry.divider] is a line between them.
  final List<RawMenuEntry> entries;

  /// The widget that the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final icons = entries.any((e) => e.leading != null);
    // The entries of the menu that [entry] stands in: this one's, or a submenu's.
    List<RawMenuEntry> menuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
      if (menu.contains(entry)) return menu;
      for (final other in menu) {
        final found = menuOf(entry, other.children ?? const []);
        if (found.isNotEmpty) return found;
      }
      return const [];
    }

    return RawContextMenu(
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) => Fluent2MenuRowSurface(
        content: entry.labelWidget,
        label: entry.label,
        icon: entry.leading,
        icons: icons,
        secondary: entry.shortcut,
        submenu: entry.isSubmenu,
        checks: menuOf(entry, entries).any((e) => e.checked != null),
        checked: entry.checked ?? false,
        danger: entry.isDestructiveAction,
        states: {...states, if (!entry.enabled) WidgetState.disabled},
        ring: true,
      ),
      dividerBuilder: (context) => Padding(
        padding: EdgeInsets.symmetric(vertical: t.spacing.xxs),
        child: SizedBox(
          height: 1,
          child: ColoredBox(color: t.colors.neutralStroke2),
        ),
      ),
      surfaceBuilder: (context, info, rows) =>
          Fluent2MenuSurface(info: info, items: rows),
      // The whole child is its target, and the pointer says a menu is there.
      child: MouseRegion(
        cursor: SystemMouseCursors.contextMenu,
        hitTestBehavior: HitTestBehavior.opaque,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMenuEntry>('entries', entries))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
