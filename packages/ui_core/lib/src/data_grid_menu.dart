/// The menu of a data grid's cells, and that of its columns.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'context_menu.dart';
import 'data_grid.dart';
import 'localizations.dart';
import 'menubar.dart';
import 'motion.dart';
import 'open_request.dart';
import 'shortcut_label.dart';
import 'table_columns.dart';
import 'tap_target.dart';

/// What the menu of a cell in a [RawDataGrid] does. It is the [RawMenuEntry.data] of
/// each item in it, such as for an icon.
///
/// {@category Data display}
enum RawDataGridCommand {
  /// Copies the selected cells and empties them.
  cut(LogicalKeyboardKey.keyX),

  /// Copies the selected cells.
  copy(LogicalKeyboardKey.keyC),

  /// Writes what was copied over them.
  paste(LogicalKeyboardKey.keyV),

  /// Empties them.
  clear(LogicalKeyboardKey.delete);

  const RawDataGridCommand(this._key);

  final LogicalKeyboardKey _key;

  /// Its shortcut in the grid on this platform.
  SingleActivator get shortcut {
    if (this == clear) return SingleActivator(_key);
    final isApple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    return SingleActivator(_key, meta: isApple, control: !isApple);
  }
}

/// The two menus of a [RawDataGrid], for a right click or a finger that is held: Cut,
/// Copy, Paste and Clear over its cells, and over a heading the columns to hide and
/// show.
///
/// The builders draw them, as in a [RawContextMenu]. Give what [builder] gets to
/// [RawDataGrid.onChooseColumns]. For a menu of another kind, such as a sheet on a
/// phone, [cellItems] and [columnItems] have what is in them.
///
/// ```dart
/// RawDataGridMenu<Uri>(
///   controller: controller,
///   itemBuilder: (context, item, items, states) => Text(item.label),
///   surfaceBuilder: (context, info, items) => Column(children: items),
///   builder: (context, chooseColumns) => RawDataGrid<Uri>(
///     controller: controller,
///     rowExtent: 32,
///     headingBuilder: (context, heading) => Text(heading.column.label),
///     cellBuilder: (context, cell) => Text(cell.text),
///     onChooseColumns: chooseColumns,
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawDataGridMenu<R extends Object> extends StatefulWidget {
  /// The menus of the grid that [builder] makes.
  const RawDataGridMenu({
    super.key,
    required this.controller,
    this.isEditable = false,
    this.semanticLabel,
    required this.itemBuilder,
    this.dividerBuilder,
    required this.surfaceBuilder,
    this.motion,
    required this.builder,
  });

  /// The controller of the grid.
  final RawDataGridController<R> controller;

  /// Whether people can change cells. Without it the menu only copies.
  final bool isEditable;

  /// What a screen reader calls the grid, as in [RawDataGrid.semanticLabel].
  final String? semanticLabel;

  /// Builds an item for its states, as in [RawContextMenu.itemBuilder]. All items of
  /// the same menu are there too: where one of them has a check mark, the others
  /// usually leave room for it.
  final Widget Function(
    BuildContext context,
    RawMenuEntry item,
    List<RawMenuEntry> items,
    Set<WidgetState> states,
  )
  itemBuilder;

  /// Builds the line between items; null leaves a gap of 1 pixel.
  final WidgetBuilder? dividerBuilder;

  /// Builds the menu's surface round its items ([RawContextMenu.surfaceBuilder]).
  final RawMenuBarOverlayBuilder surfaceBuilder;

  /// How the menus open and close ([RawContextMenu.motion]).
  final RawMotion? motion;

  /// Builds the grid.
  final Widget Function(
    BuildContext context,
    void Function(BuildContext heading, String id) chooseColumns,
  )
  builder;

  /// What the menu of the cells has in it, each with its [RawDataGridCommand]. The
  /// shortcuts are left out where people use a finger.
  static List<RawMenuEntry> cellItems(
    BuildContext context,
    RawDataGridController<Object> controller, {
    required bool isEditable,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final hasKeys = RawTapTargets.of(context).inputOn() != RawInput.touch;
    RawMenuEntry item(
      RawDataGridCommand command,
      String label,
      VoidCallback onPressed,
    ) => RawMenuEntry(
      label: label,
      data: command,
      shortcut: hasKeys ? rawShortcutLabel(context, command.shortcut) : null,
      onPressed: onPressed,
    );
    return [
      if (isEditable)
        item(
          RawDataGridCommand.cut,
          words.cutButtonLabel,
          () => unawaited(controller.cut()),
        ),
      item(
        RawDataGridCommand.copy,
        words.copyButtonLabel,
        () => unawaited(controller.copy()),
      ),
      if (isEditable) ...[
        item(
          RawDataGridCommand.paste,
          words.pasteButtonLabel,
          () => unawaited(controller.paste()),
        ),
        const RawMenuEntry.divider(),
        item(
          RawDataGridCommand.clear,
          words.clearButtonTooltip,
          controller.clear,
        ),
      ],
    ];
  }

  /// What the menu of the columns has in it, for what [RawDataGrid.onChooseColumns]
  /// gives: one that hides the column with this [id], then all columns, with a check
  /// mark at those that are shown, and last one that shows them all.
  static List<RawMenuEntry> columnItems(BuildContext heading, String id) {
    final words = RawWidgetsLocalizations.of(heading),
        choices = RawTableColumns.choicesOf(heading);
    String nameOf(RawTableColumnChoice choice) =>
        choice.column.label ?? choice.column.id;
    return [
      for (final choice in choices)
        if (choice.column.id == id && choice.onPressed != null) ...[
          RawMenuEntry(
            label: words.tableMenuHideLabel(nameOf(choice)),
            onPressed: choice.onPressed,
          ),
          const RawMenuEntry.divider(),
        ],
      for (final choice in choices)
        RawMenuEntry(
          label: nameOf(choice),
          checked: choice.shown,
          onPressed: choice.onPressed,
        ),
      const RawMenuEntry.divider(),
      RawMenuEntry(
        label: words.tableMenuShowAllLabel,
        onPressed: RawTableColumns.showAllOf(heading),
      ),
    ];
  }

  @override
  State<RawDataGridMenu<R>> createState() => _RawDataGridMenuState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDataGridController<R>>('controller', controller),
      )
      ..add(FlagProperty('isEditable', value: isEditable, ifTrue: 'editable'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(ObjectFlagProperty<Function>.has('itemBuilder', itemBuilder))
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('dividerBuilder', dividerBuilder),
      )
      ..add(
        ObjectFlagProperty<RawMenuBarOverlayBuilder>.has(
          'surfaceBuilder',
          surfaceBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Function>.has('builder', builder));
  }
}

class _RawDataGridMenuState<R extends Object>
    extends State<RawDataGridMenu<R>> {
  final _menu = MenuController();

  // The columns to choose from; null for the menu of the cells.
  List<RawMenuEntry>? _columns;

  void _chooseColumns(BuildContext heading, String id) {
    final items = RawDataGridMenu.columnItems(heading, id);
    final box = heading.findRenderObject()! as RenderBox,
        area = context.findRenderObject()! as RenderBox;
    final corner = switch (Directionality.of(context)) {
      TextDirection.ltr => box.size.bottomLeft(Offset.zero),
      TextDirection.rtl => box.size.bottomRight(Offset.zero),
    };
    setState(() => _columns = items);
    _menu.open(position: area.globalToLocal(box.localToGlobal(corner)));
  }

  bool _asked(RawOpenChangeRequest request) {
    if (!request.open) return true;
    // Without rows there is nothing to copy.
    if (widget.controller.rowCount == 0) return false;
    setState(() => _columns = null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel;
    final items =
        _columns ??
        RawDataGridMenu.cellItems(
          context,
          widget.controller,
          isEditable: widget.isEditable,
        );
    return Listener(
      onPointerDown: (event) {
        // From the menu of the columns right to that of a cell.
        if (_menu.isOpen && event.buttons == kSecondaryButton) {
          setState(() => _columns = null);
        }
      },
      child: RawContextMenu(
        controller: _menu,
        menuChildren: items,
        semanticLabel: _columns == null
            ? label
            : RawWidgetsLocalizations.of(context).tableMenuLabel,
        regionLabel: label,
        motion: widget.motion,
        onOpenChangeRequested: _asked,
        itemBuilder: (context, item, _, states) =>
            widget.itemBuilder(context, item, items, states),
        dividerBuilder: widget.dividerBuilder,
        surfaceBuilder: widget.surfaceBuilder,
        child: widget.builder(context, _chooseColumns),
      ),
    );
  }
}
