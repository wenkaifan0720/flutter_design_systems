import 'dart:math' as math;
import 'dart:ui' as ui show Image;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'change.dart' show GlassLook;
import 'concentric.dart' show ShapeCut;
import 'glass.dart';
import 'page_shadow.dart';
import 'passage.dart';
import 'run.dart';
import 'source.dart';
import 'zoom.dart';

/// Carries a page out of a card or a button on the page before it, and back into it. A finger can take it on the way too, and it gets smaller
/// under that. The route tells it when; [ZoomedPage] shows it. Points and seconds; `doc/provenance.md` says where the numbers come from.
class PageZoom extends ChangeNotifier {
  /// Runs on [_vsync]; [_find] looks for what the page comes out of and where on its page that lies, and [_room] is as large as both pages.
  PageZoom(this._vsync, this._find, this._room);

  final TickerProvider _vsync;
  final (Source, Rect)? Function() _find;
  final Size Function() _room;

  ZoomMotion? _motion;
  SourceBox? _source;
  bool _on = false;

  /// Whether the page came, goes or is moved this way last, and not from the side.
  bool get zooms => _zooms;
  bool _zooms = false;

  /// How the page moves; null at its place.
  ZoomMotion? get motion => _on ? _motion : null;

  /// What it comes out of, where that is drawn along with it.
  SourceBox? get source => _source;

  /// The glass under it, where it comes out of a button in a bar.
  GlassLook? get glass => _glass;
  GlassLook? _glass;

  /// Whether it is at its place, or gone.
  bool get still => !_on || _motion!.gone;

  Rect get _whole => Offset.zero & _room();

  /// Comes out of what it is to come out of. Whether that is there.
  bool open() {
    final found = _find();
    if (found == null) return _zooms = false;
    _anew(found.$1).unfold(found.$2, Moves.all);
    return _zooms = _on = true;
  }

  /// Goes back into it, or fades where it is if that has gone. False where it is at its place and there is nothing to go back into.
  bool close() {
    final found = _find();
    if (!_on) {
      if (found == null) return _zooms = false;
      _rest(found);
    }
    final motion = _motion!;
    if (found case (final source, final at)? when _same(source)) {
      _lend(source);
      motion.fold(Moves.all, to: at);
      // The page beneath may not have been laid out since the screen was turned.
      SchedulerBinding.instance.addPostFrameCallback((_) => _again());
    } else {
      _lend(null);
      motion
        ..put(motion.rect)
        ..vanish(Moves.all);
    }
    return _zooms = true;
  }

  void _again() {
    final motion = this.motion;
    if (motion == null || motion.asked || motion.gone) return;
    if (_find() case (final source, final at)? when _same(source)) {
      _lend(source);
      motion.home(at);
    }
  }

  // Whether it stands in a bar as it did, or doesn't.
  bool _same(Source source) => source.bar == (_motion!.out == ZoomFrom.bar);

  /// A finger takes it. Whether it can: there is something for it to go back into.
  bool take() {
    final found = _find();
    if (found == null) return false;
    if (!_on) _rest(found);
    _motion!.hold(_whole);
    return _zooms = true;
  }

  /// The finger that came down [at] a point and went [by] so far has pulled it down.
  void pullDown(Offset at, Offset by) {
    final room = _whole.size,
        way = math.max(by.dy - _slop, 0.0),
        size = math.max(1 - way / (_far * room.height), _least),
        width = room.width * size,
        middle =
            room.width / 2 + (at.dx - room.width / 2) * (1 - size) + by.dx / 2,
        top = .945 * (way + at.dy * (1 - size)),
            // It is cut off at its foot, which hardly moves.
            foot =
            room.height - way * way / (4.35 * room.height);
    _motion?.hold(
      Rect.fromLTRB(
        middle - width / 2,
        top,
        middle + width / 2,
        math.max(foot, top + room.height * size / 2),
      ),
    );
  }

