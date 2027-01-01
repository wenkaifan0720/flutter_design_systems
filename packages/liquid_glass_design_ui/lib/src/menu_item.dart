import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// One line of a menu: something to do, a submenu of more of them, a few of them side by side as icons, or a heading or a line between groups
/// of rows.
///
/// The same in every menu: [GlassMenu], [GlassContextMenu], [GlassMenuBar], [GlassSplitButton], and the menus of a [GlassBarItem] and a
/// [GlassChatBubble].
///
/// ```dart
/// GlassMenu(
///   semanticLabel: 'More',
///   items: [
///     GlassMenuItem.icons([
///       GlassMenuItem(label: 'Copy', icon: const Icon(Symbols.content_copy), onPressed: copy),
///       GlassMenuItem(label: 'Share', icon: const Icon(Symbols.ios_share), onPressed: share),
///     ]),
///     GlassMenuItem.submenu(label: 'Sort By', items: [
///       GlassMenuItem(label: 'Date', onPressed: byDate),
///       GlassMenuItem(label: 'Name', onPressed: byName),
///     ]),
///     const GlassMenuItem.heading('Show'),
///     GlassMenuItem(label: 'Hidden Files', checked: hidden, closeOnActivate: false, onPressed: toggleHidden),
///     const GlassMenuItem.divider(),
///     GlassMenuItem(label: 'Delete', icon: const Icon(Symbols.delete), isDestructiveAction: true, onPressed: delete),
///   ],
///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.more_horiz)),
/// )
/// ```
@immutable
class GlassMenuItem {
  /// A row named [label], with an [icon] before it, that runs [onPressed].
  const GlassMenuItem({
    required String this.label,
    this.subtitle,
    this.icon,
    required this.onPressed,
    this.isDestructiveAction = false,
    this.checked,
    this.mixed = false,
    this.shortcut,
    this.closeOnActivate = true,
    this.alternate,
  }) : assert(
         !mixed || checked != true,
         'A mixed row is neither on nor off: leave checked out.',
       ),
       items = null,
       _kind = _Kind.row;

  /// A row named [label] that opens [items]: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop,
  /// beside the row.
  const GlassMenuItem.submenu({
    required String this.label,
    this.subtitle,
    this.icon,
    required List<GlassMenuItem> this.items,
  }) : onPressed = null,
       isDestructiveAction = false,
       checked = null,
       mixed = false,
       shortcut = null,
       closeOnActivate = true,
       alternate = null,
       _kind = _Kind.row;

  /// The [items] side by side, by their icons, as the few that a menu is opened for most. Two or three have their labels under them, four stand
  /// without. Of more the first four stand here and the rest are rows under them. A line sets them apart from the rows around.
  ///
  /// Each has an icon, and a label that a screen reader hears and that it shows as a row; none is a submenu, and a subtitle or a shortcut
  /// doesn't show. One that is [checked] has a grey ground. At the largest text sizes those with labels are rows. With a Mac's sizes all of them
  /// stand in one line without their labels, which a pointer that rests on one shows.
  const GlassMenuItem.icons(List<GlassMenuItem> this.items)
    : label = null,
      subtitle = null,
      icon = null,
      onPressed = null,
      isDestructiveAction = false,
      checked = null,
      mixed = false,
      shortcut = null,
      closeOnActivate = true,
      alternate = null,
      _kind = _Kind.icons;

  /// What the rows after it have in common, small and grey over them, up to the next heading or divider. Where rows stand before it, the line
  /// that sets them apart comes with it.
  const GlassMenuItem.heading(String this.label)
    : subtitle = null,
      icon = null,
      onPressed = null,
      isDestructiveAction = false,
      items = null,
      checked = null,
      mixed = false,
      shortcut = null,
      closeOnActivate = true,
      alternate = null,
      _kind = _Kind.heading;

  /// A line that sets the rows before it apart from the rows after it.
  const GlassMenuItem.divider()
    : label = null,
      subtitle = null,
      icon = null,
      onPressed = null,
      isDestructiveAction = false,
      items = null,
      checked = null,
      mixed = false,
      shortcut = null,
      closeOnActivate = true,
      alternate = null,
      _kind = _Kind.divider;

  // The room between the icons side by side and the rest of them under them.
  const GlassMenuItem._gap()
    : label = null,
      subtitle = null,
      icon = null,
      onPressed = null,
      isDestructiveAction = false,
      items = null,
      checked = null,
      mixed = false,
      shortcut = null,
      closeOnActivate = true,
      alternate = null,
      _kind = _Kind.gap;

  /// What the row says, and what a screen reader says; null for a divider and for [GlassMenuItem.icons].
  final String? label;

  /// A second line under the [label], smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are
  /// on. A screen reader hears it after the label. The row grows by its line (16 points on an iPad, 18 on a phone). A desktop's menu, one
  /// line to a row, leaves it out.
  final String? subtitle;

  /// Comes before the [label]. Left out at the largest text sizes, as Apple does. A Mac's menu shows it as well, though from macOS 27 on
  /// Apple's usually come without them.
  final Widget? icon;

  /// Called when the row is chosen, once the menu has begun to close; see [closeOnActivate]. The row is grey and can't be chosen when it and
  /// [items] are null.
  final VoidCallback? onPressed;

  /// Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
  final bool isDestructiveAction;

  /// What a submenu holds, or [GlassMenuItem.icons].
  final List<GlassMenuItem>? items;

