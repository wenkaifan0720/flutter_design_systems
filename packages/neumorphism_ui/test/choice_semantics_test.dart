// Every choice of one in Neumorphism announces as ui_core's RawSegmentedButton
// does (a radio group whose options say checked or not, one of a group), and
// every toggle as its many-choice form does (a button that says selected or
// not): the segmented button, the toggle group in its three forms, a latch
// bank, a push bank, a set of choice tiles and a radio group; a chip, its own
// toggle. The reference is read off RawSegmentedButton itself, so the two
// cannot drift.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/plain_page.dart';

const _options = ['Alpha', 'Bravo', 'Charlie'];

/// What an option says: its checked state, whether it is one of a group,
/// its selected state, whether it is a button, and whether a radio group
/// holds it.
typedef _Say = ({
  ui.CheckedState checked,
  bool exclusive,
  ui.Tristate selected,
  bool button,
  bool inRadioGroup,
});

Future<void> _pump(WidgetTester t, Widget part) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          NeumorphicHost(brightness: Brightness.light, child: app!),
      home: plainPage(
        Padding(
          padding: const EdgeInsets.all(20),
          child: Align(alignment: Alignment.topLeft, child: part),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

List<SemanticsNode> _nodes(WidgetTester t) {
  final root =
      t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
  final all = <SemanticsNode>[];
  bool visit(SemanticsNode n) {
    all.add(n);
    n.visitChildren(visit);
    return true;
  }

  visit(root);
  return all;
}

/// What the option whose label holds [word] says.
_Say _sayOf(WidgetTester t, String word) {
  final node = _nodes(t).singleWhere(
    (n) =>
        !n.isMergedIntoParent &&
        RegExp('(^|\\W)$word(\\W|\$)').hasMatch(n.getSemanticsData().label) &&
        n.getSemanticsData().hasAction(ui.SemanticsAction.tap),
    orElse: () => throw TestFailure('no option says "$word"'),
  );
  final f = node.getSemanticsData().flagsCollection;
  var inGroup = false;
  for (var p = node.parent; p != null; p = p.parent) {
    if (p.getSemanticsData().role == ui.SemanticsRole.radioGroup) {
      inGroup = true;
    }
  }
  return (
    checked: f.isChecked,
    exclusive: f.isInMutuallyExclusiveGroup,
    selected: f.isSelected,
    button: f.isButton,
    inRadioGroup: inGroup,
  );
}

/// What RawSegmentedButton's chosen and unchosen options say.
Future<(_Say, _Say)> _reference(
  WidgetTester t, {
  bool multi = false,
  bool empty = false,
}) async {
  await _pump(
    t,
    RawSegmentedButton<String>(
      options: _options,
      selected: const {'Alpha'},
      onSelectionChanged: (_) {},
      multiSelectionEnabled: multi,
      emptySelectionAllowed: empty,
      labelOf: (v) => v,
      semanticLabel: 'Reference',
      itemBuilder: (context, v, states) => Text(v),
    ),
  );
  return (_sayOf(t, 'Alpha'), _sayOf(t, 'Bravo'));
}

void main() {
  final one = <String, Widget Function()>{
    'NeumorphicSegmentedButton': () => NeumorphicSegmentedButton<String>(
      semanticLabel: 'View',
      segments: [
        for (final o in _options) NeumorphicButtonSegment(o, label: Text(o)),
      ],
      value: 'Alpha',
      onChanged: (_) {},
    ),
    'NeumorphicToggleGroup (one choice)': () => NeumorphicToggleGroup<String>(
      semanticLabel: 'Align',
      items: [
        for (final o in _options) NeumorphicButtonSegment(o, label: Text(o)),
      ],
      selected: const {'Alpha'},
      multiple: false,
      allowEmpty: false,
      onChanged: (_) {},
    ),
    'NeumorphicToggleGroup (one choice or none)': () =>
        NeumorphicToggleGroup<String>(
          semanticLabel: 'Align',
          items: [
            for (final o in _options)
              NeumorphicButtonSegment(o, label: Text(o)),
          ],
          selected: const {'Alpha'},
          multiple: false,
          onChanged: (_) {},
        ),
    'NeumorphicLatchGroup': () => NeumorphicLatchGroup(
      options: [for (final o in _options) NeumorphicLatch(label: Text(o))],
      value: 'Alpha',
      onChanged: (_) {},
    ),
    'NeumorphicChoices': () => NeumorphicChoices(
      options: [for (final o in _options) NeumorphicChoice(label: Text(o))],
      value: 'Alpha',
      onChanged: (_) {},
    ),
    'NeumorphicPushGroup': () => NeumorphicPushGroup(
      items: [
        for (final o in _options)
          NeumorphicPush(
            icon: const Icon(NeumorphicGlyphs.sun),
            label: o,
            selected: o == 'Alpha',
            onPressed: () {},
          ),
      ],
    ),
    'NeumorphicRadioGroup': () => NeumorphicRadioGroup<String>(
      semanticLabel: 'Plan',
      options: [for (final o in _options) NeumorphicRadio(o, label: Text(o))],
      value: 'Alpha',
      onChanged: (_) {},
    ),
  };
  final many = <String, Widget Function()>{
    'NeumorphicToggleGroup (many)': () => NeumorphicToggleGroup<String>(
      semanticLabel: 'Format',
      items: [
        for (final o in _options) NeumorphicButtonSegment(o, label: Text(o)),
      ],
      selected: const {'Alpha'},
      onChanged: (_) {},
    ),
    'NeumorphicChips': () => Wrap(
      spacing: 8,
      children: [
        for (final o in _options)
          NeumorphicChip(
            label: Text(o),
            selected: o == 'Alpha',
            onPressed: () {},
          ),
      ],
    ),
  };

  for (final MapEntry(key: name, value: build) in one.entries) {
    testWidgets('$name announces as RawSegmentedButton\'s one choice', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final (chosen, other) = await _reference(t);
      await _pump(t, build());
      expect(_sayOf(t, 'Alpha'), chosen, reason: 'the chosen option');
      expect(_sayOf(t, 'Bravo'), other, reason: 'an option not chosen');
      semantics.dispose();
    });
  }
  for (final MapEntry(key: name, value: build) in many.entries) {
    testWidgets('$name announce as RawSegmentedButton\'s many choices', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final (chosen, other) = await _reference(t, multi: true);
      await _pump(t, build());
      expect(_sayOf(t, 'Alpha'), chosen, reason: 'the chosen option');
      expect(_sayOf(t, 'Bravo'), other, reason: 'an option not chosen');
      semantics.dispose();
    });
  }
}
