import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart'
    show WidgetsBinding, WidgetsFlutterBinding;

import 'ahead.dart';
import 'around_none.dart' if (dart.library.js_interop) 'around_web.dart';
import 'lull.dart';
import 'ramp.dart';
import 'warm_up.dart';

/// The shader programs: the glass, the lens of a control, and the blur of the page behind them. Those a first touch asks for come first.
enum GlassProgram {
  /// The lens over a chosen place.
  lens(3),

  /// One pane that is touched, or of a style with optics of its own.
  glass(2),

  /// One pane with a tail.
  tail(2),

  /// Panes that flow together.
  group(2),

  /// What lies on glass that opens or closes.
  words(1),

  /// One pane of the standard glass that is neither touched nor tinted.
  still(2),

  /// The same, tinted.
  tinted(2),

  /// The pane of a tab bar at rest with the chosen tab's mark on it.
  bar(3),

  /// The blur, which all of the others read.
  blur(1);

  const GlassProgram(this.pictures);

  /// How many pictures it reads.
  final int pictures;
}

/// Loads the shader programs and keeps them.
///
/// Metal compiles a shader as it loads, and no frame is drawn meanwhile: a twentieth of a second to a quarter for each, and more on Windows. So
/// there the first page loads only those it is drawn with, and the others follow one at a time, while nobody does anything. One that is needed
/// before its turn is asked for at once.
abstract final class GlassPrograms {
  static final _there = <GlassProgram, ui.FragmentProgram>{};
  static final _coming = <GlassProgram, Future<void>>{};

  // Those that failed to load and wait to be asked for again, and those some glass was drawn without; all glass needs the blur.
  static final _lost = <GlassProgram>{}, _missed = {GlassProgram.blur};

  /// Whether the app's first frame waits for the shaders it is drawn with, three seconds at most: under a [GlassHost], and after [loadGlass].
  static bool awaited = false;

  /// How long an app waits for them at most before it shows its first frame without.
  static const patience = Duration(seconds: 3);

  /// Whether [loadGlass] has waited that long. Then no host waits once more.
  static var late = false;

  /// Where they are. In the tests of this package itself they have another path.
  static String folder = 'packages/liquid_glass_design_ui/shaders';

  /// [program], or null until it is there: then it is asked for.
  static ui.FragmentProgram? of(GlassProgram program) {
    want(program);
    return _there[program];
  }

  /// Asks for [program] if it isn't there; [news] tells once it has come. What a touch brings up asks as the finger comes down, and has it
  /// by the next frame.
  static void want(GlassProgram program) {
    if (plain || has(program)) return;
    _missed.add(program);
    if (!_lost.contains(program)) unawaited(bring([program]));
  }

  /// Whether [program] is there.
  static bool has(GlassProgram program) => _there.containsKey(program);

  /// The program to draw the standard glass with that nobody touches, [tinted] or not, or null while there is none. That of a tab bar draws
  /// the same as plain glass where it is given no mark, and that of touched glass the same as tinted glass where it is given no light.
  static GlassProgram? atRest({required bool tinted}) =>
      (tinted
              ? const [GlassProgram.tinted, GlassProgram.glass]
              : const [GlassProgram.still, GlassProgram.bar])
          .where(has)
          .firstOrNull;

  /// Whether all that takes these [programs] can be drawn as it will stay. Asks for what is missing.
  static bool meet(Set<GlassProgram> programs) {
    final needed = programs.contains(GlassProgram.bar)
        ? programs.difference(const {GlassProgram.still})
        : programs;
    needed.forEach(want);
    return needed.every(has);
  }

  /// Whether glass can be drawn. Until then it is a plain fill.
  static bool get ready => has(.blur);

  /// Whether all of them are there.
  static bool get complete => _there.length == GlassProgram.values.length;

  /// Tells when all that some glass was drawn without have come, so that it draws itself again.
  static Listenable get news => _news;
  static final _news = _News();

  // Ours: it tries again a second after a failure, then after twice as long each time, up to half a minute.
  static const _soonest = Duration(seconds: 1), _latest = Duration(seconds: 30);
  static var _wait = _soonest;

  /// Whether glass stays a plain fill: in a web build without WebAssembly, unless the app asks for glass there too. Each capture of the page
  /// is drawn on the browser's main thread in that build, and a page with glass comes to a few frames a second.
  static bool get plain => withoutWasm && !_anyway;
  static var _anyway = false, _told = false, _warmed = false;

