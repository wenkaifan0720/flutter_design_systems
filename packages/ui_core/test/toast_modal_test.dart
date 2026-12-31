import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// The bare reference painter: the message, and the action as a pressable.
Widget _paint(BuildContext context, RawToastDetails details) => Container(
  key: ValueKey('toast-${details.toast.message}'),
  color: const Color(0xFFEEEEEE),
  padding: const EdgeInsets.all(8),
  child: Row(
    children: [
      Expanded(child: Text(details.toast.message)),
      if (details.runAction != null)
        RawButton(
          onPressed: details.runAction,
          minimumSize: const Size(48, 48),
          builder: (context, states, _) => Text(details.toast.actionLabel!),
        ),
    ],
  ),
);

late RawToasterState _toaster;

// Why each watched toast closed, once it has: read after pumping, so a toast
// that never closes fails the expectation rather than hanging the test.
final _reasons = <RawToastController, RawToastClosedReason>{};
RawToastController _watch(RawToastController shown) {
  unawaited(shown.closed.then((reason) => _reasons[shown] = reason));
  return shown;
}

late BuildContext _page;

Widget _app({Widget? home}) => harness(
  home ??
      Builder(
        builder: (context) {
          _page = context;
          return const SizedBox.expand();
        },
      ),
  wrap: (context, navigator) => RawToaster(
    constraints: const BoxConstraints(maxWidth: 300),
    toastBuilder: _paint,
    child: Builder(
      builder: (context) {
        _toaster = RawToaster.of(context);
        return navigator!;
      },
    ),
  ),
);

// A menu that blocks, as Material's popup menu does: a popup route whose
// barrier is clear and closes it on a tap.
class _MenuRoute extends PopupRoute<void> {
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Dismiss menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 150);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => const Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 160, height: 120, child: Text('Menu')),
  );
}

// One that takes longer to leave than a toast to come in.
class _SlowRoute extends _MenuRoute {
  @override
  Duration get transitionDuration => const Duration(milliseconds: 600);
}

// The modal routes a look stands over the page: a dialog, a sheet, and a
// menu that blocks. Each names itself in its page.
final _modals = <String, Route<void> Function()>{
  'dialog': () => RawModalDialogRoute<void>(
    builder: (context, details) => const Center(
      child: SizedBox(width: 200, height: 100, child: Text('Dialog')),
    ),
  ),
  'sheet': () => RawBottomSheetRoute<void>(
    builder: (context, details) =>
        const SizedBox(height: 240, child: Text('Sheet')),
  ),
  'menu': _MenuRoute.new,
};

String _label(String kind) => kind[0].toUpperCase() + kind.substring(1);

