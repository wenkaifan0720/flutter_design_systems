// Each signature option drawn on a few parts (a window's title bar on the desk, two buttons, a field, a scroll area
// and the busy mark), by day and by night: the options sheet. `flutter test --update-goldens --tags goldens
// test/options_test.dart` records them; untagged, each option builds without an exception.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart'
    show RetroDesktopColumn;

import 'support.dart';
import 'support/plain_page.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String group,
  String name,
  RetroDesktopThemeData Function(RetroDesktopThemeData base) apply,
});

final List<_Option> _options = [
  (group: 'appearance', name: 'platinum', apply: (t) => t),
  (
    group: 'appearance',
    name: 'chisel',
    apply: (t) => t.copyWith(appearance: RetroDesktopAppearance.chisel),
  ),
  for (final (name, pattern) in [
    ('dither', RetroDesktopPattern.dither),
    ('solid', const RetroDesktopPattern.solid()),
    ('checker', RetroDesktopPattern.checker),
    ('bricks', RetroDesktopPattern.bricks),
    ('weave', RetroDesktopPattern.weave),
    (
      'bitmap',
      const RetroDesktopPattern.bitmap([
        '1100',
        '1100',
        '0011',
        '0011',
      ], cell: 2),
    ),
  ])
    (group: 'desktop', name: name, apply: (t) => t.copyWith(desktop: pattern)),
  for (final finish in RetroDesktopTitleFinish.values)
    (
      group: 'title bar',
      name: finish.name,
      apply: (t) => t.copyWith(titleBar: t.titleBar.copyWith(finish: finish)),
    ),
  (
    group: 'title bar',
    name: 'title at start, buttons',
    apply: (t) => t.copyWith(
      titleBar: const RetroDesktopTitleBar(
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
    ),
  ),
  (
    group: 'bevel',
    name: 'flat 0',
    apply: (t) => t.copyWith(bevel: const RetroDesktopBevel(depth: 0)),
  ),
  (
    group: 'bevel',
    name: 'soft 1',
    apply: (t) => t.copyWith(bevel: RetroDesktopBevel.soft),
  ),
  (
    group: 'bevel',
    name: 'hard 2',
    apply: (t) =>
        t.copyWith(bevel: const RetroDesktopBevel(depth: 2, hard: true)),
  ),
  (
    group: 'bevel',
    name: 'soft 3',
    apply: (t) => t.copyWith(bevel: const RetroDesktopBevel(depth: 3)),
  ),
  for (final busy in RetroDesktopBusyMark.values)
    (group: 'busy', name: busy.name, apply: (t) => t.copyWith(busy: busy)),
  for (final arrows in RetroDesktopScrollArrows.values)
    (
      group: 'scroll arrows',
      name: arrows.name,
      apply: (t) => t.copyWith(scrollArrows: arrows),
    ),
];

class _Scene extends StatefulWidget {
  const _Scene({this.desk = false});

  /// A small window over a large desk, so a desk pattern reads.
  final bool desk;
  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.desk
      ? const RetroDesktopDesk(
          child: Center(
            child: SizedBox(
              width: 210,
              height: 120,
              child: RetroDesktopWindowScope(
                active: true,
                compact: false,
                child: RetroDesktopWindow(
                  title: Text('Desk'),
                  child: Text('The pattern around me'),
                ),
              ),
            ),
          ),
        )
      : RetroDesktopDesk(
          child: Padding(
            padding: const EdgeInsets.all(16),
            // The front window: its title bar draws in the finish the option sets.
            child: RetroDesktopWindowScope(
              active: true,
              compact: false,
              child: RetroDesktopWindow(
                title: const Text('Options'),
                child: RetroDesktopColumn(
                  gap: 10,
                  children: [
                    Row(
                      children: [
                        RetroDesktopButton(
                          const Text('Save'),
                          isDefaultAction: true,
                          onPressed: () {},
                        ),
                        const SizedBox(width: 8),
                        RetroDesktopButton(
                          const Text('Cancel'),
                          onPressed: () {},
                        ),
                        const Spacer(),
                        const RetroDesktopCircularProgressIndicator(size: 24),
                      ],
                    ),
                    const RetroDesktopTextField(
                      labelText: 'Name',
                      hintText: 'File name',
                    ),
                    SizedBox(
                      height: 96,
                      child: RetroDesktopScrollArea(
                        controller: _scroll,
                        child: ListView(
                          controller: _scroll,
                          children: [
                            for (var i = 1; i <= 12; i++) Text('Row $i'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
}

Widget _app(RetroDesktopThemeData theme, {bool desk = false}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: retroDesktopPages,
  debugShowCheckedModeBanner: false,
  builder: (context, child) =>
      RetroDesktopTheme(data: theme.atWidth(1024), child: child!),
  home: plainPage(_Scene(desk: desk)),
);

String _slug(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

void main() {
  setUpAll(() async {
    await loadRetroDesktopFonts();
  });

  for (final o in _options) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      final theme = o.apply(RetroDesktopThemeData.classic(b));
      testWidgets('${o.group}: ${o.name} by $mode builds', (tester) async {
        tester.view.physicalSize = const Size(420, 330);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(theme, desk: o.group == 'desktop'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });
      testWidgets('${o.group}: ${o.name} by $mode matches its golden', (
        tester,
      ) async {
        if (!_recorded) return;
        // Shot at 2x, as an app on a high-density screen shows it.
        tester.view.physicalSize = const Size(420, 330) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(theme, desk: o.group == 'desktop'));
        await tester.pump(const Duration(milliseconds: 300));
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile(
            'goldens/options/${_slug(o.group)}/${_slug(o.name)}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }
}
