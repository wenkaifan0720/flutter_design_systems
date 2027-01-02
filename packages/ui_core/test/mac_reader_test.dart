// On a Mac the system is told where the keyboard is, what the text fields are
// called, and it is told the right element. A field that hides its text is heard
// by its length alone.
// The system's elements are made up here; what VoiceOver says was heard on a
// Mac.
import 'dart:async';
import 'dart:ui' as ui show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/hidden_text.dart';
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

  /// What VoiceOver was told to go to since this was last asked.
  List<String> take() {
    final all = [..._told];
    _told.clear();
    return all;
  }

  final List<String> _told = [];

  _Element elementOf(String label) => _all[nodeOf(label)]!;

  SemanticsNode nodeOf(String label) =>
      _all.keys.firstWhere((node) => node.getSemanticsData().label == label);

  @override
  List<Object> pagesOf(int number) {
    times++;
    if (keepsUp) catchUp();
    if (number != 0) return const [];
    // Others come first: one that is empty, and one with as many parts.
    return [
      if (_page case final page?) ...[_Element(page.node, ''), _others(page)],
      ?_page,
    ];
  }

  _Element _others(_Element like) =>
      _Element(like.node, like.isField ? 'Another' : like.label)
        ..children = [for (final part in like.children) _others(part)];

  Object? _view = 'The first';
  set view(Object? value) => _view = value;

  @override
  Object? get view {
    looks++;
    return isInMenu ? null : _view;
  }

  @override
  bool isInMenu = false;

  @override
  int? numberOf(Object view) => view == 'The first' ? 0 : null;

  // Another window may well look the same.
  @override
  List<Object> pagesIn(Object view) {
    times++;
    if (keepsUp) catchUp();
    return [?_page];
  }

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

  @override
  void goTo(Object element) {
    _told.add((element as _Element).label);
    wentTo = nameOf(element);
    // It asks back at once.
    if (said != element) throw StateError('The app says something else');
  }

  @override
  void answer(Object? element) {
    if (element != null && (_view == null || isInMenu)) {
      throw StateError('Not ours to say');
    }
    said = element as _Element?;
    hasAnswered = true;
    if (element == null) left++;
  }

  /// How often that was left to the system.
  int left = 0;

  /// How often it was asked what has the keyboard.
  int looks = 0;

  @override
  bool hasAnswered = false;

  /// What the app says has the keyboard, and not the system.
  _Element? said;

  /// How that reads.
  String? get answered => said == null ? null : nameOf(said!);

  /// The name of what VoiceOver went to last.
  String? wentTo;

  /// Whether a text field of the system's has the keyboard.
  bool hasKeyboard = false;

  @override
  bool takeKeyboard(int number) {
    final had = hasKeyboard;
    hasKeyboard = false;
    return had;
  }

  /// Whether VoiceOver can still read what is being typed.
  bool isEditorInSight = true;

  /// Whether the system has made a text field of its own.
  bool hasFields = true;

  @override
  bool hideEditor() {
    times++;
    if (keepsUp) catchUp();
    if (!hasFields || !_all.values.any((element) => element.isField)) {
      return false;
    }
    isEditorInSight = false;
    return true;
  }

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
    if (element == _all[client] && (hasKeyboard || _isTyping)) {
      filledTyped = true;
    }
    (element as _Element).text = text;
  }

  /// Every text that a field was given.
  final List<String> filled = [];

  /// Whether the field that is being typed in was given a text.
  bool filledTyped = false;

  @override
  Object? typedIn(int number) => _all[client];

  @override
  String get secureField => 'secure text field';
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
      // Nothing that is gone is named, whatever the test did.
      await tester.pumpWidget(const SizedBox());
      expect(mac.said, isNull);
      await _rest(tester);
      expect(mac.said, isNull);
      MacReader.elements = null;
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

  // What is heard of each part of the page, and a text field's text.
  List<String> heard(WidgetTester tester) {
    final found = <String>[];
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.label.isNotEmpty || data.flagsCollection.isTextField) {
        found.add(
          '${data.label.replaceAll('\n', ', ')}'
          '${data.flagsCollection.isTextField ? ' [${data.value}]' : ''}',
        );
      }
      if (node.mergeAllDescendantsIntoThisNode) return;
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
    return found;
  }

  group('a field that hides its text', () {
    setUp(HiddenText.reset);

    Widget password(
      TextEditingController words, {
      bool isHidden = true,
      bool autofocus = false,
    }) => _field(
      'Password',
      isHidden: isHidden,
      controller: words,
      autofocus: autofocus,
    );

    // The texts the system was given.
    Iterable<String> sent(WidgetTester tester) => [
      for (final call in tester.testTextInput.log)
        if (call.method == 'TextInput.setEditingState')
          (call.arguments as Map)['text'] as String,
    ];

    test('is heard by its name, its kind and its length', (tester) async {
      final words = text('plum');
      await tester.pumpWidget(page([_field('Email'), password(words)]));
      await _rest(tester);
      expect(heard(tester), ['Email []', 'Password, secure text field, ••••']);
      words.clear();
      await _rest(tester);
      expect(heard(tester), ['Email []', 'Password, secure text field']);
    });

    test('gets the keyboard once the system keeps the text to itself', (
      tester,
    ) async {
      await tester.pumpWidget(page([password(text('plum'), autofocus: true)]));
      for (var i = 0; i < 20; i++) {
        final state = tester.testTextInput.editingState;
        if (mac.isEditorInSight) expect(state?['text'], isNot('plum'));
        expect(heard(tester).join(), isNot(contains('plum')));
        await tester.pump(const Duration(milliseconds: 1));
      }
      expect(mac.isEditorInSight, isFalse);
      expect(tester.testTextInput.isVisible, isTrue);
      await _rest(tester);
      expect(sent(tester), everyElement(matches(r'^•*$')));
      expect(mac.take(), ['Password\nsecure text field, ••••']);
    });

    // What the system has now, as it types on.
    TextEditingValue system(WidgetTester tester) => TextEditingValue.fromJSON(
      tester.testTextInput.editingState!.cast<String, dynamic>(),
    );

    // Typed by the system: with [isMarked] it is still being put together.
    void type(WidgetTester tester, String letters, {bool isMarked = false}) {
      final now = system(tester);
      final over = now.composing.isCollapsed ? now.selection : now.composing;
      final to = over.start + letters.length;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: now.text.replaceRange(over.start, over.end, letters),
          selection: TextSelection.collapsed(offset: to),
          composing: isMarked
              ? TextRange(start: over.start, end: to)
              : TextRange.empty,
        ),
      );
    }

    Future<void> undo(WidgetTester tester, {bool isBack = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
      if (isBack) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      if (isBack) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await tester.pump();
    }

    test('is as Flutter made it while VoiceOver is off', (tester) async {
      mac.hasVoiceOver = false;
      final words = text('plum');
      await tester.pumpWidget(
        page([_field('Email'), password(words, autofocus: true)]),
      );
      await _rest(tester);
      type(tester, 's');
      await _rest(tester);
      expect(words.text, 'plums');
      expect(heard(tester), ['Email []', 'Password [•••••]']);
      expect(mac.elementOf('Password').name, 'Password');
      expect(mac.isEditorInSight, isTrue);
      expect(sent(tester), isNotEmpty);
      expect(sent(tester), everyElement('plum'));
    });

    test('is in words once VoiceOver begins, and no more as it ends', (
      tester,
    ) async {
      mac.hasVoiceOver = false;
      final words = text('plum');
      await tester.pumpWidget(page([password(words, autofocus: true)]));
      await _rest(tester);
      const at2 = TextSelection.collapsed(offset: 2);
      words.selection = at2;
      await _rest(tester);
      expect(
        system(tester),
        const TextEditingValue(text: 'plum', selection: at2),
      );

      // Nothing else changes as it begins.
      mac.hasVoiceOver = true;
      await _rest(tester, 260);
      tester.testTextInput.log.clear();
      await _rest(tester);
      expect(sent(tester), everyElement(matches(r'^•*$')));
      expect(mac.isEditorInSight, isFalse);
      expect(heard(tester), ['Password, secure text field, ••••']);
      expect(words.value, const TextEditingValue(text: 'plum', selection: at2));
      expect(
        system(tester),
        const TextEditingValue(text: '••••', selection: at2),
      );
      type(tester, 'a');
      await tester.pump();
      expect(words.text, 'plaum');

      mac.hasVoiceOver = false;
      await _rest(tester);
      const at3 = TextSelection.collapsed(offset: 3);
      expect(heard(tester), ['Password [•••••]']);
      expect(
        words.value,
        const TextEditingValue(text: 'plaum', selection: at3),
      );
      expect(
        system(tester),
        const TextEditingValue(text: 'plaum', selection: at3),
      );
      expect(tester.testTextInput.isVisible, isTrue);
      type(tester, 'b');
      await tester.pump();
      expect(words.text, 'plabum');
    });

    test('asks for VoiceOver no more while the app is hidden', (tester) async {
      mac.hasVoiceOver = false;
      await tester.pumpWidget(page([password(text('plum'))]));
      await _rest(tester, 1000);
      expect(mac.asks, inInclusiveRange(4, 8));
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      mac.asks = 0;
      await _rest(tester, 1000);
      expect(mac.asks, 0);
      mac.hasVoiceOver = true;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _rest(tester, 60);
      expect(heard(tester), ['Password, secure text field, ••••']);
      mac.asks = 0;
      await _rest(tester, 1000);
      expect(mac.asks, 4);
    });

    test('asks for VoiceOver as it gets the keyboard', (tester) async {
      mac.hasVoiceOver = false;
      await tester.pumpWidget(page([_field('Email'), password(text('plum'))]));
      await _rest(tester);
      await tab(tester);
      mac.hasVoiceOver = true;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      tester.testTextInput.log.clear();
      await tester.pump(const Duration(milliseconds: 16));
      expect(sent(tester), isNotEmpty);
      expect(sent(tester), everyElement(matches(r'^•*$')));
    });

    test('takes what is typed', (tester) async {
      final words = text('plum');
      final changes = <String>[], handedIn = <String>[];
      mac.hasFields = false;
      await tester.pumpWidget(
        page([
          RawTextField(
            controller: words,
            obscureText: true,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.deny('x')],
            onChanged: changes.add,
            onSubmitted: handedIn.add,
          ),
        ]),
      );
      await tester.pump();
      type(tester, 's');
      expect(words.text, 'plums');
      type(tester, 'x');
      expect(words.text, 'plums');

      // A letter of two keys.
      type(tester, '´', isMarked: true);
      expect(words.text, 'plums´');
      expect(system(tester).composing, const TextRange(start: 5, end: 6));
      type(tester, 'é');
      expect(words.text, 'plumsé');
      expect(changes, ['plums', 'plums´', 'plumsé']);

      // In the middle: one that goes, and one in the place of two.
      final field = tester.state<EditableTextState>(find.byType(EditableText));
      void select(int from, int to) => field.userUpdateTextEditingValue(
        field.textEditingValue.copyWith(
          selection: TextSelection(baseOffset: from, extentOffset: to),
        ),
        SelectionChangedCause.keyboard,
      );
      select(1, 2);
      type(tester, '');
      expect(words.text, 'pumsé');
      select(0, 2);
      type(tester, 'b');
      expect(words.text, 'bmsé');
      expect(words.selection, const TextSelection.collapsed(offset: 1));

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? <String, Object?>{'text': 'fig '}
            : null,
      );
      await field.pasteText(SelectionChangedCause.keyboard);
      expect(words.text, 'bfig msé');
      expect(words.selection, const TextSelection.collapsed(offset: 5));

      // The app changes it, and it is handed in.
      words.value = const TextEditingValue(
        text: 'o',
        selection: TextSelection.collapsed(offset: 1),
      );
      type(tester, 'k');
      expect(words.text, 'ok');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(handedIn, ['ok']);
      expect(sent(tester), everyElement(matches(r'^•*$')));

      // And with the editor out of sight.
      await tester.tap(find.byType(RawTextField));
      await tester.pump(const Duration(milliseconds: 500));
      type(tester, '´', isMarked: true);
      mac.hasFields = true;
      await tester.pump(const Duration(seconds: 3));
      expect(sent(tester), everyElement(matches(r'^•*$')));
      type(tester, 'é');
      await tester.pump(const Duration(seconds: 2));
      await _rest(tester);
      expect(words.text, 'oké');
      expect(sent(tester), everyElement(matches(r'^•*$')));
      expect(system(tester).text, '•••');
      expect(heard(tester), ['secure text field, •••']);
    });

    test('undoes what was typed, and nothing else', (tester) async {
      final words = text('plum');
      mac.hasFields = false;
      await tester.pumpWidget(page([password(words, autofocus: true)]));
      await tester.pump(const Duration(milliseconds: 600));
      type(tester, 's');
      await tester.pump(const Duration(milliseconds: 600));
      await undo(tester);
      expect(words.text, 'plum');
      type(tester, 's');
      await tester.pump(const Duration(milliseconds: 600));
      mac.hasFields = true;
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      type(tester, 't');
      expect(words.text, 'plumst');
      await tester.pump(const Duration(seconds: 1));
      await undo(tester);
      expect(words.text, 'plums');
      await undo(tester);
      expect(words.text, 'plum');
      await undo(tester);
      expect(words.text, 'plum');
      await undo(tester, isBack: true);
      expect(words.text, 'plums');
      await undo(tester, isBack: true);
      expect(words.text, 'plumst');
      expect(sent(tester), everyElement(matches(r'^•*$')));
    });

    test('undoes so as well where it is shown before that', (tester) async {
      final words = text('plum');
      mac.hasFields = false;
      await tester.pumpWidget(page([password(words, autofocus: true)]));
      await tester.pump(const Duration(milliseconds: 20));
      type(tester, 's');
      await tester.pumpWidget(
        page([password(words, isHidden: false, autofocus: true)]),
      );
      expect(system(tester).text, 'plums');
      await tester.pump(const Duration(seconds: 1));
      type(tester, 't');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 3; i++) {
        await undo(tester);
        expect(words.text, 'plums');
      }
    });

    test('keeps its text to itself from the moment a screen reader comes', (
      tester,
    ) async {
      final words = text('plum');
      await tester.pumpWidget(page([password(words, autofocus: true)]));
      await tester.pump(const Duration(seconds: 1));
      expect(system(tester).text, 'plum');
      tester.testTextInput.log.clear();
      final reader = tester.ensureSemantics();
      await tester.pump();
      expect(sent(tester).first, '••••');
      type(tester, 's');
      expect(words.text, 'plums');
      await _rest(tester);
      expect(heard(tester), ['Password, secure text field, •••••']);
      expect(tester.testTextInput.isVisible, isTrue);

      // And an ordinary one again when it goes.
      reader.dispose();
      await _rest(tester);
      expect(system(tester).text, 'plums');
      type(tester, 't');
      expect(words.text, 'plumst');
    }, hasReader: false);

    test('leaves none for the field that had the keyboard last', (
      tester,
    ) async {
      final name = text('');
      await tester.pumpWidget(
        page([
          _field('Name', controller: name),
          password(text('plum')),
          password(text('')),
        ]),
      );
      await _rest(tester);
      mac.follow();
      await tab(tester);
      await tester.enterText(find.byType(EditableText).first, 'fig');
      await tester.pump();
      mac.follow();
      expect(mac.client?.getSemanticsData().value, 'fig');
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        final had = <String?>[];
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          mac.follow();
          had.add(mac.client?.getSemanticsData().value);
        }
        expect(had.last, isNull);
        expect(had, contains(['••••', '•'][i]));
        expect(tester.testTextInput.isVisible, isTrue);
        expect(heard(tester), [
          'Name [fig]',
          'Password, secure text field, ••••',
          'Password, secure text field',
        ]);
      }
      expect(sent(tester), isNot(contains('plum')));
    });

    test('takes no keyboard where it is shown by the keyboard', (tester) async {
      final words = text('plum');
      Widget form({required bool isHidden}) =>
          page([password(words, isHidden: isHidden), _button('Show')]);
      await tester.pumpWidget(form(isHidden: true));
      await _rest(tester);
      await tab(tester);
      await tab(tester);
      await _rest(tester);
      mac.follow();
      for (final isHidden in [false, true, false]) {
        await tester.pumpWidget(form(isHidden: isHidden));
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          mac.follow();
          expect(mac.client, isNull);
        }
        expect(heard(tester), [
          isHidden ? 'Password, secure text field, ••••' : 'Password [plum]',
          'Show',
        ]);
        expect(tester.testTextInput.isVisible, isFalse);
      }
    });

    test('is heard so where nothing can be typed in it', (tester) async {
      await tester.pumpWidget(
        page([
          _field(
            'Password',
            isHidden: true,
            isReadOnly: true,
            controller: text('plum'),
          ),
        ]),
      );
      await _rest(tester);
      expect(heard(tester), ['Password, secure text field, ••••']);
    });

    test('can be typed in where the system has no text field', (tester) async {
      mac.hasFields = false;
      await tester.pumpWidget(page([password(text(''), autofocus: true)]));
      await tester.pump(const Duration(seconds: 3));
      await _rest(tester);
      expect(tester.testTextInput.isVisible, isTrue);
      expect(heard(tester), ['Password, secure text field']);
    });

    test('says how long the text is once the typing rests', (tester) async {
      final words = text('');
      await tester.pumpWidget(page([password(words)]));
      await _rest(tester);
      await tab(tester);
      _said(tester);
      for (final typed in ['p', 'pl', 'plu', 'plum']) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: typed,
            selection: TextSelection.collapsed(offset: typed.length),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(words.text, 'plum');
      expect(_said(tester), isEmpty);
      await _rest(tester);
      expect(_said(tester), ['••••']);
      await _rest(tester);
      expect(_said(tester), isEmpty);
    });

    test('is a text field while it is shown, and has the keyboard with each '
        'change', (tester) async {
      final words = text('plum');
      await tester.pumpWidget(page([password(words, autofocus: true)]));
      await _rest(tester);
      mac.take();
      for (final isHidden in [false, true, false, true]) {
        final shown = tester.testTextInput.log
            .where((call) => call.method == 'TextInput.show')
            .length;
        await tester.pumpWidget(
          page([password(words, isHidden: isHidden, autofocus: true)]),
        );
        // First comes a text field that takes the keyboard.
        for (var frame = 0; isHidden && frame < 2; frame++) {
          expect(heard(tester).single, startsWith('Password ['));
          expect(heard(tester).single, isNot(contains('plum')));
          await tester.pump();
        }
        expect(heard(tester), [
          isHidden ? 'Password, secure text field, ••••' : 'Password []',
        ]);
        await _rest(tester);
        expect(heard(tester), [
          isHidden ? 'Password, secure text field, ••••' : 'Password [plum]',
        ]);
        expect(mac.take(), hasLength(1));
        expect(
          tester.testTextInput.log
              .where((call) => call.method == 'TextInput.show')
              .length,
          greaterThan(shown),
        );
        expect(tester.testTextInput.isVisible, isTrue);
      }
    });

    test('is heard where a button stands in it', (tester) async {
      await tester.pumpWidget(
        page([
          RawInputDecorator(
            labelText: 'Password',
            builder: (context, parts) => parts.control,
            child: RawTextField(
              controller: text('plum'),
              obscureText: true,
              builder: (context, details) => Row(
                children: [
                  Expanded(child: details.editableText),
                  _button('Show'),
                ],
              ),
            ),
          ),
        ]),
      );
      await _rest(tester);
      expect(heard(tester), ['Password, secure text field, ••••', 'Show']);
    });

    test('can be a code', (tester) async {
      Widget code({required bool isHidden}) => page([
        RawOtpField(
          length: 4,
          obscureText: isHidden,
          semanticLabel: 'Code',
          slotBuilder: (context, slot) => const SizedBox.square(dimension: 20),
        ),
      ]);
      await tester.pumpWidget(code(isHidden: true));
      await _rest(tester);
      expect(heard(tester), ['Code, secure text field']);
      await tester.pumpWidget(code(isHidden: false));
      await _rest(tester);
      expect(heard(tester), ['Code []']);
    });

    for (final (where, platform, hasReader) in [
      ('on Windows', TargetPlatform.windows, true),
      ('on an iPhone', TargetPlatform.iOS, true),
    ]) {
      test(
        'is a text field $where',
        (tester) async {
          await tester.pumpWidget(
            page([password(text('plum'), autofocus: true)]),
          );
          expect(tester.testTextInput.isVisible, isTrue);
          await _rest(tester);
          expect(heard(tester), ['Password [••••]']);
          expect(mac.asked, isFalse);
        },
        platform: platform,
        hasReader: hasReader,
      );
    }

    test('gets the keyboard at once without a screen reader', (tester) async {
      await tester.pumpWidget(page([password(text('plum'), autofocus: true)]));
      expect(tester.testTextInput.isVisible, isTrue);
      await _rest(tester);
      expect(mac.asked, isFalse);
      expect(mac.isEditorInSight, isTrue);
    }, hasReader: false);
  });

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

  test('a button that changes the text of a field keeps the keyboard', (
    tester,
  ) async {
    final words = TextEditingController(text: 'plum');
    addTearDown(words.dispose);
    await tester.pumpWidget(
      page([_field('Fruit', controller: words), _button('Clear', words.clear)]),
    );
    await _rest(tester);
    await tab(tester);
    await tab(tester);
    await _rest(tester);
    expect(mac.take(), contains('Clear'));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    mac.hasKeyboard = true;
    await _rest(tester);
    expect(words.text, isEmpty);
    expect(mac.hasKeyboard, isFalse);
    expect(mac.take(), ['Clear'], reason: 'VoiceOver stands there again');

    // One that is typed in has it rightly.
    await tester.tap(find.byType(RawTextField));
    await _rest(tester);
    expect(tester.testTextInput.isVisible, isTrue);
    words.text = 'fig';
    mac.hasKeyboard = true;
    await _rest(tester);
    expect(mac.hasKeyboard, isTrue);
  });

  test('nothing is asked without a field', (tester) async {
    await tester.pumpWidget(page([const Text('Email')]));
    await _rest(tester);
    expect(mac.asked, isFalse);
  });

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
    await _rest(tester, 1000);
    expect(mac.take(), isEmpty);
    mac.catchUp();
    await _rest(tester, 9000);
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

  // As a combobox says on its field whether the list is open.
  test('a text field in a part that says more of it is named and gone to', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            _field('Title'),
            MergeSemantics(
              child: Semantics(
                expanded: false,
                child: Semantics(
                  container: true,
                  child: const RawTextField(hintText: 'City'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await _rest(tester);
    expect(mac.names, ['Title', 'City']);
    await tab(tester);
    await _rest(tester);
    mac.take();
    await tab(tester);
    await _rest(tester);
    expect(mac.wentTo, 'City');
  });

  test('VoiceOver is sent nowhere while it is off', (tester) async {
    mac.hasVoiceOver = false;
    await tester.pumpWidget(page([_field('Title'), _field('City')]));
    await _rest(tester);
    await tab(tester);
    await tab(tester);
    expect(mac.take(), isEmpty);
    expect(mac.names, ['Title', 'City']);
    mac.hasVoiceOver = true;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tab(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    expect(mac.take(), hasLength(1));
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
        // The next one is empty, or has another text.
        for (final isBack in [true, true, false, false]) {
          await tab(tester, isBack: isBack);
          expect(mac.elementOf('Title').text, 'pear');
          expect(mac.elementOf('City').text, 'elm');
        }
        expect(mac.filledTyped, isFalse);
      });

      test('no field has a letter of a password as the keyboard moves', (
        tester,
      ) async {
        HiddenText.reset();
        await begin(tester);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
        mac.came();
        final strayed = mac.elementOf('City').text;
        expect(strayed, isOn ? matches(r'^•*$') : 'plum');
        await tester.pump();
        // The first look, after a thousandth of a second.
        await tester.pump(const Duration(milliseconds: 1));
        if (!isOn) expect(mac.elementOf('City').text, 'elm');
        await _rest(tester);
        expect(mac.elementOf('City').text, 'elm');
        expect(mac.elementOf('Title').text, 'pear');
      });
    });
  }

  test('a field has the text of the next one as long as it has its name', (
    tester,
  ) async {
    await tester.pumpWidget(
      page([
        _field('Title', controller: text('pear')),
        _field('City', controller: text('elm')),
      ]),
    );
    await _rest(tester);
    await tab(tester);
    await tab(tester);
    mac.client = mac.nodeOf('City');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    mac.came();
    final city = mac.elementOf('City');
    final had = <(String, String)>{};
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      had.add((city.name, city.text));
      // VoiceOver may take some time to ask.
      if (i == 10) expect(city.name, 'Title');
    }
    expect(had, {('Title', 'pear'), ('City', 'elm')});
  });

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

  test('VoiceOver comes to the password it begins over, whenever it asks', (
    tester,
  ) async {
    HiddenText.reset();
    mac.hasVoiceOver = false;
    await tester.pumpWidget(
      page([
        _field('Title', controller: text('fig')),
        _field(
          'Word',
          isHidden: true,
          controller: text('plum'),
          autofocus: true,
        ),
      ]),
    );
    await _rest(tester, 1000);
    expect(mac.said, isNull);
    mac.hasVoiceOver = true;
    // It takes its time, and then asks the app what has the keyboard.
    await _rest(tester, 30000);
    expect(mac.answered, startsWith('Word'));
  });

  group('the app says where the keyboard is', () {
    test('for as long as it is there', (tester) async {
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      expect(mac.said, isNull);
      for (final name in ['Save', 'Send', 'Save']) {
        await tab(tester);
        expect(mac.answered, name);
        await _rest(tester, 5000);
        expect(mac.answered, name);
      }
      FocusManager.instance.primaryFocus!.unfocus();
      await _rest(tester);
      expect(mac.said, isNull);
    });

    // Other programs ask as well, and the system never answers by itself again.
    test('also once VoiceOver has ended', (tester) async {
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      await tab(tester);
      mac.hasVoiceOver = false;
      await tab(tester);
      expect(mac.answered, 'Send');
    });

    test('and looks for that seldom at rest, and not behind other apps', (
      tester,
    ) async {
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      await tab(tester);
      Future<int> looks([int seconds = 10]) async {
        mac.looks = 0;
        await _rest(tester, seconds * 1000);
        return mac.looks;
      }

      await looks();
      expect(await looks(), inInclusiveRange(80, 105));
      // A menu or a panel opens after a key or a click.
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      expect(await looks(1), greaterThan(45));
      await looks();
      await tester.tapAt(const Offset(700, 500));
      expect(await looks(1), greaterThan(45));
      void become(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      // As the system has it: no window has the keyboard then.
      mac.view = null;
      become(AppLifecycleState.inactive);
      await _rest(tester);
      expect(mac.said, isNull);
      await looks(2);
      expect(await looks(), 0);
      mac.view = 'The first';
      become(AppLifecycleState.resumed);
      await _rest(tester);
      expect(mac.answered, 'Save');

      mac.hasVoiceOver = false;
      await _rest(tester);
      expect(await looks(), inInclusiveRange(9, 11));
      // A panel has it, and then the page again.
      mac.view = null;
      await _rest(tester, 1100);
      expect(mac.said, isNull);
      mac.view = 'The first';
      await _rest(tester, 1400);
      expect(mac.answered, 'Save');
      // And as often as before, once VoiceOver is back.
      mac.hasVoiceOver = true;
      await _rest(tester, 1100);
      expect(await looks(), greaterThan(80));
    });

    test('also under a menu, which has the keyboard for a moment', (
      tester,
    ) async {
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      await tab(tester);
      expect(mac.take(), ['Save']);
      mac.isInMenu = true;
      await _rest(tester, 3000);
      expect(mac.answered, 'Save');
      expect(mac.take(), isEmpty);
      // Then VoiceOver is back with it.
      mac.isInMenu = false;
      await _rest(tester);
      expect(mac.answered, 'Save');
      expect(mac.take(), ['Save']);
      // What goes meanwhile isn't named any more, and nothing else is.
      mac.isInMenu = true;
      await _rest(tester);
      await tester.pumpWidget(page([_button('Send')]));
      await _rest(tester);
      expect(mac.said, isNull);
      expect(mac.take(), isEmpty);
    });

    test('and says nothing that the system knows, without VoiceOver', (
      tester,
    ) async {
      mac.hasVoiceOver = false;
      await tester.pumpWidget(page([_button('Save')]));
      await _rest(tester);
      await tab(tester);
      expect(mac.said, isNull);
    });

    test('with its new element, as the part moves on the page', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      const key = GlobalObjectKey('Save');
      Widget save() => RawButton(
        key: key,
        focusNode: node,
        onPressed: () {},
        builder: (context, states, _) => const Text('Save'),
      );
      await tester.pumpWidget(page([save(), _button('Send')]));
      await _rest(tester);
      node.requestFocus();
      await _rest(tester);
      expect(mac.take(), ['Save']);
      final before = mac.said;
      await tester.pumpWidget(
        page([
          _button('Send'),
          Semantics(container: true, explicitChildNodes: true, child: save()),
        ]),
      );
      // The system makes another element for that, and not at once.
      await tester.pump(const Duration(milliseconds: 20));
      mac.catchUp(anew: [mac.nodeOf('Save')]);
      await _rest(tester);
      expect(mac.answered, 'Save');
      expect(mac.said, isNot(before));
      expect(mac.said, mac.elementOf('Save'));
      // VoiceOver may be somewhere else by now.
      expect(mac.take(), isEmpty);
    });

    for (final (what, next) in [
      ('something else of the system', null),
      ('another of its windows', 'The second'),
    ]) {
      test('and not while $what has it', (tester) async {
        await tester.pumpWidget(page([_button('Save'), _button('Send')]));
        await _rest(tester);
        await tab(tester);
        expect(mac.take(), ['Save']);
        // Nothing tells Flutter of it.
        mac.view = next;
        await tester.pump(const Duration(milliseconds: 20));
        expect(mac.said, isNull);
        await _rest(tester, 1000);
        expect(mac.said, isNull);
        expect(mac.take(), isEmpty);
        mac.view = 'The first';
        await _rest(tester);
        expect(mac.answered, 'Save');
        expect(mac.take(), ['Save']);
      });
    }

    for (final (what, change)
        in <(String, Future<void> Function(WidgetTester))>[
          (
            'a part that is taken away',
            (tester) => tester.pumpWidget(page([const Text('Saved')])),
          ),
          (
            'a page that is left',
            (tester) => tester.pumpWidget(const SizedBox()),
          ),
          (
            'a page that another one comes over',
            (tester) async {
              Navigator.of(tester.element(find.text('Save'))).push(
                PageRouteBuilder<void>(
                  pageBuilder: (context, _, _) => const Text('Another'),
                ),
              );
              await tester.pump();
              await tester.pump();
            },
          ),
        ]) {
      test('and never $what', (tester) async {
        await tester.pumpWidget(page([_button('Save'), _button('Send')]));
        await _rest(tester);
        await tab(tester);
        expect(mac.answered, 'Save');
        await change(tester);
        // With the very change, and not a moment later.
        expect(mac.said, isNull);
        await _rest(tester);
        expect(mac.answered, isNot('Save'));
      });
    }

    test('and nothing once the semantics are off', (tester) async {
      final reading = tester.ensureSemantics();
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      await tab(tester);
      expect(mac.answered, 'Save');
      reading.dispose();
      expect(SemanticsBinding.instance.semanticsEnabled, isFalse);
      expect(mac.said, isNull);
      await _rest(tester, 1000);
      expect(mac.said, isNull);
      // And again as they come back, before the keyboard moves. VoiceOver looks
      // for that itself as it begins.
      mac.take();
      final again = tester.ensureSemantics();
      await _rest(tester);
      expect(mac.answered, 'Save');
      expect(mac.take(), isEmpty);
      await tab(tester);
      expect(mac.answered, 'Send');
      again.dispose();
      await tester.pump();
    }, hasReader: false);

    test('however long the system takes', (tester) async {
      await tester.pumpWidget(
        page([_field('Title'), _button('Save'), _field('City')]),
      );
      await _rest(tester);
      await tab(tester);
      expect(mac.answered, 'Title');
      // A Mac that is busy has the new elements a second later.
      mac.keepsUp = false;
      await tester.pumpWidget(
        page([
          _field('Title'),
          _button('Save'),
          _field('City'),
          _button('Send'),
        ]),
      );
      await tab(tester);
      await _rest(tester, 1000);
      expect(mac.said, isNull);
      mac.catchUp();
      await _rest(tester, 2500);
      expect(mac.answered, 'Save');
      expect(mac.names, containsAll(['Title', 'City']));
    });

    test('and with the name of each field, if it takes long', (tester) async {
      await tester.pumpWidget(
        page([_field('Title', controller: text('fig')), _field('City')]),
      );
      await _rest(tester);
      await tab(tester);
      mac.came();
      await tab(tester);
      mac.came();
      mac.keepsUp = false;
      await tester.pumpWidget(
        page([
          _field('Title', controller: text('plum')),
          _field('City'),
          _button('Send'),
        ]),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await _rest(tester, 1000);
      mac.catchUp();
      await _rest(tester, 2500);
      expect(mac.answered, 'Title');
      expect(mac.elementOf('Title').text, 'plum');
      expect(mac.names, ['Title', 'City']);
    });

    // As a text field of the system's gives the keyboard to another view.
    test('though nothing of Flutter\'s has it for a moment', (tester) async {
      await tester.pumpWidget(page([_button('Save'), _button('Send')]));
      await _rest(tester);
      // At any moment of the first third of a second.
      for (var at = 0; at < 320; at += 3) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        for (var i = 0; i < at; i++) {
          await tester.pump(const Duration(milliseconds: 1));
        }
        mac.view = null;
        await tester.pump(const Duration(milliseconds: 3));
        mac.view = 'The first';
        await _rest(tester, 600);
        expect(mac.answered, at.isEven ? 'Save' : 'Send', reason: '$at ms');
      }
    });

    // The system has no answer of its own then.
    test('in a window that opens once another one has said it', (tester) async {
      mac.hasAnswered = true;
      await tester.pumpWidget(
        page([_field('Title'), _field('City', autofocus: true)]),
      );
      await _rest(tester);
      expect(mac.answered, 'City');
    });

    // Dart begins anew, and the app still says what it was told before.
    test('and nothing of before a hot restart', (tester) async {
      final old = SemanticsNode();
      mac
        ..hasAnswered = true
        ..said = _Element(old, 'Old');
      final reading = tester.ensureSemantics();
      await tester.pumpWidget(page([_button('Save')]));
      await _rest(tester);
      expect(mac.said, isNull);
      // What the system would say is only true for a moment.
      final left = mac.left;
      await _rest(tester);
      expect(mac.left, greaterThan(left + 2));
      await tab(tester);
      expect(mac.answered, 'Save');
      reading.dispose();
      await tester.pump();
    }, hasReader: false);

    test('where the app has moved it, after another window', (tester) async {
      final nodes = [FocusNode(), FocusNode()];
      for (final node in nodes) {
        addTearDown(node.dispose);
      }
      await tester.pumpWidget(
        page([
          _field('Title', focusNode: nodes[0]),
          _field('City', focusNode: nodes[1]),
        ]),
      );
      await _rest(tester);
      nodes[0].requestFocus();
      await _rest(tester);
      mac.view = null;
      await _rest(tester);
      // As with what was chosen in the panel.
      nodes[1].requestFocus();
      await _rest(tester);
      expect(mac.said, isNull);
      mac.view = 'The first';
      await _rest(tester);
      expect(mac.answered, 'City');
      mac.view = null;
      await _rest(tester);
      nodes[1].unfocus();
      await _rest(tester);
      mac.view = 'The first';
      await _rest(tester);
      expect(mac.said, isNull);
    });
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

  test('the field typed in before has the name of the next one until VoiceOver '
      'was told of that', (tester) async {
    await tester.pumpWidget(
      page([
        _field('Title'),
        _field('City'),
        _field('Password', isHidden: true),
        _field('From elsewhere'),
      ]),
    );
    await _rest(tester);
    mac.follow();
    Future<List<String>> lent(String field) async {
      final names = <String>{};
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        names.add(mac.elementOf(field).name);
      }
      return names.toList();
    }

    await tab(tester);
    await tester.enterText(find.byType(EditableText).first, 'fig');
    await _rest(tester);
    mac.follow();
    expect(mac.client, mac.nodeOf('Title'));
    expect(await lent('Title'), ['City', 'Title']);
    // A password is a text field first, which hasn't the keyboard.
    expect(await lent('Title'), ['Title', 'Password']);
    expect(mac.elementOf('Title').name, 'Title');

    // A name from elsewhere stays.
    mac.name(mac.elementOf('Title'), 'From Flutter');
    expect(await lent('Title'), ['From Flutter']);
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
    await _rest(tester, 200);
    expect(mac.take(), isEmpty);
    expect(mac.answered, 'Cancel');
    await _rest(tester, 800);
    expect(mac.take(), ['Delete this photo?']);
    // VoiceOver alone was brought there.
    expect(mac.answered, 'Cancel');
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
    expect(mac.said, isNull);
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
