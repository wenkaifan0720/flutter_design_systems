// The names keycap_ui 0.3.0 renames: keycap_ui.dart calls them as before `dart fix --apply`,
// keycap_ui.dart.expect as after.
import 'package:flutter/widgets.dart';
import 'package:keycap_ui/keycap_parts.dart' show KeycapMenuRow;
import 'package:keycap_ui/keycap_ui.dart';

void calls(BuildContext context) {
  final v11 = const KeycapCommandPalette(commands: [], hint: 'Text');
  print(v11.hint);
  final v13 = KeycapHost(
    light: KeycapThemeData.light(),
    dark: KeycapThemeData.light(),
    child: const SizedBox(),
  );
  print(v13.light);
  print(v13.dark);
  final v14 = const KeycapStepProgress(steps: ['One', 'Two'], current: 1);
  print(v14.current);
  final v15 = const KeycapListTile(title: 'Text', destructive: true);
  print(v15.destructive);
  final v16 = const KeycapMenuRow(label: 'Text', height: 40, destructive: true);
  print(v16.destructive);
  final v17 = KeycapSheetAction(
    label: 'Text',
    onPressed: () {},
    destructive: true,
  );
  print(v17.destructive);
  final v18 = KeycapScaffold(
    destinations: const [],
    selectedIndex: 1,
    body: const SizedBox(),
    onSelected: (_) {},
  );
  print(v18.onSelected);
  final v19 = KeycapNavigationBar(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v19.onSelected);
  final v20 = KeycapNavigationRail(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v20.onSelected);
  final v21 = KeycapSideNavigation(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v21.onSelected);
  final v22 = KeycapIconButton(
    icon: const SizedBox(),
    semanticLabel: 'Text',
    onPressed: () {},
    selected: true,
  );
  print(v22.selected);
  final v23 = KeycapDisclosure(
    title: 'Text',
    open: true,
    initiallyOpen: true,
    onChanged: (_) {},
    child: const SizedBox(),
  );
  print(v23.open);
  print(v23.initiallyOpen);
  print(v23.onChanged);
  final v24 = KeycapRadioGroup<String>(
    options: const ['One', 'Two'],
    labelOf: (v) => v,
    onChanged: (_) {},
    value: 'Text',
  );
  print(v24.value);
  final v25 = KeycapPagination(page: 1, pageCount: 1, onChanged: (_) {});
  print(v25.onChanged);
  final v26 = KeycapPageDots(count: 1, index: 1, onChanged: (_) {});
  print(v26.count);
  print(v26.index);
  print(v26.onChanged);
  showKeycapCommandPalette(context: context, commands: const [], hint: 'Text');
  print(KeycapTextTheme.of(KeycapColors.light));
}
