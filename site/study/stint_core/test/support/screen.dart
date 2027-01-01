import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'ready.dart';

/// Opens an edition's pages. What is on them is found by what a screen reader
/// hears, so that a check reads the same for every look.
class StudioTester {
  const StudioTester(this.app, {required this.loadFonts});

  final Widget Function(StintLaunch launch, StintRepository repository) app;

  /// Loads the edition's own faces: the test font draws every letter an em
  /// wide, and nothing would fit.
  final Future<void> Function() loadFonts;

  /// Opens the page [query] names, and gives back what the app keeps.
  Future<StintRepository> open(
    WidgetTester tester,
    String query, {
    double width = 402,
    double height = 874,
    StintRepository? repository,
    int step = 50,
  }) async => (await start(
    tester,
    query,
    width: width,
    height: height,
    repository: repository,
    step: step,
  )).$1;

  /// [open], with the settings, which change while the page stands.
  Future<(StintRepository, StintSettings)> start(
    WidgetTester tester,
    String query, {
    double width = 402,
    double height = 874,
    StintRepository? repository,
    int step = 50,
  }) async {
    resize(tester, width, height);
    addTearDown(tester.view.reset);
    await makeReady(tester, loadFonts);
    final launch = StintLaunch.fromUri(
      Uri.parse('https://stint.example/?$query'),
    );
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    final kept = repository ?? StintRepository(clock: () => studyMorning);
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: app(launch.sharing(settings), kept),
      ),
    );
    await settle(tester, 900, step);
    return (kept, settings);
  }

  void resize(WidgetTester tester, double width, [double height = 874]) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
  }
}

/// What a window [width] wide is used on: a phone and a tablet by finger, a wider
/// one is a computer's, with a mouse ([mouseOn]).
TestVariant<Object?> deviceAt(double width) => width < 1000
    ? const DefaultTestVariant()
    : TargetPlatformVariant.only(TargetPlatform.macOS);

/// Gives a window [width] wide the mouse of a computer, at rest beside the window:
/// in its corner a key may stand, whose tip then lies over the page.
Future<void> mouseOn(WidgetTester tester, double width) async {
  if (width < 1000) return;
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(-1, -1));
  addTearDown(mouse.removePointer);
}

/// Lets a page come to rest. An agent's mark turns for as long as it works,
/// so the page never does by itself. A frame each [step]: where only the page at
/// rest is looked at, few are enough.
Future<void> settle(
  WidgetTester tester, [
  int milliseconds = 900,
  int step = 50,
]) async {
  await tester.pump();
  for (var at = 0; at < milliseconds; at += step) {
    await tester.pump(Duration(milliseconds: step));
  }
}

/// Lets an agent finish what it is at.
Future<void> letWork(WidgetTester tester) async {
  for (var second = 0; second < 14; second++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await settle(tester);
}

/// Presses [key] with the platform's shortcut key held, or with the [other] one:
/// Command and Control.
Future<void> shortcut(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool other = false,
}) async {
  final held = stintCommandKey != other
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  await tester.sendKeyDownEvent(held);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(held);
}

/// Whether the button [label] is there and can't be pressed.
bool asleep(WidgetTester tester, String label) => heard(tester).any((node) {
  final data = node.getSemanticsData();
  return data.label == label &&
      data.flagsCollection.isEnabled == Tristate.isFalse;
});

/// What a screen reader is told, in reading order.
List<SemanticsNode> heard(WidgetTester tester) {
  final all = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) all.add(node);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return all;
}

/// All of it as text, a line each.
String words(WidgetTester tester) => [
  for (final node in heard(tester))
    if (node.getSemanticsData() case final data)
      '${data.label} ${data.value} ${data.hint}'.trim(),
].where((said) => said.isNotEmpty).join('\n');

/// A control by its spoken name: the whole of it, or what a pattern finds.
FinderBase<SemanticsNode> control(
  Pattern label, [
  SemanticsAction action = SemanticsAction.tap,
]) => find.semantics.byPredicate((node) {
  if (node.isMergedIntoParent) return false;
  final data = node.getSemanticsData();
  // An icon key may be named by its tooltip alone, as Material's is.
  final said = (data.label.isEmpty ? data.tooltip : data.label).trim();
  return data.hasAction(action) &&
      (label is String
          ? said == label
          // What a control stands at may be in its name or its value.
          : said.contains(label) || '$said: ${data.value}'.contains(label));
}, describeMatch: (_) => 'control "$label"');

RegExp starting(String label) => RegExp('^${RegExp.escape(label)}');

/// What people type in, in the last text field whose spoken name begins with
/// [label]. On a Mac that name is on a node of its own, which no widget has.
Finder entryNamed(WidgetTester tester, String label) {
  final field = heard(tester).lastWhere((node) {
    final data = node.getSemanticsData();
    return data.flagsCollection.isTextField && data.label.startsWith(label);
  });
  final place = placeOf(field);
  return find.byElementPredicate(
    (element) =>
        element.widget is EditableText &&
        switch (element.renderObject) {
          final RenderBox box => place.contains(
            box.localToGlobal(box.size.center(Offset.zero)),
          ),
          _ => false,
        },
    description: 'the entry of "$label"',
  );
}

