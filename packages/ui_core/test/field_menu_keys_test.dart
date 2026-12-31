import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_menu.dart';
import 'package:ui_core/ui_core.dart';

// The menu of a text field by keys: the Menu key, or Shift with F10.
void main() {
  late FocusNode focus;
  late TextEditingController words;
  late List<bool> focused;
  String? copied;

  setUp(() {
    focus = FocusNode();
    words = TextEditingController(text: 'Garden plan');
    focused = [];
    focus.addListener(() => focused.add(focus.hasFocus));
    copied = 'Rose';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return switch (call.method) {
            'Clipboard.hasStrings' => {'value': copied?.isNotEmpty ?? false},
            'Clipboard.getData' => {'text': copied},
            _ => null,
          };
        });
  });

  // Each item is its label, and with a star while it is highlighted.
  Widget menu(BuildContext context, EditableTextState field) =>
      RawTextSelectionMenu.editable(
        context,
        field,
        builder: (context, menu) => Flex(
          direction: menu.layout == RawTextSelectionMenuLayout.bar
              ? Axis.horizontal
              : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in menu.items)
              RawButton(
                onPressed: item.onPressed,
                builder: (context, states, _) => Text(
                  states.contains(WidgetState.focused)
                      ? '${item.label} *'
                      : item.label,
                ),
              ),
          ],
        ),
      );

  Future<void> pump(
    WidgetTester t, {
    Widget Function(Widget field)? round,
    EditableTextContextMenuBuilder? builder,
    TextDirection direction = TextDirection.ltr,
    int? maxLines = 1,
    bool readOnly = false,
  }) async {
    addTearDown(focus.dispose);
    addTearDown(words.dispose);
    final field = RawTextField(
      controller: words,
      focusNode: focus,
      maxLines: maxLines,
      readOnly: readOnly,
      contextMenuBuilder: builder ?? menu,
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) => Overlay.wrap(
          child: Directionality(
            textDirection: direction,
            child: FocusScope(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(100),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 400,
                        child: round == null ? field : round(field),
                      ),
                      RawButton(
                        onPressed: () {},
                        builder: (_, _, _) => const Text('Next'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    focus.requestFocus();
    await t.pump();
    focused.clear();
  }

  Future<void> open(WidgetTester t) async {
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await t.pumpAndSettle();
  }

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  // The highlighted item, or null.
  String? lit() {
    final items = find.textContaining(' *').evaluate();
    if (items.isEmpty) return null;
    return (items.single.widget as Text).data!.replaceFirst(' *', '');
  }

  final shown = find.textContaining(RegExp(r'^(Cut|Copy|Paste|Select all)'));

  // The menu with controls of the app's own instead of RawButtons.
  Widget ownMenu(BuildContext context, EditableTextState field) =>
      RawTextSelectionMenu.editable(
        context,
        field,
        builder: (context, menu) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in menu.items)
              RawTextSelectionMenuControl(
                onPressed: item.onPressed,
                builder: (context, highlighted) => GestureDetector(
                  onTap: item.onPressed,
                  child: Text(highlighted ? '${item.label} *' : item.label),
                ),
              ),
          ],
        ),
      );
  const some = TextSelection(baseOffset: 7, extentOffset: 11);
  const computers = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.linux,
  });

  testWidgets('the keys choose among controls of the app\'s own', (t) async {
    await pump(t, builder: ownMenu);
    words.selection = some;
    await open(t);
    expect(lit(), 'Cut');
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(lit(), 'Copy');
    await key(t, LogicalKeyboardKey.enter);
    expect((copied, words.text), ('plan', 'Garden plan'));
    expect(shown, findsNothing);
    expect(focused, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('the Menu key opens it, the first item highlighted, and the '
      'arrows go round', (t) async {
    await pump(t);
    words.selection = some;
    await open(t);
    expect(shown, findsNWidgets(4));
    expect(lit(), 'Cut');
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(lit(), 'Copy');
    await key(t, LogicalKeyboardKey.end);
    expect(lit(), 'Select all');
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(lit(), 'Cut');
    await key(t, LogicalKeyboardKey.arrowUp);
    expect(lit(), 'Select all');
    await key(t, LogicalKeyboardKey.home);
    expect(lit(), 'Cut');
    expect(words.selection, some);
    expect(focused, isEmpty, reason: 'The field keeps the focus.');
  }, variant: computers);

  testWidgets('Shift with F10 opens it too, and F10 alone does not', (t) async {
    await pump(t);
    words.selection = some;
    await key(t, LogicalKeyboardKey.f10);
    expect(shown, findsNothing);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await key(t, LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(lit(), 'Cut');
  }, variant: computers);

  testWidgets('Enter presses the item, and the field goes on', (t) async {
    await pump(t);
    words.selection = some;
    await open(t);
    await key(t, LogicalKeyboardKey.enter);
    expect(words.text, 'Garden ');
    expect(copied, 'plan');
    expect(shown, findsNothing);
    expect(focus.hasPrimaryFocus, isTrue);
    // At the caret there is nothing to cut.
    await open(t);
    expect(lit(), 'Paste');
    await key(t, LogicalKeyboardKey.space);
    expect(words.text, 'Garden plan');
    expect(focused, isEmpty);
  }, variant: computers);

  testWidgets('Escape closes it alone, with the caret and the selection as '
      'they were', (t) async {
    var dismissed = 0;
    await pump(
      t,
      round: (field) => Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) => dismissed++,
          ),
        },
        child: field,
      ),
    );
    for (final selection in const [some, TextSelection.collapsed(offset: 3)]) {
      words.selection = selection;
      await open(t);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.escape);
      expect(shown, findsNothing);
      expect(words.selection, selection);
      expect(words.text, 'Garden plan');
      expect(focus.hasPrimaryFocus, isTrue);
    }
    expect(dismissed, 0);
    await key(t, LogicalKeyboardKey.escape);
    expect(dismissed, 1);
    expect(focused, isEmpty);
  }, variant: computers);

  testWidgets('the Menu key closes it again', (t) async {
    await pump(t);
    words.selection = some;
    await open(t);
    await open(t);
    expect(shown, findsNothing);
  }, variant: computers);

  testWidgets('a typed letter goes to an item and not into the text', (
    t,
  ) async {
    await pump(t);
    words.selection = some;
    await open(t);
    for (final (letter, item) in const [('s', 'Select all'), ('c', 'Cut')]) {
      final taken = await t.sendKeyEvent(
        LogicalKeyboardKey(letter.codeUnitAt(0)),
        character: letter,
      );
      await t.pumpAndSettle(const Duration(seconds: 1));
      expect(taken, isTrue);
      expect(lit(), item);
    }
    expect(
      await t.sendKeyEvent(LogicalKeyboardKey.keyX, character: 'x'),
      isTrue,
    );
    expect(words.text, 'Garden plan');
  }, variant: computers);

  testWidgets('Tab closes it and goes on', (t) async {
    await pump(t);
    await open(t);
    expect(shown, findsWidgets);
    await key(t, LogicalKeyboardKey.tab);
    expect(shown, findsNothing);
    expect(focus.hasFocus, isFalse);
  }, variant: computers);

  testWidgets('a shortcut closes it and does what it does', (t) async {
    await pump(t);
    words.selection = some;
    await open(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await key(t, LogicalKeyboardKey.keyC);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(copied, 'plan');
    expect(shown, findsNothing);
  }, variant: computers);

  for (final direction in TextDirection.values) {
    testWidgets('it opens under the caret or the selected text, '
        '${direction.name}', (t) async {
      await pump(t, direction: direction);
      Offset under(int offset) {
        final render = t
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
        final caret = render.getLocalRectForCaret(TextPosition(offset: offset));
        return render.localToGlobal(caret.bottomLeft);
      }

      for (final selection in const [
        some,
        TextSelection(baseOffset: 11, extentOffset: 7),
        TextSelection.collapsed(offset: 3),
      ]) {
        words.selection = selection;
        await t.pump();
        await open(t);
        final at = t.getTopLeft(shown.first);
        expect(at.dx, closeTo(under(selection.start).dx, 2));
        expect(at.dy, closeTo(under(selection.start).dy, 3));
        await key(t, LogicalKeyboardKey.escape);
      }
    }, variant: computers);
  }

  testWidgets('after a right click it opens at the caret, not at the click', (
    t,
  ) async {
    await pump(t);
    await t.tapAt(
      t.getCenter(find.byType(RawTextField)) + const Offset(150, 0),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(shown, findsWidgets);
    expect(lit(), isNull);
    final click = t.getTopLeft(shown.first);
    words.selection = const TextSelection.collapsed(offset: 0);
    await t.pumpAndSettle();
    await open(t);
    expect(lit(), isNotNull);
    expect(t.getTopLeft(shown.first).dx, lessThan(click.dx - 100));
  }, variant: computers);

  testWidgets('a right click on the open menu takes the keys from it', (
    t,
  ) async {
    await pump(t);
    words.selection = some;
    await open(t);
    expect(lit(), 'Cut');
    // The first may only close the menu.
    for (var i = 0; i < 2 && (i == 0 || shown.evaluate().isEmpty); i++) {
      await t.tapAt(
        t.getCenter(find.byType(RawTextField)) + const Offset(150, 0),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
    }
    expect(shown, findsWidgets);
    expect(lit(), isNull);
    expect(
      await t.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a'),
      isFalse,
    );
  }, variant: computers);

  testWidgets('with nothing to do the keys stay with the text', (t) async {
    copied = null;
    words.text = '';
    await pump(t);
    await open(t);
    expect(shown, findsNothing);
    expect(
      await t.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a'),
      isFalse,
    );
  }, variant: computers);

  testWidgets('a disabled item is passed over', (t) async {
    await pump(
      t,
      builder: (context, field) => Column(
        children: [
          for (final (label, on) in const [
            ('Cut', false),
            ('Copy', true),
            ('Paste', false),
          ])
            RawButton(
              onPressed: on ? () {} : null,
              builder: (_, states, _) => Text(
                states.contains(WidgetState.focused) ? '$label *' : label,
              ),
            ),
        ],
      ),
    );
    await open(t);
    expect(lit(), 'Copy');
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(lit(), 'Copy');
  }, variant: computers);

  testWidgets('in a RawContextMenu the field shows its own menu alone', (
    t,
  ) async {
    await pump(
      t,
      round: (field) => RawContextMenu(
        menuChildren: [RawMenuEntry(label: 'Rename', onPressed: () {})],
        itemBuilder: (context, entry, level, states) => Text(entry.label),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
        child: field,
      ),
    );
    words.selection = some;
    await open(t);
    expect(lit(), 'Cut');
    expect(find.text('Rename'), findsNothing);
    await open(t);
    expect(find.text('Rename'), findsNothing);
  }, variant: computers);

  testWidgets('a browser that shows its own menu keeps the key', (t) async {
    RawBrowserMenu.onWeb = true;
    RawBrowserMenu.enabled = () => true;
    addTearDown(() {
      RawBrowserMenu.onWeb = kIsWeb;
      RawBrowserMenu.enabled = () => BrowserContextMenu.enabled;
    });
    await pump(t);
    words.selection = some;
    expect(await t.sendKeyEvent(LogicalKeyboardKey.contextMenu), isFalse);
    await t.pumpAndSettle();
    expect(shown, findsNothing);
    RawBrowserMenu.enabled = () => false;
    expect(await t.sendKeyEvent(LogicalKeyboardKey.contextMenu), isTrue);
    await t.pumpAndSettle();
    expect(lit(), 'Cut');
  }, variant: computers);

  testWidgets('on a Mac it does nothing', (t) async {
    await pump(t);
    words.selection = some;
    expect(await t.sendKeyEvent(LogicalKeyboardKey.contextMenu), isFalse);
    await t.pumpAndSettle();
    expect(shown, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on Android the arrows go along the row', (t) async {
    await pump(t);
    words.selection = some;
    await open(t);
    expect(lit(), 'Cut');
    expect(t.getBottomLeft(shown.first).dy, lessThan(110));
    await key(t, LogicalKeyboardKey.arrowRight);
    expect(lit(), 'Copy');
    await key(t, LogicalKeyboardKey.arrowLeft);
    await key(t, LogicalKeyboardKey.arrowLeft);
    expect(lit(), 'Select all');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('in a row too wide for the screen the keys take only what is in '
      'sight, and its button turns the page', (t) async {
    t.view
      ..physicalSize = const Size(260, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pump(t, builder: RawTextField.defaultContextMenuBuilder);
    words.selection = some;
    await open(t);
    expect(find.text('Cut'), findsOneWidget);
    expect(find.text('Select all'), findsNothing);
    // The last in sight is the button that turns the page.
    await key(t, LogicalKeyboardKey.end);
    await key(t, LogicalKeyboardKey.enter);
    expect(find.text('Cut'), findsNothing);
    for (var i = 0; i < 3; i++) {
      if (find.text('Select all').evaluate().isNotEmpty) break;
      await key(t, LogicalKeyboardKey.enter);
    }
    expect(find.text('Select all'), findsOneWidget);
    expect(words.text, 'Garden plan');
    await key(t, LogicalKeyboardKey.end);
    await key(t, LogicalKeyboardKey.enter);
    expect(
      words.selection,
      const TextSelection(baseOffset: 0, extentOffset: 11),
    );
    expect(focus.hasPrimaryFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a screen reader hears the highlighted item', (t) async {
    final said = <String>[];
    t.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {
          'type': 'announce',
          'data': {'message': final String words},
        }) {
          said.add(words);
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await pump(
      t,
      builder: RawTextField.defaultContextMenuBuilder,
      round: (field) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
          child: field,
        ),
      ),
    );
    words.selection = some;
    await open(t);
    await key(t, LogicalKeyboardKey.arrowDown);
    expect(said, ['Cut', 'Copy']);
  }, variant: computers);
}