  /// The same finger has taken it to its [side], 1 for the right and -1 for the left.
  void pullAside(Offset at, Offset by, double side) {
    final room = _whole.size,
        way = math.max(by.dx * side - _slop, 0.0),
        size = math.max(1 - way / (_far * room.width), _least);
    // The point under the finger stays there.
    _motion?.hold((at + by - at * size) & room * size);
  }

  /// How much smaller than the screen a finger has made it.
  double get smaller => 1 - (motion?.rect.width ?? _whole.width) / _whole.width;

  /// The finger lets go of it at [speed] points a second.
  void leave(Offset speed) => _motion?.leave(
    Offset(
      speed.dx.clamp(-_fastest, _fastest),
      speed.dy.clamp(-_fastest, _fastest),
    ),
  );

  // How far a finger goes before it moves; how many of the screen's own heights or widths it would have to go to make nothing of it; and how
  // small it gets at least.
  static const _slop = 6.0, _far = 1.55, _least = .3, _fastest = 3000.0;

  // At its place, about to leave it.
  void _rest((Source, Rect) found) {
    final whole = _whole;
    _anew(found.$1)
      ..unfold(found.$2, Moves.none)
      ..put(whole);
    _on = true;
  }

  ZoomMotion _anew(Source found) {
    _motion?.dispose();
    _on = false;
    _lend(found);
    final (:box, :bar, :over) = found;
    _glass = bar && box is GlassSourceBox ? box.look : null;
    return _motion = ZoomMotion(
      _vsync,
      // Out of a button in the page, whose glass lies on it, it is square at first.
      corner: bar || over || box is! GlassSourceBox
          ? box.shape.resolve(box.size)
          : 0,
      out: bar
          ? ZoomFrom.bar
          : over
          ? ZoomFrom.over
          : box is GlassSourceBox
          ? ZoomFrom.button
          : ZoomFrom.card,
    )..addListener(_moved);
  }

  // A button in a bar stays there: it comes and goes with its bar.
  void _lend(Source? found) {
    final box = found == null || found.bar ? null : found.box;
    if (box != _source) _source?.lent = false;
    _source = box?..lent = true;
  }

  void _moved() {
    if (!_on) return;
    final motion = _motion!;
    // At its place it needs nothing drawn along with it, and what it came out of is on its own page again.
    final there = motion.resting && !motion.held;
    if (there || motion.gone) _lend(null);
    if (there) _on = false;
    notifyListeners();
  }

  /// The shadow round it.
  ui.Image get shadow => _shadow ??= PageShadow.picture();
  ui.Image? _shadow;

  @override
  void dispose() {
    _shadow?.dispose();
    _source?.lent = false;
    _source = null;
    _on = false;
    _motion?.dispose();
    super.dispose();
  }
}

/// Shows [child], a page, where [zoom] has it.
class ZoomedPage extends StatelessWidget {
  /// Shows it.
  const ZoomedPage({super.key, required this.zoom, required this.child});

  /// How it moves.
  final PageZoom zoom;

  /// The page.
  final Widget child;

  // How round its corners are where the screen doesn't tell its own.
  static const _corner = 48.0;

