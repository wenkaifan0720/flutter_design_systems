import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'programs.dart';
import 'soft.dart';
import 'source.dart';
import 'squircle.dart';
import 'tone.dart';

/// How a [GlassSwap] changes what it shows, as SwiftUI's content transitions do.
enum GlassSwapStyle {
  /// The old and the new cross in place, as SwiftUI changes a [Text], and letters they share stay as they are: for words.
  fade,

  /// The old shrinks to half its size and the new grows from there, as SF Symbols replace each other: for icons.
  symbol,

  /// The old blurs away as the new clears, and the size goes over to the new one's as one glass does that turns into another: for all that lies
  /// on a pane of glass, such as a [Glass] that says something longer. On its way it is cut at the pane's outline.
  blur,
}

/// Something small that turns into something else where it stands: "Copy" to "Copied", play to pause, an arrow to a stop. Or all that lies on a
/// pane of glass, whose size goes along, with [GlassSwapStyle.blur].
///
/// ```dart
/// GlassSwap<bool>.symbol(value: playing, builder: (context, playing) => Icon(playing ? Symbols.pause : Symbols.play_arrow))
///
/// Glass(
///   child: GlassSwap<Delivery>(
///     value: delivery,
///     style: GlassSwapStyle.blur,
///     builder: (context, delivery) => Padding(padding: const EdgeInsets.all(14), child: DeliveryText(delivery)),
///   ),
/// )
/// ```
///
/// It changes when [value] does, and its width goes along, so what stands beside it follows. Changed back half way it goes back the way it
/// came. With Reduce Motion the size is there at once and the two only fade. What leaves takes no taps and no focus and isn't read; a screen
/// reader isn't told of the change: put a [Semantics] with `liveRegion` round one it must hear at once.
class GlassSwap<T> extends StatelessWidget {
  /// Changes in the way of [style].
  const GlassSwap({
    super.key,
    required this.value,
    required this.builder,
    this.style = GlassSwapStyle.fade,
    this.alignment,
  });

  /// Changes one icon for another.
  const GlassSwap.symbol({
    super.key,
    required this.value,
    required this.builder,
    this.alignment = Alignment.center,
  }) : style = GlassSwapStyle.symbol;

  /// What is shown; a value unlike the last is a change.
  final T value;

  /// Builds what stands for a value.
  final Widget Function(BuildContext context, T value) builder;

  /// How it changes.
  final GlassSwapStyle style;

  /// Where the old and the new stand while the width changes; null: where the old one stood, so that a word in the middle of a button stays there.
  final AlignmentGeometry? alignment;

  // Measured from SwiftUI on iOS and macOS: words cross, and the width goes along, on its own spring, without a bounce; a symbol is replaced
  // eased in and out, the old one gone at half its size when the new one shows at half its own.
  static const _fade = RawMotion.spring(dampingRatio: 1, stiffness: 170),
      _replace = RawMotion.timed(
        duration: Duration(milliseconds: 430),
        curve: Curves.easeInOutQuad,
      );

  // Two views with one glass effect ID: the glass goes over on SwiftUI's bouncy spring. The time what lies on it takes for both ways; how
  // clear it is meanwhile says [_Way].
  static const _frame = RawMotion.spring(dampingRatio: .7, stiffness: 157.9),
      _clock = RawMotion.timed(duration: _whole, curve: Curves.linear);
  static const _whole = Duration(milliseconds: 420);

  @override
  Widget build(BuildContext context) => style == GlassSwapStyle.blur
      ? _OnPane(
          child: RawSwap<T>(
            value: value,
            builder: builder,
            alignment: alignment,
            clipBehavior: Clip.none,
            motion: _clock,
            sizeMotion: _frame,
            transitionBuilder: (context, details, child) => _Blurred(
              presence: details.presence,
              leaving: details.isLeaving,
              fades: rawReduceMotionOf(context),
              child: child,
            ),
          ),
        )
      : _small();

