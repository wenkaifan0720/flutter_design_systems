/// An item of a menu that opens a menu beside it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'context_menu.dart';
import 'internal/menu_items.dart';
import 'menu_row.dart';
import 'menubar.dart';
import 'motion.dart' show RawMotion;

/// An item that opens a menu beside it, for a menu of your own with [RawMenuRow]s. A [RawMenuBar] and a
/// [RawContextMenu] have it for every [RawMenuEntry] with children.
///
/// The pointer over it, a press and the arrow key towards the menu open it. The other arrow key, Escape and another item
/// of your menu close it. A command in it closes it and runs; close your own menu in its [RawMenuEntry.onPressed].
///
/// ```dart
/// RawPopover(
///   arrowKeyNavigation: true,
///   anchorBuilder: (context, anchor) => RawButton(
///     onPressed: anchor.toggle,
///     builder: (context, states, _) => const Text('More'),
///   ),
///   overlayBuilder: (context, info) => RawSubmenuRow(
///     entry: RawMenuEntry(
///       label: 'Move to',
///       children: [
///         RawMenuEntry(
///           label: 'Archive',
///           onPressed: () => info.closeFor(RawOpenChangeReason.itemPress),
///         ),
///       ],
///     ),
///     itemBuilder: (context, entry, level, states) => Text(entry.label),
///     surfaceBuilder: (context, info, items) =>
///         Column(mainAxisSize: MainAxisSize.min, children: items),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawSubmenuRow extends StatefulWidget {
  /// An item that opens the [RawMenuEntry.children] of [entry].
  const RawSubmenuRow({
    super.key,
    required this.entry,
    required this.itemBuilder,
    required this.surfaceBuilder,
    this.dividerBuilder,
    this.focusNode,
    this.mouseCursor,
    this.margin = 8,
    this.motion,
    this.closeMotion,
    this.submenuDelay,
  });

  /// The item, with its menu as [RawMenuEntry.children].
  final RawMenuEntry entry;

  /// Builds this item, [WidgetState.selected] while its menu is open, and those of its menu.
  final RawMenuItemBuilder itemBuilder;

  /// Builds the surface of its menu round the `items`. Let them scroll when they don't fit in [RawPopoverInfo.maxSize].
  final RawMenuBarOverlayBuilder surfaceBuilder;

  /// Builds the line between items; null leaves a gap of 1 pixel.
  final WidgetBuilder? dividerBuilder;

  /// The focus node of this item; null creates one.
  final FocusNode? focusNode;

  /// The mouse cursor over the items; null uses the click cursor over those that can be selected.
  final MouseCursor? mouseCursor;

  /// The least space between its menu and the edges of the screen.
  final double margin;

  /// How its menu opens and closes, as [RawPopover.motion].
  final RawMotion? motion;

  /// How its menu closes; null uses [motion].
  final RawMotion? closeMotion;

  /// How long the pointer rests on it before its menu opens, as [RawMenuBar.submenuDelay].
  final Duration? submenuDelay;

  @override
  State<RawSubmenuRow> createState() => _RawSubmenuRowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('entry', entry.label))
      ..add(
        ObjectFlagProperty<RawMenuItemBuilder>.has('itemBuilder', itemBuilder),
      )
      ..add(
        ObjectFlagProperty<RawMenuBarOverlayBuilder>.has(
          'surfaceBuilder',
          surfaceBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('dividerBuilder', dividerBuilder),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('margin', margin, defaultValue: 8.0))
      ..add(
        DiagnosticsProperty<Duration>(
          'submenuDelay',
          submenuDelay,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}

class _RawSubmenuRowState extends State<RawSubmenuRow> {
  final MenuController _menu = MenuController();
  FocusNode? _own;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawSubmenu(
    entry: widget.entry,
    root: _menu,
    controller: _menu,
    focusNode:
        widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'submenu row')),
    painters: RawMenuPainters(
      itemBuilder: widget.itemBuilder,
      surfaceBuilder: widget.surfaceBuilder,
      dividerBuilder: widget.dividerBuilder,
      mouseCursor: widget.mouseCursor,
      margin: widget.margin,
      motion: widget.motion,
      closeMotion: widget.closeMotion,
      submenuDelay: widget.submenuDelay,
    ),
  );
}
