// testListKeys on a list drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/list_keys.dart';

void main() {
  for (final arrowsSelect in [true, false]) {
    _test(arrowsSelect: arrowsSelect);
  }
}

void _test({required bool arrowsSelect}) => testListKeys(
  arrowsSelect: arrowsSelect,
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: home),
        RawButton(onPressed: () {}, builder: (_, _, _) => const Text('Reply')),
      ],
    ),
  ),
  list: (items, selected, onSelected) => RawListSelection<String>(
    values: items,
    selected: {?selected},
    arrowsSelect: arrowsSelect,
    onChanged: (now) => onSelected(now.single),
    labelOf: (item) => item,
    child: ListView(
      children: [
        for (final item in items)
          RawListSelectionItem<String>(
            value: item,
            builder: (context, row) => RawButton(
              focusNode: row.focusNode,
              onPressed: row.press,
              builder: (context, states, _) => Text(item),
            ),
          ),
      ],
    ),
  ),
);
