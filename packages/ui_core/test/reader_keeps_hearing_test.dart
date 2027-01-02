@Tags(['alone'])
library;

// On a Mac and on Windows a screen reader goes on hearing the app after a menu or a popover has closed: nothing that is open moves in the tree of
// what it hears, which Flutter's engine there can't take (reader_tree.dart). The binding fails a test by itself where something does.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';
import 'reader_tree.dart';

const _fade = RawMotion.timed(duration: Duration(milliseconds: 200));

Widget _button(String label, [VoidCallback? onPressed]) => RawButton(
  onPressed: onPressed ?? () {},
  semanticLabel: label,
  excludeSemantics: true,
  builder: (_, _, _) => SizedBox(width: 80, height: 40, child: Text(label)),
);

Widget _popover(
  MenuController controller,
  String label, {
  bool? blocks,
  bool menu = true,
  RawMotion motion = _fade,
  Widget? inside,
}) => RawPopover(
  controller: controller,
  semanticLabel: label,
  blockSemantics: blocks,
  arrowKeyNavigation: menu,
  motion: motion,
  anchorBuilder: (_, anchor) => _button('Open $label', anchor.toggle),
  overlayBuilder: (_, _) => inside ?? _button('In $label'),
);

Widget _page(List<Widget> children, {String words = 'Page'}) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Column(
    mainAxisSize: MainAxisSize.min,
    children: [Text(words), ...children],
  ),
);

Set<String> _heard(WidgetTester tester) => {
  for (final node
      in find.semantics.byPredicate((node) => node.label.isNotEmpty).evaluate())
    node.label,
};

