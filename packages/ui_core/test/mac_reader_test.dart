// On a Mac the system is told what the text fields are called, and what each holds.
// Its elements are made up here; what VoiceOver says was heard on a Mac.
import 'dart:ui' as ui show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/mac_elements.dart';
import 'package:ui_core/src/internal/mac_reader.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Element {
  _Element(this.node, this.label, {this.isField = false});

  final SemanticsNode node;
  final String label;
  final bool isField;
  String name = '';

  /// The text that the system has of a text field: none, until it is typed in.
  String text = '';
  List<_Element> children = const [];
}

// A Mac's elements: like the semantics as they were when it last caught up.
class _Mac implements MacElements {
  _Mac(this.tester) {
    catchUp();
  }

  final WidgetTester tester;

  bool _hasVoiceOver = true;
  set hasVoiceOver(bool value) => _hasVoiceOver = value;

  @override
  bool get hasVoiceOver {
    asks++;
    return _hasVoiceOver;
  }

  /// How often that was asked.
  int asks = 0;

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
      final isField = data.flagsCollection.isTextField;
      final was = old[node];
      // One that becomes a text field, or is none any more, is another element.
      final element =
          was != null && was.isField == isField && was.label == label
          ? was
          : _Element(node, label, isField: isField);
      return (_all[node] = element)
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

  _Element elementOf(String label) => _all[nodeOf(label)]!;

  SemanticsNode nodeOf(String label) =>
      _all.keys.firstWhere((node) => node.getSemanticsData().label == label);

  @override
  List<Object> get pages {
    times++;
    if (keepsUp) catchUp();
    // Another view's pages come first: one that is empty, and one with as many
    // parts.
    return [
      if (_page case final page?) ...[_Element(page.node, ''), _others(page)],
      ?_page,
    ];
  }

  _Element _others(_Element like) =>
      _Element(like.node, like.isField ? 'Another' : like.label)
        ..children = [for (final part in like.children) _others(part)];

  @override
  List<Object> childrenOf(Object element) => (element as _Element).children;

  @override
  String nameOf(Object element) => switch (element as _Element) {
    _Element(name: '', :final label) => label,
    _Element(:final name) => name,
  };

  @override
  bool isField(Object element) => (element as _Element).isField;

  @override
  void name(Object element, String name) => (element as _Element).name = name;

  /// The text field the system writes into: the one whose text changed last, for
  /// as long as it is there.
  SemanticsNode? client;
  Map<SemanticsNode, String> _texts = {};

  /// What the system does with each change of the page.
  void follow() {
    final before = _texts;
    _texts = {};
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.flagsCollection.isTextField) _texts[node] = data.value;
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    _texts.forEach((node, text) {
      if (!before.containsKey(node) || before[node] == text) return;
      client = node;
      _isTyping = false;
    });
    if (!_texts.containsKey(client)) client = null;
    _all[client]?.text = _texts[client]!;
  }

  /// What the system does as [text] is typed: it writes it into the field that
  /// was typed in last, until [follow] finds the change in another one.
  void typed(String text) {
    _all[client]?.text = text;
    _isTyping = true;
  }

  bool _isTyping = false;

  /// What the system does as the keyboard comes to another field: it writes that
  /// one's text into the one that was typed in last.
  void came() {
    final now = tester.testTextInput.editingState;
    if (!tester.testTextInput.hasAnyClients || now == null) return;
    _all[client]?.text = now['text'] as String;
  }

  @override
  void fill(Object element, String text) {
    filled.add(text);
    final node = _all.keys.where((node) => _all[node] == element).first;
    final hasKeyboard = node.flagsCollection.isFocused == ui.Tristate.isTrue;
    if (element == typedIn && (hasKeyboard || _isTyping)) filledTyped = true;
    (element as _Element).text = text;
  }

  /// Every text that a field was given.
  final List<String> filled = [];

  /// Whether the field that is being typed in was given a text.
  bool filledTyped = false;

  @override
  Object? get typedIn => _all[client];
}

Widget _field(
  String name, {
  bool isHidden = false,
  bool isReadOnly = false,
  TextEditingController? controller,
  FocusNode? focusNode,
  bool autofocus = false,
}) => MergeSemantics(
  child: Semantics(
    label: name,
    child: RawTextField(
      obscureText: isHidden,
      readOnly: isReadOnly,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
    ),
  ),
);

