// The Mac's elements are made here, with no app or window.
@TestOn('vm')
library;

import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/apple_messages.dart';
import 'package:ui_core/src/internal/desktop_semantics.dart';
import 'package:ui_core/src/internal/mac_elements.dart';
import 'package:ui_core/src/internal/mac_elements_native.dart';
import 'package:ui_core/src/internal/mac_reader.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

(bool, String) _passwordRole() => (
  says(appleClass('NSThread'), 'isMainThread'),
  macElementsWithoutApp().secureField,
);

AppleObject _new(String name) =>
    ask(ask(appleClass(name), 'new'), 'autorelease');

AppleObject _proxy(AppleObject target, String protocol) {
  final runtime = DynamicLibrary.process();
  final named = runtime
      .lookupFunction<
        AppleObject Function(Pointer<Uint8>),
        AppleObject Function(Pointer<Uint8>)
      >('objc_getProtocol');
  final checker = runtime
      .lookupFunction<
        AppleObject Function(
          AppleObject,
          AppleObject,
          AppleObject,
          AppleObject,
        ),
        AppleObject Function(AppleObject, AppleObject, AppleObject, AppleObject)
      >('objc_msgSend');
  final type = withText(protocol, named);
  expect(type, isNot(nullptr));
  return checker(
    appleClass('NSProtocolChecker'),
    messageName('protocolCheckerWithTarget:protocol:'),
    target,
    type,
  );
}

class _Window extends TestFlutterView {
  _Window(TestFlutterView first)
    : super(
        view: first,
        platformDispatcher: first.platformDispatcher,
        display: first.display,
      );

  @override
  int get viewId => 1;
}

// The Mac has caught up with Flutter and gives each node its own element.
class _Mac implements MacElements {
  @override
  bool hasVoiceOver = true;

  @override
  bool hasAnswered = false;

  @override
  Object? view = 0;

  int asked = 0;

  @override
  int? numberOf(Object view) {
    asked++;
    return view is int ? view : null;
  }

  @override
  bool get isInMenu => false;

  @override
  List<Object> pagesOf(int number) => [
    for (final window in WidgetsBinding.instance.renderViews)
      if (window.flutterView.viewId == number)
        ?window.owner?.semanticsOwner?.rootSemanticsNode,
  ];

  int walks = 0;

  @override
  List<Object> pagesIn(Object view) {
    walks++;
    return pagesOf(view as int);
  }

  @override
  List<Object> childrenOf(Object element) => [
    for (final child in (element as SemanticsNode).debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    ))
      if (!child.isMergedIntoParent) child,
  ];

  bool hasTitle = true;
  final _names = <Object, String>{};

  @override
  String nameOf(Object element) {
    final data = (element as SemanticsNode).getSemanticsData();
    if (isField(element)) return _names[element] ?? '';
    if (!hasTitle && data.label == 'Progress') return '';
    return data.label.isEmpty ? data.tooltip : data.label;
  }

  // The Mac hasn't made its element yet.
  SemanticsNode? missing;

  @override
  bool isField(Object element) {
    if (element == missing) return false;
    final flags = (element as SemanticsNode).getSemanticsData().flagsCollection;
    return flags.isTextField && !flags.isReadOnly;
  }

  @override
  void name(Object element, String name) => _names[element] = name;

  @override
  void fill(Object element, String text) {}

  String? focus;
  final heard = <String>[];

  @override
  void answer(Object? element) {
    hasAnswered = true;
    focus = element == null ? null : nameOf(element);
  }

  @override
  void goTo(Object element) => heard.add(nameOf(element));

  SemanticsNode? client;

  @override
  Object? typedIn(int number) => client;

  @override
  bool takeKeyboard(int number) => false;

  @override
  bool hideEditor() => true;

  @override
  String get secureField => 'secure text field';
}

Widget _button(String name, FocusNode focus) => RawButton(
  focusNode: focus,
  onPressed: () {},
  builder: (context, states, _) => Text(name),
);

