// Every choice of one in Ledger announces as ui_core's RawSegmentedButton
// does (a radio group whose options say checked or not, one of a group), and
// every set of toggles as its many-choice form does (buttons that say
// selected or not): the segmented control, the toggle group in its three
// forms, the filters, the glyph picker, and a chip row's chips. The
// reference is read off RawSegmentedButton itself, so the two cannot drift.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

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
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, app) => LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        child: app!,
      ),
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
    'LedgerSegmentedControl': () => LedgerSegmentedControl<String>(
      options: _options,
      value: 'Alpha',
      onChanged: (_) {},
    ),
    'LedgerToggleGroup (one choice)': () => LedgerToggleGroup<String>(
      options: _options,
      selected: const {'Alpha'},
      semanticLabel: 'Span',
      labelOf: (v) => v,
      onSelectionChanged: (_) {},
    ),
    'LedgerToggleGroup (one choice or none)': () => LedgerToggleGroup<String>(
      options: _options,
      selected: const {'Alpha'},
      semanticLabel: 'Span',
      labelOf: (v) => v,
      emptySelectionAllowed: true,
      onSelectionChanged: (_) {},
    ),
    'LedgerFilters': () => LedgerFilters<String>(
      options: _options,
      value: 'Alpha',
      semanticLabel: 'Kinds',
      onChanged: (_) {},
    ),
    'LedgerIconPicker': () => LedgerIconPicker(
      choices: const [
        LedgerIconChoice(LucideIcons.plane, 'Alpha'),
        LedgerIconChoice(LucideIcons.shield, 'Bravo'),
        LedgerIconChoice(LucideIcons.house, 'Charlie'),
      ],
      value: LucideIcons.plane,
      onChanged: (_) {},
    ),
  };
  final many = <String, Widget Function()>{
    'LedgerToggleGroup (many)': () => LedgerToggleGroup<String>(
      options: _options,
      selected: const {'Alpha'},
      semanticLabel: 'Days',
      labelOf: (v) => v,
      multiSelectionEnabled: true,
      onSelectionChanged: (_) {},
    ),
    'LedgerChipRow of LedgerChips': () => LedgerChipRow(
      semanticLabel: 'Tags',
      children: [
        for (final o in _options)
          LedgerChip(Text(o), selected: o == 'Alpha', onTap: () {}),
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