// Frame by frame, as a popover comes in over some.
Future<void> _rest(WidgetTester tester, [int milliseconds = 400]) async {
  await tester.pump();
  for (var at = 0; at < milliseconds; at += 20) {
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

  Future<void> tab(WidgetTester tester, {bool isBack = false}) async {
    if (isBack) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    if (isBack) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    mac.came();
    await _rest(tester);
  }

  TextEditingController text(String words) {
    final controller = TextEditingController(text: words);
    addTearDown(controller.dispose);
    return controller;
  }

  test('another element for the same field is named as well', (tester) async {
    Widget fields(String above) => page([Text(above), _field('Email')]);
    await tester.pumpWidget(fields('Sign in'));
    await _rest(tester);
    expect(mac.names, ['Email']);

    // As the page changes.
    mac.catchUp(anew: [mac.nodeOf('Email')]);
    expect(mac.names, isEmpty);
    await tester.pumpWidget(fields('Welcome back'));
    await _rest(tester);
    expect(mac.names, ['Email']);

    // And where the system comes with it after the first time it was told.
    await tester.pumpWidget(fields('Hello'));
    await tester.pump(const Duration(milliseconds: 40));
    mac.catchUp(anew: [mac.nodeOf('Email')]);
    expect(mac.names, isEmpty);
    await _rest(tester);
    expect(mac.names, ['Email']);
  });

  test('a page that scrolls is asked once it rests', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      harness(
        ListView(
          controller: scroll,
          children: [
            _field('Email'),
            for (var i = 0; i < 60; i++)
              SizedBox(height: 40, child: Text('Line $i')),
          ],
        ),
      ),
    );
    await _rest(tester);
    expect(mac.names, ['Email']);
    mac.times = 0;
    for (var i = 1; i <= 40; i++) {
      scroll.jumpTo(i * 1.0);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(mac.times, 0);
    await _rest(tester);
    expect(mac.times, 1);
  });

  test('nothing is asked without a field', (tester) async {
    await tester.pumpWidget(page([const Text('Email')]));
    await _rest(tester);
    expect(mac.asked, isFalse);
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

  for (final isOn in [true, false]) {
    test('each field has its own text with VoiceOver ${isOn ? 'on' : 'off'}', (
      tester,
    ) async {
      mac.hasVoiceOver = isOn;
      final title = text('plum');
      await tester.pumpWidget(
        page([
          _field('Title', controller: title),
          _field('City'),
          _field('Note', controller: text('fig')),
        ]),
      );
      await _rest(tester);
      // The system has nothing of a field that wasn't typed in yet.
      expect(mac.elementOf('Title').text, 'plum');
      expect(mac.elementOf('Note').text, 'fig');

      await tab(tester);
      mac.follow();
      title.text = 'pear';
      await tester.pump();
      mac.follow();
      await tab(tester);
      // The first letter goes into the field before, too.
      mac.typed('e');
      expect(mac.elementOf('Title').text, 'e');
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'e',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pump();
      mac.follow();
      await _rest(tester);
      expect(mac.elementOf('Title').text, 'pear');
      expect(mac.elementOf('City').text, 'e');
      expect(mac.filledTyped, isFalse);
    });
  }

  test('the field before has no letter of a password while VoiceOver is off', (
    tester,
  ) async {
    mac.hasVoiceOver = false;
    final title = text('');
    await tester.pumpWidget(
      page([
        _field('Title', controller: title),
        _field('Word', isHidden: true),
      ]),
    );
    await _rest(tester);
    await tab(tester);
    mac.follow();
    title.text = 'fig';
    await tester.pump();
    mac.follow();
    await tab(tester);
    for (final typed in ['p', 'pl', 'plu']) {
      mac.typed(typed);
      if (typed == 'p') expect(mac.elementOf('Title').text, 'p');
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: typed,
          selection: TextSelection.collapsed(offset: typed.length),
        ),
      );
      // Faster than the page comes to rest.
      await tester.pump(const Duration(milliseconds: 16));
      mac.follow();
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(mac.elementOf('Title').text, 'fig');
    // And as the keyboard leaves it, the password is hidden there too.
    await tab(tester);
    mac.client = null;
    await _rest(tester);
    title.text = 'figs';
    await _rest(tester);
    expect(mac.elementOf('Title').text, 'figs');
    expect(mac.elementOf('Word').text, '•••');
  });

  for (final isOn in [true, false]) {
    group('with VoiceOver ${isOn ? 'on' : 'off'}', () {
      late TextEditingController title, word, city;

      // Title and City were typed in, and the keyboard is in City.
      Future<void> begin(WidgetTester tester) async {
        mac.hasVoiceOver = isOn;
        title = text('');
        word = text('plum');
        city = text('');
        await tester.pumpWidget(
          page([
            _field('Title', controller: title),
            _field('Word', isHidden: true, controller: word),
            _field('City', controller: city),
          ]),
        );
        await _rest(tester);
        await tab(tester);
        mac.follow();
        title.text = 'pear';
        await tester.pump();
        mac.follow();
        await tab(tester);
        await tab(tester);
        mac.follow();
        city.text = 'elm';
        await tester.pump();
        mac.follow();
        await _rest(tester);
      }

      test('a field that the keyboard leaves keeps its text', (tester) async {
        await begin(tester);
        expect(mac.elementOf('Title').text, 'pear');
        expect(mac.elementOf('City').text, 'elm');
        // The next one is empty, or has another text. VoiceOver finds the keyboard
        // in the field typed in last, which stands for it that long.
        for (final (isBack, next, had) in [
          (true, 'Word', 'plum'),
          (true, 'Title', 'pear'),
          (false, 'Word', 'plum'),
          (false, 'City', 'elm'),
        ]) {
          await tab(tester, isBack: isBack);
          final last = mac.elementOf('City');
          expect(mac.elementOf('Title').text, 'pear');
          expect((last.name, last.text), isOn ? (next, had) : ('City', 'elm'));
        }
        // And no longer than the keyboard is in a text field.
        FocusManager.instance.primaryFocus!.unfocus();
        await _rest(tester);
        expect(mac.names, ['Title', 'Word', 'City']);
        expect(mac.elementOf('City').text, 'elm');
        expect(mac.filledTyped, isFalse);
      });

      test('no field keeps a letter of a password', (tester) async {
        await begin(tester);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
        mac.came();
        expect(mac.elementOf('City').text, 'plum');
        await tester.pump();
        // The first look, after a thousandth of a second.
        await tester.pump(const Duration(milliseconds: 1));
        if (!isOn) expect(mac.elementOf('City').text, 'elm');
        // The first letter typed goes there too, until the system has found the
        // change in the other one.
        mac.typed('plums');
        word.text = 'plums';
        await tester.pump();
        mac.follow();
        await _rest(tester);
        expect(mac.elementOf('City').text, 'elm');
        expect(mac.elementOf('Title').text, 'pear');
        expect(mac.names, ['Title', 'Word', 'City']);
      });
    });
  }

  test(
    'the field typed in last stands for the next one until a letter is typed',
    (tester) async {
      final city = text('elm');
      await tester.pumpWidget(
        page([
          _field('Title', controller: text('pear')),
          _field('City', controller: city),
          _field('Note'),
        ]),
      );
      await _rest(tester);
      await tab(tester);
      mac.follow();
    mac.client = mac.nodeOf('Title');
      final title = mac.elementOf('Title');
      Future<Set<String>> named() async {
        final names = {title.name};
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          names.add(title.name);
        }
        return names;
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // VoiceOver asks at once.
      expect(title.name, 'City');
      expect(await named(), {'City'});
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(await named(), {'Note'});
      await tab(tester, isBack: true);
      expect(title.name, 'City');
      city.text = 'elms';
      await tester.pump();
      mac.follow();
      await _rest(tester);
      expect(mac.names, ['Title', 'City', 'Note']);
      expect((title.text, mac.elementOf('City').text), ('pear', 'elms'));

      // A name from elsewhere stays.
      mac.name(mac.elementOf('City'), 'From Flutter');
      await tab(tester, isBack: true);
      expect(mac.elementOf('City').name, 'From Flutter');
    },
  );

  test('what is being put together in the next field is not broken off', (
    tester,
  ) async {
    mac.hasVoiceOver = false;
    final title = text('pear');
    await tester.pumpWidget(
      page([_field('Title', controller: title), _field('City')]),
    );
    await _rest(tester);
    await tab(tester);
    mac.client = mac.nodeOf('Title');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    mac.came();
    await tester.pump();
    // The first key comes before the first look.
    mac.typed('n');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'n',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(mac.filledTyped, isFalse);
    mac.follow();
    await _rest(tester);
    expect(mac.elementOf('Title').text, 'pear');
  });

  test('letters that are still put together stay as the keyboard moves on', (
    tester,
  ) async {
    mac.hasVoiceOver = false;
    final title = text(''), nodes = [FocusNode(), FocusNode()];
    for (final node in nodes) {
      addTearDown(node.dispose);
    }
    await tester.pumpWidget(
      page([
        _field('Title', controller: title, focusNode: nodes[0]),
        _field('City', controller: text('Oslo'), focusNode: nodes[1]),
      ]),
    );
    nodes[0].requestFocus();
    await _rest(tester);
    mac.follow();
    mac.typed('に');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'に',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      ),
    );
    await tester.pump();
    mac.follow();
    await _rest(tester);
    // As with a click: the keyboard goes before they are committed.
    nodes[1].requestFocus();
    await tester.pump();
    mac.came();
    await _rest(tester);
    expect(title.text, 'に');
    expect(title.value.composing, TextRange.empty);
    expect(mac.elementOf('Title').text, 'に');
    expect(mac.elementOf('City').text, 'Oslo');
  });

  test('the system is never given a letter of a hidden text', (tester) async {
    mac.hasVoiceOver = false;
    final word = text('plum');
    await tester.pumpWidget(
      page([
        _field('Title', controller: text('fig')),
        _field('Word', isHidden: true, controller: word),
      ]),
    );
    await _rest(tester);
    Future<void> change(String now) async {
      mac.follow();
      word.text = now;
      await tester.pump();
      mac.follow();
      await _rest(tester);
    }

    // Changed by the app, typed in, left, and with VoiceOver on and off.
    await change('plums');
    await tab(tester);
    await tab(tester);
    await change('plumsy');
    mac.client = null;
    await change('plumsyx');
    mac.hasVoiceOver = true;
    await _rest(tester);
    await change('plum');
    await tab(tester);
    await change('plump');
    mac.hasVoiceOver = false;
    await _rest(tester);
    mac.client = null;
    await change('plum');
    await _rest(tester);
    expect(mac.elementOf('Word').text, '••••');
    expect(mac.filled.toSet().difference({'fig', ''}), isNotEmpty);
    expect(mac.filled, everyElement(anyOf('fig', matches(r'^•*$'))));
  });

  test('a field that the app changes while another is typed in has its text', (
    tester,
  ) async {
    final title = text('plum'), city = text('');
    await tester.pumpWidget(
      page([
        _field('Title', controller: title),
        _field('City', controller: city),
      ]),
    );
    await _rest(tester);
    await tab(tester);
    await tab(tester);
    city.text = 'e';
    await tester.pump();
    mac.follow();
    await _rest(tester);
    title.text = 'pear';
    await tester.pump();
    await _rest(tester, 20);
    expect(mac.elementOf('Title').text, 'pear');
    expect(mac.elementOf('City').text, 'e');
    expect(mac.filledTyped, isFalse);
  });

  test(
    'the field being typed in is given no text, wherever the keyboard goes',
    (tester) async {
      final title = text('plum'), city = text('fig');
      await tester.pumpWidget(
        page([
          _field('Title', controller: title),
          _field('City', controller: city),
        ]),
      );
      await _rest(tester);
      await tab(tester);
      // Back and forth, and never at rest in between.
      for (var turn = 0; turn < 12; turn++) {
        final typed = turn.isEven ? title : city;
        typed.text = '${typed.text}s';
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 7));
        mac.follow();
        await tester.pump(const Duration(milliseconds: 23));
      }
      expect(mac.filledTyped, isFalse);
      await _rest(tester);
      expect(mac.elementOf('Title').text, title.text);
      expect(mac.elementOf('City').text, city.text);
      expect(mac.filledTyped, isFalse);
    },
  );
}
