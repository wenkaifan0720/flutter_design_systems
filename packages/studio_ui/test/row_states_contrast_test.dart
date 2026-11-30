// A usability floor the family keeps (contrast): an app's bare Text under
// StudioApp, with no screen round it, reads at 4.5:1 on the app's ground by
// day and by night, and after a theme change; and the words of a row
// hovered, focused under the keys and chosen (a tree's, a list's, a menu's,
// a data table's and a select's options) keep 4.5:1 on its slot, by day and
// by night, left to right and right to left. ui_core_test's contrast check
// reads the pixels behind every word; a ground it cannot see through it
// leaves alone, so every pixel the app draws must be opaque too (a
// see-through row would show the window's black). The CONTRAST lines are the
// READY's numbers.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

// Pixels the app leaves see-through (alpha under 250 of 255).
Future<int> _seeThrough(WidgetTester tester) async {
  final count = await tester.runAsync(() async {
    final image = await captureImage(tester.element(find.byType(WidgetsApp)));
    final bytes = (await image.toByteData())!;
    image.dispose();
    var n = 0;
    for (var i = 3; i < bytes.lengthInBytes; i += 4) {
      if (bytes.getUint8(i) < 250) n++;
    }
    return n;
  });
  return count!;
}

Future<void> _readable(WidgetTester tester, String what) async {
  final report = await const DesignContrastCheck(
    look: 'Studio',
  ).check(tester.element(find.byType(WidgetsApp)), runAsync: tester.runAsync);
  final clear = await _seeThrough(tester);
  // ignore: avoid_print
  print(
    'CONTRAST|$what|problems ${report.problems.length}|'
    'advisories ${report.advisories.length}|see-through px $clear',
  );
  expect(report.problems, isEmpty, reason: what);
  expect(report.advisories, isEmpty, reason: what);
  expect(clear, 0, reason: '$what: every pixel opaque');
}

Widget _app(
  Brightness b,
  Widget home, {
  StudioThemeData? theme,
  bool rtl = false,
}) => StudioApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  darkTheme: theme,
  brightness: b,
  locale: rtl ? const Locale('ar') : null,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  home: home,
);

Future<void> _show(
  WidgetTester tester,
  Brightness b,
  Widget part, {
  bool rtl = false,
}) async {
  tester.view.physicalSize = const Size(900, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      b,
      rtl: rtl,
      StudioScreen(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: 420, child: part),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The pointer rests over [label]'s row.
Future<TestGesture> _hover(WidgetTester tester, Finder label) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(label));
  await tester.pumpAndSettle();
  return mouse;
}

