// The checks for the larger parts and the lists that move.
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core_test/large_parts.dart';
import 'package:ui_core_test/pull_mark.dart';
import 'package:ui_core_test/row_actions.dart';

import 'app.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => MacOs9App(
        brightness: brightness,
        locale: locale,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: [locale],
        home: child,
      ),
      // Its fill is not measured, as it is drawn in squares.
      slideFillInset: null,
      slideToConfirm: (label, onConfirm) =>
          MacOs9SlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          MacOs9HoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          MacOs9Mentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          MacOs9Thumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => MacOs9Board<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => MacOs9TextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => MacOs9TextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        minLines: 3,
        maxLines: 6,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          MacOs9Meter.parts(
            parts,
            label: 'Storage',
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: macOs9LoadFonts,
  );
  testRowMoves(
    app: page,
    list: (items, onReorder) => MacOs9ReorderableListView<String>(
      items: items,
      labelOf: (item) => item,
      onReorder: onReorder,
    ),
  );
  testSwipeActions(
    app: page,
    row: (title, action, onAction) => MacOs9SwipeActions(
      endActions: [MacOs9SwipeAction(label: action, onPressed: onAction)],
      child: MacOs9ListTile(title: Text(title), onPressed: () {}),
    ),
  );
  testPullMark(
    app: page,
    refresh: (onRefresh, list) =>
        MacOs9RefreshIndicator(onRefresh: onRefresh, child: list),
  );
}
