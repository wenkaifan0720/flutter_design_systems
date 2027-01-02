// The checks for the larger parts and the lists that move.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:ui_core_test/large_parts.dart';
import 'package:ui_core_test/pull_mark.dart';
import 'package:ui_core_test/row_actions.dart';

import 'app.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => Win95App(
        brightness: brightness,
        locale: locale,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: [locale],
        home: child,
      ),
      // Its fill is not measured, as it is drawn in squares.
      slideFillInset: null,
      slideToConfirm: (label, onConfirm) =>
          Win95SlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          Win95HoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          Win95Mentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          Win95Thumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => Win95Board<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => Win95TextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => Win95TextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        minLines: 3,
        maxLines: 6,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          Win95Meter.parts(
            parts,
            label: 'Storage',
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: win95LoadFonts,
  );
  testRowMoves(
    app: page,
    list: (items, onReorder) => Win95ReorderableListView<String>(
      items: items,
      labelOf: (item) => item,
      onReorder: onReorder,
    ),
  );
  testSwipeActions(
    app: page,
    row: (title, action, onAction) => Win95SwipeActions(
      endActions: [Win95SwipeAction(label: action, onPressed: onAction)],
      child: Win95ListTile(title: Text(title), onPressed: () {}),
    ),
  );
  testPullMark(
    app: page,
    refresh: (onRefresh, list) =>
        Win95RefreshIndicator(onRefresh: onRefresh, child: list),
  );
}
