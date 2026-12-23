import 'package:flutter/widgets.dart';

/// One line of a menu: something to do, a submenu of more of them, or a line between groups of rows.
///
/// The same in every menu: [GlassMenu], [GlassContextMenu], [GlassMenuBar], [GlassSplitButton], and the menus of a [GlassBarItem] and a
/// [GlassChatBubble].
///
/// ```dart
/// GlassMenu(
///   semanticLabel: 'More',
///   items: [
///     GlassMenuItem(label: 'Copy', icon: const Icon(Symbols.content_copy), onSelected: copy),
///     GlassMenuItem.submenu(label: 'Sort By', items: [
///       GlassMenuItem(label: 'Date', onSelected: byDate),
///       GlassMenuItem(label: 'Name', onSelected: byName),
///     ]),
///     const GlassMenuItem.divider(),
///     GlassMenuItem(label: 'Delete', icon: const Icon(Symbols.delete), destructive: true, onSelected: delete),
///   ],
///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.more_horiz)),
/// )
/// ```
@immutable
class GlassMenuItem {
  /// A row named [label], with an [icon] before it, that runs [onSelected].
  const GlassMenuItem({
    required String this.label,
    this.subtitle,
    this.icon,
    required this.onSelected,
    this.destructive = false,
    this.checked,
    this.shortcut,
  }) : items = null;

  /// A row named [label] that opens [items]: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop,
  /// beside the row.
  const GlassMenuItem.submenu({
    required String this.label,
    this.subtitle,
    this.icon,
    required List<GlassMenuItem> this.items,
  }) : onSelected = null,
       destructive = false,
       checked = null,
       shortcut = null;

  /// A line that sets the rows before it apart from the rows after it.
  const GlassMenuItem.divider()
    : label = null,
      subtitle = null,
      icon = null,
      onSelected = null,
      destructive = false,
      items = null,
      checked = null,
      shortcut = null;

  /// What the row says, and what a screen reader says; null for a divider.
  final String? label;

  /// A second line under the [label], smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are
  /// on. A screen reader hears it after the label. The row grows by its line (16 points on an iPad, 18 on a phone). A desktop's menu, one
  /// line to a row, leaves it out.
  final String? subtitle;

  /// Comes before the [label]. Left out at the largest text sizes, as Apple does.
  final Widget? icon;

  /// Called when the row is chosen, once the menu has begun to close. The row is grey and can't be chosen when it and [items] are null.
  final VoidCallback? onSelected;

  /// Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
  final bool destructive;

  /// What a submenu holds.
  final List<GlassMenuItem>? items;

  /// Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked. A menu with any such row keeps a
  /// column for the check at the start of every row. Null: it doesn't toggle.
  final bool? checked;

  /// Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac). The menu shows them; the app makes them work, as with [Shortcuts]
  /// or [CallbackShortcuts].
  final MenuSerializableShortcut? shortcut;
}
