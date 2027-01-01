/// Tests for whether a button says that what it opens is open ([testOpenAndClosed]), and a text field that its list is
/// open ([testFieldOpenAndClosed]).
///
/// ```dart
/// testOpenAndClosed(
///   app: (home) => PlannerApp(home: home),
///   parts: {
///     'a select': () => PlannerSelect(
///       options: const ['Hall', 'Garden'],
///       value: 'Hall',
///       onChanged: (_) {},
///     ),
///   },
/// );
/// testFieldOpenAndClosed(
///   app: (home) => PlannerApp(home: home),
///   fields: {
///     'a combobox': () => PlannerCombobox(
///       options: const ['Hall', 'Garden'],
///       onSelected: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a screen reader hears of a button that opens something whether that is open: closed at first, open while
/// it shows, and closed again after Escape. A dialog or a sheet may hide the button while it is open.
///
/// It must be the button itself that says it. An element without a name round the button isn't enough. And it says it
/// once: not that it is open and that it is selected too.
///
/// [app] puts a home page in the design system's app. [parts] are what to test, such as a select, a split button and a
/// date field, with their names. Each is tested on a phone and in a desktop's window, but the names in [onlyOnPhones] and
/// [onlyInWindows] only there. In each, the button is the first control that says whether it is open.
void testOpenAndClosed({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> parts,
  Set<String> onlyOnPhones = const {},
  Set<String> onlyInWindows = const {},
}) {
  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final (where, platform, window, notThere) in [
      ('on a phone', TargetPlatform.iOS, const Size(400, 820), onlyInWindows),
      (
        'in a window',
        TargetPlatform.macOS,
        const Size(1200, 900),
        onlyOnPhones,
      ),
    ]) {
      if (notThere.contains(name)) continue;
      testWidgets('$name says whether it is open, $where', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(app(Center(child: part())));
        await restOf(tester);
        final before = saidOn(tester).keys.toSet();
        expect(
          idleOpensOn(tester),
          isEmpty,
          reason: 'An element beside the button says it, not the button.',
        );
        expect(
          saidTwiceOn(tester),
          isEmpty,
          reason: 'It says that it is closed and that it is not selected.',
        );
        final button = opensOn(tester).keys.firstOrNull;
        expect(
          button,
          isNotNull,
          reason: 'No button in it says that it opens something.',
        );
        // Its size may change as it opens.
        bool? isOpen() => opensOn(tester).entries
            .where(
              (control) => (control.key.center - button!.center).distance < 4,
            )
            .firstOrNull
            ?.value;
        expect(
          isOpen(),
          isFalse,
          reason: 'It says that it is open before a press.',
        );
        await tester.tapAt(button!.center);
        await restOf(tester);
        expect(
          saidOn(tester).keys.toSet().difference(before),
          isNotEmpty,
          reason: 'The press opened nothing.',
        );
        expect(
          isOpen(),
          isNot(false),
          reason: 'It says that it is closed while it is open.',
        );
        expect(
          saidTwiceOn(tester),
          isEmpty,
          reason: 'It says that it is open and that it is selected.',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await restOf(tester);
        expect(
          isOpen(),
          isFalse,
          reason: 'It does not say that it is closed after Escape.',
        );
        await tester.pumpWidget(const SizedBox());
        await restOf(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

/// Tests that a screen reader hears of a text field with a list whether the list is open: closed at first, open once a
/// press on the field shows it, and closed again after Escape. The field itself must say it, for that is what has the
/// focus.
///
/// [app] puts a home page in the design system's app. [fields] are those to type in that open a list, such as a combobox
/// and a tag input, with their names.
void testFieldOpenAndClosed({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> fields,
}) {
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final (where, platform, window) in [
      ('on a phone', TargetPlatform.iOS, const Size(400, 820)),
      ('in a window', TargetPlatform.macOS, const Size(1200, 900)),
    ]) {
      testWidgets('$name says whether its list is open, $where', (
        tester,
      ) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          app(Align(alignment: Alignment.topCenter, child: field())),
        );
        await restOf(tester);
        final before = saidOn(tester).keys.toSet();
        expect(
          idleOpensOn(tester),
          isEmpty,
          reason: 'An element beside the text field says it too.',
        );
        expect(
          fieldOpenOn(tester),
          isFalse,
          reason: 'What it says before a press.',
        );
        await tester.tapAt(fieldOn(tester));
        await restOf(tester);
        expect(
          saidOn(tester).keys.toSet().difference(before),
          isNotEmpty,
          reason: 'The press opened nothing.',
        );
        expect(
          fieldOpenOn(tester),
          isTrue,
          reason: 'What it says while the list is open.',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await restOf(tester);
        expect(
          fieldOpenOn(tester),
          isFalse,
          reason: 'What it says after Escape.',
        );
        await tester.pumpWidget(const SizedBox());
        await restOf(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}
