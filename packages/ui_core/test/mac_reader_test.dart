// On a Mac the system is told which text fields hide their text, so that
// VoiceOver doesn't read it out, and it is told of the right ones. The system's
// elements are made up here; what VoiceOver says was heard on a Mac.
import 'package:flutter/semantics.dart';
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

  /// The labels of the fields whose text is kept secret.
  List<String> get secrets => [
    for (final element in _all.values)
      if (element.isSecret) element.node.getSemanticsData().label,
  ];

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
  List<Object> childrenOf(Object element) => (element as _Element).children;

  @override
  String nameOf(Object element) => (element as _Element).label;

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

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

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
      page([const Text('Sign in'), _field('Password', isHidden: true)]),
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

  test('nothing is asked without such a field', (tester) async {
    await tester.pumpWidget(page([_field('Email')]));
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
}
