/// A test that a screen reader hears the error of a field as it comes ([testErrorHeard]).
///
/// ```dart
/// testErrorHeard(
///   app: (home) => PlannerApp(home: home),
///   fields: {
///     'a text field': (error) =>
///         PlannerTextField(hintText: 'City', errorText: error),
///   },
///   errorWidgets: {
///     'a text field': (error) =>
///         PlannerTextField(hintText: 'City', error: error),
///   },
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a screen reader hears the error of each of [fields] once as it comes, and again as it changes or comes back,
/// while the field stays where the screen reader is.
///
/// An error often comes while one types. A field that puts another widget round itself for it is a new one for a screen
/// reader, which then reads its name in the middle of a word.
///
/// Each of [errorWidgets] is a field whose error is a widget of the app's. A screen reader has to find it once: the field says
/// the words of a [Text], and any other widget is read itself as long as the field has no words for it.
///
/// [app] puts a home page in the design system's app. Each of [fields] builds a field with the error text it is given, or
/// null for none, and each of [errorWidgets] the same with a widget.
void testErrorHeard({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function(String? error)> fields,
  Map<String, Widget Function(Widget? error)> errorWidgets = const {},
}) {
  for (final MapEntry(key: name, value: field) in errorWidgets.entries) {
    testWidgets('a screen reader hears an error of your own on $name once', (
      tester,
    ) async {
      const words = 'Pick a city';
      final error = ValueNotifier<Widget?>(null);
      addTearDown(error.dispose);
      tester.view
        ..physicalSize = const Size(1000, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final announced = hear(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 480,
              child: ValueListenableBuilder(
                valueListenable: error,
                builder: (context, error, _) => field(error),
              ),
            ),
          ),
        ),
      );
      await restOf(tester);
      announced.clear();
      error.value = const Text(words);
      await restOf(tester);
      expect(announced, [words], reason: 'What it is told as a Text comes.');
      expect(
        timesSaidOn(tester, words),
        1,
        reason: 'How often it finds the words of a Text on the page.',
      );
      error.value = null;
      await restOf(tester);
      announced.clear();
      error.value = const Row(
        children: [SizedBox.square(dimension: 8), Text(words)],
      );
      await restOf(tester);
      expect(
        timesSaidOn(tester, words),
        1,
        reason:
            'How often it finds the words of an error that is no Text on the '
            'page.',
      );
      expect(announced, isNot(contains('')), reason: 'It is told nothing.');
      await tester.pumpWidget(const SizedBox());
      await restOf(tester);
      semantics.dispose();
    });
  }
  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('a screen reader hears the error of $name as it comes', (
      tester,
    ) async {
      final error = ValueNotifier<String?>(null);
      addTearDown(error.dispose);
      final page = app(
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 480,
            child: ValueListenableBuilder(
              valueListenable: error,
              builder: (context, error, _) => field(error),
            ),
          ),
        ),
      );
      tester.view
        ..physicalSize = const Size(1000, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final announced = hear(tester);
      void announces(bool value) =>
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(supportsAnnounce: value);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      announces(true);
      await tester.pumpWidget(page);
      await restOf(tester);
      final controls = idsOn(tester);
      announced.clear();
      for (final (words, moment) in [
        ('Pick a city', 'comes'),
        ('Pick another', 'changes'),
        (null, 'goes'),
        ('Pick a city', 'comes back'),
      ]) {
        error.value = words;
        await restOf(tester);
        expect(announced, [
          ?words,
        ], reason: 'What a screen reader is told as the error $moment.');
        announced.clear();
        expect(
          controls.difference(idsOn(tester)),
          isEmpty,
          reason: 'As the error $moment, these are new to a screen reader.',
        );
      }

      // Android takes no announcements: it reads a live region.
      error.value = null;
      announces(false);
      await restOf(tester);
      error.value = 'Pick a city';
      final live = <String>{};
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        live.addAll(liveOn(tester));
      }
      expect(
        live.where((words) => words.contains('Pick a city')),
        isNotEmpty,
        reason: 'The error is in no live region, which Android reads.',
      );
      await tester.pumpWidget(const SizedBox());
      await restOf(tester);
      semantics.dispose();
    });
  }
}
