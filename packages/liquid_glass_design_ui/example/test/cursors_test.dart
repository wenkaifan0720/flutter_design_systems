import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The pointer's cursor over every part of the catalogue, at rest and with what it opens: a hand wherever a click does something, or a
// cursor that says more (text, an open hand on what is dragged, a cross where a colour is picked), and the arrow on a part that is off.

// Pressed with a mouse, they open something with controls of its own.
const _openers = [
  ('Split button', 'More options'),
  ('Button group', 'More'),
  ('Toolbar each person arranges', 'Customize'),
  ('Floating button', 'New'),
  ('Alert', 'Two actions'),
  ('Alert', 'With a field'),
  ('Confirmation dialog', 'Remove…'),
  ('Menu', 'Options'),
  ('Menu', 'Sort by'),
  ('Command palette', 'Commands'),
  ('Search in a bar', 'Search'),
  ('Compact date picker', 'Starts'),
  ('Colour well', 'Colour'),
  ('Breadcrumb', 'More'),
  ('Popover', 'With a tail'),
  ('Sheet', 'Open a sheet'),
  ('Tour', 'Start the tour'),
  ('Glass that opens out of a button', 'Share'),
];

// Where the arrow is right, though the check reads a control.
bool _allowed(String part, String problem) =>
    // A bubble opens its menu under a right-click; a plain click does nothing. The composer's shows what was sent as bubbles.
    (part == 'Chat bubble' || part == 'Composer') &&
        problem.startsWith('a control "') &&
        !problem.contains('"Send"') &&
        !problem.contains('"Add"') ||
    // A chart is read by a pointer resting on it, as the check allows the others, which have no name of their own.
    problem.startsWith('a control "Total"') ||
    // What VoiceOver finds beside something open, to close it. To a pointer it is the page there, which has the arrow, as on an iPad.
    problem.startsWith('a control "Dismiss"') ||
    // On an iPad only its knob takes a mouse, so that the line beside it has the arrow.
    defaultTargetPlatform == TargetPlatform.iOS && _besideKnob(problem) ||
    // A click just above or under a stepper's capsule, in the room round it, steps nothing.
    RegExp(r'^a slider "(Guests|Nights|People)" .*\(4 of the 8 spots')
        .hasMatch(problem);

// Some of the slider shows its cursor: the knob.
bool _besideKnob(String problem) {
  final spots = RegExp(
    r'^a slider ".*" shows the arrow cursor .*\((\d+) of the (\d+) spots',
  ).firstMatch(problem);
  return spots != null && int.parse(spots[1]!) < int.parse(spots[2]!);
}

void main() {
  final platforms = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  });
  const size = Size(1440, 900);
  const cursors = DesignCursorCheck(label: 'Liquid Glass'),
      drags = DesignDragCursorCheck(label: 'Liquid Glass');

  Future<void> show(WidgetTester t) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const Catalogue(
          brightness: Brightness.light,
          photos: false,
          bar: false,
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  Finder tile(String part) =>
      find.byKey(ValueKey(('part', part)), skipOffstage: false);
  Future<void> bring(WidgetTester t, String part) async {
    await Scrollable.ensureVisible(t.element(tile(part)), alignment: .5);
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('every part', (t) async {
    final semantics = t.ensureSemantics();
    await show(t);
    final parts = [
      for (final e
          in find
              .byWidgetPredicate(
                (w) => w.key is ValueKey<(String, String)>,
                skipOffstage: false,
              )
              .evaluate())
        if ((e.widget.key! as ValueKey<(String, String)>).value case (
          'part',
          final name,
        ))
          name,
    ];
    expect(parts, hasLength(greaterThan(60)));
    final problems = <String>{};
    for (final part in parts) {
      await bring(t, part);
      final report = await cursors.checkOn(t, at: tile(part));
      problems.addAll([
        for (final p in report.problems)
          if (!_allowed(part, p)) '$part: $p',
      ]);
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
    semantics.dispose();
  }, variant: platforms);

  testWidgets('what each part opens', (t) async {
    final semantics = t.ensureSemantics();
    final problems = <String>{};
    for (final (part, name) in _openers) {
      await show(t);
      await bring(t, part);
      final opener = find.descendant(
        of: tile(part),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Semantics && w.properties.label == name ||
              w is Text && w.data == name,
        ),
      );
      expect(opener, findsWidgets, reason: '$part, $name');
      await t.tap(opener.first, kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      final report = await cursors.checkOn(t, at: find.byType(WidgetsApp));
      problems.addAll([
        for (final p in report.problems)
          if (!_allowed(part, p)) '$part, $name: $p',
      ]);
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
    semantics.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }, variant: platforms);

  testWidgets('a wheel and a grabber are held', (t) async {
    final semantics = t.ensureSemantics();
    final problems = <String>{};
    for (final part in const [
      'Wheel picker',
      'Date wheels',
      'Inset list with rows and sections',
    ]) {
      await show(t);
      await bring(t, part);
      final report = await drags.checkOn(t, at: tile(part));
      problems.addAll([for (final p in report.problems) '$part: $p']);
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
    semantics.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }, variant: platforms);
}
