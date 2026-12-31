import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'ahead_none.dart' if (dart.library.js_interop) 'ahead_web.dart' as layer;
import 'around_none.dart' if (dart.library.js_interop) 'around_web.dart';
import 'lull.dart';
import 'programs.dart';
import 'warm_up.dart';

/// Programs made ahead in WebKit and Chromium, with nobody waiting for them.
///
/// A browser compiles a program when something is first drawn with it, and the page stands still meanwhile. Here what needs them is
/// drawn into a picture that nobody sees. The layer in `assets/programs_ahead.js` has the browser make them beside the page and leaves those
/// draws out. Once they are there it goes, and each is drawn with once, for what the graphics card itself makes of it at its first drawing.
///
/// What is drawn, and in which order, is the warm-up's list. An app in a page of others, such as an example in an article, has that warm-up alone.
///
/// Whatever goes wrong here ends it, and the app goes on as without it.
abstract final class Ahead {
  // How many are made at a time: a phone that has too much to do takes the page's graphics away.
  static const _atOnce = 4;

  /// Whether programs may be made ahead here.
  static bool get may => layer.may && !embedded;

  /// Brings the layer, once. Whether it is there.
  static Future<bool> ready() => _ready ??= _guarded(() async {
    if (!may || !await layer.bring()) return false;
    // It knows the engine by these colours.
    await _read(
      _drawing((c) {
        for (final (i, color) in const [_side, _middle, _side].indexed) {
          c.drawRect(
            ui.Rect.fromLTWH(0, i.toDouble(), 1, 1),
            ui.Paint()
              ..color = color
              ..isAntiAlias = false,
          );
        }
      }),
      ahead: true,
    );
    // An app that never shows a page has no warm-up, which would end it.
    if (layer.on) _unused = Timer(const Duration(seconds: 30), leave);
    return layer.on;
  });
  static Future<bool>? _ready;
  static Timer? _unused;

  static const _side = ui.Color(0xFF2F6BD1), _middle = ui.Color(0xFFD12F6B);

  /// Has the programs made that nearly every first page is drawn with, in three seconds at most. No longer list: an iPhone showed the page .7 s later
  /// for one of twice as many.
  static Future<void> first() => (_first = _guarded(() async {
    if (!await ready()) return false;
    await _withPage(
      (image) => drawn([
        for (final one in WarmUp.firstPage(image)) one.draw,
      ], ahead: true),
    );
    return _made(within: 1500);
  })).timeout(const Duration(seconds: 3), onTimeout: () => false);
  static Future<bool>? _first;

  /// Has all of the list made, in its order. Once they are there each is drawn with while nobody does anything, beside the page and on it: the
  /// graphics card makes itself ready for each of the two when it is first drawn to. [trial] is drawn under the page.
  ///
  /// Tells whether the list is done with. If not, the ordinary warm-up has it.
  static Future<bool> rest(Trial trial) => _guarded(() async {
    // One draws ahead at a time, also where the first page didn't wait for its own to end.
    await _first;
    if (!await ready() || !layer.on) return false;
    _unused?.cancel();
    // A finger, a key or words that arrive stop it until there has been none for a moment. What never rests, such as a caret or a spinner, puts
    // off what is drawn with them for three seconds at most.
    final lull = Lull(null, const Duration(seconds: 3), true);
    try {
      // The first page first: until nothing of it is on its way.
      for (var calm = 0, i = 0; calm < 2 && i < 50 && !lull.over; i++) {
        await _pause(30);
        calm = WidgetsBinding.instance.hasScheduledFrame ? 0 : calm + 1;
      }
      return await _withPage((image) => _all(image, trial, lull));
    } finally {
      trial.value = null;
      lull.dispose();
    }
  }).whenComplete(leave);

  static Future<bool> _all(ui.Image image, Trial trial, Lull lull) async {
    // The picture in them is made for good first: drawn ahead it would be left empty, and it stays.
    await drawn([(c) => c.drawImage(image, ui.Offset.zero, ui.Paint())]);
    final all = [
      for (final one in WarmUp.drawings(image))
        if (one.program == null || GlassPrograms.has(one.program!)) one,
    ];

    // They are made beside the page, where nobody waits for them. Whether all of them came.
    Future<bool> ask(Iterable<WarmUpDrawing> some) async {
      for (final (program: _, :draw, :onPage) in some) {
        // What is drawn on the page has others there, for which its frame waits.
        if (onPage) continue;
        if (!await _made(most: _atOnce - 1)) return false;
        await lull.next(beside: true);
        if (lull.over) return false;
        await drawn([
          isSoft(draw) ? (c) => draw(c..scale(_odd)) : draw,
        ], ahead: true);
      }
      return _made();
    }

    Future<void> use(Iterable<WarmUpDrawing> some) async {
      Future<void> quiet({bool soon = true}) =>
          lull.next(soon: soon, waits: () => trial.value = null);
      for (final (:program, :draw, :onPage) in some) {
        if (!onPage) {
          await quiet();
          if (lull.over) return;
          trial.value = null;
          await drawn([draw]);
          await _pause(17);
        }
        if (!trial.watched) continue;
        for (final inLayer in [false, if (onPage) true]) {
          await quiet(soon: !onPage);
          if (lull.over || !trial.watched) return;
          trial.value = (c) => underThePage(c, draw, inLayer: inLayer);
          await WidgetsBinding.instance.endOfFrame;
          await _pause(4);
          // A glass keeps the graphics card for longer than a frame. The next one waits for it, so that a touch comes in between.
          if (program == null) continue;
          await _read(_drawing((_) {}));
          await _pause(17);
        }
      }
    }

    // The glass at the head of the list, with which every touch draws, goes first and by itself: what is drawn with for the first time waits for all
    // that is being made.
    final head = all.indexWhere((one) => one.program == null),
        glass = all.take(head),
        others = all.skip(head);
    if (!await ask([(program: null, draw: _eye, onPage: false), ...glass])) {
      return lull.over;
    }
    await use(glass);
    if (!await ask(others)) return lull.over;
    // All are there.
    leave();
    await use(others.where((one) => !one.onPage));
    // The page itself waits for the programs of these, for a fifth of a second each. Beside a spinner that would be seen, so they wait for its end.
    await use(others.where((one) => one.onPage));
    return true;
  }

