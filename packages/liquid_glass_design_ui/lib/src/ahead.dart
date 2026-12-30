import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'ahead_none.dart' if (dart.library.js_interop) 'ahead_web.dart' as layer;
import 'around_none.dart' if (dart.library.js_interop) 'around_web.dart';
import 'warm_extra.dart';
import 'warm_up.dart';

/// Programs made ahead in WebKit, with nobody waiting for them.
///
/// A browser compiles a program when something is first drawn with it, and WebKit has the page stand still meanwhile. The layer in
/// `assets/programs_ahead.js` lets it make them beside the page: a dry pass draws what needs them into a picture nobody sees, the layer leaves those
/// draws out, and the programs come. Each is then drawn with once, for what the graphics card itself makes of it at its first drawing.
///
/// TRIAL. What is missing:
/// - The lists are what a walk through one example app needed, by numbers of drawings. They have to come from the package's own parts, with a test
///   that says when a part is drawn with a program that is in none of them.
/// - An app in a page of others, such as an example in an article, has the warm-up of before.
/// - A drawing leaves its pictures and shaders to the garbage collector.
abstract final class Ahead {
  // The first page's: its words and fills, and the glass, which has to wait for its shaders.
  static const _first = '26,820,268,380,812,892,193,609,817,206,836', _firstGlass = '284,288,290';

  // By need: what any first touch takes is made ahead and drawn before what comes later is begun.
  static const _dry = [
    '107,196,284,380,817,812,1,2,253,492,604,286,826,824,618,212,461,200,275,996,344,204,102,285,'
    '362,916,458,106',
    '940,921,924,87,4,108,265,109,110,249,364,884,112,113,912,909,1100,151,149,115,930,894,998,27,'
    '240,220,324,900,928,287,150,396',
    '137,205,898,224,227,203,148,830,934,270,353,564,147,875,133,280,908,225,226',
  ];

  // Each for good. An s has a soft shadow in it, a g the glass; it is drawn beside the page (o), on it (p), or on it in a layer (l).
  static const _real = [
    's276o,460l,66o,822o,812o,19o,188p,1o,1p,2p,2o,604o,604p,826o,826p,824o,824p,618p,212o,212p,'
    '564l,200p,275p,997p,213p,204p,102p,618o,273l,997l,916o,461o,562p,106o,106p,g284l,g596p,g286l,'
    'g286p,g285p,g285l',
    '145p,998l,894l,270l,270p,192l,192p,28p,s903o,49p,275o,213o,940o,926o,924o,366l,4o,45p,884p,'
    '11p,22o,364o,884o,112o,113o,1101p,147o,149o,115o,930o,894o,998o,27o,214o,214p,220o,220p,324o,'
    '324p,928o,1101l,61o,500l,62o,50p,g265p,g265l,g912p,g912l,g909p,g909l,g287l,g287p',
    '204o,137o,137p,205p,896p,900p,224p,227p,203o,203p,148o,830o,830p,934o,270o,363l,21o,564p,147p,'
    '875p,133o,133p,280o,280p,g908p,225o,225p,226o,226p',
  ];

  // How many are made at a time. While the first page waits it is as many as a page would ask for; later few, as a phone that has too much to do
  // takes the page's graphics away.
  static const _atOnce = 4, _atFirst = 16;

  /// Whether programs may be made ahead here.
  static bool get may => layer.may && !embedded;

  /// Asks for the first page's programs, or for those with its [glass].
  static Future<void> first({required bool glass}) async {
    if (!await _there()) return;
    layer.atOnce = _atFirst;
    final page = _page(), image = page.toImageSync(64, 64), all = _all(image);
    final rec = ui.PictureRecorder(), c = ui.Canvas(rec), size = WarmUp.size;
    for (final one in (glass ? _firstGlass : _first).split(',')) {
      final picture = _drawing(all[int.parse(one)].draw);
      c.drawImage(
        picture.toImageSync(size.width.toInt(), size.height.toInt()),
        ui.Offset.zero,
        ui.Paint(),
      );
    }
    await _read(rec.endRecording(), dry: true);
  }

  /// Until all that was asked for is there, a second and a half at most.
  static Future<void> settled() async {
    final clock = Stopwatch()..start();
    while (layer.left > 0 && clock.elapsedMilliseconds < 1500) {
      await _pause(8);
    }
  }