void main() {
  setUpAll(() {
    if (Platform.isMacOS) {
      DynamicLibrary.open('/System/Library/Frameworks/AppKit.framework/AppKit');
    }
  });

  testWidgets('a password needs no AppKit away from the main thread', (
    tester,
  ) async {
    final role = await tester.runAsync(() => Isolate.run(_passwordRole));
    expect(role, (false, ''));
  }, skip: !Platform.isMacOS);

  testWidgets('only a proxy that offers children is asked for them', (
    tester,
  ) async {
    final target = _new('NSView');
    final page = _proxy(target, 'NSAccessibility');
    final other = _proxy(target, 'NSObject');
    const children = 'accessibilityChildren';
    final selector = messageName(children);
    expect(saysOf(page, 'respondsToSelector:', selector), isTrue);
    expect(saysOf(other, 'respondsToSelector:', selector), isFalse);
    expect(knowsAppleMessage(page, children), isTrue);
    expect(knowsAppleMessage(other, children), isFalse);
    expect(macElementsWithoutApp().childrenOf(other), isEmpty);
  }, skip: !Platform.isMacOS);

  testWidgets('an answer does not keep the window alive', (tester) async {
    expect(appleConstant('NSApp'), nullptr);
    final view = _new('NSView');
    final mac = macElementsWithoutApp(view);
    final notes = ask(
      ask(appleClass('NSThread'), 'mainThread'),
      'threadDictionary',
    );
    final key = write('ui_core.answers');
    expect(askOf(notes, 'objectForKey:', key), nullptr);
    try {
      mac.answer(_new('NSButtonCell'));
      final answer = askOf(notes, 'objectForKey:', key);
      expect(answer, isNot(view));
      expect(ask(answer, 'pointerValue'), view);
    } finally {
      give(notes, 'removeObjectForKey:', key);
    }
  }, skip: !Platform.isMacOS);

  late _Mac mac;
  void test(String what, Future<void> Function(WidgetTester) body) =>
      testWidgets(what, (tester) async {
        MacReader.elements = mac = _Mac();
        try {
          await tester.pumpWidget(const SizedBox());
          await body(tester);
        } finally {
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(milliseconds: 400));
          MacReader.elements = null;
        }
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  FocusNode keyboard() {
    final node = FocusNode();
    addTearDown(node.dispose);
    return node;
  }

  test('a panel gets the focus promptly after VoiceOver stops', (tester) async {
    final save = keyboard();
    await tester.pumpWidget(harness(_button('Save', save)));
    save.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(mac.focus, 'Save');
    mac.hasVoiceOver = false;
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Save'));
    mac.view = null;
    await tester.pump(const Duration(milliseconds: 100));
    expect(mac.focus, isNull);
  });

  test('each window gets its own focus back', (tester) async {
    final second = _Window(tester.view);
    Widget button(String name, bool focused) => Semantics(
      container: true,
      button: true,
      focused: focused,
      label: name,
      textDirection: TextDirection.ltr,
      child: const SizedBox.expand(),
    );

    Future<void> windows({bool save = false, bool send = false}) async {
      await tester.pumpWidget(
        ViewAnchor(
          view: View(view: second, child: button('Send', send)),
          child: button('Save', save),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }

    await windows();
    RawDesktopSemantics.ensure();
    await windows(save: true);
    expect(mac.focus, 'Save');
    mac.view = 1;
    await windows(save: true, send: true);
    expect(mac.focus, 'Send');
    mac.view = 0;
    await tester.pump(const Duration(seconds: 1));
    expect(mac.focus, 'Save');
    expect(mac.heard, ['Save', 'Send', 'Save']);
    await tester.pumpWidget(const SizedBox());
    RawDesktopSemantics.ensure();
  });

  test('a window in another engine is left to that engine', (tester) async {
    final save = keyboard();
    await tester.pumpWidget(harness(_button('Save', save)));
    save.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(mac.focus, 'Save');
    mac.view = Object();
    await tester.pump(const Duration(milliseconds: 100));
    expect(mac.focus, isNull);
    mac.asked = 0;
    await tester.pump(const Duration(seconds: 8));
    expect(mac.asked, 0);
  });

  for (final opens in [true, false]) {
    test(
      'a read-only field ${opens ? 'that opens a list' : 'without an action'} gets the focus',
      (tester) async {
        final field = keyboard();
        await tester.pumpWidget(
          harness(
            MergeSemantics(
              child: Semantics(
                label: 'Date',
                child: RawTextField(
                  focusNode: field,
                  readOnly: true,
                  onTap: opens ? () {} : null,
                ),
              ),
            ),
          ),
        );
        field.requestFocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(field.hasFocus, isTrue);
        expect(mac.heard, ['Date']);
        expect(mac.focus, 'Date');
      },
    );
  }

  test('a button named by its tooltip gets the focus', (tester) async {
    final button = keyboard();
    await tester.pumpWidget(
      harness(
        RawButton(
          focusNode: button,
          onPressed: () {},
          builder: (context, states, _) => Semantics(
            tooltip: 'Print',
            child: const SizedBox.square(dimension: 32),
          ),
        ),
      ),
    );
    button.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(button.hasFocus, isTrue);
    expect(mac.heard, ['Print']);
    expect(mac.focus, 'Print');
  });

  test('changes beside the focus leave its element alone', (tester) async {
    final save = keyboard();
    Widget page(int percent) =>
        harness(Column(children: [_button('Save', save), Text('$percent%')]));
    await tester.pumpWidget(page(0));
    save.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(mac.focus, 'Save');
    mac.walks = 0;
    for (var i = 1; i <= 40; i++) {
      await tester.pumpWidget(
        page(i),
        duration: const Duration(milliseconds: 16),
      );
    }
    expect(mac.walks, 0);
    expect(mac.focus, 'Save');
  });

  for (final hasTitle in [true, false]) {
    test(
      'a dialog ${hasTitle ? 'returns to its button' : 'announces its missing title'} while a field changes',
      (tester) async {
        final save = keyboard();
        final text = TextEditingController();
        addTearDown(text.dispose);
        mac.hasTitle = hasTitle;
        await tester.pumpWidget(harness(const SizedBox()));
        RawDesktopSemantics.ensure();
        await tester.pumpWidget(
          harness(
            Semantics(
              container: true,
              scopesRoute: true,
              explicitChildNodes: true,
              child: Column(
                children: [
                  Semantics(
                    container: true,
                    namesRoute: true,
                    child: const Text('Progress'),
                  ),
                  RawTextField(controller: text),
                  _button('Save', save),
                ],
              ),
            ),
          ),
        );
        save.requestFocus();
        await tester.pump();
        for (var i = 0; i < 17; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        if (hasTitle) expect(mac.focus, 'Progress');
        for (var i = 1; i <= 40; i++) {
          text.text = '$i%';
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(
          tester.takeAnnouncements().map((one) => one.message),
          hasTitle ? <String>[] : ['Progress'],
        );
        expect(mac.focus, 'Save');
      },
    );
  }

  test('a field is named at once while another is still waited for', (
    tester,
  ) async {
    Widget page(String first, String next) => harness(
      Column(
        children: [
          for (final name in [first, next])
            MergeSemantics(
              child: Semantics(label: name, child: const RawTextField()),
            ),
        ],
      ),
    );
    await tester.pumpWidget(page('From', 'To'));
    await tester.pump(const Duration(milliseconds: 400));
    SemanticsNode field(Finder Function(Finder) which) =>
        tester.getSemantics(which(find.byType(MergeSemantics)));
    final first = field((all) => all.first);
    mac.missing = field((all) => all.last);
    await tester.pumpWidget(page('From', 'Towards'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpWidget(page('Start', 'Towards'));
    await tester.pump(const Duration(milliseconds: 20));
    expect(mac.nameOf(first), 'Start');
  });

  test('the field just left gets its name back while the page changes', (
    tester,
  ) async {
    final first = keyboard(), next = keyboard();
    Widget field(String name, FocusNode node) => MergeSemantics(
      child: Semantics(
        label: name,
        child: RawTextField(focusNode: node),
      ),
    );
    Widget page(int percent) => harness(
      Column(
        children: [field('From', first), field('To', next), Text('$percent%')],
      ),
    );
    await tester.pumpWidget(page(0));
    first.requestFocus();
    await tester.pump();
    await tester.enterText(find.byType(EditableText).first, 'Oslo');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final from = mac.client = tester.getSemantics(
      find.byType(MergeSemantics).first,
    );
    expect(mac.nameOf(from), 'From');
    next.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(mac.nameOf(from), 'To');
    for (var i = 1; i <= 40; i++) {
      await tester.pumpWidget(
        page(i),
        duration: const Duration(milliseconds: 16),
      );
    }
    expect(mac.nameOf(from), 'From');
  });

  testWidgets('a field cell brings the editor into view in time to hide it', (
    tester,
  ) async {
    final cell = _new('NSTextFieldCell');
    giveBool(cell, 'setEditable:', value: true);
    final view = _new('NSView');
    give(
      view,
      'setAccessibilityChildren:',
      askOf(appleClass('NSArray'), 'arrayWithObject:', cell),
    );
    final editor = _new('NSView');
    giveBool(editor, 'setAccessibilityElement:', value: true);
    var asks = 0;
    final mac = macElementsWithoutApp(view, () => ++asks == 1 ? null : editor);
    final element = mac.pagesIn(view).single as AppleObject;
    expect(mac.isField(element), isTrue);
    expect(isKind(element, appleClass('NSTextField')), isFalse);
    expect(says(editor, 'isAccessibilityElement'), isTrue);
    expect(mac.hideEditor(), isTrue);
    expect(says(editor, 'isAccessibilityElement'), isFalse);
  }, skip: !Platform.isMacOS);

  test('a heading replaced before it is read leaves the first button audible', (
    tester,
  ) async {
    final save = keyboard();
    Widget page(String title) => harness(
      Semantics(
        container: true,
        scopesRoute: true,
        explicitChildNodes: true,
        child: Column(
          children: [
            Semantics(
              key: ValueKey(title),
              container: true,
              header: true,
              child: Text(title),
            ),
            _button('Save', save),
          ],
        ),
      ),
    );
    await tester.pumpWidget(harness(const SizedBox()));
    RawDesktopSemantics.ensure();
    await tester.pumpWidget(page('Loading'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(page('Settings'));
    save.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 400));
    expect(mac.focus, 'Save');
    expect(mac.heard, ['Save']);
    expect(tester.takeAnnouncements(), isEmpty);
  });
}