  Widget _small() => _Together(
    child: RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      // A long word on its way out isn't drawn over what stands beside it. A symbol only gets smaller.
      clipBehavior: style == GlassSwapStyle.symbol ? Clip.none : Clip.hardEdge,
      motion: style == GlassSwapStyle.symbol ? _replace : _fade,
      transitionBuilder: (context, details, child) =>
          style == GlassSwapStyle.symbol
          ? _Replaced(presence: details.presence, child: child)
          : _Crossed(presence: details.presence, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(EnumProperty('style', style))
      ..add(DiagnosticsProperty('alignment', alignment, defaultValue: null));
  }
}

// A symbol on its way: as large as it is there, and not seen under half its size, where the other one takes over.
class _Replaced extends AnimatedWidget {
  const _Replaced({required Animation<double> presence, required this.child})
    : super(listenable: presence);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final there = (listenable as Animation<double>).value;
    return Opacity(
      opacity: there < .5 ? 0 : 1,
      child: Transform.scale(scale: there.clamp(.5, 1), child: child),
    );
  }
}

// A word on its way, as strong as it is there.
class _Crossed extends SingleChildRenderObjectWidget {
  const _Crossed({required this.presence, super.child});

  final Animation<double> presence;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCrossed(presence);

  @override
  void updateRenderObject(BuildContext context, _RenderCrossed renderObject) =>
      renderObject.presence = presence;
}

class _RenderCrossed extends RenderProxyBox {
  _RenderCrossed(this._presence);

  _RenderTogether? _together;

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (value == _presence) return;
    if (attached) {
      _presence.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _presence = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(markNeedsPaint);
    var above = parent;
    while (above != null && above is! _RenderTogether) {
      above = above.parent;
    }
    _together = above as _RenderTogether?;
    _together?._crossing.add(this);
  }

  @override
  void detach() {
    _together?._crossing.remove(this);
    _together = null;
    _presence.removeListener(markNeedsPaint);
    super.detach();
  }

  // Where it draws, with room for letters that reach out of their line.
  Rect get _reach => (Offset.zero & size).inflate(size.height / 2);

  @override
  void paint(PaintingContext context, Offset offset) {
    final there = _presence.value.clamp(0.0, 1.0),
        adds = _together?._adds ?? false;
    // At rest it costs nothing.
    if (there == 0 || there == 1 && !adds) {
      layer = null;
      if (there == 1) super.paint(context, offset);
      return;
    }
    if (needsCompositing) {
      layer = context.pushOpacity(
        offset,
        (there * 255).round(),
        super.paint,
        oldLayer: layer as OpacityLayer?,
      );
      return;
    }
    layer = null;
    context.canvas.saveLayer(
      _reach.shift(offset),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, there)
        ..blendMode = adds ? BlendMode.plus : BlendMode.srcOver,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}

// What two words that cross are drawn on: there their strengths add up, so that a letter both have stays as dark as it is, where two that fade
// over each other would let the ground through.
class _Together extends SingleChildRenderObjectWidget {
  const _Together({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTogether();
}

class _RenderTogether extends RenderProxyBox {
  final Set<_RenderCrossed> _crossing = {};

  // Only what is drawn on one canvas can be added up.
  bool get _adds => _crossing.length > 1 && !needsCompositing;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_adds) return super.paint(context, offset);
    var reach = Offset.zero & size;
    for (final piece in _crossing) {
      reach = reach.expandToInclude(
        MatrixUtils.transformRect(piece.getTransformTo(this), piece._reach),
      );
    }
    context.canvas.saveLayer(reach.shift(offset), Paint());
    super.paint(context, offset);
    context.canvas.restore();
  }
}

// How clear and how blurred one of the two is on its way.
class _Way extends ChangeNotifier
    implements ValueListenable<({double clear, double blur})> {
  _Way(this._presence, this._leaving, this.fades) : _goes = _leaving {
    _presence.addListener(notifyListeners);
  }

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (value == _presence) return;
    _presence.removeListener(notifyListeners);
    _presence = value..addListener(notifyListeners);
  }

  // Whether it is on the way out of what was all there. Turned round half way it goes back the way it came, so that it never jumps.
  bool _goes, _leaving;
  set leaving(bool value) {
    if (value == _leaving) return;
    _leaving = value;
    if (_presence.value <= 0) _goes = false;
    if (_presence.value >= 1) _goes = true;
  }

  // Whether it doesn't blur.
  bool fades;

  bool get changes => _presence.value > 0 && _presence.value < 1;

