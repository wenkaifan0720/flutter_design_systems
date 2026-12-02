// The names gloss_ui 0.3.0 and 0.6.0 rename: gloss_ui.dart calls them as before `dart fix --apply`,
// gloss_ui.dart.expect as after.
import 'package:gloss_ui/gloss_ui.dart';

void calls(BuildContext context) {
  final v13 = GlossFileDrop(
    onChoose: () {},
    chooseLabel: 'Text',
    label: 'Text',
    hint: 'Text',
  );
  print(v13.label);
  print(v13.hint);
  final v14 = GlossCommandPalette(commands: const [], hint: 'Text');
  print(v14.hint);
  showGlossCommandPalette(context, commands: const [], hint: 'Text');
  final v15 = GlossHost(light: null, dark: null, child: const SizedBox());
  print(v15.light);
  print(v15.dark);
  final v16 = GlossPreview(
    child: const SizedBox(),
    light: null,
    dark: null,
    activeIndex: 1,
  );
  print(v16.light);
  print(v16.dark);
  print(v16.activeIndex);
  final v17 = GlossAppShell(
    destinations: const [],
    branches: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v17.onSelected);
  final v18 = GlossNavigationBar(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v18.onSelected);
  final v19 = GlossNavigationRail(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v19.onSelected);
  final v20 = GlossSidebar(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v20.onSelected);
  final v22 = GlossTabBar(tabs: const [], selectedIndex: 1, onSelected: (_) {});
  print(v22.onSelected);
  final v23 = GlossDialogAction(
    label: const Text('Text'),
    onPressed: () {},
    primary: true,
    destructive: true,
  );
  print(v23.primary);
  print(v23.destructive);
  final v24 = GlossListTile(title: const Text('Text'), destructive: true);
  print(v24.destructive);
  final v25 = GlossIconButton(
    onPressed: () {},
    icon: const SizedBox(),
    tooltip: 'Text',
    selected: true,
  );
  final v26 = GlossIconButton.plain(
    onPressed: () {},
    icon: const SizedBox(),
    tooltip: 'Text',
    selected: true,
  );
  print(v25.selected);
  final v27 = GlossDisclosure(
    title: const Text('Text'),
    child: const SizedBox(),
    onChanged: (_) {},
  );
  print(v27.onChanged);
  final v28 = GlossStepProgress(steps: const [], current: 1);
  print(v28.current);
  final v29 = GlossPageDots(count: 1, index: 1, onChanged: (_) {});
  print(v29.count);
  print(v29.index);
  print(v29.onChanged);
  final v30 = GlossPagination(page: 1, pageCount: 1, onChanged: (_) {});
  print(v30.onChanged);
  final v31 = GlossBadge(count: 1, max: 1);
  print(v31.max);
  GlossTextTheme.of(const GlossColors.light());
  final v32 = GlossRadioGroup<String>(
    options: const [],
    value: 'a',
    labelOf: (v) => '$v',
    onChanged: (_) {},
  );
  print(v32.value);
  print([
    v1,
    v2,
    v3,
    v4,
    v5,
    v6,
    v7,
    v8,
    v9,
    v10,
    v11,
    v12,
    v13,
    v14,
    v15,
    v16,
    v17,
    v18,
    v19,
    v20,
    v22,
    v23,
    v24,
    v25,
    v26,
    v27,
    v28,
    v29,
    v30,
    v31,
    v32,
  ]);
}
