// Every control reaches at least ui_core's touch floor, 40 by 40, to a finger on a phone, and no two controls reach over each other unless one
// holds the other. The drawings stay the look's 28 lp; the reach around them grows (`RetroDesktopReach`). Every part that takes
// a callback is enumerated from the source, so a new one fails here until it is named in the table; then every example
// page is held to the same at 390.
import 'dart:io';

import 'package:flutter/gestures.dart' show HitTestResult, TapGestureRecognizer;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/theme.dart'
    show retroDesktopDeskWidth;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'pages/account_page.dart';
import 'pages/agenda_page.dart';
import 'pages/document_page.dart';
import 'pages/home_page.dart';
import 'pages/month_page.dart';
import 'pages/readings_page.dart';
import 'pages/shelf_page.dart';
import 'pages/table_page.dart';
import 'support.dart';
import 'interactive_samples.dart';

void _tap() {}

final _parts = {
  for (final sample in retroDesktopInteractiveSamples.entries)
    sample.key: () => sample.value(_tap),
};

/// The parts a finger drives through ui_core's detectors, not a press (the rating's stars, ui_core's `RawRating`:
/// a tap or a sweep along the row; the colour picker's field and strips); and the list table, one focus stop whose rows take a finger as the
/// period's lists did.
const _byPointer = {
  'RetroDesktopMeter',
  'RetroDesktopSoundBars',
  'RetroDesktopRangeSlider',
  'RetroDesktopColorPicker',
  'RetroDesktopRating',
  'RetroDesktopResizable',
  'RetroDesktopTreeView',
  'RetroDesktopListTable',
  'RetroDesktopRulerPicker',
  'RetroDesktopDialPicker',
  'RetroDesktopHeatmap',
  'RetroDesktopScatterChart',
};

/// Public parts that take a callback, read from the library.
Set<String> _interactive() {
  final found = <String>{};
  final cls = RegExp(
    r'^class (RetroDesktop\w+)[^{]*\{(.*?)^\}',
    multiLine: true,
    dotAll: true,
  );
  final cb = RegExp(
    r'final (?:VoidCallback|ValueChanged<[^>]+>|void Function\([^)]*\))\? \w+',
  );
  for (final file in Directory(
    'lib/src/retro_desktop',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    for (final m in cls.allMatches(file.readAsStringSync())) {
      if (m[1] != 'AnimatedRetroDesktopTheme' &&
          (cb.hasMatch(m[2]!) || m[2]!.contains('EditableText('))) {
        found.add(m[1]!);
      }
    }
  }
  return found;
}

/// Every place a finger lands in the part: what takes a tap, and every text field's press (its bare editor if it has none).
/// With [off], a press with nothing wired yet counts too: an example page leaves its callbacks to the app.
/// With [gestures], so does a bare detector: the parts ui_core drives by pointer (a thumb, a handle, a wheel, a row).
List<(String, Rect)> _reaches(
  Element part, {
  bool off = false,
  bool gestures = false,
}) {
  final out = <(String, Rect)>[];
  for (final e in collectAllElementsFrom(part, skipOffstage: true)) {
    final w = e.widget;
    bool held() =>
        e.findAncestorWidgetOfExactType<RetroDesktopPressable>() != null ||
        e.findAncestorWidgetOfExactType<RawButton>() != null;
    final takes = switch (w) {
      RetroDesktopPressable(:final onPressed, :final onLongPress) =>
        off || onPressed != null || onLongPress != null,
      // ui_core's own presses: a split button's halves, a table's headers.
      RawButton(:final onPressed, :final onLongPress) =>
        e.findAncestorWidgetOfExactType<RetroDesktopPressable>() == null &&
            (off || onPressed != null || onLongPress != null),
      // A radio of a group: Flutter's RawRadio, its whole option the press.
      RawRadio(:final enabled) => off || enabled,
      // The dial tells a press from a page that scrolls by recognisers of its own.
      RawGestureDetector(gestures: final own) when gestures =>
        own.containsKey(TapGestureRecognizer) &&
            e.findAncestorWidgetOfExactType<GestureDetector>() == null &&
            !held(),
      GestureDetector() when gestures =>
        !held() &&
            (w.onTap != null ||
                w.onPanDown != null ||
                w.onPanStart != null ||
                w.onHorizontalDragStart != null ||
                w.onVerticalDragStart != null),
      // A field: its gestures take the whole box it lays out, ui_core's
      // field's own or Flutter's detector round the look's number input.
      RawTextField() || TextSelectionGestureDetector() => true,
      EditableText() =>
        e.findAncestorWidgetOfExactType<RawTextField>() == null &&
            e.findAncestorWidgetOfExactType<TextSelectionGestureDetector>() ==
                null,
      _ => false,
    };
    if (!takes) continue;
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    out.add((
      '${w.runtimeType} ${e.toStringShort()}'.split('(').first,
      _felt(box, rect),
    ));
  }
  return out;
}

/// Where taps reach [box], drawn at [rect]: past the sides of one narrower than the
/// floor, a word in a line, as far as a tap there still lands on it.
Rect _felt(RenderBox box, Rect rect) {
  final floor = RawTapTargets.fallback.touch.width;
  if (rect.width >= floor) return rect;
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  bool lands(double x) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      Offset(x, rect.center.dy),
      view.viewId,
    );
    return result.path.any((entry) => identical(entry.target, box));
  }

  var (left, right) = (rect.left, rect.right);
  for (final step in const [1.0, .1, .01]) {
    while (right - left < floor && lands(left - step)) {
      left -= step;
    }
    while (right - left < floor && lands(right + step)) {
      right += step;
    }
  }
  return Rect.fromLTRB(left, rect.top, right, rect.bottom);
}

