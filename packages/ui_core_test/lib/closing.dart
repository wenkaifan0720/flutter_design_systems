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

import 'dart:math' as math;
import 'dart:typed_data' show Uint32List;
import 'dart:ui' show PointerDeviceKind, Scene, SceneBuilder;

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
/// a dialog with their names. In each, a tap on a control opens it. [typed] has, by the name of a part, what is typed
/// after the tap, for a list that opens by typing, such as that of a mentions field. With [moves] each of them has to
/// open with a movement, as the lists of a design system do whose menus move.
void testClosing({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> parts,
  Map<String, String> typed = const {},
  bool moves = false,
}) {
  assert(
    typed.keys.every(parts.containsKey),
    'typed names a part not in parts.',
  );
  for (final MapEntry(key: name, value: part) in parts.entries) {
    // Where the part opens, by platform, as each has one window.
    final openers = <TargetPlatform, _Opener>{};
    for (final (on, platform, window, lessMotion, ways) in _devices) {
      // Its pictures are the same without semantics, which only the search for the control needs.
      testWidgets('$name goes as it came, $on', semanticsEnabled: false, (
        tester,
      ) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: lessMotion);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        EditableText.debugDeterministicCursor = true;
        final film = _Film(
          tester,
          () => app(_page(part())),
          platform,
          openers,
          typed: typed[name],
        );
        try {
          for (final MapEntry(key: way, value: close) in ways.entries) {
            final opened = await film.open();
            final opening = film.opening!;
            final openedIn = _moves(opening.steps);
            if (moves && !lessMotion) {
              expect(
                _moves(opening.steps, least: _faint),
                greaterThan(2),
                reason: 'It opens at once.',
              );
            }
            await close(tester);
            final closing = await film.shoot(opened);
            // It stayed open: this isn't one of its ways.
            if (_apart(closing.last, opening.first) >
                _apart(closing.last, opened)) {
              continue;
            }
            final steps = closing.steps;
            if (openedIn > 2 && !lessMotion) {
              // What comes a row at a time may go in a step fewer than it came.
              expect(
                _moves(steps),
                greaterThan(math.min(2, openedIn - 2)),
                reason:
                    '$way: it opens in $openedIn steps, and closes in fewer.',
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

/// The middle of the control that opens it, and where it is once it is open.
typedef _Opener = ({Offset control, Rect place});

/// Pictures one after another, of which it keeps the first and the last, and how far each is from the one before.
class _Reel {
  _Reel(this.first) : last = first;

  final Uint8List first;
  Uint8List last;
  final List<int> _changes = [];

  int get length => _changes.length;

  /// Adds [picture], and gives back how far it is from the one before.
  int add(Uint8List picture) {
    final change = _apart(last, picture);
    _changes.add(change);
    last = picture;
    return change;
  }

  /// Adds [count] pictures that are all as the one before, up to [picture].
  void addStill(int count, Uint8List picture) {
    _changes.addAll(List.filled(count, 0));
    last = picture;
  }

  /// How far each is from the one before, as a share of the way from the first to the last.
  List<double> get steps {
    final whole = _apart(first, last);
    return [
      if (whole > 0)
        for (final change in _changes) change / whole,
    ];
  }
}

/// The pictures of what a control opens, in the place where it opens.
class _Film {
  _Film(this.tester, this.app, this.platform, this._openers, {this.typed});

  final WidgetTester tester;
  final Widget Function() app;
  final TargetPlatform platform;

  /// What is typed after the tap; null where the tap alone opens it.
  final String? typed;

  final Map<TargetPlatform, _Opener> _openers;
  late _Opener _opener;
  TestGesture? _mouse;

  /// The pictures as it opens, from the one before anything has opened. It opens the same each time, so once is enough.
  _Reel? opening;

  /// Opens it, leaves it open, and gives back how it looks then.
  Future<Uint8List> open() async {
    _opener = _openers[platform] ??= await _find();
    await _show();
    await _focus(_opener.control);
    if (opening != null) {
      await _start(_opener.control);
      await restOf(tester);
      return _picture();
    }
    final before = await _picture();
    await _start(_opener.control);
    return (opening = await shoot(before)).last;
  }

  Future<_Opener> _find() async {
    final semantics = tester.ensureSemantics();
    try {
      return await _firstOpener();
    } finally {
      semantics.dispose();
    }
  }

  Future<_Opener> _firstOpener() async {
    await _show();
    for (final control in controlsOn(tester)) {
      await _focus(control.center);
      final said = saidOn(tester);
      await _start(control.center);
      await restOf(tester);
      final fresh = saidOn(tester)
        ..removeWhere((words, _) => said.containsKey(words));
      if (fresh.isEmpty) {
        await _show();
        continue;
      }
      return (
        control: control.center,
        place: _clearOf(
          fresh.values.reduce((a, b) => a.expandToInclude(b)),
          // A list at the caret may lie over its own field, whose colours have
          // changed before anything is typed.
          typed == null ? control.inflate(12) : Rect.zero,
        ),
      );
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

  /// Gives the focus to the field in which something is [typed], before that.
  Future<void> _focus(Offset control) async {
    if (typed == null) return;
    await _press(control);
    await restOf(tester);
  }

  /// Does what opens it: a press on [control], or typing into it.
  Future<void> _start(Offset control) async {
    final typed = this.typed;
    if (typed == null) return _press(control);
    if (tester.testTextInput.hasAnyClients) {
      tester.testTextInput.enterText(typed);
    }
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

  /// The pictures from now on, after [first], until nothing has changed for a while.
  Future<_Reel> shoot(Uint8List first) async {
    final reel = _Reel(first);
    // The frames without a picture yet; null where nothing was drawn anew.
    final waiting = <Scene?>[];
    // For how many pictures it has stood still, the first one left out.
    var quiet = -1;
    // What was pressed before may have drawn a frame of its own.
    var drawn = true;
    while (true) {
      tester.binding.addPostFrameCallback((_) => drawn = true);
      await tester.pump(_frame);
      waiting.add(drawn ? _scene() : null);
      drawn = false;
      final still = quiet + waiting.length;
      final rests = still > 4 && !tester.binding.hasScheduledFrame;
      final ends = rests || still >= 40 || reel.length + waiting.length >= 240;
      // The longer it has stood still, the more frames wait for the next look.
      if (waiting.length < quiet && !ends) continue;
      quiet = await _develop(waiting, reel) ?? still;
      waiting.clear();
      if (ends && (quiet == still || reel.length >= 240)) return reel;
    }
  }

  /// Adds the pictures of [scenes] to [reel]. Where the last one is as the one before them, they all are, and null is given
  /// back; otherwise for how many pictures it stands still at their end.
  Future<int?> _develop(List<Scene?> scenes, _Reel reel) async {
    final last = scenes.lastIndexWhere((scene) => scene != null);
    final newest = last < 0 ? reel.last : await _pictureOf(scenes[last]!);
    int? quiet;
    if (_apart(reel.last, newest) == 0) {
      reel.addStill(scenes.length, newest);
    } else {
      quiet = 0;
      for (final (i, scene) in scenes.indexed) {
        final picture = i >= last
            ? newest
            : scene == null
            ? reel.last
            : await _pictureOf(scene);
        quiet = reel.add(picture) > 0 ? 0 : quiet! + 1;
      }
    }
    for (final scene in scenes) {
      scene?.dispose();
    }
    return quiet;
  }

  Future<Uint8List> _picture() async {
    final scene = _scene();
    final picture = await _pictureOf(scene);
    scene.dispose();
    return picture;
  }

  Scene _scene() {
    final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
    final place = _opener.place;
    return layer.buildScene(
      SceneBuilder()..pushOffset(-place.left, -place.top),
    );
  }

  Future<Uint8List> _pictureOf(Scene scene) async => (await tester.runAsync(
    () async {
      final size = _opener.place.size;
      final image = await scene.toImage(size.width.ceil(), size.height.ceil());
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!.buffer.asUint8List();
    },
  ))!;

  Future<void> end() async {
    await _mouse?.removePointer();
    await tester.pumpWidget(const SizedBox());
    await restOf(tester);
  }
}

// How far two pictures are apart; colours that the eye takes for one don't
// count.
int _apart(Uint8List a, Uint8List b) {
  if (identical(a, b)) return 0;
  // Most dots are as they were: a word each.
  final dots = Uint32List.sublistView(a), others = Uint32List.sublistView(b);
  var sum = 0;
  for (var dot = 0; dot < dots.length; dot++) {
    if (dots[dot] == others[dot]) continue;
    for (var i = dot * 4; i < dot * 4 + 4; i++) {
      final d = (a[i] - b[i]).abs();
      if (d > 5) sum += d;
    }
  }
  return sum;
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
