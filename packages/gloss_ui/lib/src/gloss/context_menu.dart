/// Gloss's context menu: [GlossContextMenu].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'popovers.dart' show GlossMenuPanel, GlossMenuRow, glossPanelArrival;
import 'surface.dart' show GlossEngravedLine;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu of [entries] for [child], on Gloss's porcelain menu panel, opened
/// at the pointer on a long press, a right click, Shift+F10 or the Menu
/// key. A row under the pointer or the keys lights with the glaze; a
/// destructive one takes the danger text colour; [RawMenuEntry.divider] is
/// an engraved line. Arrows move, Enter runs, Escape closes and gives the
/// focus back.
///
/// ```dart
/// GlossContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class GlossContextMenu extends StatelessWidget {
  /// A context menu of [entries] for [child].
  const GlossContextMenu({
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
  Widget build(BuildContext context) => RawContextMenu(
    semanticLabel: semanticLabel,
    menuChildren: entries,
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    itemBuilder: (context, entry, level, states) => GlossMenuRow(
      label: entry.labelWidget ?? Text(entry.label),
      states: {...states, if (entry.onPressed == null) WidgetState.disabled},
      icon: entry.leading,
      trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
      isDestructiveAction: entry.isDestructiveAction,
    ),
    dividerBuilder: (context) => const Padding(
      padding: EdgeInsets.symmetric(vertical: GlossSpacing.tight),
      child: GlossEngravedLine(),
    ),
    surfaceBuilder: (context, info, rows) => glossPanelArrival(
      info,
      GlossMenuPanel(
        maxHeight: info.maxSize.height.clamp(120.0, 360.0),
        children: rows,
      ),
    ),
    // The whole child is its target, and the pointer says a menu is there.
    child: MouseRegion(
      cursor: SystemMouseCursors.contextMenu,
      hitTestBehavior: HitTestBehavior.opaque,
      child: child,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMenuEntry>('entries', entries))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