  /// All others, while nobody does anything. False where that isn't possible. [trial] is drawn under the page.
  static Future<bool> rest(
    ValueNotifier<void Function(ui.Canvas)?> trial,
  ) async {
    if (!await _there()) return false;
    layer.atOnce = _atOnce;
    final binding = WidgetsBinding.instance, clock = Stopwatch()..start();
    // The first page first: until nothing of it is on its way.
    for (var calm = 0; calm < 2 && clock.elapsedMilliseconds < 1500;) {
      await _pause(30);
      calm = binding.hasScheduledFrame ? 0 : calm + 1;
    }
    final page = _page(), image = page.toImageSync(64, 64), all = _all(image);
    // The picture in them is made for good first: a dry pass would leave it empty, and it stays.
    await _read(_drawing((c) => c.drawImage(image, ui.Offset.zero, ui.Paint())));

    final still = Stopwatch()..start();
    var idle = 1000;
    void stirred() {
      still.reset();
      idle = 0;
    }

    void touched(PointerEvent event) {
      if (event is PointerDownEvent ||
          event is PointerMoveEvent ||
          event is PointerUpEvent ||
          event is PointerSignalEvent) {
        stirred();
      }
    }

    bool typed(KeyEvent _) {
      stirred();
      return false;
    }

    GestureBinding.instance.pointerRouter.addGlobalRoute(touched);
    HardwareKeyboard.instance.addHandler(typed);
    for (final (at, group) in _dry.indexed) {
      clock.reset();
      for (final one in group.split(',')) {
        if (clock.elapsedMilliseconds >= 5) {
          await _pause(17);
          clock.reset();
        }
        final (:draw, :onPage) = all[int.parse(one)];
        if (!onPage) await _read(_asOne(_drawing(draw)), dry: true);
      }
      while (layer.left > 0) {
        await _pause(50);
      }
      // One a frame, the glass alone and with more time; a finger or a key stops it until nobody has done anything for a second.
      for (final one in _real[at].split(',')) {
        final glass = one.startsWith('g'), shadow = one.startsWith('s');
        final where = one[one.length - 1],
            draw = all[int.parse(one.replaceAll(RegExp('[gsopl]'), ''))].draw;
        // What never rests, such as a caret or a spinner, puts it off for three seconds at most.
        while (idle + still.elapsedMilliseconds < 1000 ||
            binding.hasScheduledFrame && still.elapsedMilliseconds < 3000) {
          if (trial.value != null) trial.value = null;
          await _pause(20);
        }
        void drawn(ui.Canvas c) {
          c.save();
          // The engine keeps a soft shadow by its size: this one is no part's.
          if (shadow) c.scale(1.03);
          draw(c);
          c.restore();
        }

        if (where == 'o') {
          trial.value = null;
          await _read(_asOne(_drawing(drawn)));
          await _pause(glass ? 100 : 12);
          continue;
        }
        trial.value = (c) => _underThePage(c, drawn, inLayer: where == 'l');
        await binding.endOfFrame;
        await _pause(glass ? 150 : 4);
      }
    }
    trial.value = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(touched);
    HardwareKeyboard.instance.removeHandler(typed);
    image.dispose();
    page.dispose();
    layer.through();
    return true;
  }

  // Whether the layer stands between the engine and the graphics card. Where nothing has been drawn yet it comes there with the first reading; where a
  // frame was drawn before the layer was loaded, with the end of the next one.
  static Future<bool> _there() async {
    if (!may || !await layer.bring()) return false;
    if (!layer.on) await _read(_drawing((_) {}), dry: true);
    return layer.on;
  }

  static List<({void Function(ui.Canvas) draw, bool onPage})> _all(
    ui.Image image,
  ) => [
    for (final (program: _, :draw, :onPage) in WarmUp.drawings(image))
      (draw: draw, onPage: onPage),
    for (final (_, draw, _) in extra(image)) (draw: draw, onPage: false),
  ];

  static ui.Picture _page() => _drawing((c) => c.drawPaint(ui.Paint()));

  static ui.Picture _drawing(void Function(ui.Canvas) draw) {
    final rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    return rec.endRecording();
  }

  // [picture] in a picture of its own, as large as the drawings are.
  static ui.Picture _asOne(ui.Picture picture) {
    final size = WarmUp.size;
    return _drawing(
      (c) => c.drawImage(
        picture.toImageSync(size.width.toInt(), size.height.toInt()),
        ui.Offset.zero,
        ui.Paint(),
      ),
    );
  }

  // Has [picture] drawn: a pixel of it is read back, which waits for all of it. The layer knows a dry pass by its three pixels.
  static Future<void> _read(ui.Picture picture, {bool dry = false}) async {
    final pixel = picture.toImageSync(1, dry ? 3 : 1);
    if (dry) layer.dry = true;
    await pixel.toByteData();
    if (dry) layer.dry = false;
    pixel.dispose();
    picture.dispose();
  }

  static void _underThePage(
    ui.Canvas c,
    void Function(ui.Canvas) draw, {
    required bool inLayer,
  }) {
    c.drawColor(const ui.Color(0xFFEEEEEE), ui.BlendMode.src);
    if (inLayer) {
      c.saveLayer(null, ui.Paint()..color = const ui.Color(0x80000000));
    }
    draw(c);
    if (inLayer) c.restore();
    // The browser leaves out what lies under a page that covers it all, unless something looks at it.
    c
      ..scale(2)
      ..drawCircle(
        const ui.Offset(30, 20),
        10,
        ui.Paint()
          ..color = const ui.Color(0x80000000)
          ..blendMode = ui.BlendMode.difference,
      );
  }

  static Future<void> _pause(int milliseconds) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));
}