bool _inside(Rect a, Rect b) =>
    a.left >= b.left - .5 &&
    a.top >= b.top - .5 &&
    a.right <= b.right + .5 &&
    a.bottom <= b.bottom + .5;

List<String> _problems(List<(String, Rect)> reaches) {
  final problems = <String>[];
  for (final (what, r) in reaches) {
    final floor = RawTapTargets.fallback.touch;
    if (r.width < floor.width - .01 || r.height < floor.height - .01) {
      problems.add(
        '$what at ${r.topLeft} reaches ${r.width.toStringAsFixed(1)} by ${r.height.toStringAsFixed(1)}',
      );
    }
  }
  for (var i = 0; i < reaches.length; i++) {
    for (var j = i + 1; j < reaches.length; j++) {
      final (a, ra) = reaches[i];
      final (b, rb) = reaches[j];
      if (_inside(ra, rb) || _inside(rb, ra)) continue;
      final o = ra.intersect(rb);
      if (o.width > .5 && o.height > .5) {
        problems.add(
          '$a at ${ra.topLeft} and $b at ${rb.topLeft} overlap by ${o.size}',
        );
      }
    }
  }
  return problems;
}

const _nav = [
  RetroDesktopNavItem(
    label: 'Today',
    short: 'Today',
    icon: Icon(LucideIcons.house),
    onPressed: _tap,
  ),
  RetroDesktopNavItem(
    label: 'Places',
    short: 'Places',
    icon: Icon(LucideIcons.compass),
    onPressed: _tap,
  ),
  RetroDesktopNavItem(
    label: 'You',
    short: 'You',
    icon: Icon(LucideIcons.user),
    onPressed: _tap,
  ),
];

/// The example pages, wired as an app wires them.
final _pages = <String, Widget Function()>{
  'home': () => const HomePage(onOpen: _tap),
  'agenda': () => const AgendaPage(onOpen: _tap),
  'document': () => const DocumentPage(onOpen: _tap),
  'readings': () => const ReadingsPage(onOpen: _tap),
  'shelf': () => const ShelfPage(onOpen: _tap),
  'table': () => const TablePage(),
  'account': () => const AccountPage(onSave: _tap),
  'month': () => const MonthPage(onOpen: _tap),
};

void main() {
  setUpAll(loadRetroDesktopFonts);

  test('every part that takes a callback is named in the table', () {
    // RetroDesktopInput is a code generator's glue, not the package's: it builds a RetroDesktopTextField, named here.
    // RetroDesktopMonthName stands over a calendar and is pressed in its sample.
    final found = _interactive()
      ..remove('RetroDesktopInput')
      ..remove('RetroDesktopMonthName');
    // A sample may show one class another way ('RetroDesktopButton (wide)', 'RetroDesktopButton.text'): its class
    // is the name before the first space or dot.
    final named = {
      for (final key in _parts.keys) key.split(' ').first.split('.').first,
    };
    expect(
      found.difference(named),
      isEmpty,
      reason: 'a new control: add it to the table',
    );
    expect(
      named.difference(found),
      isEmpty,
      reason: 'gone from the library: take it out',
    );
  });

  for (final (i, MapEntry(key: name, value: build)) in _parts.entries.indexed) {
    for (final dark in const [false, true]) {
      // Every day each part once, by day and by night in turn; the other in the sweep.
      testWidgets(
        '$name reaches the touch floor at 390 ${dark ? 'dark' : 'light'}',
        tags: sweepUnless(dark == i.isOdd),
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          const key = ValueKey('part');
          await tester.pumpWidget(
            retroDesktopApp(
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [KeyedSubtree(key: key, child: build())],
                  ),
                ),
              ),
              dark: dark,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          final reaches = _reaches(
            find.byKey(key).evaluate().single,
            gestures: _byPointer.contains(name),
          );
          expect(reaches, isNotEmpty, reason: 'nothing in $name takes a tap');
          expect(_problems(reaches), isEmpty);
        },
      );
    }
  }

  // On this touch host, a close action keeps the touch floor's target at either
  // layout width. A display-only title bar fits the larger chrome type in 30px.
  for (final (width, closes, bar) in const [
    (390.0, true, 40.0),
    (390.0, false, 30.0),
    (1440.0, true, 40.0),
    (1440.0, false, 30.0),
  ]) {
    testWidgets(
      'a window ${closes ? 'that closes' : 'that does not close'} at $width: its bar is $bar tall',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var closed = 0;
        await tester.pumpWidget(
          retroDesktopApp(
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: RetroDesktopWindow(
                  title: const Text('A window'),
                  onClose: closes ? () => closed++ : null,
                  child: const Text('Inside'),
                ),
              ),
            ),
            width: width,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final bars = find.descendant(
          of: find.byType(RetroDesktopWindow),
          matching: find.byType(CustomMultiChildLayout),
        );
        expect(tester.getSize(bars.first).height, bar);
        if (!closes) return;
        final reaches = _reaches(
          find.byType(RetroDesktopWindow).evaluate().single,
        );
        expect(reaches, hasLength(1));
        final (_, press) = reaches.single;
        if (width < retroDesktopDeskWidth) {
          expect(_problems(reaches), isEmpty);
          expect(press.top, tester.getTopLeft(bars.first).dy);
        }
        await tester.tapAt(press.center);
        expect(closed, 1);
      },
    );
  }

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    testWidgets('the $name page: every press reaches the touch floor at 390', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        retroDesktopApp(
          RetroDesktopChromeScope(
            brand: 'Your name',
            nav: _nav,
            active: 0,
            child: page(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        _problems(_reaches(tester.binding.rootElement!, off: true)),
        isEmpty,
      );
    });
  }
}
