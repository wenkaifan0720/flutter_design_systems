// What a field with a list does with the user's own text: a combo box that takes
// other values, and a search box with suggestions.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

const _sizes = [
  Fluent2Option(10.0, '10'),
  Fluent2Option(10.5, '10.5'),
  Fluent2Option(12.0, '12'),
];

class _FontSize extends StatefulWidget {
  const _FontSize({this.empty});

  final String? empty;

  @override
  State<_FontSize> createState() => _FontSizeState();
}

class _FontSizeState extends State<_FontSize> {
  double size = 12;
  final did = <double>[];

  @override
  Widget build(BuildContext context) => Fluent2Combobox<double>(
    semanticLabel: 'Font size',
    options: _sizes,
    value: size,
    empty: widget.empty,
    onChanged: (value) => setState(() {
      did.add(value);
      size = value;
    }),
    onCreate: double.tryParse,
  );
}

const _pages = ['Bluetooth', 'Battery', 'Display'];

class _Search extends StatefulWidget {
  const _Search({this.find, this.opens = false});

  final Future<Iterable<Fluent2SearchSuggestion>> Function(String text)? find;
  final bool opens;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String text = '';
  final did = <String>[];

  Iterable<Fluent2SearchSuggestion> _find(String text) => [
    if (text.isEmpty)
      const Fluent2SearchSuggestion('Last search')
    else
      for (final page in _pages)
        if (page.toLowerCase().contains(text.toLowerCase()))
          Fluent2SearchSuggestion(
            page,
            icon: const Fluent2Icon(Fluent2Icons.settings),
            secondary: 'Settings',
            onSelected: widget.opens ? () => did.add('open $page') : null,
          ),
  ];

