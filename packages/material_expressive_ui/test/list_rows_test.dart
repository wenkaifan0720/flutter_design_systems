// The rows of a list chosen by the arrow keys, letters and clicks.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/list_keys.dart';

void main() => testListKeys(
  app: (home) => ExpressiveApp(home: home),
  list: (items, selected, onSelected) => RawListSelection<String>(
    values: items,
    selected: {?selected},
    onChanged: (now) => onSelected(now.single),
    labelOf: (item) => item,
    child: ListView(
      children: [
        for (final item in items)
          RawListSelectionItem<String>(
            value: item,
            builder: (context, row) => ExpressiveListTile.selectable(
              title: Text(item),
              selected: row.selected,
              onTap: row.press,
              focusNode: row.focusNode,
            ),
          ),
      ],
    ),
  ),
);