  @override
  Widget build(BuildContext context) {
    final own = MediaQuery.displayCornerRadiiOf(context),
        screen = MediaQuery.sizeOf(context),
        dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, room) => ListenableBuilder(
        listenable: zoom,
        child: child,
        builder: (context, child) {
          final size = room.biggest,
              whole = Offset.zero & size,
              motion = zoom.motion;
          if (motion != null) {
            motion.room = (
              box: BoxConstraints.tight(size),
              at: (_) => Offset.zero,
            );
            if (motion.asked) motion.place(whole);
          }
          final at = motion?.rect ?? whole,
              shape = GlassShape.rounded(
                motion == null
                    ? 0
                    : _radius(motion, size == screen ? own : null),
              ),
              source = zoom.source,
              card =
                  motion == null ||
                      source == null ||
                      motion.fades ||
                      motion.card <= 0
                  ? null
                  : Positioned(
                      left: 0,
                      top: 0,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: _card(motion, source, dpr),
                        ),
                      ),
                    ),
              over = motion?.over ?? false,
              pane = motion == null ? 0.0 : _pane(motion);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (zoom.glass case final look? when pane > 0)
                Positioned.fromRect(
                  rect: at,
                  child: GlassPane(
                    look: look,
                    shape: shape,
                    dpr: dpr,
                    share: pane < 1 ? (glass: pane, words: pane) : null,
                  ),
                ),
              Positioned.fromRect(
                key: const ValueKey('place'),
                rect: at,
                child: CustomPaint(
                  painter: motion == null
                      ? null
                      : _Shadow(
                          zoom,
                          shape,
                          motion.held ? at.width / size.width : 1,
                          motion.way,
                          // Round a page that covers the screen nothing of it shows, and it takes a layer as large to draw.
                          size == screen && _covers(at, whole)
                              ? 0
                              : motion.fades
                              ? motion.page
                              : 1,
                        ),
                  child: ShapeCut(
                    shape: shape,
                    clipBehavior: motion == null ? Clip.none : Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.passthrough,
                      clipBehavior: Clip.none,
                      children: [
                        if (!over) ?card,
                        CarriedWords(
                          key: const ValueKey('page'),
                          passage: motion,
                          child: child,
                        ),
                        if (over) ?card,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // To a twentieth of a point.
  static bool _covers(Rect page, Rect screen) {
    final least = screen.deflate(.05);
    return page.left <= least.left &&
        page.top <= least.top &&
        page.right >= least.right &&
        page.bottom >= least.bottom;
  }

  // The screen's own, all the way to its place. Where they aren't known it is square there.
  static double _radius(ZoomMotion motion, BorderRadius? own) {
    if (own != null) return motion.radius(own.topLeft.x);
    final to = motion.goal, at = motion.rect;
    final short = motion.held
        ? 24.0
        : (to.width - at.width).abs() + (to.top - at.top).abs();
    return motion.radius(_corner) * (short / 24).clamp(0.0, 1.0);
  }

  // How much there is of the glass under it: all until the page covers it, and on the way back until it runs into the bar's.
  static double _pane(ZoomMotion motion) => motion.fades
      ? motion.page
      : motion.asked
      ? (motion.page < 1 ? 1 : 0)
      : (motion.way / .15).clamp(0.0, 1.0);

  // A button's glass is carried with it, as large as the page is now.
  static Widget _card(ZoomMotion motion, SourceBox source, double dpr) {
    if (source is! GlassSourceBox) {
      return ZoomCard(motion: motion, source: source);
    }
    final size = source.size, scale = motion.rect.width / size.width;
    return SizedBox.fromSize(
      size: size * scale,
      child: LentGlass(
        source: source,
        dpr: dpr,
        share: (glass: motion.card, words: motion.card),
        words: (held) => Transform.scale(
          scale: scale,
          alignment: Alignment.topLeft,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: size.width,
            maxWidth: size.width,
            minHeight: size.height,
            maxHeight: size.height,
            child: held,
          ),
        ),
      ),
    );
  }
}

// The shadow of a page, round it only: it gets larger and darker on the [way] out, and smaller again with the page under a finger.
class _Shadow extends CustomPainter {
  const _Shadow(this.zoom, this.shape, this.held, this.way, this.there);

  final PageZoom zoom;
  final GlassShape shape;
  final double held, way, there;

  static const _dark = .35, _soon = 1.24;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    PageShadow.draw(
      canvas,
      zoom.shadow,
      page,
      shape.path(page),
      size: held * math.min(way, 1),
      dark: _dark * math.min(_soon * way, 1) * there,
    );
  }

  @override
  bool shouldRepaint(_Shadow old) =>
      old.shape != shape ||
      old.held != held ||
      old.way != way ||
      old.there != there;
}
