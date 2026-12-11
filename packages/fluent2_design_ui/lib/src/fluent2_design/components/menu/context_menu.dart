/// Fluent 2's context menu: [Fluent2ContextMenu].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/menu_surface.dart';
import '../../theme.dart';
import 'menu.dart' show Fluent2MenuRowSurface;

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// Fluent's Menu for [child], opened at the pointer on a long press, a
/// right click, Shift+F10 or the Menu key: [entries] as Fluent's menu rows
/// (the glyph, the words in body1, a shortcut in the third text colour, a
/// destructive one in the danger text colour) on its menu surface,
/// [RawMenuEntry.divider] a hairline between groups. Down and Up move,
/// Enter runs, Escape closes and gives the focus back.
///
/// ```dart
/// Fluent2ContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class Fluent2ContextMenu extends StatelessWidget {
  /// A context menu of [entries] for [child].
  const Fluent2ContextMenu({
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
    final t = context.fluent2Theme;
    final icons = entries.any((e) => e.leading != null);
    return RawContextMenu(
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) => Fluent2MenuRowSurface(
        content: entry.labelWidget,
        label: entry.label,
        icon: entry.leading,
        icons: icons,
        secondary: entry.shortcut,
        danger: entry.isDestructiveAction,
        states: {...states, if (entry.onPressed == null) WidgetState.disabled},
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