  /// Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked. A menu with any such row keeps a
  /// column for the check at the start of every row. Null: it doesn't toggle.
  final bool? checked;

  /// Whether it stands for several that are not all the same, as Bold does for words of which some are: a short line in the place of the
  /// check, and a screen reader hears it mixed. It toggles without a [checked], and never with one that is true.
  ///
  /// Chosen, it runs [onPressed] as any row, and the app says what it is from then on; mostly that is on.
  final bool mixed;

  /// Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac). The menu shows them; the app makes them work, as with [Shortcuts]
  /// or [CallbackShortcuts].
  final MenuSerializableShortcut? shortcut;

  /// Whether the menu closes as the row is chosen. Off, it stays open, for a check that one may want to try out or several to set at once:
  /// give the menu its new [checked] in [onPressed], as with setState. A menu of [showGlassMenu] asks its `itemBuilder` again.
  final bool closeOnActivate;

  /// What the row is instead while Option is held, Alt on other systems, as Close Window is Close All Windows in a Mac's menus: its name, its
  /// icon, its shortcut and what it does change together, in the same place, and back as the key is let go. With Control, Shift or Command
  /// held too the row stays what it is. Each has a [shortcut] of its own, mostly the same with Option.
  ///
  /// Only a desktop's menu has it, and the system's own menu bar on macOS leaves it out ([GlassMenuBar]), so have what it does in another place
  /// as well. It is a row with something to do, no submenu, and has no [alternate] itself.
  ///
  /// ```dart
  /// GlassMenuItem(
  ///   label: 'Close Window',
  ///   shortcut: const SingleActivator(LogicalKeyboardKey.keyW, meta: true),
  ///   onPressed: close,
  ///   alternate: GlassMenuItem(
  ///     label: 'Close All Windows',
  ///     shortcut: const SingleActivator(LogicalKeyboardKey.keyW, meta: true, alt: true),
  ///     onPressed: closeAll,
  ///   ),
  /// )
  /// ```
  final GlassMenuItem? alternate;

  final _Kind _kind;

  /// Whether it is on: false for a [mixed] row, null for one that doesn't toggle.
  @internal
  bool? get on => mixed ? false : checked;

  /// Whether it is a row, with something to do or a submenu.
  @internal
  bool get isRow => _kind == _Kind.row;

  /// Whether it is a line between groups.
  @internal
  bool get isDivider => _kind == _Kind.divider;

  /// Whether it is a group's heading.
  @internal
  bool get isHeading => _kind == _Kind.heading;

  /// Whether it is icons side by side.
  @internal
  bool get isIcons => _kind == _Kind.icons;

  /// Whether it is a row that opens a submenu.
  @internal
  bool get opens => isRow && items != null;
}

enum _Kind { row, divider, heading, icons, gap }

/// [items] as a menu lays them out: a line before a heading and around icons side by side, and as rows those icons that don't stand beside
/// others: all but the first [most] (null: none), or all of them where there are fewer than [least].
@internal
List<GlassMenuItem> menuLines(
  List<GlassMenuItem> items, {
  int least = 2,
  int? most = 4,
}) {
  final out = <GlassMenuItem>[];
  void apart() {
    if (out.isNotEmpty && !out.last.isDivider && !out.last.isHeading) {
      out.add(const GlassMenuItem.divider());
    }
  }

  var after = false; // icons, which a line sets apart from what comes next
  for (final item in items) {
    assert(switch (item.alternate) {
      null => true,
      final other => other.isRow && !other.opens && other.alternate == null,
    }, 'An alternate is a row with something to do, without one of its own.');
    if (item.isIcons) {
      final all = item.items!, n = all.length;
      assert(
        all.every((one) => one.isRow && !one.opens && one.icon != null),
        'Each of GlassMenuItem.icons has an icon and something to do.',
      );
      final side = n < least ? 0 : math.min(n, most ?? n);
      apart();
      if (side > 0) {
        out.add(side == n ? item : GlassMenuItem.icons(all.sublist(0, side)));
        if (side < n) out.add(const GlassMenuItem._gap());
      }
      out.addAll(all.skip(side));
      after = true;
      continue;
    }
    if (after || item.isHeading) {
      if (!item.isDivider) apart();
    }
    after = false;
    out.add(item);
  }
  return out;
}

/// The places of [lines] from the top down in a menu that opens upwards: turned over, so that the first is next to the button, but with each
/// heading still over its rows.
@internal
List<int> menuUpwards(List<GlassMenuItem> lines) {
  final out = <int>[];
  var group = 0;
  for (var i = lines.length - 1; i >= 0; i--) {
    if (lines[i].isHeading) {
      out.insert(group, i);
    } else {
      out.add(i);
    }
    if (lines[i].isDivider) group = out.length;
  }
  return out;
}

/// What the rows of a menu do, for a screen reader, on what the menu belongs to: a submenu's after its name.
@internal
Map<CustomSemanticsAction, VoidCallback> menuActions(
  BuildContext context,
  List<GlassMenuItem> items, [
  String before = '',
]) => {
  for (final GlassMenuItem(:label, :onPressed, :isIcons, items: more) in items)
    if (isIcons)
      ...menuActions(context, more!, before)
    else if (label != null) ...{
      if (onPressed != null)
        CustomSemanticsAction(label: '$before$label'): onPressed,
      if (more != null)
        ...menuActions(
          context,
          more,
          '$before$label${RawWidgetsLocalizations.of(context).listSeparator}',
        ),
    },
};
