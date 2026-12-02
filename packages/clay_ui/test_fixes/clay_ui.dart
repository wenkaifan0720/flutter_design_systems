// The names clay_ui 0.3.0 renames: clay_ui.dart calls them as before `dart fix --apply`,
// clay_ui.dart.expect as after.
import 'package:clay_ui/clay_host.dart';
import 'package:clay_ui/clay_ui.dart';

void calls(BuildContext context) {
  final v13 = const ClayCommandPalette(commands: [], hint: 'Text');
  print(v13.hint);
  final v15 = ClayPreview(
    activeIndex: 1,
    light: ClayThemeData.clay(Brightness.light),
    dark: ClayThemeData.clay(Brightness.light),
    child: const SizedBox(),
  );
  print(v15.activeIndex);
  print(v15.light);
  print(v15.dark);
  final v16 = ClayHost(
    light: ClayThemeData.clay(Brightness.light),
    dark: ClayThemeData.clay(Brightness.light),
    child: const SizedBox(),
  );
  print(v16.light);
  print(v16.dark);
  final v17 = const ClayStepProgress(steps: ['One', 'Two'], current: 1);
  print(v17.current);
  final v18 = ClayDialogAction(
    label: 'Text',
    onPressed: () {},
    primary: true,
    destructive: true,
  );
  print(v18.primary);
  print(v18.destructive);
  final v19 = const ClayListTile(title: 'Text', destructive: true);
  print(v19.destructive);
  showClayCommandPalette(context, commands: const [], hint: 'Text');
  final v101 = ClayAppShell(
    tabs: const [],
    selectedIndex: 1,
    child: const SizedBox(),
    onSelected: (_) {},
  );
  print(v101.onSelected);
  final v102 = ClayScaffold(body: const SizedBox(), onSelected: (_) {});
  print(v102.onSelected);
  final v103 = ClayNavigationBar(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v103.onSelected);
  final v104 = ClayNavigationRail(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v104.onSelected);
  final v105 = ClaySidebar(
    destinations: const [],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v105.onSelected);
  final v106 = ClayTabBar(
    tabs: const ['One', 'Two'],
    selectedIndex: 1,
    onSelected: (_) {},
  );
  print(v106.onSelected);
  final v107 = ClayIconButton(
    onPressed: () {},
    icon: const SizedBox(),
    tooltip: 'Text',
    selected: true,
  );
  print(v107.selected);
  final v108 = ClayDisclosure(
    title: 'Text',
    child: const SizedBox(),
    onChanged: (_) {},
  );
  print(v108.onChanged);
  final v109 = const ClayBadge(count: 1, max: 1);
  print(v109.max);
  final v110 = ClayRadioGroup<String>(
    options: const ['One', 'Two'],
    labelOf: (v) => v,
    onChanged: (_) {},
    value: 'Text',
  );
  print(v110.value);
  final v111 = ClayPagination(page: 1, count: 1, onChanged: (_) {});
  print(v111.count);
  print(v111.onChanged);
  final v112 = ClayPageDots(count: 1, index: 1, onChanged: (_) {});
  print(v112.count);
  print(v112.index);
  print(v112.onChanged);
  final vPlain = const ClayIconButton.plain(
    onPressed: null,
    icon: SizedBox(),
    tooltip: 'Text',
    selected: true,
  );
  print(vPlain.selected);
  print(
    ClayTextTheme.of(
      ink: const Color(0xFF000000),
      secondaryInk: const Color(0xFF000000),
    ),
  );
  final v201 = ClayFileDrop(onChoose: () {}, label: 'Text', hint: 'Text');
  print(v201.label);
  print(v201.hint);
  // 0.7.0: ClayForm is RawForm, whose onSubmit is onSubmitted.
  print(ClayForm(onSubmit: () {}, child: const SizedBox()));
}
