// On a Mac the system is told where the keyboard is, what the text fields are
// called and which of them hide their text, and it is told the right element.
// The system's elements are made up here; what VoiceOver says was heard on a
// Mac.
import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/mac_elements.dart';
import 'package:ui_core/src/internal/mac_reader.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Element {
  _Element(this.node, this.label);

  final SemanticsNode node;
  final String label;
  String name = '';
  bool isSecret = false;
  List<_Element> children = const [];
}

// A Mac's elements: like the semantics as they were when it last caught up.
class _Mac implements MacElements {
  _Mac(this.tester) {
    catchUp();
  }

  final WidgetTester tester;
  bool keepsUp = true;
  bool get asked => times > 0;
  int times = 0;
  _Element? _page;
  Map<SemanticsNode, _Element> _all = {};

  /// The system has the elements of the nodes there are now, and made those of
  /// [anew] once more.
  void catchUp({Iterable<SemanticsNode> anew = const []}) {
    final old = {..._all}..removeWhere((node, _) => anew.contains(node));
    _all = {};
    _Element like(SemanticsNode node) {
      final data = node.getSemanticsData();
      final label = data.flagsCollection.isTextField ? '' : data.label;
      return (_all[node] = old[node] ?? _Element(node, label))
        ..children = [
          if (!node.mergeAllDescendantsIntoThisNode)
            for (final part in node.debugListChildrenInOrder(
              DebugSemanticsDumpOrder.traversalOrder,
            ))
              if (!part.isMergedIntoParent) like(part),
        ];
    }

    final owner = tester.binding.renderViews.first.owner!.semanticsOwner;
    _page = switch (owner?.rootSemanticsNode) {
      final root? => like(root),
      null => null,
    };
  }

  /// The names of the fields, in the order in which they are read.
  List<String> get names => [
    for (final element in _all.values)
      if (element.name.isNotEmpty) element.name,
  ];

  /// What VoiceOver was told to go to since this was last asked.
  List<String> take() {
    final all = [..._told];
    _told.clear();
    return all;
  }

  final List<String> _told = [];

  /// The labels of the fields whose text is kept secret.
  List<String> get secrets => [
    for (final element in _all.values)
      if (element.isSecret) element.node.getSemanticsData().label,
  ];

  _Element elementOf(String label) => _all[nodeOf(label)]!;

  SemanticsNode nodeOf(String label) =>
      _all.keys.firstWhere((node) => node.getSemanticsData().label == label);

  @override
  List<Object> get pages {
    times++;
    if (keepsUp) catchUp();
    // Another view's page comes first.
    return [if (_page case final page?) _Element(page.node, ''), ?_page];
  }

  @override
  List<Object> get frontPages => pages;

  @override
  List<Object> childrenOf(Object element) => (element as _Element).children;

  @override
  String nameOf(Object element) => switch (element as _Element) {
    _Element(name: '', :final label) => label,
    _Element(:final name) => name,
  };

  @override
  void name(Object element, String name) => (element as _Element).name = name;

  @override
  void goTo(Object element) => _told.add((element as _Element).label);

  @override
  void keepSecret(Object element, {required bool isSecret}) =>
      (element as _Element).isSecret = isSecret;
}

Widget _field(String name, {bool isHidden = false, Key? key}) => MergeSemantics(
  key: key,
  child: Semantics(
    label: name,
    child: RawTextField(obscureText: isHidden),
  ),
);

