/// A test for components that change while they are used, such as a select, a menu or tabs: their text and icons must
/// have enough contrast in each state.
///
/// ```dart
/// testStatesRead(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   apps: {
///     'light': (child) => PlannerApp(home: child),
///     'dark': (child) => PlannerApp(brightness: Brightness.dark, home: child),
///   },
///   parts: {
///     'select': () => PlannerSelect(
///       options: const ['Draft', 'Review', 'Final'],
///       value: 'Review',
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_core_test.dart';

import 'src/internal/opened.dart';

/// Tests that the text and the icons of each of [parts] have enough contrast in each of [apps], in the states that
/// [unreadStates] goes through.
///
/// [apps] puts a widget in the design system's app, for example once in light, once in dark and once in high contrast.
/// [failUnder] is the lowest contrast for text and for icons. [loadFonts] loads the design system's fonts.
void testStatesRead({
  required Map<String, Widget Function(Widget child)> apps,
  required Map<String, Widget Function()> parts,
  required Future<void> Function() loadFonts,
  DesignContrastLevels failUnder = _levels,
}) {
  assert(apps.isNotEmpty && parts.isNotEmpty, 'Name an app and a part.');
  setUpAll(loadFonts);
  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final MapEntry(key: theme, value: app) in apps.entries) {
      testWidgets('$name, $theme: every word can be read in every state', (
        tester,
      ) async {
        expect(
          await unreadStates(
            tester,
            app: app,
            part: part,
            failUnder: failUnder,
          ),
          isEmpty,
        );
      });
    }
  }
}

const _levels = DesignContrastLevels(words: 4.5, icons: 3);

/// Returns the text and the icons of a [part] in [app] that have too little contrast, each with the state in which it
/// was found first.
///
/// It reads the component as it is, at its first four focus stops with Enter and the down arrow, and with its first
/// eight texts hovered and pressed. Then it clicks the first text and does the same with the texts that this opens.
Future<List<String>> unreadStates(
  WidgetTester tester, {
  required Widget Function(Widget child) app,
  required Widget Function() part,
  DesignContrastLevels failUnder = _levels,
}) async {
  final unread = <String, String>{};
  Future<void> read(String state) async {
    final report = await tester.runDesignCheck(
      DesignContrastCheck(failUnder: failUnder, pixelRatio: 2),
    );
    for (final problem in report.problems) {
      unread.putIfAbsent(problem, () => state);
    }
  }

  Future<void> show() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_settled);
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(width: 360, child: part()),
          ),
        ),
      ),
    );
    await tester.pump(_settled);
  }

  await show();
  await read('at rest');
  await _walkTheKeys(tester, read);

  await show();
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  final own = _words(tester);
  await _goOver(tester, mouse, own.length, read);
  if (own.isNotEmpty) {
    await mouse.moveTo(own.first.$2);
    await mouse.down(own.first.$2);
    await mouse.up();
    await restOf(tester);
    await read('after a click on "${own.first.$1}"');
    final open = _words(tester).length;
    if (open > own.length) {
      await _goOver(tester, mouse, open, read, from: own.length);
    }
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(_settled);
  return [
    for (final MapEntry(key: problem, value: state) in unread.entries)
      '$state: $problem',
  ];
}

const _settled = Duration(seconds: 1);

const _away = Offset(790, 590);
const _stops = 4;
const _most = 8;

Future<void> _walkTheKeys(
  WidgetTester tester,
  Future<void> Function(String state) read,
) async {
  final been = <FocusNode>{};
  for (var stop = 0; stop < _stops; stop++) {
    final pressed = <String>[];
    for (final key in const [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await restOf(tester);
      if (key == LogicalKeyboardKey.tab) {
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || !been.add(focus)) return;
      }
      pressed.add(key.keyLabel);
      await read(
        'stop ${stop + 1} of the keyboard, after ${pressed.join(', ')}',
      );
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await restOf(tester);
  }
}

// The pointer on each word, then holding it; let go beside the part, so that
// nothing is chosen.
Future<void> _goOver(
  WidgetTester tester,
  TestGesture mouse,
  int count,
  Future<void> Function(String state) read, {
  int from = 0,
}) async {
  for (var i = from; i < count && i < from + _most; i++) {
    final words = _words(tester);
    if (i >= words.length) return;
    final (word, at) = words[i];
    await mouse.moveTo(at);
    await restOf(tester);
    await read('with the pointer on "$word"');
    await mouse.down(at);
    await tester.pump();
    // Shorter than a long press.
    await tester.pump(const Duration(milliseconds: 400));
    await read('with "$word" held');
    await mouse.moveTo(_away);
    await mouse.up();
    await restOf(tester);
  }
}

// The words on the screen and the middle of each, in the order they are painted.
List<(String, Offset)> _words(WidgetTester tester) => [
  for (final element in find.byType(RichText).hitTestable().evaluate())
    if (element.renderObject case final RenderParagraph words
        when words.hasSize && words.text.toPlainText().trim().isNotEmpty)
      (
        words.text.toPlainText(),
        words.localToGlobal(words.size.center(Offset.zero)),
      ),
];
