// The rows of a list chosen by the arrow keys, letters and clicks.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/list_keys.dart';

void main() => testListKeys(
  app: (home) => RetroDesktopApp(home: home),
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
            builder: (context, row) => RetroDesktopListTile(
              title: Text(item),
              selected: row.selected,
              onPressed: row.press,
              focusNode: row.focusNode,
            ),
          ),
      ],
    ),
  ),
);