void main() {
  for (final kind in _modals.keys) {
    testWidgets('under a $kind a toast takes no focus, no screen reader and '
        'no tap, and its time waits (neumorphism r4 F3)', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app());
      var undone = 0;
      final shown = _watch(
        _toaster.show(
          RawToast(
            message: 'Saved',
            actionLabel: 'Undo',
            onAction: () => undone++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final undoAt = tester.getCenter(find.text('Undo'));
      expect(find.semantics.byLabel(RegExp('Saved')), findsOneWidget);

      unawaited(Navigator.of(_page).push(_modals[kind]!()));
      await tester.pump();
      await tester.pump();
      expect(
        find.semantics.byLabel(RegExp('Saved')),
        findsNothing,
        reason: 'out of a screen reader\'s reach as it starts to fade',
      );
      await tester.pumpAndSettle();
      expect(find.text(_label(kind)), findsOneWidget);

      expect(
        find.semantics.byLabel(RegExp('Saved')),
        findsNothing,
        reason: 'a screen reader hears the $kind, not the toast',
      );
      Focus.of(tester.element(find.text('Undo'))).requestFocus();
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Undo'))).hasFocus,
        isFalse,
        reason: 'no focus reaches the toast',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.f6);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Undo'))).hasFocus,
        isFalse,
        reason: 'nor F6',
      );
      expect(_toaster.paused, isTrue);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(_toaster.shownCount, 1, reason: 'its time waits under the $kind');

      // A tap where its key stood reaches the barrier, not the key.
      await tester.tapAt(undoAt);
      await tester.pumpAndSettle();
      expect(undone, 0);
      // The barrier closed it, or the sheet took the tap.
      if (find.text(_label(kind)).evaluate().isNotEmpty) {
        Navigator.of(_page).pop();
        await tester.pumpAndSettle();
      }

      // Back over the page, the toast is a toast again.
      expect(_toaster.paused, isFalse);
      expect(find.semantics.byLabel(RegExp('Saved')), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(_reasons[shown], RawToastClosedReason.action);
      semantics.dispose();
    });
  }

  testWidgets('a toast comes back from under a dialog with the time it had '
      'left', (tester) async {
    await tester.pumpWidget(_app());
    final shown = _watch(_toaster.show(const RawToast(message: 'Saved')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_toaster.shownCount, 1);
    unawaited(Navigator.of(_page).push(_modals['dialog']!()));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 20));
    expect(_toaster.shownCount, 1);
    Navigator.of(_page).pop();
    await tester.pump();
    expect(_toaster.shownCount, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Saved'), findsOneWidget, reason: 'a second was left');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
    expect(_reasons[shown], RawToastClosedReason.timeout);
  });

  testWidgets('a toast raised under a sheet waits for it to close, then runs '
      'its whole time', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    unawaited(Navigator.of(_page).push(_modals['sheet']!()));
    await tester.pumpAndSettle();
    final shown = _watch(_toaster.show(const RawToast(message: 'Added')));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('Added')), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(_toaster.shownCount, 1, reason: 'it waits under the sheet');
    Navigator.of(_page).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.semantics.byLabel(RegExp('Added')), findsOneWidget);
    expect(
      find.text('Added'),
      findsOneWidget,
      reason: 'its four seconds run now',
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_reasons[shown], RawToastClosedReason.timeout);
    semantics.dispose();
  });

  testWidgets('an Undo toast keeps its action through a dialog, however long '
      'it stays open', (tester) async {
    await tester.pumpWidget(_app());
    var undone = 0;
    _toaster.show(
      RawToast(
        message: 'Deleted',
        actionLabel: 'Undo',
        onAction: () => undone++,
      ),
    );
    await tester.pumpAndSettle();
    unawaited(Navigator.of(_page).push(_modals['dialog']!()));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    Navigator.of(_page).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
  });

  testWidgets('a popover that does not block, and a page pushed over the '
      'page, leave the toasts alone', (tester) async {
    await tester.pumpWidget(
      _app(
        home: Builder(
          builder: (context) {
            _page = context;
            return Align(
              alignment: Alignment.topCenter,
              child: RawPopover(
                anchorBuilder: (context, anchor) => GestureDetector(
                  onTap: anchor.toggle,
                  child: const SizedBox(
                    width: 120,
                    height: 40,
                    child: Text('More'),
                  ),
                ),
                overlayBuilder: (context, info) => const SizedBox(
                  width: 120,
                  height: 80,
                  child: Text('Popover'),
                ),
              ),
            );
          },
        ),
      ),
    );
    var undone = 0;
    _toaster.show(
      RawToast(message: 'Saved', actionLabel: 'Undo', onAction: () => undone++),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Popover'), findsOneWidget);
    expect(_toaster.paused, isFalse);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);

    _toaster.show(const RawToast(message: 'Moved'));
    await tester.pumpAndSettle();
    unawaited(
      Navigator.of(_page).push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) =>
              const SizedBox.expand(child: Text('Detail')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_toaster.paused, isFalse);
    expect(
      find.semantics.byLabel(RegExp('Moved')),
      findsOneWidget,
      reason: 'heard over a pushed page',
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(
      find.text('Moved'),
      findsNothing,
      reason: 'its time ran on the page',
    );
  });

  testWidgets('a toaster in a dialog of its own is not put aside by it', (
    tester,
  ) async {
    late RawToasterState inner;
    await tester.pumpWidget(_app());
    unawaited(
      Navigator.of(_page).push(
        RawModalDialogRoute<void>(
          builder: (context, details) => Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: RawToaster(
                toastBuilder: _paint,
                child: Builder(
                  builder: (context) {
                    inner = RawToaster.of(context);
                    return const Text('Dialog');
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    var undone = 0;
    inner.show(
      RawToast(
        message: 'Copied',
        actionLabel: 'Undo',
        onAction: () => undone++,
      ),
    );
    await tester.pumpAndSettle();
    expect(inner.paused, isFalse);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
  });

  testWidgets('a dialog on a navigator inside the page (a shell '
      "destination's) puts the toasts aside too", (tester) async {
    late BuildContext inner;
    await tester.pumpWidget(
      _app(
        home: Navigator(
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            pageBuilder: (context, _, _) => Builder(
              builder: (context) {
                inner = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    _toaster.show(const RawToast(message: 'Saved', duration: null));
    await tester.pumpAndSettle();
    unawaited(Navigator.of(inner).push(_modals['dialog']!()));
    await tester.pumpAndSettle();
    expect(_toaster.paused, isTrue);
    expect(find.semantics.byLabel(RegExp('Saved')), findsNothing);
    Navigator.of(inner).pop();
    await tester.pumpAndSettle();
    expect(_toaster.paused, isFalse);
    expect(find.semantics.byLabel(RegExp('Saved')), findsOneWidget);
  });

  testWidgets('with focus above the navigator (a menu bar of the app\'s), '
      'the toasts come back as the dialog closes', (tester) async {
    final bar = FocusNode(debugLabel: 'menu bar');
    addTearDown(bar.dispose);
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) {
            _page = context;
            return const SizedBox.expand();
          },
        ),
        wrap: (context, navigator) => RawToaster(
          toastBuilder: _paint,
          child: Builder(
            builder: (context) {
              _toaster = RawToaster.of(context);
              return Column(
                children: [
                  Focus(
                    focusNode: bar,
                    child: const SizedBox(height: 40, child: Text('File')),
                  ),
                  Expanded(child: navigator!),
                ],
              );
            },
          ),
        ),
      ),
    );
    _toaster.show(const RawToast(message: 'Saved', duration: null));
    await tester.pumpAndSettle();
    unawaited(Navigator.of(_page).push(_modals['dialog']!()));
    await tester.pumpAndSettle();
    expect(_toaster.paused, isTrue);
    bar.requestFocus();
    await tester.pumpAndSettle();
    expect(_toaster.paused, isTrue, reason: 'the dialog still stands');
    Navigator.of(_page).pop();
    await tester.pumpAndSettle();
    expect(_toaster.paused, isFalse, reason: 'it closed');
    expect(find.semantics.byLabel(RegExp('Saved')), findsOneWidget);
  });

  // A page is a node of its own to a screen reader, as Material's and
  // Cupertino's routes make it.
  Widget inPage() => harness(
    Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: RawToaster(
        toastBuilder: _paint,
        child: Builder(
          builder: (context) {
            _page = context;
            _toaster = RawToaster.of(context);
            return const Center(child: Text('The page'));
          },
        ),
      ),
    ),
  );

  // Heard, and outlined where it stands.
  void expectHeardWhereItIs(WidgetTester tester, String message) {
    final node = find.semantics.byLabel(RegExp(message));
    expect(node, findsOneWidget);
    var rect = node.evaluate().single.rect;
    for (
      SemanticsNode? at = node.evaluate().single;
      at != null;
      at = at.parent
    ) {
      if (at.transform case final to?) {
        rect = MatrixUtils.transformRect(to, rect);
      }
    }
    final ratio = tester.view.devicePixelRatio;
    final drawn = tester.getRect(find.byKey(ValueKey('toast-$message')));
    expect(rect.left / ratio, moreOrLessEquals(drawn.left, epsilon: 1));
    expect(rect.top / ratio, moreOrLessEquals(drawn.top, epsilon: 1));
    expect(rect.right / ratio, moreOrLessEquals(drawn.right, epsilon: 1));
    expect(rect.bottom / ratio, moreOrLessEquals(drawn.bottom, epsilon: 1));
  }

  // The route hides the page from a screen reader until it is gone. What the
  // region of the toasts becomes in that time has to count afterwards.
  for (final MapEntry(key: name, value: route) in {
    ..._modals,
    'slow menu': _SlowRoute.new,
    // A page over the page, as a file's.
    'page': () => PageRouteBuilder<void>(
      transitionsBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, _) =>
          const SizedBox.expand(child: Text('The file')),
    ),
  }.entries) {
    testWidgets('in a page, a toast shown as a $name closes is heard', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(inPage());
      unawaited(Navigator.of(_page).push(route()));
      await tester.pumpAndSettle();
      Navigator.of(_page).pop();
      _toaster.show(const RawToast(message: 'Saved', duration: null));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel(RegExp('The page')), findsOneWidget);
      expectHeardWhereItIs(tester, 'Saved');
      semantics.dispose();
    });

    testWidgets('in a page, a second toast shown as a $name closes is heard, '
        'and the first still is', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(inPage());
      final first = _watch(
        _toaster.show(const RawToast(message: 'Saved', duration: null)),
      );
      await tester.pumpAndSettle();
      unawaited(Navigator.of(_page).push(route()));
      await tester.pumpAndSettle();
      Navigator.of(_page).pop();
      _toaster.show(const RawToast(message: 'Moved', duration: null));
      await tester.pumpAndSettle();
      expectHeardWhereItIs(tester, 'Saved');
      expectHeardWhereItIs(tester, 'Moved');
      expect(_reasons[first], isNull);
      semantics.dispose();
    });
  }

  // A menu that a hold opens is no route and has no focus: the toaster doesn't
  // hear of it, and the page behind it is as silent.
  testWidgets('in a page, a toast shown while something without the focus '
      'silences the page is heard after it, a later one too', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(inPage());
    for (final message in ['Saved', 'Moved']) {
      final silent = OverlayEntry(
        builder: (_) => const BlockSemantics(
          child: IgnorePointer(child: SizedBox.expand()),
        ),
      );
      Navigator.of(_page).overlay!.insert(silent);
      await tester.pumpAndSettle();
      final shown = _toaster.show(RawToast(message: message, duration: null));
      await tester.pumpAndSettle();
      silent
        ..remove()
        ..dispose();
      await tester.pumpAndSettle();
      expectHeardWhereItIs(tester, message);
      shown.dismiss();
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel(message), findsNothing);
    }
    semantics.dispose();
  });
}