// Keys move focus until a row holding [label] has it (Tab, then the arrows).
Future<void> _focus(WidgetTester tester, String label) async {
  bool there() {
    final node = FocusManager.instance.primaryFocus;
    final at = node?.context;
    if (at == null) return false;
    return find
        .descendant(
          of: find.byElementPredicate((e) => e == at),
          matching: find.text(label),
        )
        .evaluate()
        .isNotEmpty;
  }

  for (final key in [
    ...List.filled(6, LogicalKeyboardKey.tab),
    ...List.filled(6, LogicalKeyboardKey.arrowDown),
  ]) {
    if (there()) break;
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
  expect(there(), isTrue, reason: 'the keys reach $label');
}

void main() {
  setUpAll(studioLoadFonts);

  testWidgets('the opacity check sees an app that paints no ground', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => const Center(
          child: Text('Room tone', textDirection: TextDirection.ltr),
        ),
      ),
    );
    final clear = await _seeThrough(tester);
    // ignore: avoid_print
    print('CONTRAST|control: WidgetsApp with no ground|see-through px $clear');
    expect(clear, greaterThan(0));
  });

  for (final b in Brightness.values) {
    final other = b == Brightness.light ? Brightness.dark : Brightness.light;
    testWidgets(
      'a bare Text under StudioApp reads on its ground by ${b.name}',
      (tester) async {
        const words = Text('Room tone, 4 takes');
        await tester.pumpWidget(_app(b, words));
        await tester.pumpAndSettle();
        await _readable(tester, 'bare Text by ${b.name}');
        // The platform turns the other way: the words ease with the theme.
        await tester.pumpWidget(_app(other, words));
        await tester.pumpAndSettle();
        await _readable(tester, 'bare Text by ${b.name}, then ${other.name}');
        // The app's own finish.
        await tester.pumpWidget(
          _app(
            b,
            words,
            theme: StudioThemeData.from(
              indicator: const Color(0xFF2CD4C0),
              finish: const Color(0xFF7FA8AC),
              brightness: b,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _readable(tester, 'bare Text by ${b.name}, an app\'s own finish');
      },
    );

    for (final rtl in [false, true]) {
      final dir = rtl ? 'rtl' : 'ltr';
      testWidgets(
        'tree rows hovered, focused and chosen read by ${b.name} $dir',
        (tester) async {
          final tree = StudioTreeController<String>(
            roots: const ['src', 'docs', 'assets'],
            childrenOf: (x) => x == 'src' ? const ['lib', 'test'] : const [],
            expanded: const ['src'],
          );
          addTearDown(tree.dispose);
          await _show(
            tester,
            b,
            rtl: rtl,
            StudioTree<String>(
              controller: tree,
              labelOf: (x) => x,
              semanticLabel: 'Files',
            ),
          );
          tree.select('lib');
          await tester.pumpAndSettle();
          await _hover(tester, find.text('docs'));
          await _focus(tester, 'lib');
          await _readable(
            tester,
            'tree by ${b.name} $dir: lib chosen+focused, docs hovered',
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await _readable(tester, 'tree by ${b.name} $dir: test focused');
        },
      );

      testWidgets(
        'list rows hovered, focused and chosen read by ${b.name} $dir',
        (tester) async {
          await _show(
            tester,
            b,
            rtl: rtl,
            StudioListGroup(
              children: [
                StudioListTile(title: 'Pilot', selected: true, onTap: () {}),
                StudioListTile(title: 'Field notes', onTap: () {}),
                StudioListTile(title: 'Room tone', onTap: () {}),
              ],
            ),
          );
          await _hover(tester, find.text('Room tone'));
          await _focus(tester, 'Field notes');
          await _readable(
            tester,
            'list by ${b.name} $dir: Pilot chosen, Field notes focused, Room tone hovered',
          );
        },
      );

      testWidgets('menu rows hovered and focused read by ${b.name} $dir', (
        tester,
      ) async {
        await _show(
          tester,
          b,
          rtl: rtl,
          StudioMenu(
            items: [
              for (final name in ['Rename', 'Duplicate', 'Export', 'Delete'])
                StudioMenuItem(label: name, onPressed: () {}),
            ],
            builder: (context, toggle, open) =>
                StudioButton('More', onPressed: toggle),
          ),
        );
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await _hover(tester, find.text('Export'));
        await _focus(tester, 'Duplicate');
        await _readable(
          tester,
          'menu by ${b.name} $dir: Duplicate focused, Export hovered',
        );
      });

      testWidgets(
        'table rows hovered, focused and chosen read by ${b.name} $dir',
        (tester) async {
          final table = StudioTableController<String>(
            rows: const ['Pilot', 'Field notes', 'Room tone'],
            rowKey: (r) => r,
            columns: const [
              StudioDataColumn<String>(id: 'title', label: 'Episode'),
            ],
          );
          addTearDown(table.dispose);
          await _show(
            tester,
            b,
            rtl: rtl,
            StudioDataTable<String>(controller: table, cell: (r, _) => r),
          );
          table.toggle('Pilot');
          await tester.pumpAndSettle();
          await _hover(tester, find.text('Room tone'));
          await _focus(tester, 'Field notes');
          await _readable(
            tester,
            'table by ${b.name} $dir: Pilot chosen, Field notes focused, Room tone hovered',
          );
        },
      );

      testWidgets(
        'select options hovered, focused and chosen read by ${b.name} $dir',
        (tester) async {
          await _show(
            tester,
            b,
            rtl: rtl,
            StudioSelect<int>(
              labelText: 'Channels',
              value: 1,
              items: const [
                StudioSelectItem(value: 0, label: 'Mono'),
                StudioSelectItem(value: 1, label: 'Stereo'),
                StudioSelectItem(value: 2, label: 'Surround'),
                StudioSelectItem(value: 3, label: 'Ambisonic'),
              ],
              onChanged: (_) {},
            ),
          );
          await tester.tap(find.text('Stereo'));
          await tester.pumpAndSettle();
          await _hover(tester, find.text('Ambisonic'));
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await _readable(
            tester,
            'select by ${b.name} $dir: Stereo chosen, the next focused, Ambisonic hovered',
          );
        },
      );

      testWidgets('segments hovered, focused and chosen read by ${b.name} $dir', (
        tester,
      ) async {
        await _show(
          tester,
          b,
          rtl: rtl,
          StudioSegmentedButton<int>(
            segments: const [
              StudioSegment(value: 0, label: 'Day'),
              StudioSegment(value: 1, label: 'Week'),
              StudioSegment(value: 2, label: 'Month'),
              StudioSegment(value: 3, label: 'Year'),
            ],
            value: 1,
            onChanged: (_) {},
          ),
        );
        await _hover(tester, find.text('Year'));
        await _focus(tester, 'Month');
        await _readable(
          tester,
          'segments by ${b.name} $dir: Week chosen, Month focused, Year hovered',
        );
      });
    }
  }
}
