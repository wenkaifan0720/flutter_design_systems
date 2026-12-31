// What the audit of 5.0.0 found faint or missing: a pointer and the keyboard
// on a pale key (a sliver of reflection only), the keyboard on a bar's places
// (nothing; a pointer leaves them as they are), a press on a flat part (a page,
// a toggle, a day, a dot), and the keyboard on a rating, a colour's beads and a
// row's grip.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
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
      GlossApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: Align(child: child)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws under a resting pointer, then under a press held on
/// it, that it did not draw before, and the press past the pointer.
///
/// The pointer rests on [at] when the part answers in one of its pieces;
/// the box read reaches [around] past the part.
Future<(PaintChange, PaintChange, PaintChange)> _touched(
  WidgetTester tester,
  Finder part, {
  Finder? at,
  double around = 0,
}) async {
  final where = tester.getCenter(at ?? part);
  final rest = await paintOf(tester, part, around: around);
  final pointer = await mouse(tester);
  await pointer.moveTo(where);
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part, around: around);
  await pointer.down(where);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final held = await paintOf(tester, part, around: around);
  // Away before letting go: nothing is chosen.
  await pointer.moveTo(const Offset(690, 690));
  await pointer.up();
  await tester.pumpAndSettle();
  return (under.since(rest), held.since(rest), held.since(under));
}

/// What [part] draws once Tab has been pressed [times] over.
Future<PaintChange> _keyed(
  WidgetTester tester,
  Finder part, [
  int times = 1,
]) async {
  final rest = await paintOf(tester, part, around: 0);
  await (times == 0 ? readerFocus(tester, part) : tab(tester, times));
  return (await paintOf(tester, part, around: 0)).since(rest);
}

/// The pale parts whose pointer and keyboard read as a sliver of reflection:
/// the part, the piece the pointer rests on, the box read, and the Tabs to
/// it.
final _pale = <String, (Widget Function(), Finder Function(), int)>{
  'a pearl key': (
    () => GlossButton(onPressed: () {}, child: const Text('Cancel')),
    () => find.byType(GlossButton),
    1,
  ),
  'a chip': (
    () => GlossChip(
      label: const Text('Saved'),
      selected: false,
      onSelected: (_) {},
    ),
    () => find.byType(GlossChip),
    1,
  ),
  'an icon key': (
    () => GlossIconButton(
      onPressed: () {},
      icon: const Icon(LucideIcons.plus),
      tooltip: 'Add',
    ),
    () => find.byType(GlossIconButton),
    1,
  ),
  'a plain icon': (
    () => GlossIconButton.plain(
      onPressed: () {},
      icon: const Icon(LucideIcons.plus),
      tooltip: 'Add',
    ),
    () => find.byType(GlossIconButton),
    1,
  ),
  'a checkbox': (
    () =>
        GlossCheckbox(value: false, semanticLabel: 'Email', onChanged: (_) {}),
    () => find.byType(GlossCheckbox),
    1,
  ),
  'a switch': (
    () => GlossSwitch(value: false, semanticLabel: 'Wi-Fi', onChanged: (_) {}),
    () => find.byType(GlossSwitch),
    1,
  ),
};

