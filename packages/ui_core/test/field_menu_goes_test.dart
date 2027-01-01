import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// When the menu of a text field goes. On iOS 27.2 a UITextField and a UITextView
// put it away as a finger starts to scroll the page, at a caret and with words
// selected, and don't bring it back; on Android it is there again at rest.
void main() {
  const field = ValueKey('field'), row = ValueKey('row');
  const menu = Align(alignment: Alignment.topLeft, child: Text('Menu'));
  final shown = find.text('Menu');

  late FocusNode focus;
  late TextEditingController words;
  late ScrollController page;
  // What the field's row holds; null: the field.
  late ValueNotifier<Widget?> instead;
  setUp(() {
    instead = ValueNotifier(null);
    focus = FocusNode();
    words = TextEditingController(text: 'Garden plan');
    page = ScrollController();
  });
  Future<void> pump(WidgetTester t, {Widget Function(Widget)? round}) async {
    for (final it in [focus, words, page, instead]) {
      addTearDown(it.dispose);
    }
    final list = ListView(
      controller: page,
      children: [
        const SizedBox(height: 200),
        SizedBox(
          key: field,
          height: 48,
          child: ValueListenableBuilder(
            valueListenable: instead,
            builder: (_, other, _) =>
                other ??
                RawTextField(
                  controller: words,
                  focusNode: focus,
                  contextMenuBuilder: (_, _) => menu,
                ),
          ),
        ),
        const SizedBox(key: row, height: 2000),
      ],
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) =>
            Overlay.wrap(child: round == null ? list : round(list)),
      ),
    );
  }

  Future<void> open(WidgetTester t, {bool selected = false}) async {
    final at = t.getTopLeft(find.byKey(field)) + const Offset(20, 20);
    await t.longPressAt(at);
    await t.pumpAndSettle();
    // An iPhone's shows it at a tap on the caret that the hold has put there.
    if (shown.evaluate().isEmpty) {
      await t.pump(const Duration(seconds: 1));
      await t.tapAt(at);
      await t.pumpAndSettle();
    }
    if (selected) {
      words.selection = const TextSelection(baseOffset: 0, extentOffset: 6);
      await t.pump();
    }
    expect(shown, findsOneWidget);
    expect(focus.hasFocus, isTrue);
  }

  const iOS = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  for (final selected in const [false, true]) {
    final where = selected ? 'with words selected' : 'at a caret';
    for (final from in const [field, row]) {
      testWidgets(
        'on iOS it goes for good as a finger scrolls, $where, from $from',
        (t) async {
          await pump(t);
          await open(t, selected: selected);
          final finger = await t.startGesture(
            t.getTopLeft(find.byKey(from)) + const Offset(300, 30),
          );
          await finger.moveBy(const Offset(0, -30));
          await finger.moveBy(const Offset(0, -30));
          await t.pump();
          expect(page.offset, greaterThan(0));
          expect(shown, findsNothing);
          await finger.up();
          await t.pumpAndSettle();
          expect(shown, findsNothing);
          expect(focus.hasFocus, isTrue);
          // It can be opened again.
          await open(t);
        },
        variant: iOS,
      );
    }

    testWidgets('on Android it is away while the page scrolls, $where', (
      t,
    ) async {
      await pump(t);
      await open(t, selected: selected);
      for (var i = 0; i < 2; i++) {
        final finger = await t.startGesture(
          t.getTopLeft(find.byKey(row)) + const Offset(300, 90),
        );
        await finger.moveBy(const Offset(0, -30));
        await finger.moveBy(const Offset(0, -30));
        await t.pump();
        expect(shown, findsNothing);
        await finger.up();
        await t.pumpAndSettle();
        expect(shown, findsOneWidget);
      }
    }, variant: android);
  }

  testWidgets('on iOS it moves with the field as the page scrolls by itself', (
    t,
  ) async {
    await pump(t);
    await open(t);
    unawaited(
      page.animateTo(
        60,
        duration: const Duration(milliseconds: 100),
        curve: Curves.linear,
      ),
    );
    await t.pumpAndSettle();
    expect(page.offset, 60);
    expect(shown, findsOneWidget);
  }, variant: iOS);

  // iOS puts its own menu away as the finger comes down, before the tap is known.
  for (final selected in const [false, true]) {
    for (final early in const [false, true]) {
      testWidgets(
        'on iOS a tap on ${selected ? 'selected words' : 'the caret'} closes it'
        '${early ? ', also where it goes at the touch' : ''}, '
        'and the next opens it again',
        (t) async {
          await pump(t);
          await open(t, selected: selected);
          final at = t.getTopLeft(find.byKey(field)) + const Offset(20, 20);
          for (final there in [false, true, false]) {
            await t.pump(const Duration(seconds: 1));
            final finger = await t.startGesture(at);
            if (early) {
              t
                  .state<EditableTextState>(find.byType(EditableText))
                  .hideToolbar(false);
            }
            await t.pump();
            await finger.up();
            await t.pumpAndSettle();
            expect(shown, there ? findsOneWidget : findsNothing);
          }
        },
        variant: iOS,
      );
    }
  }

  testWidgets('the page hears of each scroll once', (t) async {
    final heard = <Type>[];
    await pump(
      t,
      round: (page) => NotificationListener<ScrollNotification>(
        onNotification: (it) {
          if (it is! ScrollUpdateNotification) heard.add(it.runtimeType);
          return false;
        },
        child: page,
      ),
    );
    await open(t);
    heard.clear();
    await t.dragFrom(const Offset(400, 500), const Offset(0, -60));
    await t.pumpAndSettle();
    expect(heard.where((it) => it == ScrollStartNotification), hasLength(1));
    expect(heard.where((it) => it == ScrollEndNotification), hasLength(1));
  }, variant: phones);

  testWidgets('it is not left over when the focus goes in the same moment', (
    t,
  ) async {
    await pump(t);
    final text = t.state<EditableTextState>(find.byType(EditableText));
    text.renderEditable.selectPositionAt(
      from: t.getCenter(find.byKey(field)),
      cause: SelectionChangedCause.longPress,
    );
    focus.unfocus();
    text.showToolbar();
    await t.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
    expect(shown, findsNothing);
    await open(t);
  }, variant: phones);

  testWidgets('a field that is gone hears nothing more', (t) async {
    await pump(t);
    await open(t);
    instead.value = const SizedBox();
    await t.pumpAndSettle();
    expect(shown, findsNothing);
    await t.dragFrom(const Offset(400, 500), const Offset(0, -60));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }, variant: phones);

  group('a code field\'s', () {
    late Completer<Map<String, Object?>> clipboard;
    Future<void> press(WidgetTester t) async {
      clipboard = Completer();
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.hasStrings'
            ? await clipboard.future
            : null,
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      instead.value = RawOtpField(
        length: 4,
        focusNode: focus,
        slotBuilder: (_, _) => const SizedBox(width: 40, height: 48),
        contextMenuBuilder: (_, _, _) => menu,
      );
      await pump(t);
      await t.longPressAt(
        t.getTopLeft(find.byKey(field)) + const Offset(20, 20),
      );
      await t.pump();
      expect(focus.hasFocus, isTrue);
    }

    testWidgets('does not open once the focus has gone', (t) async {
      await press(t);
      focus.unfocus();
      await t.pump();
      clipboard.complete({'value': true});
      await t.pumpAndSettle();
      expect(shown, findsNothing);
    });

    testWidgets('goes as the page scrolls', (t) async {
      await press(t);
      clipboard.complete({'value': true});
      await t.pumpAndSettle();
      expect(shown, findsOneWidget);
      await t.dragFrom(const Offset(400, 500), const Offset(0, -60));
      await t.pumpAndSettle();
      expect(page.offset, greaterThan(0));
      expect(shown, findsNothing);
      expect(focus.hasFocus, isTrue);
    });
  });
}
