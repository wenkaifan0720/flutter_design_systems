// One app's style on every part, through the theme alone: choices 28 square,
// one-line controls 40 high, every outline 12 round with a 2 px line. By day
// and by night at 2x, beside the same parts in Terminal's own drawing: the
// "same app style on every part" strip of the options sheet. Fills nested in
// a frame (the pane's rows, the well, the chosen end of the toggle group)
// keep one centre with it: the frame's corners less the inset.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'support/plain_page.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const OutlinedBorder _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

/// [base] with the app's style on every part, set once in its theme.
TermThemeData appStyled(TermThemeData base) {
  final side = BorderSide(color: base.accent, width: 2);
  TermStyle sized(Size size) =>
      TermStyle.from(fixedSize: size, shape: _round, side: side);
  final choice = sized(const Size(28, 28));
  final control = sized(const Size.fromHeight(40));
  final square = sized(const Size(40, 40));
  final outlined = TermStyle.from(shape: _round, side: side);
  final tall = TermStyle.from(
    minimumSize: const Size(0, 40),
    shape: _round,
    side: side,
  );
  return base.copyWith(
    components: TermComponentThemes(
      checkbox: choice,
      radio: choice,
      switchTheme: sized(const Size(52, 28)),
      button: control,
      filledButton: control,
      iconButton: square,
      splitButton: control,
      toggleGroup: control,
      link: control,
      chip: control,
      tag: sized(const Size.fromHeight(28)),
      badge: outlined,
      textField: tall,
      select: tall,
      otpField: square,
      tabBar: control,
      navigationBar: control,
      pagination: square,
      breadcrumb: control,
      slider: outlined,
      avatar: square,
      pane: outlined,
      listTile: tall,
      dialog: outlined,
      banner: outlined,
      tooltip: outlined,
      menu: outlined,
    ),
  );
}

Widget _row(String name, List<Widget> parts) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(width: 96, child: Text(name)),
      for (final p in parts) ...[p, const SizedBox(width: 18)],
    ],
  ),
);

class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row('choices', [
          TermCheckbox(
            value: true,
            onChanged: (_) {},
            label: const Text('dry run'),
          ),
          TermCheckbox(
            value: false,
            onChanged: (_) {},
            label: const Text('verbose'),
          ),
          TermRadio<int>(
            value: 0,
            groupValue: 0,
            onChanged: (_) {},
            label: const Text('staging'),
          ),
          TermRadio<int>(
            value: 1,
            groupValue: 0,
            onChanged: (_) {},
            label: const Text('production'),
          ),
          TermSwitch(
            value: true,
            onChanged: (_) {},
            label: const Text('watch'),
          ),
          TermSwitch(
            value: false,
            onChanged: (_) {},
            label: const Text('notify'),
          ),
        ]),
        _row('buttons', [
          TermButton(label: const Text('cancel'), onPressed: () {}),
          TermButton.filled(label: const Text('deploy'), onPressed: () {}),
          TermIconButton(
            glyph: const Text('+'),
            semanticLabel: 'add',
            onPressed: () {},
          ),
          TermSplitButton(
            label: const Text('rerun'),
            onPressed: () {},
            actions: [RawSplitAction(label: 'rerun failed', onPressed: () {})],
          ),
          TermLink(label: const Text('open logs'), onPressed: () {}),
        ]),
        _row('chips', [
          TermChip(
            label: const Text('failed'),
            selected: true,
            onSelected: (_) {},
          ),
          TermChip(
            label: const Text('passed'),
            selected: false,
            onSelected: (_) {},
          ),
          const TermTag(label: Text('live')),
          const TermBadge(count: 3),
          TermToggleGroup<String>(
            options: const ['day', 'week', 'month'],
            selected: const {'day'},
            onSelectionChanged: (_) {},
            labelOf: (v) => v,
          ),
        ]),
        _row('way', [
          SizedBox(
            width: 260,
            child: TermTabBar(
              tabs: const [Text('steps'), Text('log'), Text('env')],
              selectedIndex: 0,
              onTap: (_) {},
            ),
          ),
          TermPagination(page: 2, pageCount: 5, onChanged: (_) {}),
          TermBreadcrumb(
            crumbs: [
              (label: '~', onPressed: () {}),
              (label: 'runs', onPressed: null),
            ],
          ),
        ]),
        _row('fields', [
          const SizedBox(
            width: 240,
            child: TermTextField(labelText: 'branch', hintText: 'main'),
          ),
          SizedBox(
            width: 240,
            child: TermSelect<String>(
              labelText: 'env',
              value: 'staging',
              items: const [
                TermSelectItem(value: 'staging', label: 'staging'),
                TermSelectItem(value: 'production', label: 'production'),
              ],
              onChanged: (_) {},
            ),
          ),
          SizedBox(
            width: 220,
            child: TermSlider(
              value: 0.6,
              onChanged: (_) {},
              semanticLabel: 'level',
            ),
          ),
          const TermAvatar(name: 'Mira Chen'),
        ]),
        _row('surfaces', [
          SizedBox(
            width: 300,
            child: TermPane(
              title: const Text('runs'),
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TermListTile(
                    title: const Text('#1482 main'),
                    selected: true,
                    onTap: () {},
                  ),
                  TermListTile(
                    title: const Text('#1481 release'),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            width: 180,
            child: TermPane(
              title: Text('env'),
              padding: EdgeInsets.zero,
              child: TermPane(child: Text('staging')),
            ),
          ),
          const SizedBox(
            width: 300,
            child: TermBanner(message: Text('disk almost full')),
          ),
          SizedBox(
            width: 280,
            child: TermNavigationBar(
              destinations: const [
                TermNavigationDestination(label: Text('runs')),
                TermNavigationDestination(label: Text('logs')),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ]),
      ],
    ),
  );
}

Widget _app(
  TermThemeData theme, {
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: TermTheme(
      data: theme,
      child: ColoredBox(
        color: theme.background,
        child: const Align(
          alignment: AlignmentDirectional.topStart,
          child: _Parts(),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFaces);

  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    final base = b == Brightness.light
        ? TermThemeData.light()
        : TermThemeData.dark();
    for (final (name, theme, direction) in [
      ('plain', base, TextDirection.ltr),
      ('app', appStyled(base), TextDirection.ltr),
      // Right to left: framed groups' fills keep to the outer corners.
      ('app_rtl', appStyled(base), TextDirection.rtl),
    ]) {
      testWidgets('every part, $name, by $mode', (tester) async {
        tester.view.physicalSize = const Size(1440, 620) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(theme, direction: direction));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile(
            'goldens/options/slots/every_part_${name}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }
}
