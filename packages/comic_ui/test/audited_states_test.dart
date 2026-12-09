// What the audit of 5.0.1 found faint or missing under the pointer: the even tint on a button, a chip, a tab and the
// rest, and nothing on a menu bar's name or a tree's row.
import 'package:comic_ui/comic_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
  // A desktop, where a pointer's highlights show from the first frame.
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      ComicApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(40), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws under a resting pointer that it did not draw before.
Future<PaintChange> _under(
  WidgetTester tester,
  Finder part, {
  double around = 10,
}) async {
  final rest = await paintOf(tester, part, around: around);
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part, around: around);
  return under.since(rest);
}

/// Comic letters in capitals: the words as written, whatever their case.
Finder _words(String words) =>
    find.textContaining(RegExp(words, caseSensitive: false));

Widget _tree() => const _Tree();

class _Tree extends StatefulWidget {
  const _Tree();

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  final _folders = RawTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) =>
        folder == 'Files' ? const ['Notes', 'Maps'] : const [],
  );

  @override
  void dispose() {
    _folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    child: ComicTreeView<String>(
      semanticLabel: 'Folders',
      controller: _folders,
      labelOf: (folder) => folder,
    ),
  );
}

/// The parts whose pointer read faint or missing, each with where it rests.
final _parts = <String, (Widget Function(), Finder Function())>{
  'a filled button': (
    () => ComicButton.filled(onPressed: () {}, child: const Text('Save')),
    () => find.byType(ComicButton),
  ),
  'a button': (
    () => ComicButton(onPressed: () {}, child: const Text('Reset')),
    () => find.byType(ComicButton),
  ),
  'a chip': (
    () => ComicChip.filter(
      const Text('Saved'),
      selected: false,
      onSelected: (_) {},
    ),
    () => find.byType(ComicChip),
  ),
  'a chosen chip': (
    () => ComicChip.filter(
      const Text('Saved'),
      selected: true,
      onSelected: (_) {},
    ),
    () => find.byType(ComicChip),
  ),
  'an icon button': (
    () => ComicIconButton(
      const Icon(ComicGlyphs.plus),
      semanticLabel: 'Add a day',
      onPressed: () {},
    ),
    () => find.byType(ComicIconButton),
  ),
  'a tab': (
    () => SizedBox(
      width: 320,
      child: ComicTabBar(
        tabs: const ['Overview', 'Activity'],
        selectedIndex: 0,
        onTap: (_) {},
      ),
    ),
    () => _words('activity'),
  ),
  'a checkbox': (
    () => ComicCheckbox(
      semanticLabel: 'Email receipt',
      value: false,
      onChanged: (_) {},
    ),
    () => find.byType(ComicCheckbox),
  ),
  'a switch': (
    () => ComicSwitch(
      semanticLabel: 'Reminders',
      value: false,
      onChanged: (_) {},
    ),
    () => find.byType(ComicSwitch),
  ),
  "a menu bar's name": (
    () => SizedBox(
      width: 360,
      child: ComicMenuBar(
        menus: [
          RawMenuEntry(
            label: 'Edit',
            children: [RawMenuEntry(label: 'Mark reviewed', onPressed: () {})],
          ),
        ],
      ),
    ),
    () => _words('edit'),
  ),
  "a tree's row": (_tree, () => _words('files')),
};

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final MapEntry(key: name, value: (build, find)) in _parts.entries) {
      testWidgets('the pointer shows on $name ($by)', (tester) async {
        await _show(tester, build(), brightness: brightness);
        final under = await _under(tester, find());
        expect(under.drawn, isTrue, reason: '$under');
      });
    }

    testWidgets("the pointer's screen keeps off a filled button's letters "
        '($by)', (tester) async {
      await _show(
        tester,
        ComicButton.filled(onPressed: () {}, child: const Text('Save')),
        brightness: brightness,
      );
      // The test's letters are solid blocks of their ink, the fill between
      // them: a dot on a letter is a pixel of that ink that changed.
      final letters = await paintOf(tester, _words('save'), around: -3);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(find.byType(ComicButton)));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, _words('save'), around: -3);
      final ink = letters.rgba.sublist(0, 3);
      var inked = 0, marked = 0, screened = 0;
      for (var i = 0; i < letters.rgba.length; i += 4) {
        var moved = 0;
        var isInk = true;
        for (var k = 0; k < 3; k++) {
          isInk = isInk && letters.rgba[i + k] == ink[k];
          final d = (under.rgba[i + k] - letters.rgba[i + k]).abs();
          if (d > moved) moved = d;
        }
        if (isInk) {
          inked++;
          if (moved > 8) marked++;
        } else if (moved > 24) {
          screened++;
        }
      }
      expect(inked, greaterThan(200));
      expect(marked, 0);
      // The screen does print between them.
      expect(screened, greaterThan(0));
    });
  }

  testWidgets("the pointer shows on a tree's row read from the right", (
    tester,
  ) async {
    await _show(tester, _tree(), direction: TextDirection.rtl);
    final under = await _under(tester, _words('files'));
    expect(under.drawn, isTrue, reason: '$under');
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          ComicReorderableListView<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            shrinkWrap: true,
            itemBuilder: (context, stop) => Text(stop),
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(ComicReorderableListView<String>);
        final rest = await paintOf(tester, list);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, list)).since(rest);
        // The grip is a small part of the list: its mark, not a share of it.
        expect(keyed.over24, greaterThan(40), reason: '$keyed');
      },
    );
  }
}