// Frame by frame, as a popover comes in over some.
Future<void> _rest(WidgetTester tester, [int milliseconds = 400]) async {
  await tester.pump();
  for (var at = 0; at < milliseconds; at += 20) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Widget _button(String name, [VoidCallback? pressed]) => RawButton(
  onPressed: pressed ?? () {},
  builder: (context, states, _) => Text(name),
);

List<String> _said(WidgetTester tester) => [
  for (final one in tester.takeAnnouncements()) one.message,
];

void main() {
  late _Mac mac;

  void test(
    String what,
    Future<void> Function(WidgetTester tester) body, {
    TargetPlatform platform = TargetPlatform.macOS,
    bool hasReader = true,
  }) => testWidgets(
    what,
    (tester) async {
      await tester.pumpWidget(const SizedBox());
      MacReader.elements = mac = _Mac(tester);
      addTearDown(() => MacReader.elements = null);
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    },
    semanticsEnabled: hasReader,
    variant: TargetPlatformVariant.only(platform),
  );

  Widget page(List<Widget> fields) => harness(Column(children: fields));

  test('a field that hides its text is kept secret before the keyboard is in '
      'it, and others are read', (tester) async {
    await tester.pumpWidget(
      page([
        _field('Email'),
        _field('Password', isHidden: true),
        _field('Code from your phone'),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(mac.secrets, ['Password']);
    await _rest(tester);
    expect(mac.secrets, ['Password']);
  });

  test('it is read while it is shown, and kept secret again', (tester) async {
    for (final isHidden in [true, false, true, false]) {
      await tester.pumpWidget(page([_field('Password', isHidden: isHidden)]));
      await _rest(tester);
      expect(mac.secrets, isHidden ? ['Password'] : isEmpty);
    }
  });

  test('another element for the same field is told as well', (tester) async {
    Widget fields(String above) =>
        page([Text(above), _field('Password', isHidden: true)]);
    await tester.pumpWidget(fields('Sign in'));
    await _rest(tester);
    expect(mac.secrets, ['Password']);

    // As the page changes.
    mac.catchUp(anew: [mac.nodeOf('Password')]);
    expect(mac.secrets, isEmpty);
    await tester.pumpWidget(fields('Welcome back'));
    await _rest(tester);
    expect(mac.secrets, ['Password']);

    // And where the system comes with it after the first time it was told.
    await tester.pumpWidget(fields('Hello'));
    await tester.pump(const Duration(milliseconds: 40));
    mac.catchUp(anew: [mac.nodeOf('Password')]);
    expect(mac.secrets, isEmpty);
    await _rest(tester);
    expect(mac.secrets, ['Password']);
  });

  test('it waits for the elements of the page that is shown', (tester) async {
    await tester.pumpWidget(page([_field('Email'), _field('Name')]));
    await _rest(tester);
    mac.keepsUp = false;
    await tester.pumpWidget(
      page([
        const Text('Sign in'),
        const Text('Welcome back'),
        _field('Password', isHidden: true),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(mac.secrets, isEmpty);
    mac.catchUp();
    await tester.pump(const Duration(milliseconds: 20));
    expect(mac.secrets, ['Password']);
  });

  test('a page that scrolls is asked once it rests', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      harness(
        ListView(
          controller: scroll,
          children: [
            _field('Password', isHidden: true),
            for (var i = 0; i < 60; i++)
              SizedBox(height: 40, child: Text('Line $i')),
          ],
        ),
      ),
    );
    await _rest(tester);
    expect(mac.secrets, ['Password']);
    mac.times = 0;
    for (var i = 1; i <= 40; i++) {
      scroll.jumpTo(i * 1.0);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(mac.times, 0);
    await _rest(tester);
    expect(mac.times, 1);
    expect(mac.secrets, ['Password']);
  });

  test('nothing is asked without a field', (tester) async {
    await tester.pumpWidget(page([const Text('Email')]));
    await _rest(tester);
    expect(mac.asked, isFalse);
  });

  test('nothing is asked without a screen reader', (tester) async {
    await tester.pumpWidget(page([_field('Password', isHidden: true)]));
    await _rest(tester);
    expect(mac.asked, isFalse);
  }, hasReader: false);

  test('nothing is asked on another system', (tester) async {
    await tester.pumpWidget(page([_field('Password', isHidden: true)]));
    await _rest(tester);
    expect(mac.asked, isFalse);
  }, platform: TargetPlatform.windows);

  Future<void> tab(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await _rest(tester);
  }

  test('VoiceOver goes with the keyboard, once for each move', (tester) async {
    await tester.pumpWidget(
      harness(Column(children: [_button('Save'), _button('Share')])),
    );
    await _rest(tester);
    expect(mac.take(), isEmpty);
    await tab(tester);
    expect(mac.take(), ['Save']);
    await _rest(tester);
    expect(mac.take(), isEmpty);
    await tab(tester);
    expect(mac.take(), ['Share']);
  });

  test("it waits for the system's elements, and goes nowhere if they stay "
      'another', (tester) async {
    Widget page(List<String> names) =>
        harness(Column(children: [for (final name in names) _button(name)]));
    await tester.pumpWidget(page(['Save']));
    await _rest(tester);
    mac.keepsUp = false;
    await tester.pumpWidget(page(['Cancel', 'Delete']));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await _rest(tester, 50);
    expect(mac.take(), isEmpty);
    mac.catchUp();
    await tester.pump(const Duration(milliseconds: 20));
    expect(mac.take(), ['Cancel']);

    // As many parts as before, and others.
    await tester.pumpWidget(page(['Keep', 'Move']));
    await tab(tester);
    expect(mac.take(), isEmpty);
    mac.catchUp();
    await _rest(tester);
    expect(mac.take(), isEmpty, reason: 'it is too late for that');
  });

  test('a text field is called by its name', (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    Widget page(String name) => harness(
      Column(
        children: [
          Semantics(
            container: true,
            label: name,
            child: RawTextField(controller: words, hintText: 'As on the box'),
          ),
          const RawTextField(hintText: 'Search'),
        ],
      ),
    );
    await tester.pumpWidget(page('Weight'));
    await _rest(tester);
    expect(mac.names, ['Weight, As on the box', 'Search']);

    // The hint goes with the first letter; the name of the second was it alone.
    await tester.enterText(find.byType(EditableText).first, '2');
    await tester.enterText(find.byType(EditableText).last, '2');
    await _rest(tester);
    expect(mac.names, ['Weight', 'Search']);
    await tester.pumpWidget(page('Height'));
    await _rest(tester);
    expect(mac.names, ['Height', 'Search']);

    // One that has a name from elsewhere keeps it.
    mac.name(mac.elementOf('Height'), 'From Flutter');
    await tester.pumpWidget(page('Depth'));
    await _rest(tester);
    expect(mac.names, ['From Flutter', 'Search']);
  });

  Future<NavigatorState> opener(WidgetTester tester) async {
    await tester.pumpWidget(harness(_button('Open')));
    await tab(tester);
    expect(mac.take(), ['Open']);
    return Navigator.of(tester.element(find.text('Open')));
  }

  Route<void> dialog({bool isAlert = false}) => RawModalDialogRoute<void>(
    isAlert: isAlert,
    builder: (context, details) => RawAlertDialog(
      title: 'Delete this photo?',
      content: const Text('It stays in the bin for 30 days.'),
      actions: [
        RawDialogAction(label: 'Cancel', onPressed: details.close),
        RawDialogAction(label: 'Delete', onPressed: details.close),
      ],
    ),
  );

  test('in a dialog that opens it goes to the name, then with the keyboard, '
      'and back', (tester) async {
    final navigator = await opener(tester);
    unawaited(navigator.push(dialog()));
    await _rest(tester, 1000);
    expect(mac.take(), ['Delete this photo?']);
    await tab(tester);
    expect(mac.take(), ['Delete']);
    navigator.pop();
    await _rest(tester, 1000);
    expect(mac.take(), ['Open']);
    expect(_said(tester), isEmpty);

    // Where the keyboard goes on before the name was read, it is left out.
    unawaited(navigator.push(dialog()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await _rest(tester, 1000);
    expect(mac.take(), ['Delete']);
    navigator.pop();
    await _rest(tester, 1000);
    mac.take();

    // And where VoiceOver can't be brought to the name, it is announced.
    mac.keepsUp = false;
    unawaited(navigator.push(dialog()));
    await _rest(tester, 1000);
    await _rest(tester);
    expect(mac.take(), isEmpty);
    expect(_said(tester), ['Delete this photo?']);
  });

  test('in an alert it stands on the button, and all its text is read', (
    tester,
  ) async {
    final navigator = await opener(tester);
    unawaited(navigator.push(dialog(isAlert: true)));
    await _rest(tester, 1000);
    expect(mac.take(), ['Cancel']);
    expect(_said(tester), [
      'Delete this photo?\nIt stays in the bin for 30 days.',
    ]);
  });

  test('in a menu it goes to the first row, and on with the arrow keys', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPopover(
            role: SemanticsRole.menu,
            arrowKeyNavigation: true,
            semanticLabel: 'Sort files',
            anchorBuilder: (context, anchor) => _button('Sort', anchor.toggle),
            overlayBuilder: (context, info) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [_button('By name'), _button('By date')],
            ),
          ),
        ),
      ),
    );
    await _rest(tester);
    await tab(tester);
    expect(mac.take(), ['Sort']);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _rest(tester, 1000);
    expect(mac.take(), ['By name']);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _rest(tester);
    expect(mac.take(), ['By date']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _rest(tester, 1000);
    expect(mac.take(), ['Sort']);
    expect(_said(tester), isEmpty);
  });
}