  // Until no more than [most] are on their way, for [within] milliseconds. While somebody is in another app a phone makes none, and that time
  // doesn't count. Whether they came.
  static Future<bool> _made({int most = 0, int within = 5000}) async {
    final clock = Stopwatch()..start();
    for (var waited = 0; layer.left > most;) {
      if (waited >= within) return false;
      clock.reset();
      await _pause(8);
      waited += math.min(clock.elapsedMilliseconds, 100);
    }
    return layer.on;
  }

  static Future<bool> _guarded(Future<bool> Function() act) async {
    try {
      return await act();
    } catch (error) {
      // The graphics were taken away from the page, say.
      if (kDebugMode) {
        debugPrint(
          'liquid_glass_design_ui: no shaders are prepared ahead: $error',
        );
      }
      leave();
      return false;
    }
  }

  /// Takes the layer away for good. What is still on its way is waited for by nobody.
  static void leave() {
    _unused?.cancel();
    try {
      layer.out();
    } catch (_) {
      // Nothing of it is needed.
    }
  }

  // A scale nothing is drawn at. The engine keeps a blurred shape, by its form and scale, for all that is drawn alike; one that is drawn ahead is
  // empty, so it must be like none.
  static const _odd = .987;

  /// Whether [draw] has a blurred shape in it.
  @visibleForTesting
  static bool isSoft(void Function(ui.Canvas) draw) {
    final eyes = _Eyes();
    draw(eyes);
    return eyes.soft;
  }

  // Runs [act] with a small picture of a page.
  static Future<T> _withPage<T>(Future<T> Function(ui.Image image) act) async {
    final page = _drawing((c) => c.drawPaint(ui.Paint())),
        image = page.toImageSync(64, 64);
    try {
      return await act(image);
    } finally {
      image.dispose();
      page.dispose();
    }
  }

  static ui.Picture _drawing(void Function(ui.Canvas) draw) {
    final rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    return rec.endRecording();
  }

  // Each of [draws] in a picture of its own, all in one.
  static ui.Picture _asOne(List<void Function(ui.Canvas)> draws) => _drawing((
    c,
  ) {
    final size = WarmUp.size;
    for (final draw in draws) {
      final picture = _drawing(draw),
          image = picture.toImageSync(size.width.toInt(), size.height.toInt());
      c.drawImage(image, ui.Offset.zero, ui.Paint());
      image.dispose();
      picture.dispose();
    }
  });

  /// Has [draws] drawn, each in a picture of its own, and leaves nothing of them behind.
  @visibleForTesting
  static Future<void> drawn(
    List<void Function(ui.Canvas)> draws, {
    bool ahead = false,
  }) => _read(_asOne(draws), ahead: ahead);

  // Has [picture] drawn, and frees it: a pixel of it is read back, which waits for all of it. The layer knows what is drawn ahead by its three pixels.
  static Future<void> _read(ui.Picture picture, {bool ahead = false}) async {
    final pixel = picture.toImageSync(1, ahead ? 3 : 1);
    try {
      if (ahead) layer.begin();
      await pixel.toByteData().timeout(const Duration(seconds: 5));
    } finally {
      if (ahead) layer.end();
      pixel.dispose();
      picture.dispose();
    }
  }

  /// Draws [draw] so that the browser draws it although the page covers it.
  @visibleForTesting
  static void underThePage(
    ui.Canvas c,
    void Function(ui.Canvas) draw, {
    required bool inLayer,
  }) {
    c.drawColor(const ui.Color(0xFFEEEEEE), ui.BlendMode.src);
    if (inLayer) {
      c.saveLayer(null, ui.Paint()..color = const ui.Color(0x80000000));
    }
    c.save();
    draw(c);
    c.restore();
    if (inLayer) c.restore();
    _eye(c);
  }

  // The browser leaves out what lies under a page that covers it all, unless something looks at it: this does.
  static void _eye(ui.Canvas c) => c
    ..scale(2)
    ..drawCircle(
      const ui.Offset(30, 20),
      10,
      ui.Paint()
        ..color = const ui.Color(0x80000000)
        ..blendMode = ui.BlendMode.difference,
    );

  static Future<void> _pause(int milliseconds) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));
}

// Looks at what is drawn, and draws nothing.
class _Eyes implements ui.Canvas {
  bool soft = false;

  @override
  Object? noSuchMethod(Invocation call) {
    if (call.memberName == #drawShadow ||
        call.positionalArguments.any(
          (one) => one is ui.Paint && one.maskFilter != null,
        )) {
      soft = true;
    }
    return null;
  }
}
