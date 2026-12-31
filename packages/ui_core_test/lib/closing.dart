/// A test of how the menus, popovers and dialogs of a design system go again ([testClosing]).
///
/// ```dart
/// testClosing(
///   app: (home) => PlannerApp(home: home),
///   parts: {
///     'a select': () => PlannerSelect(
///       options: const ['Hall', 'Garden'],
///       value: 'Hall',
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that what opens with a movement closes with one too, and that nothing stands still before it goes.
///
/// It opens each part with a finger on a phone and with a mouse in a desktop's window, and closes it with Escape, with a
/// press beside it, and with Android's back button. It looks at every picture on the way. What opens at once may go at
/// once. It must not wait first, though, as a popover does that runs a spring that nothing in it moves by: for that one,
/// `RawPopover(motion: RawMotion.none)`. With Reduce Motion it may open and close at once.
///
/// [app] puts a home page in the design system's app. [parts] are what to test, such as a menu, a select, a popover and
/// a dialog with their names. In each, a tap on a control opens it. With [moves] each of them has to open with a
/// movement, as the lists of a design system do whose menus move.
void testClosing({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> parts,
  bool moves = false,
}) {
  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final (on, platform, window, lessMotion, ways) in _devices) {
      testWidgets('$name goes as it came, $on', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: lessMotion);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final semantics = tester.ensureSemantics();
        EditableText.debugDeterministicCursor = true;
        final film = _Film(tester, () => app(_page(part())), platform);
        try {
          for (final MapEntry(key: way, value: close) in ways.entries) {
            await film.open();
            final opened = _moves(_steps(film.opening));
            if (moves && !lessMotion) {
              expect(
                _moves(_steps(film.opening), least: _faint),
                greaterThan(2),
                reason: 'It opens at once.',
              );
            }
            await close(tester);
            final closing = await film.shoot();
            // It stayed open: this isn't one of its ways.
            if (_apart(closing.last, film.before) >
                _apart(closing.last, film.opening.last)) {
              continue;
            }
            final steps = _steps([film.opening.last, ...closing]);
            if (opened > 2 && !lessMotion) {
              expect(
                _moves(steps),
                greaterThan(2),
                reason: '$way: it opens in $opened steps, and closes in fewer.',
              );
            }
            final still = _stillBefore(steps);
            expect(
              still,
              lessThanOrEqualTo(_mostStill),
              reason:
                  '$way: it stands still for ${still * _frame.inMilliseconds} '
                  'ms before it goes.',
            );
          }
        } finally {
          EditableText.debugDeterministicCursor = false;
          await film.end();
          semantics.dispose();
        }
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

const Duration _frame = Duration(milliseconds: 16);

// For how many pictures it may stand there before it goes. A popover goes when a fiftieth of its way is left, and one that
// moves by a few pixels only has done them some pictures earlier.
const int _mostStill = 6;

typedef _Way = Future<void> Function(WidgetTester tester);

const Map<String, _Way> _onPhone = {
  'With a back': _back,
  'With a press beside it': _beside,
};
const Map<String, _Way> _onDesktop = {
  'With Escape': _escape,
  'With a press beside it': _beside,
};

const List<(String, TargetPlatform, Size, bool, Map<String, _Way>)> _devices = [
  ('on a phone', TargetPlatform.android, Size(400, 800), false, _onPhone),
  (
    'on a phone with less motion',
    TargetPlatform.android,
    Size(400, 800),
    true,
    _onPhone,
  ),
  ('on a desktop', TargetPlatform.windows, Size(1200, 900), false, _onDesktop),
];

// As Android sends it.
Future<void> _back(WidgetTester tester) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
      (_) {},
    );

Future<void> _escape(WidgetTester tester) =>
    tester.sendKeyEvent(LogicalKeyboardKey.escape);

// At the foot of the window, where no part of the page is, and at its top for a
// sheet that stands at the foot.
Future<void> _beside(WidgetTester tester) async {
  final window = tester.view.physicalSize;
  await tester.tapAt(Offset(window.width - 6, window.height - 6));
  await tester.pump();
  await tester.tapAt(const Offset(6, 6));
}

Widget _page(Widget part) => Align(
  alignment: Alignment.topCenter,
  child: Padding(
    padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
    child: part,
  ),
);

/// The pictures of what a control opens, in the place where it opens.
class _Film {
  _Film(this.tester, this.app, this.platform);

