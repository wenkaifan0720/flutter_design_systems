// What the audit of 5.0.1 found faint or missing under the pointer: the even tint on a button, a chip, a tab and the
// rest, and nothing on a menu bar's name or a tree's row. The tint stays even: no screen behind words in any state.
import 'dart:ui' show Tristate;

import 'package:comic_ui/comic_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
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

    for (final (name, button) in [
      ('a button', ComicButton(onPressed: () {}, child: const Text('Save'))),
      (
        'a filled button',
        ComicButton.filled(onPressed: () {}, child: const Text('Save')),
      ),
    ]) {
      testWidgets('the pointer and a press leave one plain ground behind '
          "$name's words ($by)", (tester) async {
        await _show(tester, button, brightness: brightness);
        // The face just before the word, clear of the outline and the
        // letters, wherever a press moves them: a screen or any pattern
        // there is more than one colour.
        Future<Set<int>> ground() async {
          final face = tester.getRect(find.byType(ComicButton));
          final word = tester.getRect(_words('save'));
          final shot = await paintOf(
            tester,
            find.byType(ComicButton),
            around: 0,
          );
          final at = Rect.fromLTRB(
            word.left - 10,
            word.center.dy - 6,
            word.left - 2,
            word.center.dy + 6,
          ).shift(-Offset(face.left.floorToDouble(), face.top.floorToDouble()));
          final colours = <int>{};
          for (var y = at.top.ceil(); y < at.bottom.floor(); y++) {
            for (var x = at.left.ceil(); x < at.right.floor(); x++) {
              final i = (y * shot.width + x) * 4;
              colours.add(
                shot.rgba[i] << 16 | shot.rgba[i + 1] << 8 | shot.rgba[i + 2],
              );
            }
          }
          return colours;
        }

        final rest = await ground();
        expect(rest, hasLength(1));
        final pointer = await mouse(tester);
        final center = tester.getCenter(find.byType(ComicButton));
        await pointer.moveTo(center);
        await tester.pumpAndSettle();
        final under = await ground();
        expect(under, hasLength(1), reason: 'under the pointer');
        expect(under, isNot(rest));
        await pointer.down(center);
        await tester.pumpAndSettle();
        final held = await ground();
        expect(held, hasLength(1), reason: 'held');
        expect(held, isNot(under));
        await pointer.up();
      });
    }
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
  testWidgets('a slider says it takes the focus, and takes it from its node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _show(
      tester,
      ComicSlider(value: .4, onChanged: (_) {}, label: 'Volume'),
    );
    // The slider's node stands inside the slider, under its words.
    final slider = find.descendant(
      of: find.byType(ComicSlider),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && (widget.properties.slider ?? false),
      ),
    );
    final node = tester.getSemantics(slider);
    // The node as a screen reader and the browser get it: merged.
    final said = node.getSemanticsData();
    expect(said.flagsCollection.isFocused, Tristate.isFalse);
    expect(said.hasAction(SemanticsAction.focus), isTrue);
    // What the browser's Tab on the node's element sends.
    tester.platformDispatcher.onSemanticsActionEvent!(
      SemanticsActionEvent(
        type: SemanticsAction.focus,
        nodeId: node.id,
        viewId: tester.view.viewId,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(slider).getSemanticsData().flagsCollection.isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });
  testWidgets(
    "the first option the keys reach pops, after a pointer's press on a page since left",
    (tester) async {
      await _show(
        tester,
        ComicRadioGroup<String>(
          labelText: 'Delivery',
          options: const [
            ComicRadio('pickup', 'Pickup'),
            ComicRadio('courier', 'Courier'),
          ],
          groupValue: 'pickup',
          onChanged: (_) {},
        ),
      );
      // As a browser decides: the last input says whether the focus shows.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      // A part of a page since left heard a pointer's press as the last input.
      final other = RawFocusShown((_) {});
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      await tester.pump();
      other.dispose();
      final part = find.byType(ComicRadioGroup<String>);
      final rest = await paintOf(tester, part);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, part)).since(rest);
      expect(keyed.missing, isFalse, reason: '$keyed');
    },
  );

  testWidgets(
    "a slider the keys reach first pops, after a pointer's press on a page since left",
    (tester) async {
      await _show(
        tester,
        ComicSlider(value: .4, onChanged: (_) {}, label: 'Volume'),
      );
      // As a browser decides: the last input says whether the focus shows.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      // A part of a page since left heard a pointer's press as the last input.
      final other = RawFocusShown((_) {});
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      await tester.pump();
      other.dispose();
      final part = find.byType(ComicSlider);
      final rest = await paintOf(tester, part);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, part)).since(rest);
      expect(keyed.missing, isFalse, reason: '$keyed');
    },
  );
  group('a field takes the even tint under the pointer', () {
    final fields = <String, (Widget Function(), Finder Function())>{
      'a text field': (
        () => const SizedBox(
          width: 280,
          child: ComicTextField(hintText: 'Draft title'),
        ),
        () => find.byType(ComicTextField),
      ),
      'a search field': (
        () => const SizedBox(
          width: 280,
          child: ComicSearchField(hintText: 'Find a title'),
        ),
        () => find.byType(ComicSearchField),
      ),
      'a field with add-ons': (
        () => const SizedBox(
          width: 280,
          child: ComicInputGroup(
            hintText: 'Parcel weight',
            trailing: [Text('kg')],
          ),
        ),
        () => find.byType(ComicInputGroup),
      ),
      "a code's boxes": (
        () => const SizedBox(
          width: 240,
          child: ComicInputOtp(length: 4, labelText: 'Code'),
        ),
        () => find.byType(ComicInputOtp),
      ),
      "a command palette's field": (
        () => SizedBox(
          width: 320,
          child: ComicCommand(
            commands: [RawCommand(label: 'New issue', onPressed: () {})],
          ),
        ),
        () => find.byType(EditableText),
      ),
    };
    for (final brightness in Brightness.values) {
      for (final MapEntry(key: name, value: (build, at)) in fields.entries) {
        testWidgets('$name (${brightness.name})', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final under = await _under(tester, at(), around: 0);
          expect(under.missing, isFalse, reason: '$under');
        });
      }
    }

    testWidgets('a field that is off stays as it is', (tester) async {
      await _show(
        tester,
        const SizedBox(
          width: 280,
          child: ComicTextField(hintText: 'Draft title', enabled: false),
        ),
      );
      final under = await _under(tester, find.byType(ComicTextField));
      expect(under.most, 0, reason: '$under');
    });

    testWidgets('a field the keys hold pops, and takes no tint as well', (
      tester,
    ) async {
      await _show(
        tester,
        const SizedBox(
          width: 280,
          child: ComicTextField(hintText: 'Draft title'),
        ),
      );
      final field = find.byType(ComicTextField);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = await paintOf(tester, field, around: 10);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(field));
      await tester.pumpAndSettle();
      final both = (await paintOf(tester, field, around: 10)).since(keyed);
      // The caret may have blinked; the frame and its paper have not moved.
      expect(both.over8, lessThan(60), reason: '$both');
    });
  });
}