  @override
  Widget build(BuildContext context) => Fluent2SearchBox(
    value: text,
    onChanged: (value) => setState(() => text = value),
    onSubmitted: (text) => did.add('search $text'),
    suggestions: widget.find ?? _find,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Fluent2Device device = Fluent2Device.windows,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(402, 700);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    Fluent2App(
      key: UniqueKey(),
      device: device,
      home: Directionality(
        textDirection: direction,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _field = find.byType(EditableText);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.text;

bool _hasFocus(WidgetTester tester) =>
    tester.widget<EditableText>(_field).focusNode.hasFocus;

// An option in the open list.
Finder _option(String label) => find.descendant(
  of: find.byType(Fluent2OptionSurface),
  matching: find.text(label),
);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pumpAndSettle();
}

// Enter as the system sends it: the key, and what the text input makes of it.
Future<void> _enter(WidgetTester tester) async {
  if (!await tester.sendKeyEvent(LogicalKeyboardKey.enter)) {
    await tester.testTextInput.receiveAction(TextInputAction.search);
  }
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  void test(
    String name,
    Future<void> Function(WidgetTester tester) body, {
    TargetPlatform platform = TargetPlatform.windows,
  }) => testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  for (final device in Fluent2Device.values) {
    group('${device.name}:', () {
      test('a combo box takes a value that is not in its list', (t) async {
        await _pump(t, const _FontSize(), device: device);
        final state = t.state<_FontSizeState>(find.byType(_FontSize));
        expect(_text(t), '12');
        await _type(t, '1');
        // All three contain a 1, and Enter takes none of them.
        expect(_option('10.5'), findsOne);
        await _enter(t);
        expect(state.did, [1]);
        expect(_text(t), '1');
        expect(_option('10.5'), findsNothing);

        // As people leave it, and written as its option.
        await _type(t, '10.50');
        FocusManager.instance.primaryFocus!.unfocus();
        await t.pumpAndSettle();
        expect(state.did, [1, 10.5]);
        expect(_text(t), '10.5');

        // The value it has, written in another way.
        await _type(t, '10.500');
        await _enter(t);
        expect(state.did, [1, 10.5]);
        expect(_text(t), '10.5');

        await _type(t, 'large');
        expect(find.byType(Fluent2OptionSurface), findsNothing);
        expect(find.text('No results'), findsNothing);
        await _enter(t);
        expect(_text(t), 'large');
        FocusManager.instance.primaryFocus!.unfocus();
        await t.pumpAndSettle();
        expect(state.did, [1, 10.5]);
        expect(_text(t), '10.5');
      });

      test('a search box suggests, and Enter searches for the text', (t) async {
        await _pump(t, const _Search(), device: device);
        final state = t.state<_SearchState>(find.byType(_Search));
        await _type(t, 'b');
        expect(_option('Bluetooth'), findsOne);
        expect(_option('Battery'), findsOne);
        expect(_option('Display'), findsNothing);
        await _enter(t);
        expect(state.did, ['search b']);
        expect(find.byType(Fluent2OptionSurface), findsNothing);

        await _type(t, 'bl');
        await _key(t, LogicalKeyboardKey.arrowDown);
        await _enter(t);
        expect(state.did, ['search b', 'search Bluetooth']);
        expect(state.text, 'Bluetooth');
        expect(_text(t), 'Bluetooth');
      });

      test('a press on a suggestion opens what it stands for', (t) async {
        for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
          await _pump(t, const _Search(opens: true), device: device);
          final state = t.state<_SearchState>(find.byType(_Search));
          await _type(t, 'bat');
          await t.tap(_option('Battery'), kind: kind);
          await t.pumpAndSettle();
          expect(state.did, ['open Battery'], reason: kind.name);
          expect(_text(t), 'Battery', reason: kind.name);
        }
      });

      test('its icons and labels stand under those of the field', (t) async {
        for (final direction in TextDirection.values) {
          await _pump(t, const _Search(), device: device, direction: direction);
          await _type(t, 'b');
          double start(Finder finder) => switch (direction) {
            TextDirection.ltr => t.getRect(finder).left,
            TextDirection.rtl => 402 - t.getRect(finder).right,
          };
          expect(
            start(find.byIcon(Fluent2Icons.settings).first),
            moreOrLessEquals(
              start(find.byIcon(Fluent2Icons.search)),
              epsilon: 1,
            ),
          );
          expect(
            start(_option('Battery')),
            moreOrLessEquals(start(_field), epsilon: 1),
          );
        }
      });

      test('there is room for large text, both ways', (t) async {
        for (final direction in TextDirection.values) {
          await _pump(
            t,
            const _Search(),
            device: device,
            direction: direction,
            scale: 2,
          );
          await _type(t, 'b');
          final box = t.getRect(find.byType(Fluent2FieldFrame));
          for (final row in t.widgetList(find.byType(Fluent2OptionSurface))) {
            final rect = t.getRect(find.byWidget(row));
            expect(rect.left, greaterThanOrEqualTo(box.left));
            expect(rect.right, lessThanOrEqualTo(box.right));
          }
        }
      });
    });
  }

  test('a combo box says that nothing matches when it has a text for it', (
    t,
  ) async {
    await _pump(t, const _FontSize(empty: 'Enter a size'));
    await _type(t, '7');
    expect(find.text('Enter a size'), findsOne);
  });

  test('the focus shows what was searched for last', (t) async {
    await _pump(t, const _Search());
    await t.tap(_field, kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(_option('Last search'), findsOne);
    await _type(t, 'x');
    expect(find.text('No results'), findsOne);
  });

  test('Escape closes the list first, and then clears the field', (t) async {
    await _pump(t, const _Search());
    final state = t.state<_SearchState>(find.byType(_Search));
    await _type(t, 'b');
    await _key(t, LogicalKeyboardKey.escape);
    expect(find.byType(Fluent2OptionSurface), findsNothing);
    expect(state.text, 'b');
    await _key(t, LogicalKeyboardKey.escape);
    expect(state.text, isEmpty);
    expect(_text(t), isEmpty);
    expect(_hasFocus(t), isTrue);
  });

  test('a server is asked, and once more after an error', (t) async {
    var asked = Completer<Iterable<Fluent2SearchSuggestion>>();
    await _pump(
      t,
      _Search(
        find: (text) async => text.isEmpty ? const [] : await asked.future,
      ),
    );
    await t.enterText(_field, 'b');
    await t.pump();
    await t.pump();
    expect(find.byType(Fluent2Spinner), findsOne);
    asked.completeError('offline');
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsOne);
    asked = Completer()..complete(const [Fluent2SearchSuggestion('Bluetooth')]);
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(_option('Bluetooth'), findsOne);
  });

  for (final (platform, keeps) in const [
    (TargetPlatform.windows, true),
    (TargetPlatform.macOS, true),
    (TargetPlatform.android, false),
    (TargetPlatform.iOS, false),
  ]) {
    test(
      'on ${platform.name} a search ${keeps ? 'keeps the focus' : 'hides the keyboard'}',
      (t) async {
        for (final selects in [false, true]) {
          await _pump(t, _Search(opens: selects), device: Fluent2Device.mobile);
          await _type(t, 'bat');
          if (selects) {
            await t.tap(_option('Battery'));
            await t.pumpAndSettle();
          } else {
            await _enter(t);
          }
          expect(_hasFocus(t), keeps, reason: 'selects: $selects');
        }
      },
      platform: platform,
    );
  }

  test('a screen reader hears that the field has a list', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(t, const _Search());
    expect(
      t.getSemantics(_field),
      isSemantics(isTextField: true, label: 'Search', isExpanded: false),
    );
    await _type(t, 'b');
    expect(
      t.getSemantics(_field),
      isSemantics(isTextField: true, label: 'Search', isExpanded: true),
    );
    semantics.dispose();
  });
}
