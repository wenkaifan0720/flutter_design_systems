// What a screen reader is told a dialog, a sheet or a popover is, and where it
// stands as one opens.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _title(String words) => Semantics(header: true, child: Text(words));

Widget _button(String name, {VoidCallback? onPressed}) => RawButton(
  onPressed: onPressed ?? () {},
  builder: (context, states, _) => Text(name),
);

final _content = <String, Widget>{
  'titled': Column(
    mainAxisSize: MainAxisSize.min,
    children: [_title('Delivery'), _title('When'), _button('Send')],
  ),
  'with words alone': Column(
    mainAxisSize: MainAxisSize.min,
    children: [_title('Delivery'), const Text('Tomorrow at nine')],
  ),
  'untitled': _button('Send'),
};

typedef _Opener = Route<void> Function(Widget child, String? label);

final _routes = <String, _Opener>{
  'a page': (child, label) =>
      RawModalRoute(builder: (context, details) => child),
  'a dialog': (child, label) => RawModalDialogRoute(
    semanticLabel: label,
    builder: (context, details) => child,
  ),
  'an alert': (child, label) => RawModalDialogRoute(
    isAlert: true,
    semanticLabel: label,
    builder: (context, details) => child,
  ),
  'a bottom sheet': (child, label) => RawBottomSheetRoute(
    semanticLabel: label,
    builder: (context, details) => child,
  ),
  'a side sheet': (child, label) => RawSideSheetRoute(
    semanticLabel: label,
    builder: (context, details) => child,
  ),
};

// The names of the page that a screen reader has before it, without the app's
// own, and the nodes with the focus in it.
({List<String> names, List<String> focused}) _heard(WidgetTester tester) {
  final names = <String>[];
  final focused = <String>[];
  void visit(SemanticsNode node, bool inside) {
    final flags = node.flagsCollection;
    final isPage = flags.scopesRoute && flags.namesRoute;
    if (isPage) names.add(node.label);
    if (flags.isFocused == Tristate.isTrue) focused.add(node.label);
    node.visitChildren((child) {
      visit(child, inside || isPage);
      return true;
    });
  }

  visit(tester.binding.rootPipelineOwnerSemantics, false);
  return (names: names, focused: focused);
}

extension on TestWidgetsFlutterBinding {
  SemanticsNode get rootPipelineOwnerSemantics =>
      renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!;
}

const _desktops = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
});

