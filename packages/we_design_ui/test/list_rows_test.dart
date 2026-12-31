// The rows of a list chosen by the arrow keys, letters and clicks.
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/list_keys.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() => testListKeys(
  app: (home) => WeApp(home: home),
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
            builder: (context, row) => WeListTile(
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
