import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/menu_row.dart';
import '../../theme.dart';
import 'menu.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu at the pointer: a right click, a long press, or the keyboard's
/// menu key (Shift+F10) on [child] opens [entries] there, on the menu's
/// panel with [CivicMenu]'s rows. Up and Down move through the rows, Enter
/// runs one, Escape closes it and the focus goes back; a screen reader
/// finds "Show menu" among [child]'s actions.
///
/// ```dart
/// CivicContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: const Text('Permit 4471'))
/// ```
class CivicContextMenu extends StatelessWidget {
  /// [entries] for a menu at the pointer over [child].
  const CivicContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The commands, top to bottom; [RawMenuEntry.divider] starts a group.
  final List<RawMenuEntry> entries;

  /// What it is the menu of.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Overrides for the panel and its rows, as [CivicMenu.style].
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final spring = civicSpringOf(context.civicTheme.motion.state);
    final glyphs = entries.any((e) => e.leading != null);
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) => CivicMenuRow(
        label: entry.label,
        labelWidget: entry.labelWidget,
        states: states,
        icon: entry.leading,
        glyphColumn: glyphs,
        trailing: entry.shortcut,
        destructive: entry.isDestructiveAction,
        style: style,
      ),
      dividerBuilder: (context) => CivicMenuDivider(style: style),
      surfaceBuilder: (context, info, rows) => civicRise(
        animation: info.animation,
        fromAbove: info.side == RawPopoverSide.below,
        child: CivicMenuPanel(
          style: style,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: info.maxSize.height),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
        ),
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
