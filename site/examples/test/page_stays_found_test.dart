// On a Mac a screen reader still finds the page after anything that opens has closed,
// in every design system: each button of the examples that open something is pressed
// as it presses them, and Escape closes what came, at rest and half way. In a window
// and on a phone's width.
@Tags(['alone'])
library;

import 'package:design_system_examples/generated/all.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/reader_tree.dart';

import 'looks.dart';

/// Flutter's own libraries.
const _flutter = {'material', 'cupertino'};

/// The components that open something, and those with a field that does.
const _open = {
  'action-sheet',
  'app-shell',
  'bottom-sheet',
  'breadcrumbs',
  'color-picker',
  'combobox',
  'command-palette',
  'data-grid',
  'data-table',
  'date-picker',
  'date-range-picker',
  'date-time-picker',
  'dialog',
  'filter-editor',
  'hover-card',
  'image-viewer',
  'mentions',
  'menu',
  'menu-bar',
  'month-picker',
  'multi-select',
  'navigation-bar',
  'navigation-drawer',
  'phone-field',
  'popover',
  'search-field',
  'select',
  'side-sheet',
  'split-button',
  'tag-input',
  'text-area',
  'text-editor',
  'text-field',
  'time-picker',
  'time-range-picker',
  'toast',
  'toolbar',
  'tooltip',
  'tour',
};

const _sizes = {'a window': Size(1280, 900), 'a phone': Size(390, 844)};

/// How many of an example's controls are pressed.
const _presses = 4;

void main() {
  ReaderTreeBinding.ensureInitialized();

  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    if (!looks.contains(id) || _flutter.contains(id)) continue;
    group(id, () {
      for (final MapEntry(key: name, value: example) in look.examples.entries) {
        if (!_open.contains(name.split('/').first)) continue;
        for (final MapEntry(key: where, value: size) in _sizes.entries) {
          testWidgets('$name on $where', (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final lost = <String>[];
            var opened = 0;
            final report = FlutterError.onError;
            // What has no room in the test's own typeface is another test's.
            FlutterError.onError = (details) {
              if (details.library == 'ui_core_test') {
                lost.add('${details.exception}');
              }
            };
            try {
              await tester.pumpWidget(
                look.wrapTheme(
                  Brightness.light,
                  null,
                  null,
                  GlobalKey<NavigatorState>(),
                  (context, child) => child!,
                  Center(child: Builder(builder: example)),
                ),
              );
              opened = await _opensAndCloses(tester, lost);
              await tester.pumpWidget(const SizedBox());
              await tester.pump(const Duration(seconds: 10));
            } finally {
              FlutterError.onError = report;
            }
            expect(lost, isEmpty, reason: lost.join('\n'));
            // ignore: avoid_print
            print('OPENED $opened in $id $name on $where');
          }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
        }
      }
    });
  }
}

/// The controls a screen reader can press now, first those that say they open
/// something.
List<SemanticsNode> _controls() {
  final all = find.semantics
      .byPredicate((node) {
        final data = node.getSemanticsData();
        return data.hasAction(SemanticsAction.tap) &&
            !data.flagsCollection.isTextField &&
            data.label.isNotEmpty;
      })
      .evaluate()
      .toList();
  bool opens(SemanticsNode node) =>
      node.getSemanticsData().hasAction(SemanticsAction.expand);
  return [...all.where(opens), ...all.where((node) => !opens(node))];
}

/// What a screen reader has on the screen now.
String _heard() => find.semantics
    .byPredicate((node) => node.label.isNotEmpty)
    .evaluate()
    .map((node) => node.label)
    .join('|');

/// Presses what there is and closes it again; how many times something came.
Future<int> _opensAndCloses(WidgetTester tester, List<String> lost) async {
  var opened = 0;
  Future<void> counts(Future<void> Function() act) async {
    final before = _heard();
    await act();
    if (_heard() != before) opened++;
  }

  Future<void> goes(int frames) async {
    for (var i = 0; i < frames && lost.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  void press(int index) {
    final now = _controls();
    if (index >= now.length) return;
    final node = now[index];
    node.owner!.performAction(node.id, SemanticsAction.tap);
  }

  Future<void> escapes() => tester.sendKeyEvent(LogicalKeyboardKey.escape);

  await goes(16);
  final resting = _controls().length;
  for (var i = 0; i < resting && i < _presses && lost.isEmpty; i++) {
    await counts(() async {
      press(i);
      await goes(16);
    });
    // And what is in it: a submenu, the months of a calendar.
    press(1);
    await goes(16);
    await escapes();
    await goes(16);
    await escapes();
    await goes(16);
    // Closed while it still comes, and opened while it still goes.
    press(i);
    await goes(3);
    await escapes();
    await goes(2);
    press(i);
    await goes(2);
    await escapes();
    await goes(16);
  }

  // What a mouse opens by resting on it.
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  for (final node in _controls().take(2)) {
    final box = MatrixUtils.transformRect(_toScreen(node), node.rect);
    await counts(() async {
      await mouse.moveTo(box.center);
      await goes(30);
    });
    await mouse.moveTo(Offset.zero);
    await goes(16);
  }
  await mouse.removePointer();

  // What a press on a field opens, what comes as one types, and the menu of
  // chosen words.
  final field = find.byType(EditableText).hitTestable();
  if (field.evaluate().isEmpty || lost.isNotEmpty) return opened;
  for (final frames in const [16, 3]) {
    await counts(() async {
      await tester.tap(field.first, kind: PointerDeviceKind.mouse);
      await goes(frames);
    });
    await escapes();
    await goes(frames);
    if (field.evaluate().isEmpty) return opened;
  }
  await goes(16);
  for (final words in const ['a', '@', '/']) {
    await counts(() async {
      await tester.enterText(field.first, words);
      await goes(16);
    });
    await escapes();
    await goes(16);
    if (field.evaluate().isEmpty) return opened;
  }
  await tester.enterText(field.first, 'some words');
  await goes(8);
  await counts(() async {
    await tester.tap(
      field.first,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await goes(16);
  });
  await escapes();
  await goes(16);
  return opened;
}

Matrix4 _toScreen(SemanticsNode node) {
  var all = Matrix4.identity();
  for (SemanticsNode? one = node; one != null; one = one.parent) {
    if (one.transform case final transform?) all = transform.multiplied(all);
  }
  return all;
}