  final WidgetTester tester;
  final Widget Function() app;
  final TargetPlatform platform;

  // The control that opens it, and where the part is then.
  Offset? _opener;
  Rect _place = Rect.zero;
  TestGesture? _mouse;

  /// How the place looks before anything has opened, and the pictures as it
  /// opens.
  late Uint8List before;
  late List<Uint8List> opening;

  /// Opens it, and leaves it open.
  Future<void> open() async {
    if (_opener == null) await _find();
    await _show();
    before = await _picture();
    await _press(_opener!);
    opening = [before, ...await shoot()];
  }

  Future<void> _find() async {
    await _show();
    for (final control in controlsOn(tester)) {
      final said = saidOn(tester);
      await _press(control.center);
      await restOf(tester);
      final fresh = saidOn(tester)
        ..removeWhere((words, _) => said.containsKey(words));
      if (fresh.isEmpty) {
        await _show();
        continue;
      }
      _opener = control.center;
      _place = _clearOf(
        fresh.values.reduce((a, b) => a.expandToInclude(b)),
        control.inflate(12),
      );
      return;
    }
    fail('Nothing in it opens anything.');
  }

  // [part] in whole pixels, without the rows that [control] is in: its own
  // colours change too.
  Rect _clearOf(Rect part, Rect control) {
    final window = Offset.zero & tester.view.physicalSize;
    final seen = part.intersect(window);
    final under = seen.bottom - control.bottom, over = control.top - seen.top;
    final free = !seen.overlaps(control)
        ? seen
        : under >= over
        ? Rect.fromLTRB(seen.left, control.bottom, seen.right, seen.bottom)
        : Rect.fromLTRB(seen.left, seen.top, seen.right, control.top);
    return Rect.fromLTRB(
      free.left.floorToDouble(),
      free.top.floorToDouble(),
      free.right.ceilToDouble(),
      free.bottom.ceilToDouble(),
    );
  }

  Future<void> _show() async {
    await tester.pumpWidget(const SizedBox());
    await restOf(tester);
    await tester.pumpWidget(app());
    await restOf(tester);
  }

  Future<void> _press(Offset at) async {
    if (platform != TargetPlatform.windows) return tester.tapAt(at);
    if (_mouse == null) {
      _mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await _mouse!.addPointer(location: at);
    }
    await _mouse!.moveTo(at);
    await tester.pump();
    await _mouse!.down(at);
    await _mouse!.up();
  }

  /// The pictures from now on, until nothing has changed for a while.
  Future<List<Uint8List>> shoot() async {
    final pictures = <Uint8List>[];
    for (var quiet = 0; quiet < 40 && pictures.length < 240;) {
      await tester.pump(_frame);
      final picture = await _picture();
      quiet = pictures.isEmpty || _apart(pictures.last, picture) > 0
          ? 0
          : quiet + 1;
      pictures.add(picture);
      if (quiet > 4 && !tester.binding.hasScheduledFrame) break;
    }
    return pictures;
  }

  Future<Uint8List> _picture() async => (await tester.runAsync(() async {
    final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
    final image = await layer.toImage(_place);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;

  Future<void> end() async {
    await _mouse?.removePointer();
    await tester.pumpWidget(const SizedBox());
    await restOf(tester);
  }
}

// How far two pictures are apart; colours that the eye takes for one don't
// count.
int _apart(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    final d = (a[i] - b[i]).abs();
    if (d > 5) sum += d;
  }
  return sum;
}

// How far each of [pictures] is from the one before, as a share of the way from
// the first to the last.
List<double> _steps(List<Uint8List> pictures) {
  final whole = _apart(pictures.first, pictures.last);
  return [
    if (whole > 0)
      for (var i = 1; i < pictures.length; i++)
        _apart(pictures[i - 1], pictures[i]) / whole,
  ];
}

// The steps in which something moves.
int _moves(List<double> steps, {double least = 0.01}) =>
    steps.where((step) => step > least).length;

// A step of a white list that fades in over a white page.
const double _faint = 0.001;

// For how many pictures it stood there, all but still, before it was gone in one
// step.
int _stillBefore(List<double> steps) {
  final end = steps.lastIndexWhere((step) => step > 0.02);
  var still = 0;
  while (end - still > 0 && steps[end - still - 1] < 0.002) {
    still++;
  }
  return still;
}