  /// Whether this is a web build without WebAssembly. A test may say so.
  static var withoutWasm = kIsWeb && !kIsWasm;

  // Those every page with glass is drawn with, where the others are better loaded one by one.
  static Iterable<GlassProgram> get _first => switch (defaultTargetPlatform) {
    TargetPlatform.iOS ||
    TargetPlatform.macOS ||
    TargetPlatform.windows when !kIsWeb => const [.blur],
    _ => GlassProgram.values,
  };

  /// Loads what glass can't be drawn without, once, unless it stays [plain]; [anyway] asks for it in every build.
  static Future<void> load({bool anyway = false}) async {
    if (anyway) _anyway = true;
    if (plain) {
      if (kDebugMode && !_told) {
        _told = true;
        debugPrint(
          'liquid_glass_design_ui: this web build has no WebAssembly, so glass is a plain fill. To see glass: flutter run -d chrome --wasm',
        );
      }
      // Its gradients and an app's are drawn there as well, as Flutter's own until it is there.
      unawaited(Ramp.load());
      return;
    }
    await Future.wait([
      bring(_first),
      _ramp(),
      if (Ahead.may && byItself) _page ??= _firstPage(),
    ]);
  }

  // The ramp before the first frame, or its gradients would be Flutter's own there. They will do where it takes long.
  static Future<void> _ramp() =>
      within(const Duration(seconds: 1), Ramp.load());

  /// Waits for [load], for [limit] at most, and says whether it came by then.
  ///
  /// The clock isn't a test's own, which would end with this wait still on. The wait is the caller's: a future of another zone never comes
  /// back into the body of a widget test that waits for it.
  static Future<bool> within(Duration limit, Future<void> load) {
    final came = Completer<bool>();
    final clock = Zone.root.createTimer(limit, () => came.complete(false));
    load.whenComplete(() {
      clock.cancel();
      if (!came.isCompleted) came.complete(true);
    });
    return came.future;
  }

  // In WebKit and Chromium the programs of the first page are made while its first frame waits for the shaders anyway.
  static Future<void>? _page;
  static Future<void> _firstPage() async {
    pageWaits = true;
    try {
      unawaited(Ahead.ready());
      await Future.wait([bring(_first), _ramp()]);
      if (_first.every(has)) {
        await Ahead.first();
      } else {
        // One that is late gets the ordinary warm-up.
        await Ahead.ready();
        Ahead.leave();
      }
    } finally {
      pageWaits = false;
      _news.tell();
    }
  }

  /// Whether what the first page is drawn with is still being made.
  static var pageWaits = false;

  /// Loads those of [programs] that aren't there. A failure is reported as Flutter reports errors, once, and they are asked for again until
  /// they come.
  static Future<void> bring(Iterable<GlassProgram> programs) => Future.wait([
    for (final p in programs)
      if (!has(p)) _coming[p] ??= _load(p),
  ]);

  static Future<void> _load(GlassProgram program) async {
    final asset = '$folder/${program.name}.frag';
    try {
      // The web engine remembers a program that failed to load and never asks for it again. So the file is fetched first, and once it is here
      // the engine finds it in the browser's cache.
      if (kIsWeb) await rootBundle.load(asset);
      _there[program] = await ui.FragmentProgram.fromAsset(asset);
    } catch (error, stack) {
      unawaited(_coming.remove(program));
      return _failed(program, error, stack);
    }
    if (_missed.isNotEmpty && _missed.every(has)) {
      _missed.clear();
      _news.tell();
    }
    _warmUp();
  }

  // How often the warm-up was begun or cut off, whether it is on its way or done, and whether it is done.
  static var _turn = 0, _through = false, _hosts = 0;

  /// Whether the warm-up begins by itself: in an app, and not in an app's own widget tests, whose clock stands still. A test may say so.
  static var byItself = WidgetsBinding.instance is WidgetsFlutterBinding;

  static void _warmUp() {
    if (_warmed || !byItself || !_first.every(has)) return;
    _warmed = true;
    final turn = ++_turn;
    unawaited(
      _shown().then((_) async {
        if (turn != _turn) return;
        await _warm();
        if (turn == _turn) _through = true;
      }),
    );
  }