void main() {
  ReaderTreeBinding.ensureInitialized();

  void everyWay(String what, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(
        what,
        (tester) async {
          final semantics = tester.ensureSemantics();
          await body(tester);
          semantics.dispose();
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.windows,
        }),
      );
  const short = Duration(milliseconds: 40);

  for (final (name, motion) in [
    ('that fades', _fade),
    ('without movement', RawMotion.none),
  ]) {
    for (final menu in [true, false]) {
      everyWay('${menu ? 'a menu' : 'a popover'} $name opens and closes', (
        tester,
      ) async {
        final controller = MenuController();
        Widget app(String words) => _page([
          _popover(controller, 'A', menu: menu, motion: motion),
        ], words: words);
        await tester.pumpWidget(app('Page'));
        for (var i = 0; i < 2; i++) {
          controller.open();
          await tester.pumpAndSettle();
          expect(_heard(tester), contains('In A'));
          expect(_heard(tester), isNot(contains('Page')));
          controller.close();
          await tester.pumpAndSettle();
          expect(_heard(tester), {'Page', 'Open A'});
        }
        // What changes afterwards is heard.
        await tester.pumpWidget(app('Changed'));
        await tester.pump();
        expect(_heard(tester), contains('Changed'));
      });
    }
  }

  for (final blocks in [true, false]) {
    everyWay('goes to another place in the page while it is open'
        '${blocks ? '' : ', with the page in reach'}', (tester) async {
      final controller = MenuController();
      final popover = KeyedSubtree(
        key: GlobalKey(),
        child: _popover(controller, 'A', menu: false, blocks: blocks),
      );
      Widget app({required bool framed}) => _page([
        if (framed)
          Semantics(container: true, label: 'Frame', child: popover)
        else
          popover,
      ]);
      await tester.pumpWidget(app(framed: false));
      controller.open();
      await tester.pumpAndSettle();
      for (final framed in [true, false]) {
        await tester.pumpWidget(app(framed: framed));
        await tester.pumpAndSettle();
        expect(_heard(tester), contains('In A'));
        expect(_heard(tester).contains('Page'), !blocks);
      }
      controller.close();
      await tester.pumpAndSettle();
      expect(_heard(tester), {'Page', 'Open A'});
    });
  }

  for (final tags in [true, false]) {
    everyWay('${tags ? 'a tag input' : 'a combobox'} with an open list gets a '
        'frame for its error', (tester) async {
      const colours = ['Red', 'Green'];
      Widget option(BuildContext _, String option, Set<WidgetState> _) =>
          SizedBox(height: 40, child: Text(option));
      final field = KeyedSubtree(
        key: GlobalKey(),
        child: tags
            ? RawTagInput<String>(
                values: const [],
                options: colours,
                onChanged: (_) {},
                fieldBuilder: (_, field) => plainField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                ),
                optionBuilder: option,
                tagBuilder: (_, value, _) => Text(value),
              )
            : RawCombobox<String>(
                options: colours,
                onSelected: (_) {},
                fieldBuilder: (_, field) => plainField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                ),
                optionBuilder: option,
              ),
      );
      Widget app({String? error}) => _page([
        if (error == null)
          field
        else
          RawInputDecorator(
            errorText: error,
            builder: (_, parts) => parts.control,
            child: field,
          ),
      ]);
      await tester.pumpWidget(app());
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      for (final error in ['Choose one', null]) {
        await tester.pumpWidget(app(error: error));
        await tester.pumpAndSettle();
        expect(_heard(tester), containsAll(['Page', 'Red', 'Green']));
      }
    });
  }

  const tip = Text('Tip');
  final target = GlobalKey();
  for (final MapEntry(key: what, value: (part, heard)) in {
    'a tooltip': (
      RawTooltip(
        semanticsTooltip: null,
        tooltipBuilder: (_, animation) =>
            RawTooltipContent(animation: animation, child: tip),
        child: _button('A'),
      ),
      {'Page', 'A', 'Tip'},
    ),
    // Its bubble is not for a reader, and has a node all the same.
    'a slider with its value': (
      SizedBox(
        width: 200,
        height: 40,
        child: RawSlider(
          value: .5,
          semanticLabel: 'A',
          onChanged: (_) {},
          showValueIndicator: RawSliderValueIndicator.always,
          valueIndicatorBuilder: (_, _) => tip,
          trackBuilder: (_, _) => const SizedBox(),
        ),
      ),
      {'Page', 'A'},
    ),
    'a tour': (
      RawTour(
        steps: [RawTourStep(target: target, semanticLabel: 'A')],
        step: 0,
        onStepChanged: (_) {},
        cardBuilder: (_, _) => tip,
        child: SizedBox(key: target, width: 80, height: 40),
      ),
      {'Page', 'Tip'},
    ),
  }.entries) {
    everyWay('$what goes to another place in the page while it shows', (
      tester,
    ) async {
      final one = KeyedSubtree(key: GlobalKey(), child: part);
      Widget app({required bool framed}) => _page([
        if (framed)
          Semantics(container: true, label: 'Frame', child: one)
        else
          one,
      ]);
      await tester.pumpWidget(app(framed: false));
      if (what == 'a tooltip') {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(find.text('A')));
        addTearDown(mouse.removePointer);
      }
      await tester.pumpAndSettle();
      for (final framed in [true, false]) {
        await tester.pumpWidget(app(framed: framed));
        await tester.pumpAndSettle();
        expect(find.text('Tip'), findsOne);
        expect(_heard(tester), containsAll(heard));
      }
    });
  }

  everyWay('a player fills the window, moves in the page and goes back', (
    tester,
  ) async {
    late RawPlayerDetails player;
    final one = RawPlayerControls(
      key: GlobalKey(),
      playback: const RawPlayback.live(isPlaying: false),
      onPlay: () {},
      onPause: () {},
      onFullScreenChanged: (_) {},
      controlsBuilder: (_, details) {
        player = details;
        return const Text('Controls');
      },
      child: const SizedBox(width: 200, height: 100),
    );
    Widget app({required bool framed}) => _page([
      if (framed)
        Semantics(container: true, label: 'Frame', child: one)
      else
        one,
    ]);
    await tester.pumpWidget(app(framed: false));
    for (final framed in [true, false]) {
      player.toggleFullScreen!();
      await tester.pumpAndSettle();
      expect(_heard(tester), isNot(contains('Page')));
      await tester.pumpWidget(app(framed: framed));
      await tester.pumpAndSettle();
      expect(_heard(tester), isNot(contains('Page')));
      player.toggleFullScreen!();
      await tester.pumpAndSettle();
      expect(_heard(tester), contains('Page'));
      expect(_heard(tester).join(), contains('Controls'));
    }
  });

  everyWay('closed while it opens, and opened while it closes', (tester) async {
    final controller = MenuController();
    await tester.pumpWidget(_page([_popover(controller, 'A')]));
    for (var i = 0; i < 2; i++) {
      controller.open();
      await tester.pump();
      await tester.pump(short);
      controller.close();
      await tester.pump();
      await tester.pump(short);
      controller.open();
      await tester.pump();
      await tester.pump(short);
    }
    await tester.pumpAndSettle();
    expect(_heard(tester), contains('In A'));
    expect(_heard(tester), isNot(contains('Page')));
    controller.close();
    await tester.pumpAndSettle();
    expect(_heard(tester), {'Page', 'Open A'});
  });

  everyWay('one opens while another closes, and back', (tester) async {
    final a = MenuController(), b = MenuController();
    await tester.pumpWidget(_page([_popover(a, 'A'), _popover(b, 'B')]));
    a.open();
    await tester.pumpAndSettle();
    a.close();
    b.open();
    await tester.pump();
    await tester.pump(short);
    a.open();
    b.close();
    await tester.pumpAndSettle();
    expect(_heard(tester), contains('In A'));
    expect(_heard(tester), isNot(contains('In B')));
    expect(_heard(tester), isNot(contains('Page')));
    a.close();
    await tester.pumpAndSettle();
    expect(_heard(tester), {'Page', 'Open A', 'Open B'});
  });

  everyWay('one in another: the inner closes first, or both at once', (
    tester,
  ) async {
    final outer = MenuController(), inner = MenuController();
    await tester.pumpWidget(
      _page([_popover(outer, 'A', inside: _popover(inner, 'B'))]),
    );
    for (final alone in [true, false]) {
      outer.open();
      await tester.pumpAndSettle();
      inner.open();
      await tester.pumpAndSettle();
      expect(_heard(tester), containsAll(['Open B', 'In B']));
      if (alone) {
        inner.close();
        await tester.pumpAndSettle();
        expect(_heard(tester), contains('Open B'));
        expect(_heard(tester), isNot(contains('In B')));
      }
      outer.close();
      await tester.pumpAndSettle();
      expect(_heard(tester), {'Page', 'Open A'});
    }
  });

  everyWay('thrown away while it is open, and while it closes', (tester) async {
    final controller = MenuController();
    for (final closes in [false, true]) {
      await tester.pumpWidget(_page([_popover(controller, 'A')]));
      controller.open();
      await tester.pumpAndSettle();
      if (closes) {
        controller.close();
        await tester.pump();
        await tester.pump(short);
      }
      await tester.pumpWidget(_page([]));
      await tester.pumpAndSettle();
      expect(_heard(tester), {'Page'});
    }
  });

  everyWay('a page comes over it while it closes', (tester) async {
    final controller = MenuController();
    await tester.pumpWidget(_page([_popover(controller, 'A')]));
    controller.open();
    await tester.pumpAndSettle();
    controller.close();
    await tester.pump();
    await tester.pump(short);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator))
      ..push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const Text('Next')),
      ).ignore();
    await tester.pumpAndSettle();
    expect(_heard(tester), {'Next'});
    navigator.pop();
    await tester.pumpAndSettle();
    expect(_heard(tester), {'Page', 'Open A'});
  });

  everyWay('the window gets another size while it is open', (tester) async {
    addTearDown(tester.view.reset);
    final controller = MenuController();
    await tester.pumpWidget(_page([_popover(controller, 'A')]));
    controller.open();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1500, 1500);
    await tester.pumpAndSettle();
    controller.close();
    await tester.pumpAndSettle();
    expect(_heard(tester), {'Page', 'Open A'});
  });

  for (final blocks in [true, false]) {
    everyWay('blockSemantics changes from $blocks while it is open', (
      tester,
    ) async {
      final controller = MenuController();
      Widget app({required bool blocks}) =>
          _page([_popover(controller, 'A', blocks: blocks)]);
      await tester.pumpWidget(app(blocks: blocks));
      controller.open();
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(blocks: !blocks));
      await tester.pumpAndSettle();
      expect(_heard(tester).contains('Page'), !blocks, reason: 'as it opened');
      controller.close();
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      expect(_heard(tester).contains('Page'), blocks, reason: 'the next time');
      controller.close();
      await tester.pumpAndSettle();
      expect(_heard(tester), {'Page', 'Open A'});
    });
  }

  testWidgets('elsewhere the page is heard as it starts to close', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = MenuController();
    await tester.pumpWidget(_page([_popover(controller, 'A')]));
    controller.open();
    await tester.pumpAndSettle();
    controller.close();
    await tester.pump();
    await tester.pump(short);
    expect(_heard(tester), contains('Page'));
    await tester.pumpAndSettle();
    semantics.dispose();
  }, variant: TargetPlatformVariant.mobile());
}