/// Presses the control [label], as a screen reader does.
Future<void> press(WidgetTester tester, Pattern label, {int step = 50}) async {
  final found = control(label);
  expect(found, findsAtLeast(1), reason: '$label in\n${words(tester)}');
  tester.semantics.tap(found.last);
  await settle(tester, 900, step);
}

/// Opens the question [asks] on Today, where a look shows the ones that wait
/// their turn by their names alone; in the others it is open already.
Future<void> ask(WidgetTester tester, String asks) async {
  if (control(starting(asks)).evaluate().isEmpty) return;
  await press(tester, starting(asks));
}

/// Begins a [thing] from its page: from the page's head, or, where a phone has the
/// button for what can be begun beside its bar, from there, by its [short] name.
Future<void> begin(
  WidgetTester tester,
  StintWords w,
  String thing,
  String short,
) async {
  if (control(thing).evaluate().isNotEmpty) return press(tester, thing);
  await press(tester, w.startNew);
  await press(tester, short);
}

/// Takes [option] from the list that has opened: a press on it, or a turn of the
/// wheel it is on and then its Done.
Future<void> choose(WidgetTester tester, Pattern option) async {
  final wheel = find.semantics.byPredicate((node) {
    if (node.isMergedIntoParent) return false;
    final data = node.getSemanticsData();
    return data.hasAction(SemanticsAction.increase) ||
        data.hasAction(SemanticsAction.decrease);
  }, describeMatch: (_) => 'a wheel');
  if (control(option).evaluate().isNotEmpty || wheel.evaluate().isEmpty) {
    return press(tester, option);
  }
  bool there() =>
      wheel.evaluate().last.getSemanticsData().value.contains(option);
  for (final way in [SemanticsAction.decrease, SemanticsAction.increase]) {
    while (!there()) {
      final node = wheel.evaluate().last;
      if (!node.getSemanticsData().hasAction(way)) break;
      tester.semantics.performAction(
        find.semantics.byPredicate((n) => n == node),
        way,
      );
      await settle(tester, 400);
    }
  }
  expect(there(), isTrue, reason: '$option in\n${words(tester)}');
  await press(tester, RegExp(r'^(OK|Done)$'));
}

/// Where a screen reader finds [control], in the window.
Rect placeOf(SemanticsNode control) {
  var place = control.rect;
  for (SemanticsNode? node = control; node != null; node = node.parent) {
    if (node.transform case final own?) {
      place = MatrixUtils.transformRect(own, place);
    }
  }
  return place;
}

/// Writes [text] in the field a screen reader calls [label].
Future<void> write(WidgetTester tester, String label, String text) async {
  final field = find.semantics.byPredicate((node) {
    if (node.isMergedIntoParent) return false;
    final data = node.getSemanticsData();
    return data.flagsCollection.isTextField && data.label.startsWith(label);
  }, describeMatch: (_) => 'field "$label"');
  expect(field, findsAtLeast(1), reason: '$label in\n${words(tester)}');
  tester.semantics.tap(field.last);
  await settle(tester, 200);
  tester.testTextInput.enterText(text);
  await settle(tester, 300);
}

/// The words as they are drawn. A look may letter them in capitals.
Finder drawn(String words) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText().trim().toLowerCase() == words.toLowerCase(),
  description: 'the words "$words"',
);

/// What the window shows, four bytes a dot, and how many dots a line has.
Future<(ByteData, int)> pictured(WidgetTester tester) async {
  final view = tester.binding.renderViews.first, size = view.size;
  final dots = await tester.runAsync(() async {
    // The layer the frame just painted, as a golden file's matcher takes it.
    // ignore: invalid_use_of_protected_member
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return (dots!, size.width.toInt());
}

/// The colours in [box] of a picture, from its left to its right and down.
List<Color> colorsIn((ByteData, int) picture, Rect box) {
  final (dots, width) = picture;
  return [
    for (var y = box.top.round(); y < box.bottom.round(); y++)
      for (var x = box.left.round(); x < box.right.round(); x++)
        if ((y * width + x) * 4 case final at
            when x >= 0 && x < width && at >= 0 && at < dots.lengthInBytes)
          Color.fromARGB(
            255,
            dots.getUint8(at),
            dots.getUint8(at + 1),
            dots.getUint8(at + 2),
          ),
  ];
}

/// Nothing runs over on this page.
void fits(WidgetTester tester, String page) {
  final fault = tester.takeException();
  if (fault != null) {
    fail('$page: ${fault is FlutterError ? fault.toStringDeep() : fault}');
  }
}

/// What goes sideways under a finger: a row of tabs, the board's stages.
List<ScrollableState> sidewaysLists(WidgetTester tester) => [
  for (final list in tester.stateList<ScrollableState>(find.byType(Scrollable)))
    if (axisDirectionToAxis(list.axisDirection) == Axis.horizontal &&
        list.context.findAncestorWidgetOfExactType<EditableText>() == null)
      list,
];

final _stacks = <Type, bool>{};

/// The parts in [part] that are drawn: a page that another covers wholly is kept, but
/// not drawn.
void visitDrawn(RenderObject part, RenderObjectVisitor visit) =>
    (_stacks[part.runtimeType] ??= '${part.runtimeType}' == '_RenderTheater')
    ? part.visitChildrenForSemantics(visit)
    : part.visitChildren(visit);