  /// Tells that a host is [there], or that it goes. The warm-up ends with the last one, and begins again with the next if it wasn't through.
  static void hosted({required bool there}) {
    _hosts += there ? 1 : -1;
    if (there) return _warmUp();
    if (_hosts > 0 || _through) return;
    _turn++;
    _warmed = false;
    Lull.end();
    Ahead.leave();
  }

  static void _failed(GlassProgram program, Object error, StackTrace stack) {
    final alone = _lost.isEmpty;
    _lost.add(program);
    if (!alone) return;
    if (_wait == _soonest) _report(error, stack);
    Timer(_wait, () {
      final lost = [..._lost];
      _lost.clear();
      unawaited(bring(lost));
    });
    _wait = _wait * 2 < _latest ? _wait * 2 : _latest;
  }

  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'liquid_glass_design_ui',
          context: ErrorDescription('while loading the shaders of the glass'),
          informationCollector: () => [
            ErrorHint(
              'Glass is drawn as a plain fill until they load. They are asked for again by themselves.',
            ),
          ],
        ),
      );

  /// What a host draws under its page, to have it compiled.
  static final trial = Trial();

  // Comes back once [image] has been drawn, and frees it. One pixel is read back: that waits for all of it.
  static Future<void> _drawn(ui.Image image) async {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawImage(image, ui.Offset.zero, ui.Paint());
    final picture = rec.endRecording(), pixel = picture.toImageSync(1, 1);
    try {
      await pixel.toByteData();
    } finally {
      pixel.dispose();
      picture.dispose();
      image.dispose();
    }
  }

  // Once the first frame is on the screen. A browser hears of a frame's timings only with a later frame, and a page at rest draws none:
  // waiting for those timings, the warming waited for the first touch, and the first glass to open paid for it (100 ms programs in its
  // frames). The first frame is laid out, painted and drawn in one task, so it is drawn once its callbacks are called.
  static Future<void> _shown() {
    final binding = WidgetsBinding.instance;
    if (!kIsWeb) return binding.waitUntilFirstFrameRasterized;
    final done = Completer<void>();
    void look([Duration? _]) {
      if (binding.firstFrameRasterized ||
          binding.sendFramesToEngine &&
              binding.renderViews.any((view) => view.child?.hasSize ?? false)) {
        done.complete();
      } else {
        binding.addPostFrameCallback(look);
      }
    }

    look();
    return done.future;
  }

  static Future<void> _warm() async {
    try {
      await warm();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'liquid_glass_design_ui',
          context: ErrorDescription(
            'while drawing the shaders of the glass ahead',
          ),
          informationCollector: () => [
            ErrorHint(
              'Glass is drawn all the same. Something may take longer the first time it is shown.',
            ),
          ],
        ),
      );
    }
  }

  /// A paint for [shader]. All of them round their own edges; if the renderer did too, each would be compiled twice, once for each place between
  /// two pixels and once for whole ones.
  static ui.Paint paint(ui.FragmentShader shader) => ui.Paint()
    ..isAntiAlias = false
    ..shader = shader;

  /// Loads what the first page did without, and draws each program once.
  @visibleForTesting
  static Future<void> warm() async {
    if (!WarmUp.wanted) return;
    // In WebKit and Chromium they are made beside the page instead, where that is possible.
    if (Ahead.may) {
      final turn = _turn;
      await _page;
      if (await Ahead.rest(trial) || turn != _turn) return;
    }
    // On the web the first use of a program costs a visitor a tenth of a second or two, as it is compiled then. The first frame compiles what
    // it shows. The others follow one by one, each in a moment in which nobody presses, scrolls or types: neither in the app nor in a page
    // around it. Where nothing can be heard of that page, they wait until somebody comes to the app.
    //
    // In an app of another kind there are fewer, some of which are only loaded here. What never rests, such as a spinner, puts off those that
    // every touch needs for three seconds at most; the others are asked for by what is drawn with them, if nothing rests before.
    final beside = around(),
        lull = Lull(beside, WarmUp.web ? null : const Duration(seconds: 3));
    if (embedded && beside == null) await lull.visit;
    final dot = ui.PictureRecorder();
    ui.Canvas(dot).drawPaint(ui.Paint());
    final page = dot.endRecording(),
        image = page.toImageSync(64, 64),
        size = WarmUp.size,
        clock = Stopwatch()..start();
    void clear() => trial.value = null;
    try {
      for (final (:program, :draw, :onPage) in WarmUp.drawings(image)) {
        // One on the page stays until the next takes its place, which saves the frame between them, or until somebody comes.
        if (!onPage) clear();
        // Without a host there is no page to draw on.
        if (onPage && !trial.watched) continue;
        // The last frame of what moved may still have to be drawn: it goes first.
        final waited = await lull.next(
          after: clock.elapsed,
          soon: program == .lens || program == .glass,
          waits: clear,
        );
        if (lull.over) break;
        if (waited && WarmUp.web) await _drawn(page.toImageSync(1, 1));
        clock.reset();
        if (program != null) {
          await bring([program]);
          if (!has(program)) continue;
        }
        if (onPage) {
          // The host may have gone meanwhile, and no frame would come.
          if (!trial.watched) continue;
          trial.value = draw;
          await WidgetsBinding.instance.endOfFrame;
          // A frame that still waits to be drawn makes way for the next one.
          await lull.settled();
          if (lull.over) break;
          await _drawn(page.toImageSync(1, 1));
          continue;
        }
        final rec = ui.PictureRecorder();
        draw(ui.Canvas(rec));
        final picture = rec.endRecording();
        try {
          await _drawn(
            picture.toImageSync(size.width.toInt(), size.height.toInt()),
          );
        } finally {
          picture.dispose();
        }
      }
    } finally {
      clear();
      lull.dispose();
      image.dispose();
      page.dispose();
    }
  }
}