  // As what lies on glass that turns into other glass (GlassPresence): what was there is blurred away by 150 ms, and what comes sets off
  // after 100 ms and is clear by 280.
  @override
  ({double clear, double blur}) get value {
    final there = _presence.value;
    if (there <= 0 || there >= 1) return (clear: there.clamp(0, 1), blur: 0);
    final all = GlassSwap._whole.inMilliseconds / 1000,
        clear = _goes
            ? 1 - _gone((1 - there) * all, 31.6)
            : _gone(there * all - .1, 26.3);
    return (clear: clear, blur: fades ? 0 : Soft.points(11 * (1 - clear)));
  }

  static double _gone(double time, double rate) =>
      time <= 0 ? 0 : 1 - (1 + rate * time) * math.exp(-rate * time);

  @override
  void dispose() {
    _presence.removeListener(notifyListeners);
    super.dispose();
  }
}

// All that lies on a pane, on its way.
class _Blurred extends StatefulWidget {
  const _Blurred({
    required this.presence,
    required this.leaving,
    required this.fades,
    required this.child,
  });

  final Animation<double> presence;

  // Whether it leaves; whether it only fades.
  final bool leaving, fades;
  final Widget child;

  @override
  State<_Blurred> createState() => _BlurredState();
}

class _BlurredState extends State<_Blurred> {
  late final _way = _Way(widget.presence, widget.leaving, widget.fades);

  @override
  void didUpdateWidget(_Blurred old) {
    super.didUpdateWidget(old);
    _way
      ..presence = widget.presence
      ..leaving = widget.leaving
      ..fades = widget.fades;
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Soft(
    way: _way,
    child: WordsWay(now: _way, child: widget.child),
  );
}

class _Soft extends SingleChildRenderObjectWidget {
  const _Soft({required this.way, super.child});

  final _Way way;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSoft(way);
}

class _RenderSoft extends RenderProxyBox {
  _RenderSoft(this.way);

  final _Way way;
  _RenderOnPane? _all;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    way.addListener(markNeedsPaint);
    var above = parent;
    while (above != null && above is! _RenderOnPane) {
      above = above.parent;
    }
    _all = (above as _RenderOnPane?)?.._pieces.add(this);
  }

  @override
  void detach() {
    _all?._pieces.remove(this);
    _all = null;
    way.removeListener(markNeedsPaint);
    super.detach();
  }

  final _layer = LayerHandle<BlurredWordsLayer>();

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final now = way.value;
    if (now.clear <= 0 || now.clear >= 1) {
      _layer.layer = null;
      if (now.clear >= 1) super.paint(context, offset);
      return;
    }
    context.pushLayer(
      (_layer.layer ??= BlurredWordsLayer())
        ..clear = now.clear
        ..blur = now.blur,
      super.paint,
      offset,
    );
  }
}

// While something in it changes, it is cut at the outline of the glass it lies on, which goes over to its new size meanwhile. At rest, and
// off glass, nothing is cut.
class _OnPane extends SingleChildRenderObjectWidget {
  const _OnPane({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOnPane();
}

class _RenderOnPane extends RenderProxyBox {
  final Set<_RenderSoft> _pieces = {};
  GlassSourceBox? _pane;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! GlassSourceBox) {
      above = above.parent;
    }
    _pane = above as GlassSourceBox?;
  }

  @override
  void detach() {
    _pane = null;
    super.detach();
  }

  final _cut = RoundCut();

  @override
  void dispose() {
    _cut.clear();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final pane = _pane,
        to = pane != null && _pieces.any((piece) => piece.way.changes)
            ? Matrix4.tryInvert(getTransformTo(pane))
            : null;
    if (to == null) {
      _cut.clear();
      layer = null;
      return super.paint(context, offset);
    }
    final box = pane!.shape
        .cornersOn(pane.size)
        .toRSuperellipse(
          MatrixUtils.transformRect(to, Offset.zero & pane.size),
        );
    if (GlassPrograms.withoutWasm || Squircle.round) {
      return _cut.paint(
        context,
        offset,
        Squircle.rounded(box),
        super.paint,
        composited: needsCompositing,
      );
    }
    layer = context.pushClipRSuperellipse(
      needsCompositing,
      offset,
      box.outerRect,
      box,
      super.paint,
      oldLayer: layer as ClipRSuperellipseLayer?,
    );
  }
}
