// RawCarouselController: an app drives a carousel from outside, as a
// PageController drives a PageView, and builds its own pager from the
// controller's page and position.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawCarouselDetails? _details;
final List<int> _changes = [];

Widget _view({
  RawCarouselController? controller,
  int initialPage = 0,
  bool loop = false,
  Duration? autoplayInterval,
  RawMotion motion = const RawMotion.timed(
    duration: Duration(milliseconds: 350),
    curve: Curves.easeInOutCubic,
  ),
  Key? key,
}) => SizedBox(
  width: 300,
  height: 200,
  child: RawCarousel(
    key: key,
    controller: controller,
    initialPage: initialPage,
    itemCount: 3,
    loop: loop,
    autoplayInterval: autoplayInterval,
    motion: motion,
    onPageChanged: _changes.add,
    itemBuilder: (context, i) => Center(child: Text('slide $i')),
    layoutBuilder: (context, viewport, details) {
      _details = details;
      return viewport;
    },
  ),
);

Widget _app(Widget child, {bool reduceMotion = false}) => harness(
  Align(alignment: Alignment.topLeft, child: child),
  reduceMotion: reduceMotion,
);

RawCarouselController _controller({int initialPage = 0}) {
  final controller = RawCarouselController(initialPage: initialPage);
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  setUp(_changes.clear);

  testWidgets('before a carousel takes it, it holds its first page and '
      'drives nothing', (tester) async {
    final controller = _controller(initialPage: 2);
    expect(controller.hasClients, isFalse);
    expect(controller.page, 2);
    expect(controller.position.value, 2);
    controller.jumpToPage(0);
    await controller.animateToPage(1);
    await controller.nextPage();
    await controller.previousPage();
    expect(controller.page, 2);
  });

  testWidgets('it starts the carousel on its page', (tester) async {
    final controller = _controller(initialPage: 2);
    await tester.pumpWidget(_app(_view(controller: controller)));
    expect(controller.hasClients, isTrue);
    expect(_details!.page, 2);
    expect(find.text('slide 2'), findsOneWidget);
    expect(_details!.position.value, 2);
  });

  testWidgets('given a controller, the carousel takes no initialPage', (
    tester,
  ) async {
    final controller = _controller();
    expect(
      () => RawCarousel(
        controller: controller,
        initialPage: 1,
        itemCount: 3,
        itemBuilder: (context, i) => Text('$i'),
      ),
      throwsAssertionError,
    );
  });

  testWidgets('an app animates it to a page on its motion, and the future '
      'ends when the turn lands', (tester) async {
    final controller = _controller();
    var heard = 0;
    controller.addListener(() => heard++);
    await tester.pumpWidget(_app(_view(controller: controller)));
    var landed = false;
    unawaited(controller.animateToPage(2).then((_) => landed = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 175));
    expect(_details!.position.value, inExclusiveRange(0, 2));
    expect(controller.position.value, _details!.position.value);
    expect(landed, isFalse);
    await tester.pumpAndSettle();
    expect(landed, isTrue);
    expect(controller.page, 2);
    expect(_details!.page, 2);
    expect(controller.position.value, 2);
    expect(_changes, [1, 2], reason: 'onPageChanged as a turn passes each');
    expect(heard, 2, reason: 'the controller tells its listeners each page');
  });

  testWidgets("an app's motion for one turn: none lands at once, a spring "
      'springs', (tester) async {
    final controller = _controller();
    await tester.pumpWidget(_app(_view(controller: controller)));
    unawaited(controller.animateToPage(2, motion: RawMotion.none));
    await tester.pump();
    expect(controller.page, 2);
    expect(tester.hasRunningAnimations, isFalse);

    var landed = false;
    unawaited(
      controller
          .animateToPage(
            0,
            motion: const RawMotion.spring(dampingRatio: 1, stiffness: 300),
          )
          .then((_) => landed = true),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.position.value, inExclusiveRange(0, 2));
    await tester.pumpAndSettle();
    expect(landed, isTrue);
    expect(controller.page, 0);
  });

  testWidgets('an app jumps it; a page past the ends is the end', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(_app(_view(controller: controller)));
    controller.jumpToPage(2);
    await tester.pump();
    expect(controller.page, 2);
    expect(_details!.page, 2);
    expect(tester.hasRunningAnimations, isFalse);
    expect(_changes, [2]);
    controller.jumpToPage(9);
    await tester.pump();
    expect(controller.page, 2);
    controller.jumpToPage(-1);
    await tester.pump();
    expect(controller.page, 0);
  });

  testWidgets('next and previous stop at the ends of one that does not loop', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(_app(_view(controller: controller)));
    await controller.previousPage();
    await tester.pumpAndSettle();
    expect(controller.page, 0);
    unawaited(controller.nextPage());
    await tester.pumpAndSettle();
    unawaited(controller.nextPage());
    await tester.pumpAndSettle();
    expect(controller.page, 2);
    unawaited(controller.nextPage());
    await tester.pumpAndSettle();
    expect(controller.page, 2);
    unawaited(controller.previousPage());
    await tester.pumpAndSettle();
    expect(controller.page, 1);
  });

  testWidgets('next and previous go round one that loops, never back across '
      'the others', (tester) async {
    final controller = _controller();
    await tester.pumpWidget(_app(_view(controller: controller, loop: true)));
    unawaited(controller.previousPage());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 175));
    expect(find.text('slide 1'), findsNothing, reason: 'no rewind');
    await tester.pumpAndSettle();
    expect(controller.page, 2);
    unawaited(controller.nextPage());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 175));
    expect(find.text('slide 1'), findsNothing, reason: 'no rewind');
    await tester.pumpAndSettle();
    expect(controller.page, 0);
    // A page goes the nearer way round.
    unawaited(controller.animateToPage(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 175));
    expect(find.text('slide 1'), findsNothing);
    await tester.pumpAndSettle();
    expect(controller.page, 2);
  });

  testWidgets('under reduced motion, a turn from the app lands at once', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(
      _app(_view(controller: controller), reduceMotion: true),
    );
    unawaited(controller.animateToPage(2));
    await tester.pump();
    expect(controller.page, 2);
    expect(tester.hasRunningAnimations, isFalse);
    unawaited(controller.previousPage());
    await tester.pump();
    expect(controller.page, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a swipe tells the controller as it tells onPageChanged', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(_app(_view(controller: controller)));
    await tester.drag(find.byType(PageView), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    expect(_changes, [1]);
  });

  testWidgets('a controller given in place of another: the carousel shows '
      'its page, and the old one drives it no more', (tester) async {
    final first = _controller();
    final second = _controller(initialPage: 2);
    await tester.pumpWidget(_app(_view(controller: first)));
    first.jumpToPage(1);
    await tester.pump();
    await tester.pumpWidget(_app(_view(controller: second)));
    await tester.pump();
    expect(first.hasClients, isFalse);
    expect(second.hasClients, isTrue);
    expect(_details!.page, 2);
    expect(find.text('slide 2'), findsOneWidget);
    expect(first.page, 1, reason: 'the old one keeps the page it last had');
    first.jumpToPage(0);
    await tester.pump();
    expect(first.page, 1, reason: 'with no carousel, it drives nothing');
    expect(_details!.page, 2);

    // Taken away: the carousel stays where it is, on a controller of its own.
    await tester.pumpWidget(_app(_view()));
    await tester.pump();
    expect(second.hasClients, isFalse);
    expect(_details!.page, 2);
    expect(find.text('slide 2'), findsOneWidget);

    // Given again: it shows the controller's page.
    await tester.pumpWidget(_app(_view(controller: first)));
    await tester.pump();
    expect(_details!.page, 1);
    expect(find.text('slide 1'), findsOneWidget);
    first.jumpToPage(0);
    await tester.pump();
    expect(_details!.page, 0);
  });

  testWidgets('one controller drives one carousel: two attached cannot be '
      'driven', (tester) async {
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _view(controller: controller, key: const ValueKey('a')),
            _view(controller: controller, key: const ValueKey('b')),
          ],
        ),
      ),
    );
    expect(controller.hasClients, isTrue);
    expect(() => controller.jumpToPage(1), throwsAssertionError);
    expect(() => controller.animateToPage(1), throwsAssertionError);
    expect(controller.nextPage, throwsAssertionError);
    // One taken away, the other is driven.
    await tester.pumpWidget(
      _app(
        Column(
          children: [_view(controller: controller, key: const ValueKey('b'))],
        ),
      ),
    );
    controller.jumpToPage(1);
    await tester.pump();
    expect(controller.page, 1);
  });

  for (final motion in [
    const RawMotion.timed(duration: Duration(milliseconds: 350)),
    const RawMotion.spring(dampingRatio: 1, stiffness: 300),
  ]) {
    testWidgets('the carousel gone mid-turn: the turn ends, the controller is '
        'free and can be disposed (${motion.runtimeType})', (tester) async {
      final controller = RawCarouselController();
      await tester.pumpWidget(_app(_view(controller: controller)));
      var landed = false;
      unawaited(
        controller.animateToPage(2, motion: motion).then((_) => landed = true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pump();
      expect(landed, isTrue);
      expect(controller.hasClients, isFalse);
      expect(tester.takeException(), isNull);
      controller.dispose();
    });
  }

  testWidgets("an owner that disposes its controller as the carousel goes, "
      "mid-turn, as a State does", (tester) async {
    late _OwnerState owner;
    await tester.pumpWidget(_app(_Owner(onState: (s) => owner = s)));
    unawaited(owner.controller.animateToPage(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(_app(const SizedBox()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a turn the app starts is told to a screen reader, as a '
      "control's is, while autoplay's are not", (tester) async {
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        _view(
          controller: controller,
          autoplayInterval: const Duration(seconds: 3),
        ),
      ),
    );
    expect(_details!.playing, isTrue);
    tester.takeAnnouncements();
    unawaited(controller.nextPage());
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Slide 2 of 3'),
      reason: "the app's turn is told",
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(controller.page, 2, reason: 'autoplay turned it');
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      isNot(contains('Slide 3 of 3')),
      reason: "autoplay's turn is not",
    );
    controller.jumpToPage(0);
    await tester.pump();
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Slide 1 of 3'),
      reason: "the app's jump is told",
    );
  });

  testWidgets("a pager bar built from the controller's page and one from "
      'onPageChanged agree through a swipe, frame by frame', (tester) async {
    final controller = _controller();
    var app = 0;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 300,
                height: 200,
                child: RawCarousel(
                  controller: controller,
                  itemCount: 3,
                  onPageChanged: (page) => setState(() => app = page),
                  itemBuilder: (context, i) => Center(child: Text('slide $i')),
                  layoutBuilder: (context, viewport, details) {
                    _details = details;
                    return viewport;
                  },
                ),
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Text('bar ${controller.page}'),
              ),
              ValueListenableBuilder<double>(
                valueListenable: controller.position,
                builder: (context, at, _) =>
                    Text('dots ${at.toStringAsFixed(2)}'),
              ),
              Text('app $app'),
            ],
          ),
        ),
      ),
    );
    final seen = <int>{};
    final drag = await tester.startGesture(const Offset(150, 100));
    for (var i = 0; i < 12; i++) {
      await drag.moveBy(const Offset(-20, 0));
      await tester.pump();
      expect(find.text('bar ${controller.page}'), findsOneWidget);
      expect(find.text('app ${controller.page}'), findsOneWidget);
      expect(_details!.page, controller.page);
      expect(
        find.text('dots ${_details!.position.value.toStringAsFixed(2)}'),
        findsOneWidget,
        reason: 'the dots follow the swipe mid-move',
      );
      seen.add(controller.page);
    }
    await drag.up();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('bar ${controller.page}'), findsOneWidget);
      expect(find.text('app ${controller.page}'), findsOneWidget);
    }
    await tester.pumpAndSettle();
    expect(seen, containsAll([0, 1]), reason: 'the swipe passed half way');
    expect(controller.page, 1);
    expect(find.text('bar 1'), findsOneWidget);
    expect(find.text('app 1'), findsOneWidget);
    expect(find.text('dots 1.00'), findsOneWidget);
  });

  test('it describes itself', () {
    final controller = _controller(initialPage: 1);
    expect(
      controller.toString(),
      allOf(contains('RawCarouselController#'), contains('page: 1')),
    );
    expect(controller, isA<ChangeNotifier>());
    expect(controller.position, isA<ValueListenable<double>>());
  });
}

class _Owner extends StatefulWidget {
  const _Owner({required this.onState});

  final ValueChanged<_OwnerState> onState;

  @override
  State<_Owner> createState() => _OwnerState();
}

class _OwnerState extends State<_Owner> {
  final controller = RawCarouselController();

  @override
  void initState() {
    super.initState();
    widget.onState(this);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _view(controller: controller);
}
