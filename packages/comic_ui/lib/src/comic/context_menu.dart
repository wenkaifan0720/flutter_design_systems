/// Comic's context menu: [ComicContextMenu].
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'action_rows.dart' show comicRaisedSurface;
import 'knobs.dart' show ComicSpace;
import 'parts/menu_rows.dart';
import 'raised.dart' show ComicMenuRowBox;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu of [entries] for [child], on the raised panel Comic's menus open
/// on, at the pointer: on a long press, a right click, Shift+F10 or the
/// Menu key. A row under the pointer or the keys takes the menu's tint;
/// a destructive one is lettered in the danger tone. Arrows move, Enter
/// runs, Escape closes and gives focus back.
///
/// ```dart
/// ComicContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class ComicContextMenu extends StatelessWidget {
  /// A context menu of [entries] for [child].
  const ComicContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The rows, in order; [RawMenuEntry.divider] rules between groups.
  final List<RawMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawContextMenu(
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) => comicMenuRow(
        states,
        (states) => ComicMenuRowBox(
          states: states,
          label: entry.labelWidget ?? Text(entry.label),
          icon: entry.leading,
          isDestructiveAction: entry.isDestructiveAction,
          trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
        ),
      ),
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
        child: SizedBox(
          height: t.rule(),
          child: ColoredBox(color: t.colors.divider),
        ),
      ),
      surfaceBuilder: (context, info, rows) => comicRaisedSurface(
        context,
        info.animation,
        info.maxSize,
        rows,
        width: 280,
      ),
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
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