/// The programs of glass in any shape, such as [GlassText]: they are loaded when the first of it is built, and never in an app without.
abstract final class ShapePrograms {
  static ui.FragmentProgram? _glass, _join;
  static Future<void>? _coming;
  static var _isLost = false;
  static var _wait = GlassPrograms._soonest;

  /// The glass, or null until it is there.
  static ui.FragmentProgram? get glass => _glass;

  /// What puts two pictures of shapes together; see silhouette.dart.
  static ui.FragmentProgram? get join => _join;

  /// Whether they are there.
  static bool get has => _glass != null && _join != null;

  /// Whether they are on their way, for the first time.
  static bool get isComing => _coming != null && !has && !_isLost;

  /// Asks for them if they aren't there. [GlassPrograms.news] tells once they have come.
  static void want() {
    if (!GlassPrograms.plain) unawaited(load());
  }

  /// Loads them, once. A failure is reported as Flutter reports errors, once, and they are asked for again until they come.
  static Future<void> load() => _coming ??= _load();

  static Future<void> _load() async {
    Future<ui.FragmentProgram> bring(String name) async {
      final asset = '${GlassPrograms.folder}/$name.frag';
      // See GlassPrograms._load.
      if (kIsWeb) await rootBundle.load(asset);
      return ui.FragmentProgram.fromAsset(asset);
    }

    try {
      _join = await bring('shape_join');
      _glass = await bring('silhouette');
    } catch (error, stack) {
      if (!_isLost) GlassPrograms._report(error, stack);
      _isLost = true;
      Timer(_wait, () => _coming = _load());
      _wait = _wait * 2 < GlassPrograms._latest
          ? _wait * 2
          : GlassPrograms._latest;
    }
    GlassPrograms._news.tell();
  }
}

/// What a host draws under its page.
class Trial extends ValueNotifier<void Function(ui.Canvas)?> {
  /// Nothing yet.
  Trial() : super(null);

  /// Whether there is a host.
  bool get watched => hasListeners;
}

/// Loads the glass shaders and has the app's first frame wait for those it is drawn with, as a [GlassHost] does by itself. For an app that has
/// a [GlassScope] alone, before `runApp`.
///
/// It never throws, and in a browser it waits for three seconds at most. If the shaders can't be loaded, that is reported through
/// [FlutterError.onError], and glass is drawn as a plain fill until a later try brings them.
///
/// In a web build without WebAssembly it waits for nothing, and glass is drawn as with Reduce Transparency: that build is too slow for it. With
/// [glassWithoutWasm] glass is drawn there too.
Future<void> loadGlass({bool glassWithoutWasm = false}) {
  WidgetsFlutterBinding.ensureInitialized();
  GlassPrograms.awaited = true;
  final loaded = GlassPrograms.load(anyway: glassWithoutWasm);
  // Elsewhere they come with the app, and no connection can hold them up.
  if (!kIsWeb) return loaded;
  return GlassPrograms.within(GlassPrograms.patience, loaded).then((came) {
    if (!came) GlassPrograms.late = true;
  });
}

class _News extends ChangeNotifier {
  void tell() => notifyListeners();
}