void main() {
  Future<void> open(
    WidgetTester tester,
    Route<void> route, {
    Future<void> Function(WidgetTester tester)? settle,
  }) async {
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => _button(
            'Open',
            onPressed: () => Navigator.of(context).push(route),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle?.call(tester);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: what, value: route) in _routes.entries) {
    testWidgets('$what has the name of its first heading', (tester) async {
      await open(tester, route(_content['titled']!, null));
      expect(_heard(tester).names, ['Delivery']);
    }, variant: TargetPlatformVariant.all());

    testWidgets('$what with nothing to press has the focus on its name', (
      tester,
    ) async {
      await open(tester, route(_content['with words alone']!, null));
      expect(_heard(tester).focused, ['Delivery']);
    }, variant: _desktops);

    if (what == 'a page') continue;
    testWidgets('$what has the name it is given', (tester) async {
      await open(tester, route(_content['titled']!, 'Your parcel'));
      expect(_heard(tester).names, ['Your parcel']);
    });

    testWidgets('$what without a heading says what it is', (tester) async {
      await open(tester, route(_content['untitled']!, null));
      expect(_heard(tester).names, [
        switch (what) {
          'an alert' => 'Alert',
          'a bottom sheet' => 'Bottom Sheet',
          _ => 'Dialog',
        },
      ]);
    });
  }

  for (final MapEntry(key: what, value: route) in _routes.entries) {
    testWidgets('a surface of its own gives $what its name', (tester) async {
      final name = ValueNotifier<String?>('Your parcel');
      addTearDown(name.dispose);
      await open(
        tester,
        route(
          ValueListenableBuilder(
            valueListenable: name,
            builder: (context, name, _) =>
                RawPageSemantics(label: name, child: _content['titled']!),
          ),
          null,
        ),
      );
      expect(_heard(tester).names, ['Your parcel']);
      name.value = 'Her parcel';
      await tester.pumpAndSettle();
      expect(_heard(tester).names, ['Her parcel']);
      name.value = null;
      await tester.pumpAndSettle();
      expect(_heard(tester).names, ['Delivery']);
    });
  }

  for (final (what, content, name) in [
    ('the name it is given', 'titled', 'Your parcel'),
    ('the name of its first heading', 'titled', null),
    ('a name without a heading', 'untitled', null),
  ]) {
    testWidgets('a surface on another route has $what', (tester) async {
      await open(
        tester,
        PageRouteBuilder(
          opaque: false,
          fullscreenDialog: true,
          pageBuilder: (context, _, _) =>
              RawPageSemantics(label: name, child: _content[content]!),
        ),
      );
      final expected = name ?? (content == 'titled' ? 'Delivery' : 'Dialog');
      expect(_heard(tester).names, [expected]);
      expect(_heard(tester).focused, [expected]);
    }, variant: _desktops);
  }

  testWidgets('a surface laid out on a page leaves the focus', (tester) async {
    await tester.pumpWidget(
      harness(RawPageSemantics(child: _content['titled']!)),
    );
    await tester.pumpAndSettle();
    expect(_heard(tester).names, ['Delivery']);
    expect(_heard(tester).focused, isEmpty);
  }, variant: _desktops);

  testWidgets('a heading that comes in later is the name', (tester) async {
    final heard = <String>{};
    await open(
      tester,
      RawModalDialogRoute(
        builder: (context, details) => AnimatedBuilder(
          animation: details.animation,
          child: _content['with words alone'],
          builder: (context, child) => Visibility(
            visible: details.animation.value > 0.5,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: child!,
          ),
        ),
      ),
      settle: (tester) async {
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          heard.addAll(_heard(tester).names);
        }
      },
    );
    expect(heard, {'Delivery'});
  });

  testWidgets('a name follows its heading', (tester) async {
    final step = ValueNotifier('One of two');
    addTearDown(step.dispose);
    await open(
      tester,
      RawBottomSheetRoute(
        builder: (context, details) => ValueListenableBuilder(
          valueListenable: step,
          builder: (context, words, _) => _title(words),
        ),
      ),
    );
    expect(_heard(tester).names, ['One of two']);
    step.value = 'Two of two, the last';
    await tester.pumpAndSettle();
    expect(_heard(tester).names, ['Two of two, the last']);
  });

  testWidgets('a page has a name when a part of it goes back to another page', (
    tester,
  ) async {
    // As a card that a finger held over the page.
    final card = GlobalKey();
    Widget app({required bool isHeld}) {
      final held = KeyedSubtree(key: card, child: _title('Delivery'));
      return harness(
        Column(
          children: [
            if (!isHeld) held,
            RawPageSemantics(
              child: Column(
                children: [
                  _AlwaysHolds(child: isHeld ? held : const SizedBox()),
                  _title('When'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    await tester.pumpWidget(app(isHeld: true));
    expect(_heard(tester).names, ['Delivery']);
    await tester.pumpWidget(app(isHeld: false));
    expect(_heard(tester).names, ['When']);
    await tester.pumpWidget(app(isHeld: true));
    expect(_heard(tester).names, ['Delivery']);
  });

  testWidgets('a page has the new name as its heading says other words', (
    tester,
  ) async {
    final words = ValueNotifier('One of two');
    addTearDown(words.dispose);
    await tester.pumpWidget(
      harness(
        RawPageSemantics(
          child: ValueListenableBuilder(
            valueListenable: words,
            builder: (context, words, _) => _title(words),
          ),
        ),
      ),
    );
    expect(_heard(tester).names, ['One of two']);
    words.value = 'Two of two';
    await tester.pump();
    expect(_heard(tester).names, ['Two of two']);
  });

  testWidgets('a page built again is not read again', (tester) async {
    final step = ValueNotifier(0);
    addTearDown(step.dispose);
    final child = _Read(child: _title('Delivery'));
    await tester.pumpWidget(
      harness(
        ValueListenableBuilder(
          valueListenable: step,
          builder: (context, step, _) => RawPageSemantics(child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_heard(tester).names, ['Delivery']);
    final read = tester.renderObject<_RenderRead>(find.byType(_Read));
    // Flutter's own checks read it in each frame.
    Future<int> readsOfAFrame() async {
      final before = read.reads;
      tester.binding.scheduleFrame();
      await tester.pump();
      return read.reads - before;
    }

    final idle = await readsOfAFrame();
    step.value++;
    expect(await readsOfAFrame(), idle);
  });

  testWidgets('a name follows a heading in a part of its own', (tester) async {
    final step = ValueNotifier('One of two');
    addTearDown(step.dispose);
    await open(
      tester,
      RawBottomSheetRoute(
        builder: (context, details) => SizedBox(
          height: 300,
          child: ListView(
            children: [
              ValueListenableBuilder(
                valueListenable: step,
                builder: (context, words, _) => Semantics(
                  container: true,
                  child: SizedBox(height: 40, child: _title(words)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(_heard(tester).names, ['One of two']);
    step.value = 'Two of two';
    await tester.pumpAndSettle();
    expect(_heard(tester).names, ['Two of two']);
  });

  group('a popover', () {
    Future<void> openPopover(
      WidgetTester tester,
      Widget child, {
      String? label,
      bool arrows = false,
      SemanticsRole? role,
    }) async {
      await tester.pumpWidget(
        harness(
          Center(
            child: RawPopover(
              semanticLabel: label,
              arrowKeyNavigation: arrows,
              role: role,
              anchorBuilder: (context, popover) =>
                  _button('Open', onPressed: popover.toggle),
              overlayBuilder: (context, info) => child,
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    testWidgets('that takes the focus is a page with a name', (tester) async {
      await openPopover(tester, _content['titled']!);
      expect(_heard(tester).names, ['Delivery']);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_heard(tester).names, isEmpty);

      await openPopover(tester, _content['titled']!, label: 'Your parcel');
      expect(_heard(tester).names, ['Your parcel']);
    }, variant: TargetPlatformVariant.all());

    testWidgets('with nothing to press has the focus on its name', (
      tester,
    ) async {
      await openPopover(tester, _content['with words alone']!);
      expect(_heard(tester).focused, ['Delivery']);
    }, variant: _desktops);

    testWidgets('that is a menu or a list is none', (tester) async {
      await openPopover(tester, _content['titled']!, arrows: true);
      expect(_heard(tester).names, isEmpty);
      await openPopover(tester, _content['titled']!, role: SemanticsRole.list);
      expect(_heard(tester).names, isEmpty);
    });
  });
}

// Has a child after every frame, and asks it without looking, as a widget may.
class _AlwaysHolds extends SingleChildRenderObjectWidget {
  const _AlwaysHolds({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHolds();
}

class _RenderHolds extends RenderProxyBox {
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      visitor(child!);
}

// Counts how often it is asked what it has for a screen reader.
class _Read extends SingleChildRenderObjectWidget {
  const _Read({super.child});

  @override
  _RenderRead createRenderObject(BuildContext context) => _RenderRead();
}

class _RenderRead extends RenderProxyBox {
  int reads = 0;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    reads++;
    super.visitChildrenForSemantics(visitor);
  }
}
