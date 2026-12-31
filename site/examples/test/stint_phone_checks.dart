// The phone that the Stint page draws round the app, from the app's side: its
// safe areas, the mouse as a finger, the keyboard's room and its keys, the
// colour of the bars. The page's side is tested by site/tool/phone_test.mjs.
import 'dart:ui' as ui;

import 'package:design_system_examples/phone.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart' show StintIsland;
import 'package:ui_core/ui_core.dart' show RawPageRoute, RawPlatformScope;

import 'looks.dart';

class _Page implements PhonePage {
  Brightness? ink;
  PhoneField? seen;
  final heights = <double>[];
  final ups = <bool>[];
  var grown = false;

  @override
  void bars(Brightness? ink) => this.ink = ink;
  @override
  void field(PhoneField? field) => seen = field;
  @override
  void up(bool up) => ups.add(up);
  @override
  void rise(double height) => heights.add(height);
  @override
  void island(bool grown) => this.grown = grown;
}

void main() {
  if (!withShared) return;
  late _Page page;
  late StudyPhone phone;
  late MediaQueryData media;
  late ui.FlutterView window;

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Map<String, String> asked = const {'phone': '1'},
    bool still = false,
  }) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    page = _Page();
    final dispatcher = tester.binding.platformDispatcher;
    final handle = dispatcher.onPointerDataPacket;
    addTearDown(() => dispatcher.onPointerDataPacket = handle);
    phone = StudyPhone(asked, page);
    await tester.pumpWidget(
      wrapWithView: false,
      View(
        view: phone.view,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            // The page's device says which platform it is.
            child: RawPlatformScope(
              platform: TargetPlatform.iOS,
              child: PhoneFrame(
                phone: phone,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: Builder(
                    builder: (context) {
                      media = MediaQuery.of(context);
                      window = View.of(context);
                      return Scaffold(
                        resizeToAvoidBottomInset: false,
                        body: Center(child: child),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// The browser's mouse, as the engine sends it.
  void mouse(
    WidgetTester tester,
    ui.PointerChange change,
    Offset at, {
    int buttons = 0,
    Offset delta = Offset.zero,
  }) => tester.binding.platformDispatcher.onPointerDataPacket!(
    ui.PointerDataPacket(
      data: [
        ui.PointerData(
          viewId: tester.view.viewId,
          change: change,
          kind: ui.PointerDeviceKind.mouse,
          device: 1,
          pointerIdentifier: 1,
          physicalX: at.dx,
          physicalY: at.dy,
          physicalDeltaX: delta.dx,
          physicalDeltaY: delta.dy,
          buttons: buttons,
        ),
      ],
    ),
  );

  testWidgets('the app has the safe areas of the phone, and only on it', (
    tester,
  ) async {
    await show(tester, const SizedBox());
    expect(media.padding, const EdgeInsets.only(top: 62, bottom: 34));
    expect(media.viewPadding, const EdgeInsets.only(top: 62, bottom: 34));
    expect(media.displayCornerRadii, BorderRadius.circular(62));
    phone.apply({'phone': '0'});
    await tester.pump();
    expect(media.padding, EdgeInsets.zero);
    expect(media.viewPadding, EdgeInsets.zero);
    expect(media.displayCornerRadii, isNull);
  });

  testWidgets('a field brings the keyboard up, and leaving it takes it down', (
    tester,
  ) async {
    await show(tester, const TextField(textInputAction: TextInputAction.send));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(page.seen, (keys: 'text', action: 'send', capital: false));
    await tester.pump(const Duration(milliseconds: 100));
    // Where the page has the keyboard is where the app ends.
    expect(media.viewInsets.bottom, page.heights.last);
    expect(page.heights.last, inExclusiveRange(150, 320));
    // A browser drops the focus of a field that a screen reader can reach when
    // the app moves it for the keyboard: the field has it back.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(page.seen, isNotNull);
    expect(tester.testTextInput.hasAnyClients, isTrue);
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);
    expect(media.padding.bottom, 0);
    expect(media.viewPadding.bottom, 34);
    // Some parts ask the window itself.
    expect(window.viewInsets.bottom, StudyPhone.keyboardHeight);

    await tester.pump(const Duration(seconds: 1));
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
    expect(page.seen, isNull);
    expect(page.heights.last, 0);
    expect(media.viewInsets.bottom, 0);
    expect(media.padding.bottom, 34);
  });

  /// Lets go of the field, for good.
  Future<void> leave(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
  }

  testWidgets('the switch brings the keyboard up without a field', (
    tester,
  ) async {
    await show(tester, const TextField());
    expect(page.ups, isEmpty);
    expect(media.viewInsets.bottom, 0);

    phone.apply({'keyboard': '1'});
    // The page hears of it before it moves.
    expect(page.ups, [true]);
    expect(page.heights, isEmpty);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(page.heights.last, inExclusiveRange(150, 320));
    expect(media.viewInsets.bottom, page.heights.last);
    await tester.pumpAndSettle();
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);
    expect(media.padding.bottom, 0);
    expect(page.seen, isNull);
    phone.type('a');
    phone.type('return');
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);

    phone.apply({'keyboard': '0'});
    await tester.pumpAndSettle();
    expect(page.ups, [true, false]);
    expect(media.viewInsets.bottom, 0);
    expect(media.padding.bottom, 34);
  });

  testWidgets('a field that lets go takes down what the switch brought up', (
    tester,
  ) async {
    await show(tester, const TextField());
    phone.apply({'keyboard': '1'});
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(page.seen, isNotNull);
    expect(page.ups, [true]);
    await leave(tester);
    expect(page.ups, [true, false]);
    expect(media.viewInsets.bottom, 0);
  });

  testWidgets('switched off, the field keeps the focus until it is pressed', (
    tester,
  ) async {
    final text = [TextEditingController(), TextEditingController()];
    for (final one in text) {
      addTearDown(one.dispose);
    }
    await show(
      tester,
      Column(children: [for (final one in text) TextField(controller: one)]),
    );
    final first = find.byType(TextField).first;
    await tester.tap(first);
    await tester.pumpAndSettle();
    phone.apply({'keyboard': '0'});
    await tester.pumpAndSettle();
    expect(page.ups, [true, false]);
    expect(media.viewInsets.bottom, 0);
    // The computer's own keys go on.
    tester.testTextInput.enterText('Hi');
    await tester.pump(const Duration(seconds: 1));
    expect(text.first.text, 'Hi');
    expect(page.seen, isNotNull);
    expect(media.viewInsets.bottom, 0);

    // A finger that goes over the field is no press.
    await tester.drag(first, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(page.ups, [true, false]);
    // Beside its words too.
    await tester.tapAt(tester.getTopRight(first) + const Offset(-6, 6));
    await tester.pumpAndSettle();
    expect(page.ups, [true, false, true]);
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);

    phone.apply({'keyboard': '0'});
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    expect(page.ups, [true, false, true, false, true]);
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);
  });

  testWidgets('an address opens with the keyboard up', (tester) async {
    await show(
      tester,
      const TextField(),
      asked: {'phone': '1', 'keyboard': '1'},
    );
    await tester.pump();
    expect(page.ups, [true]);
    // At once: it was up before one looked.
    expect(page.heights, [StudyPhone.keyboardHeight]);
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);
  });

  testWidgets('it goes with the phone, and is down when the phone is back', (
    tester,
  ) async {
    await show(tester, const TextField());
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    phone.apply({'phone': '0'});
    await tester.pumpAndSettle();
    expect(page.ups, [true, false]);
    phone.apply({'keyboard': '1'});
    phone.apply({'phone': '1'});
    await tester.pumpAndSettle();
    expect(page.ups, [true, false]);
    expect(media.viewInsets.bottom, 0);
    phone.apply({'keyboard': '1'});
    await tester.pumpAndSettle();
    expect(media.viewInsets.bottom, StudyPhone.keyboardHeight);
  });

  testWidgets('a reader with a keyboard of their own never gets it', (
    tester,
  ) async {
    await show(
      tester,
      const TextField(),
      asked: {'phone': '1', 'keyboard': 'none'},
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(page.ups, isEmpty);
    expect(media.viewInsets.bottom, 0);
  });

  testWidgets('reduced motion brings it without gliding', (tester) async {
    await show(tester, const TextField(), still: true);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.pump();
    expect(page.heights, [StudyPhone.keyboardHeight]);
    phone.apply({'keyboard': '0'});
    await tester.pump();
    phone.apply({'keyboard': '1'});
    await tester.pump();
    expect(page.heights, [
      StudyPhone.keyboardHeight,
      0,
      StudyPhone.keyboardHeight,
    ]);
  });

  testWidgets('keys type into the field as a keyboard does', (tester) async {
    final text = TextEditingController(text: 'ab');
    addTearDown(text.dispose);
    final changed = <String>[], sent = <String>[];
    await show(
      tester,
      TextField(
        controller: text,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [FilteringTextInputFormatter.deny('x')],
        textInputAction: TextInputAction.search,
        onChanged: changed.add,
        onSubmitted: sent.add,
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    text.selection = const TextSelection.collapsed(offset: 1);
    for (final key in ['c', 'x', '👍🏽', 'delete']) {
      phone.type(key);
      await tester.pump();
    }
    expect(text.text, 'acb');
    expect(text.selection, const TextSelection.collapsed(offset: 2));
    expect(changed, ['acb', 'ac👍🏽b', 'acb']);
    expect(page.seen!.capital, isFalse);
    text.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
    phone.type('delete');
    await tester.pump();
    expect(text.text, isEmpty);
    expect(page.seen!.capital, isTrue);
    phone.type('d');
    phone.type('return');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(sent, ['d']);
    expect(media.viewInsets.bottom, 0);
  });

  testWidgets('return is a new line in a field of several', (tester) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await show(tester, TextField(controller: text, maxLines: 4));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    phone.type('a');
    phone.type('return');
    await tester.pump();
    expect(text.text, 'a\n');
    expect(page.seen!.action, 'return');
  });

  testWidgets('the field scrolls clear of the keyboard', (tester) async {
    await show(
      tester,
      Builder(
        builder: (context) => Padding(
          padding: MediaQuery.viewInsetsOf(context),
          child: ListView(children: const [SizedBox(height: 700), TextField()]),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(874 - StudyPhone.keyboardHeight),
    );
  });

  testWidgets('a swipe from the edge goes back', (tester) async {
    await show(tester, const SizedBox());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          RawPageRoute<void>(
            transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
            builder: (_) => const Scaffold(body: Text('second')),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    mouse(
      tester,
      ui.PointerChange.down,
      const Offset(4, 400),
      buttons: kPrimaryButton,
    );
    for (var x = 24.0; x <= 324; x += 20) {
      mouse(
        tester,
        ui.PointerChange.move,
        Offset(x, 400),
        buttons: kPrimaryButton,
        delta: const Offset(20, 0),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    mouse(tester, ui.PointerChange.up, const Offset(324, 400));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
  });

  testWidgets('a number field asks for the number pad', (tester) async {
    await show(tester, const TextField(keyboardType: TextInputType.number));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(page.seen!.keys, 'number');
  });

  testWidgets('the mouse is a finger: it drags and never hovers', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var hovers = 0, taps = 0;
    await show(
      tester,
      ListView(
        controller: scroll,
        children: [
          for (var i = 0; i < 40; i++)
            MouseRegion(
              onEnter: (_) => hovers++,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(height: 60),
              ),
            ),
        ],
      ),
    );
    const at = Offset(200, 500);
    mouse(tester, ui.PointerChange.add, at);
    mouse(tester, ui.PointerChange.hover, at);
    await tester.pump();
    expect(hovers, 0);
    mouse(tester, ui.PointerChange.down, at, buttons: kPrimaryButton);
    mouse(tester, ui.PointerChange.up, at);
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1);
    // The right button is no finger.
    mouse(tester, ui.PointerChange.down, at, buttons: kSecondaryButton);
    mouse(tester, ui.PointerChange.up, at);
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1);
    mouse(tester, ui.PointerChange.down, at, buttons: kPrimaryButton);
    for (var y = 480.0; y >= 300; y -= 20) {
      mouse(
        tester,
        ui.PointerChange.move,
        Offset(200, y),
        buttons: kPrimaryButton,
        delta: const Offset(0, -20),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.offset, greaterThan(150));
    mouse(tester, ui.PointerChange.up, const Offset(200, 300));
    await tester.pumpAndSettle();
    expect(taps, 1);
    // Off the phone it is a mouse again.
    phone.apply({'phone': '0'});
    await tester.pump();
    mouse(tester, ui.PointerChange.hover, const Offset(200, 301));
    await tester.pump();
    expect(hovers, 1);
    // And as it becomes a finger, nothing stays lit under it.
    var left = false;
    await tester.pumpWidget(const SizedBox());
    await show(
      tester,
      MouseRegion(
        onExit: (_) => left = true,
        child: const SizedBox.square(dimension: 200),
      ),
      asked: const {},
    );
    mouse(tester, ui.PointerChange.hover, const Offset(201, 437));
    await tester.pump();
    phone.apply({'phone': '1'});
    await tester.pump();
    expect(left, isTrue);
  });

  testWidgets('the cursor says what can be pressed', (tester) async {
    final shown = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.mouseCursor,
      (call) async {
        shown.add((call.arguments as Map)['kind']);
        return null;
      },
    );
    var hovers = 0;
    final swapped = ValueNotifier(false);
    addTearDown(swapped.dispose);
    await show(
      tester,
      ValueListenableBuilder(
        valueListenable: swapped,
        builder: (context, swapped, _) => MouseRegion(
          onEnter: (_) => hovers++,
          cursor: swapped ? SystemMouseCursors.grab : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: const SizedBox.square(dimension: 100),
          ),
        ),
      ),
    );
    const on = Offset(201, 437), off = Offset(20, 200);
    mouse(tester, ui.PointerChange.add, off);
    mouse(tester, ui.PointerChange.hover, off);
    mouse(tester, ui.PointerChange.hover, on);
    mouse(tester, ui.PointerChange.hover, on + const Offset(5, 5));
    await tester.pump();
    expect(shown, ['basic', 'click']);
    // A press keeps it, wherever it goes, and its end looks again.
    mouse(tester, ui.PointerChange.down, on, buttons: kPrimaryButton);
    mouse(tester, ui.PointerChange.move, off, buttons: kPrimaryButton);
    expect(shown, ['basic', 'click']);
    mouse(tester, ui.PointerChange.up, off);
    expect(shown, ['basic', 'click', 'basic']);
    // The page under a mouse that stands still.
    mouse(tester, ui.PointerChange.hover, on);
    swapped.value = true;
    await tester.pump();
    expect(shown.skip(3), ['click', 'grab']);
    mouse(tester, ui.PointerChange.remove, on);
    expect(shown.last, 'basic');
    expect(hovers, 0);
    // Off the phone Flutter shows it, and back on it the phone does.
    phone.apply({'phone': '0'});
    await tester.pump();
    mouse(tester, ui.PointerChange.hover, on);
    await tester.pump();
    expect((shown.last, hovers), ('grab', 1));
    shown.clear();
    phone.apply({'phone': '1'});
    await tester.pump();
    expect(shown, ['grab']);
  });

  testWidgets('the app hears of the island, and only on the phone', (
    tester,
  ) async {
    StintIsland? island;
    await show(
      tester,
      Builder(
        builder: (context) {
          island = StintIsland.maybeOf(context);
          return const SizedBox();
        },
      ),
    );
    expect(island!.place, const Rect.fromLTWH(138, 14, 126, 37));
    island!.onGrown(true);
    expect(page.grown, isTrue);
    phone.apply({'phone': '0'});
    await tester.pump();
    expect(island, isNull);
  });

  testWidgets('the bars take the colour the app asks for', (tester) async {
    await show(
      tester,
      const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SizedBox.expand(),
      ),
    );
    expect(page.ink, Brightness.light);
    await show(
      tester,
      const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SizedBox.expand(),
      ),
    );
    expect(page.ink, Brightness.dark);
  });
}
