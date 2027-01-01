import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// A field's menu on a Mac, as AppKit's own for the same text on macOS 27.3 (an NSTextField's, an NSTextView's, a selectable label's and an
// NSSecureTextField's, read in a window that was never shown), and on an iPad with a mouse, as UIKit's documentation says: there a
// secondary click makes the edit menu a context menu.
void main() {
  String? clip;
  setUp(() {
    clip = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.setData':
              clip = (call.arguments as Map)['text'] as String?;
            case 'Clipboard.getData':
              return clip == null ? null : {'text': clip};
            case 'Clipboard.hasStrings':
              return {'value': clip?.isNotEmpty ?? false};
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS),
      ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  // [child] 100 in from the top left, or the whole page when [bare].
  Future<void> page(
    WidgetTester t,
    Widget child, {
    TargetPlatform platform = TargetPlatform.macOS,
    Size size = const Size(1440, 900),
    bool macSizes = false,
    bool bare = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: bare
            ? child
            : Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 100,
                    top: 100,
                  ),
                  child: SizedBox(width: 400, child: child),
                ),
              ),
        builder: (context, home) => Directionality(
          textDirection: way,
          child: RawPlatformScope(
            platform: platform,
            child: macSizes
                ? GlassSizes.desktop(child: GlassScope(child: home!))
                : GlassScope(child: home!),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Where letter [i] of the field's words is.
  Offset letter(WidgetTester t, int i) {
    final box = t
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    return box.localToGlobal(
      box.getLocalRectForCaret(TextPosition(offset: i)).center +
          const Offset(3, 0),
    );
  }

  Future<void> rightClick(WidgetTester t, Offset at) async {
    final g = await t.startGesture(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await g.up();
    await g.removePointer();
    await t.pumpAndSettle();
  }

  Finder menu() => find.byType(DeskMenu);
  Finder row(String label) =>
      find.descendant(of: menu(), matching: find.text(label));
  double y(WidgetTester t, String label) => t.getCenter(row(label)).dy;
  // The rows' words, from the top.
  List<String> rows(WidgetTester t) {
    final all = find.descendant(of: menu(), matching: find.byType(Text));
    final seen = [
      for (final e in all.evaluate())
        if ((e.widget as Text).data case final words?)
          (words, t.getCenter(find.byElementPredicate((x) => x == e)).dy),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final s in seen) s.$1];
  }

  Rect panel(WidgetTester t) => t.getRect(
    find.descendant(of: menu(), matching: find.byType(Glass)).first,
  );

  // A row that can do nothing: a click on it leaves the menu open and changes nothing.
  Future<void> expectGrey(WidgetTester t, String label) async {
    await t.tap(row(label), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(menu(), findsOneWidget, reason: '$label is grey');
  }

  group("a Mac's menu", () {
    testWidgets(
      "a right-click on a field's word opens a Mac's menu at the pointer: Cut, Copy and Paste, a row 24 high each",
      (t) async {
        final text = TextEditingController(text: 'Hello world again');
        addTearDown(text.dispose);
        await page(t, GlassTextField(controller: text));
        final at = letter(t, 7);
        await rightClick(t, at);
        expect(menu(), findsOneWidget);
        expect(rows(t), ['Cut', 'Copy', 'Paste']);
        expect(y(t, 'Copy') - y(t, 'Cut'), moreOrLessEquals(24, epsilon: .01));
        expect(
          y(t, 'Paste') - y(t, 'Copy'),
          moreOrLessEquals(24, epsilon: .01),
        );
        expect(panel(t).topLeft, offsetMoreOrLessEquals(at, epsilon: .01));
        // The word under the pointer is chosen, as AppKit does.
        expect(
          text.selection,
          const TextSelection(baseOffset: 6, extentOffset: 11),
        );
        // Nothing to paste: grey. With words to paste, Paste puts them in.
        await expectGrey(t, 'Paste');
        await t.tap(row('Copy'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(clip, 'world');
        clip = 'there';
        await rightClick(t, letter(t, 7));
        await t.tap(row('Paste'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(text.text, 'Hello there again');
      },
      variant: mac,
    );

    testWidgets(
      "on a page that presents as an iPhone but has a Mac's sizes, the same (Stint at 1440 in a Mac's browser)",
      (t) async {
        final text = TextEditingController(text: 'Hello world again');
        addTearDown(text.dispose);
        await page(
          t,
          GlassTextField(controller: text),
          platform: TargetPlatform.iOS,
          macSizes: true,
        );
        await rightClick(t, letter(t, 7));
        expect(menu(), findsOneWidget);
        expect(rows(t), ['Cut', 'Copy', 'Paste']);
      },
      variant: mac,
    );

    testWidgets('a finger keeps the capsule', (t) async {
      final text = TextEditingController(text: 'Hello world again');
      addTearDown(text.dispose);
      await page(t, GlassTextField(controller: text));
      await t.longPressAt(letter(t, 7));
      await t.pumpAndSettle();
      expect(find.byType(GlassEditMenu), findsOneWidget);
      expect(menu(), findsNothing);
    }, variant: mac);

    testWidgets('an empty field: Cut, Copy and Paste, all grey', (t) async {
      final text = TextEditingController();
      addTearDown(text.dispose);
      await page(t, GlassTextField(controller: text));
      await rightClick(t, t.getCenter(find.byType(EditableText)));
      expect(rows(t), ['Cut', 'Copy', 'Paste']);
      for (final label in ['Cut', 'Copy', 'Paste']) {
        await expectGrey(t, label);
      }
      expect(text.text, isEmpty);
    }, variant: mac);

    testWidgets(
      "a field that can't be changed: Cut and Paste grey, Copy copies",
      (t) async {
        final text = TextEditingController(text: 'Hello world again');
        addTearDown(text.dispose);
        clip = 'there';
        await page(t, GlassTextField(controller: text, readOnly: true));
        await rightClick(t, letter(t, 7));
        expect(rows(t), ['Cut', 'Copy', 'Paste']);
        await expectGrey(t, 'Cut');
        await expectGrey(t, 'Paste');
        expect(text.text, 'Hello world again');
        await t.tap(row('Copy'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(clip, 'world');
      },
      variant: mac,
    );

    testWidgets(
      'words that can only be selected: Copy alone, as a selectable label has it',
      (t) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await page(
          t,
          SelectableRegion(
            focusNode: focus,
            selectionControls: _Handles(),
            contextMenuBuilder: (context, state) =>
                GlassEditMenu.selectableRegion(selectableRegionState: state),
            child: const Text(
              'Hello world again',
              style: TextStyle(fontSize: 20),
            ),
          ),
        );
        final words = t.getTopLeft(find.text('Hello world again'));
        await rightClick(t, words + const Offset(7.5 * 20, 10));
        expect(rows(t), ['Copy']);
        await t.tap(row('Copy'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(clip, 'world');
      },
      variant: mac,
    );

    testWidgets(
      'a field of hidden words: Cut, Copy, Paste, Delete and Select All, with no lines between them',
      (t) async {
        final text = TextEditingController(text: 'two words');
        addTearDown(text.dispose);
        clip = 'pasted';
        await page(t, GlassTextField(controller: text, obscureText: true));
        await rightClick(t, letter(t, 1));
        expect(rows(t), ['Cut', 'Copy', 'Paste', 'Delete', 'Select All']);
        expect(
          y(t, 'Select All') - y(t, 'Cut'),
          moreOrLessEquals(4 * 24, epsilon: .01),
        );
        await expectGrey(t, 'Cut');
        await expectGrey(t, 'Copy');
        expect(clip, 'pasted');
        // The right-click chose all of it, as a secure field's words are one. Select All chooses all again; Delete takes it away.
        expect(
          text.selection,
          const TextSelection(baseOffset: 0, extentOffset: 9),
        );
        await t.tap(row('Select All'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(
          text.selection,
          const TextSelection(baseOffset: 0, extentOffset: 9),
        );
        await rightClick(t, letter(t, 1));
        await t.tap(row('Delete'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(text.text, isEmpty);
      },
      variant: mac,
    );

    testWidgets('an empty field of hidden words: all five grey', (t) async {
      final text = TextEditingController();
      addTearDown(text.dispose);
      await page(t, GlassTextField(controller: text, obscureText: true));
      await rightClick(t, t.getCenter(find.byType(EditableText)));
      expect(rows(t), ['Cut', 'Copy', 'Paste', 'Delete', 'Select All']);
      for (final label in ['Cut', 'Copy', 'Paste', 'Delete', 'Select All']) {
        await expectGrey(t, label);
      }
    }, variant: mac);

    testWidgets(
      "Look Up, Search Web and Share stand in groups of their own, before and after the edits; the app's entry stays with the group before it; Select All is left out",
      (t) async {
        ContextMenuButtonItem b(ContextMenuButtonType type, [String? label]) =>
            ContextMenuButtonItem(type: type, label: label, onPressed: () {});
        await page(
          t,
          GlassEditMenu.buttonItems(
            anchors: const TextSelectionToolbarAnchors(
              primaryAnchor: Offset(300, 200),
            ),
            buttonItems: [
              b(ContextMenuButtonType.cut),
              b(ContextMenuButtonType.copy),
              b(ContextMenuButtonType.paste),
              b(ContextMenuButtonType.selectAll),
              b(ContextMenuButtonType.lookUp),
              b(ContextMenuButtonType.searchWeb),
              b(ContextMenuButtonType.share),
              b(ContextMenuButtonType.custom, 'Replace…'),
            ],
          ),
          bare: true,
        );
        final share = RawWidgetsLocalizations.of(t.element(menu()))
            .shareButtonLabel;
        expect(rows(t), [
          'Look Up',
          'Search Web',
          'Cut',
          'Copy',
          'Paste',
          share,
          'Replace…',
        ]);
        // A row is 24 high, a line between groups 11.
        expect(
          y(t, 'Search Web') - y(t, 'Look Up'),
          moreOrLessEquals(35, epsilon: .01),
        );
        expect(
          y(t, 'Cut') - y(t, 'Search Web'),
          moreOrLessEquals(35, epsilon: .01),
        );
        expect(y(t, 'Paste') - y(t, 'Cut'), moreOrLessEquals(48, epsilon: .01));
        expect(y(t, share) - y(t, 'Paste'), moreOrLessEquals(35, epsilon: .01));
        expect(
          y(t, 'Replace…') - y(t, share),
          moreOrLessEquals(24, epsilon: .01),
        );
        expect(panel(t).topLeft, const Offset(300, 200));
      },
      variant: mac,
    );

    testWidgets('right to left it opens with its right edge at the pointer', (
      t,
    ) async {
      await page(
        t,
        GlassEditMenu.buttonItems(
          anchors: const TextSelectionToolbarAnchors(
            primaryAnchor: Offset(900, 200),
          ),
          buttonItems: [
            ContextMenuButtonItem(
              type: ContextMenuButtonType.copy,
              onPressed: () {},
            ),
          ],
        ),
        bare: true,
        way: TextDirection.rtl,
      );
      expect(panel(t).topRight, const Offset(900, 200));
    }, variant: mac);
  });

  group('the keys', () {
    testWidgets(
      "the arrows, Return and Escape go through it, and the field keeps its focus and its selection",
      (t) async {
        final text = TextEditingController(text: 'Hello world again'),
            focus = FocusNode();
        addTearDown(text.dispose);
        addTearDown(focus.dispose);
        await page(t, GlassTextField(controller: text, focusNode: focus));
        await rightClick(t, letter(t, 7));
        const word = TextSelection(baseOffset: 6, extentOffset: 11);
        // Open, the field still has the focus; the keys go to the menu.
        expect(focus.hasPrimaryFocus, isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.backspace);
        expect(text.text, 'Hello world again');
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        // The arrows moved in the menu, not in the words.
        expect(text.selection, word);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(clip, 'world');
        expect(focus.hasPrimaryFocus, isTrue);
        expect(text.selection, word);
        // Escape closes it and leaves the field as it was.
        await rightClick(t, letter(t, 7));
        expect(menu(), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(focus.hasPrimaryFocus, isTrue);
        expect(text.selection, word);
        expect(text.text, 'Hello world again');
        // A click beside it closes it too, and keeps the field.
        await rightClick(t, letter(t, 7));
        await t.tapAt(const Offset(1200, 700), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(menu(), findsNothing);
        expect(focus.hasPrimaryFocus, isTrue);
        expect(text.selection, word);
      },
      variant: mac,
    );

    testWidgets('the same over words that can only be selected', (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await page(
        t,
        SelectableRegion(
          focusNode: focus,
          selectionControls: _Handles(),
          contextMenuBuilder: (context, state) =>
              GlassEditMenu.selectableRegion(selectableRegionState: state),
          child: const Text(
            'Hello world again',
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
      final at =
          t.getTopLeft(find.text('Hello world again')) +
          const Offset(7.5 * 20, 10);
      bool chosen() => t
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .contextMenuButtonItems
          .any((b) => b.type == ContextMenuButtonType.copy);
      await rightClick(t, at);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(menu(), findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
      expect(chosen(), isTrue);
      await rightClick(t, at);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(menu(), findsNothing);
      expect(clip, 'world');
      expect(focus.hasPrimaryFocus, isTrue);
      expect(chosen(), isTrue);
    }, variant: mac);
  });

  group('an iPad and an iPhone', () {
    Finder glass() => find.descendant(
      of: find.byType(GlassEditMenu),
      matching: find.byType(Glass),
    );

    testWidgets(
      "on an iPad a right-click opens the whole menu at once at the pointer, as iPadOS's context menu",
      (t) async {
        final text = TextEditingController(text: 'Hello world again');
        addTearDown(text.dispose);
        await page(
          t,
          GlassTextField(controller: text),
          platform: TargetPlatform.iOS,
          size: const Size(1180, 820),
        );
        final at = letter(t, 7);
        await rightClick(t, at);
        expect(menu(), findsNothing);
        expect(glass(), findsOneWidget);
        expect(
          t.getRect(glass()).topLeft,
          offsetMoreOrLessEquals(at, epsilon: .01),
        );
        expect(t.getRect(glass()).width, 250);
      },
      variant: ios,
    );

    testWidgets("on an iPhone a mouse is a finger: the capsule", (t) async {
      final text = TextEditingController(text: 'Hello world again');
      addTearDown(text.dispose);
      await page(
        t,
        GlassTextField(controller: text),
        platform: TargetPlatform.iOS,
        size: const Size(440, 956),
      );
      await rightClick(t, letter(t, 7));
      expect(menu(), findsNothing);
      expect(glass(), findsOneWidget);
      // A capsule, not the menu.
      expect(t.getRect(glass()).height, lessThan(50));
    }, variant: ios);
  });
}

// Flutter asks a `contextMenuBuilder` only with handles of this kind.
class _Handles extends EmptyTextSelectionControls
    with TextSelectionHandleControls {}