/// Where one picks a place, the keyboard lights it as it lights a pale key;
/// under a pointer it stays as it is. With 0 for the Tabs, as Tab goes to the
/// chosen place alone.
final _places = <String, (Widget Function(), Finder Function(), int)>{
  "a bar's place": (
    () => GlossNavigationBar(
      destinations: const [
        GlossDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
        GlossDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    () => find.byIcon(LucideIcons.search),
    0,
  ),
};

Widget _pages() =>
    GlossPagination(page: 0, pageCount: 3, onPageChanged: (_) {});

Widget _toggles() => GlossToggleGroup<String>(
  semanticLabel: 'Layout',
  toggles: const [
    GlossToggle(value: 'List', label: Text('List')),
    GlossToggle(value: 'Grid', label: Text('Grid')),
  ],
  multiSelectionEnabled: false,
  emptySelectionAllowed: false,
  selected: const {'List'},
  onSelectionChanged: (_) {},
);

Widget _month() => GlossCalendar(
  firstDate: DateTime(2026, 11),
  lastDate: DateTime(2026, 12, 31),
  currentDate: DateTime(2026, 11, 12),
  selectedDate: DateTime(2026, 11, 18),
  onDateChanged: (_) {},
);

Widget _dots() => GlossPageDots(pageCount: 3, page: 0, onPageChanged: (_) {});

Widget _rating() =>
    GlossRating(semanticLabel: 'Rate', value: 3, onChanged: (_) {});

Widget _colour() =>
    GlossColorPicker(value: const Color(0xFF7D2E6B), onChanged: (_) {});

Widget _stops() => SizedBox(
  height: 200,
  child: GlossReorderableList<String>(
    items: const ['Park', 'Market', 'Pier'],
    labelOf: (stop) => stop,
    onReorder: (_, _) {},
    itemBuilder: (context, stop) => GlossListTile(title: Text(stop)),
  ),
);

Widget _time() => GlossTimePicker(
  semanticLabel: 'Reminder',
  value: const GlossTime(hour: 9, minute: 30),
  onChanged: (_) {},
);

Widget _wheel() => GlossWheelPicker<int>(
  items: const [1, 2, 3, 4, 5],
  value: 3,
  onChanged: (_) {},
  labelOf: (v) => '$v',
  semanticLabel: 'Count',
);

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness == Brightness.light ? 'by day' : 'by night';
    group(by, () {
      for (final MapEntry(key: name, value: (build, find, _))
          in _pale.entries) {
        testWidgets('$name lights from its foot under a pointer', (
          tester,
        ) async {
          await _show(tester, build(), brightness: brightness);
          final (under, _, _) = await _touched(tester, find());
          // More than the sliver of reflection along its top: a twentieth
          // of the part.
          expect(
            under.over8,
            greaterThan(0.05 * under.pixels),
            reason: '$under',
          );
        });
      }

      for (final MapEntry(key: name, value: (build, find, _))
          in _places.entries) {
        testWidgets('$name stays as it is under a pointer', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final (under, held, _) = await _touched(tester, find(), around: 12);
          expect(under.most, 0, reason: '$under');
          expect(held.over8, greaterThan(0), reason: '$held');
        });
      }

      for (final MapEntry(key: name, value: (build, find, tabs)) in {
        ..._pale,
        ..._places,
      }.entries) {
        testWidgets('$name lights further under the keyboard', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final part = find();
          final keyed = await _keyed(tester, part, tabs);
          expect(
            keyed.over24,
            greaterThan(0.08 * keyed.pixels),
            reason: '$keyed',
          );
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          final (under, _, _) = await _touched(tester, part);
          expect(keyed.mean, greaterThan(under.mean));
        });
      }

      testWidgets('the keyboard lights a key inside its outline: no ring', (
        tester,
      ) async {
        await _show(
          tester,
          GlossButton(onPressed: () {}, child: const Text('Cancel')),
          brightness: brightness,
        );
        final key = find.byType(GlossButton);
        final inside = await paintOf(tester, key, around: 0);
        final round = await paintOf(tester, key, around: 12);
        await tab(tester);
        final lit = (await paintOf(tester, key, around: 0)).since(inside);
        final all = (await paintOf(tester, key, around: 12)).since(round);
        expect(lit.over8, greaterThan(0));
        // Past its own shadow's soft edge nothing moves.
        expect(all.over24, lit.over24);
      });

      final flat = <String, (Widget Function(), Finder Function())>{
        "a page's number": (_pages, () => find.text('2')),
        "a toggle group's item": (_toggles, () => find.text('Grid')),
        "a month's day": (_month, () => find.text('3').first),
      };
      for (final MapEntry(key: name, value: (build, find)) in flat.entries) {
        testWidgets('$name sinks while held', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final (_, _, past) = await _touched(tester, find(), around: 12);
          expect(past.over8, greaterThan(0.2 * past.pixels), reason: '$past');
        });
      }

      testWidgets("a page's dot lights jade under a pointer and the keys", (
        tester,
      ) async {
        await _show(tester, _dots(), brightness: brightness);
        final dots = find.byType(GlossPageDots);
        final second = find.bySemanticsLabel(RegExp('2 of 3'));
        final (under, held, _) = await _touched(tester, dots, at: second);
        expect(under.over24, greaterThan(30), reason: '$under');
        expect(held.over24, greaterThan(30), reason: '$held');
        final keyed = await _keyed(tester, dots, 2);
        expect(keyed.over24, greaterThan(30), reason: '$keyed');
      });

      final keys = <String, (Widget Function(), Finder Function(), int, int)>{
        "a rating's last star": (
          _rating,
          () => find.byType(GlossRating),
          1,
          50,
        ),
        "a colour's bead": (
          _colour,
          () => find.byType(GlossColorPicker),
          1,
          120,
        ),
        "a colour's hue bead": (
          _colour,
          () => find.byType(GlossColorPicker),
          2,
          120,
        ),
        "a reorderable row's grip": (
          _stops,
          () => find.byType(GlossReorderableList<String>),
          1,
          250,
        ),
        "a time's drum": (_time, () => find.byType(GlossTimePicker), 1, 400),
        "a wheel's lens": (
          _wheel,
          () => find.byType(GlossWheelPicker<int>),
          1,
          1200,
        ),
      };
      for (final MapEntry(key: name, value: (build, find, tabs, pixels))
          in keys.entries) {
        testWidgets('$name shows the keys', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final keyed = await _keyed(tester, find(), tabs);
          expect(keyed.over24, greaterThan(pixels), reason: '$keyed');
        });
      }

      testWidgets('right to left, a key lights the same', (tester) async {
        await _show(
          tester,
          GlossButton(onPressed: () {}, child: const Text('Cancel')),
          brightness: brightness,
          direction: TextDirection.rtl,
        );
        final key = find.byType(GlossButton);
        final keyed = await _keyed(tester, key);
        expect(
          keyed.over24,
          greaterThan(0.08 * keyed.pixels),
          reason: '$keyed',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final (under, _, _) = await _touched(tester, key);
        expect(under.over8, greaterThan(0.05 * under.pixels), reason: '$under');
      });
    });
  }
}
