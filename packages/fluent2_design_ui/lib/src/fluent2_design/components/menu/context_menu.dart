/// A menu on a right click: [Fluent2ContextMenu].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/menu_rows.dart';
import 'menu.dart';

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
    final rows = Fluent2MenuRows(entries);
    return RawContextMenu(
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: rows.row,
      dividerBuilder: rows.line,
      surfaceBuilder: rows.panel,
      submenuDelay: rows.submenuDelay(context),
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
