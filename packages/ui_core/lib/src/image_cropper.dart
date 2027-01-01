/// People choose the area of an image that an app uses, and turn it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'arrow_key_control.dart';
import 'focus_shown.dart';
import 'haptics.dart';
import 'image_crop.dart';
import 'image_viewer.dart' show RawImageErrorBuilder, RawImageLoadingBuilder;
import 'internal/announce.dart';
import 'internal/crop_view.dart';
import 'internal/drags.dart' show swipesBack;
import 'internal/key_owner.dart';
import 'internal/measured_image.dart';
import 'internal/taken_pointer.dart';
import 'localizations.dart';
import 'motion.dart';

/// What the builders of a [RawImageCropper] get to draw the frame and the
/// buttons.
///
/// {@category Media & data}
@immutable
class RawImageCropDetails {
  /// Made by the cropper.
  const RawImageCropDetails({
    required this.crop,
    required this.frame,
    required this.handles,
    required this.activeHandle,
    required this.shape,
    required this.shapes,
    required this.angle,
    required this.isMoving,
    required this.isTurning,
    required this.isFocused,
    required this.turnLeft,
    required this.turnRight,
    required this.mirror,
    required this.zoomIn,
    required this.zoomOut,
    required this.reset,
    required this.onAngleChanged,
    required this.onShapeChanged,
  });

  /// The area that is chosen; null until the image has loaded.
  final RawImageCrop? crop;

  /// The frame around the area, in the space that
  /// [RawImageCropper.frameBuilder] fills. It is only up to date there.
  final Rect frame;

  /// Where the frame has handles: at its corners, and in a free shape also at
  /// its sides. `handle.withinRect(frame)` is the place of one.
  final List<Alignment> handles;

  /// The handle that is held or has the keyboard's focus; null for none.
  final Alignment? activeHandle;

  /// The shape of the area.
  final RawImageCropShape shape;

  /// The shapes to choose from.
  final List<RawImageCropShape> shapes;

  /// How far the image is turned on the screen, in degrees clockwise from -45 to
  /// 45, for a ruler.
  final double angle;

  /// Whether the image or the frame is being moved, for lines of thirds.
  final bool isMoving;

  /// Whether the [angle] is being changed, for lines closer together.
  final bool isTurning;

  /// Whether the image has the keyboard's focus.
  final bool isFocused;

  /// Turns the image left by 90 degrees; null until it has loaded.
  final VoidCallback? turnLeft;

  /// Turns the image right by 90 degrees; null until it has loaded.
  final VoidCallback? turnRight;

  /// Mirrors the image left to right; null until it has loaded.
  final VoidCallback? mirror;

  /// Zooms in; null when the area can't be smaller.
  final VoidCallback? zoomIn;

  /// Zooms out; null when the area can't be larger.
  final VoidCallback? zoomOut;

  /// Goes back to the largest part of the image as it was; null when it is that.
  final VoidCallback? reset;

  /// Turns the image to an [angle]; null until it has loaded.
  final ValueChanged<double>? onAngleChanged;

  /// Changes the [shape] to another of the [shapes]; null until the image has
  /// loaded.
  final ValueChanged<RawImageCropShape>? onShapeChanged;
}

/// Draws what is over the image of a [RawImageCropper]: the dark around
/// [RawImageCropDetails.frame], its lines and its handles. It fills the space of
/// the image and takes no presses.
///
/// {@category Media & data}
typedef RawImageCropFrameBuilder = Widget Function(
  BuildContext context,
  RawImageCropDetails details,
);

/// Lays out a [RawImageCropper]: the [image] with its frame, and the ruler and
/// the buttons round it.
///
/// {@category Media & data}
typedef RawImageCropLayoutBuilder = Widget Function(
  BuildContext context,
  RawImageCropDetails details,
  Widget image,
);

/// Lets people choose the area of an image that your app uses, such as a round
/// portrait for an account, a cover of 16:9 or a receipt without the table.
///
/// The image moves under the frame: with one finger or the mouse, and larger with
/// two fingers, the wheel or a double tap. It turns by 90 degrees and by single
/// degrees, and the frame is always full. With a ratio the frame has handles at its
/// corners, and in a free shape also at its sides.
///
/// [value] is the area. Cut the image with [RawImageCrop.toImage], or show the
/// part with a [RawCroppedImage].
///
/// ```dart
/// RawImageCropper(
///   image: const NetworkImage('https://example.com/bison.jpg'),
///   value: crop,
///   onChanged: (value) => setState(() => crop = value),
///   shapes: const [
///     RawImageCropShape.ratio(16, 9),
///     RawImageCropShape.square(),
///   ],
///   padding: const EdgeInsets.all(24),
///   frameBuilder: (context, details) => Stack(
///     children: [
///       Positioned.fromRect(
///         rect: details.frame,
///         child: DecoratedBox(
///           decoration: BoxDecoration(
///             border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
///           ),
///         ),
///       ),
///     ],
///   ),
///   layoutBuilder: (context, details, image) => Column(
///     children: [
///       Expanded(child: image),
///       GestureDetector(
///         onTap: details.turnRight,
///         child: const Text('Rotate right'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Media & data}
/// {@category Recipes}
class RawImageCropper extends StatefulWidget {
  /// A cropper for [image].
  const RawImageCropper({
    super.key,
    required this.image,
    required this.value,
    required this.onChanged,
    this.shapes = const [RawImageCropShape.free()],
    required this.frameBuilder,
    this.layoutBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.padding = EdgeInsets.zero,
    this.motion = _motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(shapes.length > 0);

  /// The image.
  ///
  /// It is decoded as large as the screen needs it, so that a photo of 48
  /// megapixels takes about 30 MB on a phone and not 195.
  final ImageProvider image;

  /// The area that is chosen. Null is the largest part of the first shape, in the
  /// middle.
  final RawImageCrop? value;

  /// Called with the new part, also while the image moves. It is called once
  /// without a change by the user: when the image has loaded and [value] is null
  /// or doesn't fit it.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawImageCrop>? onChanged;

  /// The shapes that the area can have, one or more to choose from.
  final List<RawImageCropShape> shapes;

  /// Draws the frame.
  final RawImageCropFrameBuilder frameBuilder;

  /// Lays out the image and the buttons; null shows only the image. It needs a
  /// limited width and height.
  final RawImageCropLayoutBuilder? layoutBuilder;

  /// Builds what shows while the image loads; null for nothing.
  final RawImageLoadingBuilder? loadingBuilder;

  /// Builds what shows when the image couldn't be loaded; null shows
  /// [RawWidgetsLocalizations.imageErrorLabel].
  final RawImageErrorBuilder? errorBuilder;

  /// The least space between the frame and the edges, such as for its handles.
  final EdgeInsets padding;

  /// How the image goes back to the frame, turns by 90 degrees and zooms.
  final RawMotion motion;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.cropImageLabel].
  final String? semanticLabel;

  /// The focus node of the image, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether the image takes the focus when it first appears.
  final bool autofocus;

  @override
  State<RawImageCropper> createState() => _RawImageCropperState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ImageProvider>('image', image))
      ..add(
        DiagnosticsProperty<RawImageCrop>('value', value, defaultValue: null),
      )
      ..add(ObjectFlagProperty<Function>.has('onChanged', onChanged))
      ..add(IterableProperty<RawImageCropShape>('shapes', shapes))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(ObjectFlagProperty<Function>.has('frameBuilder', frameBuilder))
      ..add(ObjectFlagProperty<Function>.has('layoutBuilder', layoutBuilder))
      ..add(ObjectFlagProperty<Function>.has('loadingBuilder', loadingBuilder))
      ..add(ObjectFlagProperty<Function>.has('errorBuilder', errorBuilder))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: _motion),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

const RawMotion _motion = RawMotion.spring(dampingRatio: 1, stiffness: 320);
const double _degree = math.pi / 180;
const double _doubleTapZoom = 2.5, _stepZoom = 1.6;
// How near a handle a finger and a mouse take it, to each side.
const double _fingerReach = 22, _mouseReach = 12;
// The frame is never smaller on the screen: two handles are two.
const double _leastSide = 44;
// Two fingers turn the image only past this, in degrees.
const double _turnsPast = 10;
const Duration _loadingAfter = Duration(milliseconds: 300);
// After a handle is let go, until the frame fills its space again.
const Duration _framesAfter = Duration(milliseconds: 500);
const Duration _restsAfter = Duration(milliseconds: 400);

const List<Alignment> _corners = [
  Alignment.topLeft,
  Alignment.topRight,
  Alignment.bottomLeft,
  Alignment.bottomRight,
];
const List<Alignment> _sides = [
  Alignment.centerLeft,
  Alignment.topCenter,
  Alignment.centerRight,
  Alignment.bottomCenter,
];

// What is on the screen now, for those that paint it.
class _Scene extends ChangeNotifier {
  CropView? _view;

  CropView? get view => _view;

  void show(CropView view) {
    if (view == _view) return;
    _view = view;
    notifyListeners();
  }

  // While the widgets that paint it are being built anyway.
  void put(CropView? view) => _view = view;
}

class _RawImageCropperState extends State<RawImageCropper>
    with SingleTickerProviderStateMixin {
  // Loading.

  MeasuredImage? _source;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageInfo? _info;
  Object? _error;
  double? _progress;
  Timer? _wait;
  bool _waits = false;

  bool get _isLoaded => _info != null;
  bool get _isEnabled => _isLoaded && widget.onChanged != null;

  void _load() {
    final window = View.of(context).physicalSize;
    // Twice as sharp as the screen, for zooming in, and never more than 64 MB.
    final source = _source = MeasuredImage(
      widget.image,
      (size) => math.min(
        math.max(1, window.shortestSide) * 2 / size.shortestSide,
        4096 / size.longestSide,
      ),
    );
    _wait = Timer(_loadingAfter, () => setState(() => _waits = true));
    final listener = _listener = ImageStreamListener(
      (info, _) {
        // Of an animation the first picture is enough.
        if (_info != null) return info.dispose();
        _info = info;
        _wait?.cancel();
        _size = source.sizeOf(info.image);
        _refresh = true;
        _take(widget.value);
        _whenBuilt(() {
          _waits = false;
          _report();
        });
      },
      onChunk: (chunk) {
        final all = chunk.expectedTotalBytes;
        _progress = all == null ? null : chunk.cumulativeBytesLoaded / all;
        if (_waits) _whenBuilt(() {});
      },
      onError: (error, _) {
        _wait?.cancel();
        _whenBuilt(() => _error = error);
      },
    );
    _stream = source.resolve(
      ImageConfiguration(bundle: DefaultAssetBundle.of(context)),
    )..addListener(listener);
  }

  // Whether this is being built: an image from the cache is there at once.
  bool _isBuilding = false;

  // Calls [act] and rebuilds, now or after the frame that is being built.
  void _whenBuilt(VoidCallback act) {
    if (!_isBuilding &&
        SchedulerBinding.instance.schedulerPhase !=
            SchedulerPhase.persistentCallbacks) {
      return setState(act);
    }
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(act);
      })
      ..ensureVisualUpdate();
  }

  void _unload() {
    _wait?.cancel();
    if (_listener case final listener?) _stream?.removeListener(listener);
    unawaited(_source?.evict());
    _info?.dispose();
    _info = null;
    _stream = null;
    _error = null;
    _progress = null;
    _waits = false;
  }

  Future<void> _retry() async {
    final image = widget.image;
    setState(_unload);
    await image.evict();
    if (mounted && identical(image, widget.image)) _load();
  }

  // The area.

  Size _size = Size.zero;
  late RawImageCropShape _shape;
  // What people asked for. The area is smaller where the image, as it is turned,
  // has no room for it, and is this large again when it has.
  Offset _center = Offset.zero;
  Size _wanted = Size.zero;
  double _angle = 0;
  // Counted on past 3, as the image turns on.
  int _turns = 0;
  bool _isMirrored = false;

  RawImageCrop? _reported;

  CropRoom get _room => CropRoom(_size, _angle);

  // The size as it is on the screen, of a [part] in the image, and the way back.
  Size _turned(Size part) => _turns.isOdd ? part.flipped : part;

  Size get _shaped {
    final ratio = _shape.aspectRatio;
    if (ratio == null) return _wanted;
    final side = math.sqrt(_wanted.width * _wanted.height);
    return _turned(Size(side * math.sqrt(ratio), side / math.sqrt(ratio)));
  }

  Size get _part {
    final part = _shaped, growth = _room.growthAt(part, _center);
    return growth < 1 ? part * growth : part;
  }

  RawImageCrop get _crop => RawImageCrop(
    rect: _room.whole(_center, _part),
    angle: _angle,
    quarterTurns: _turns % 4,
    isMirrored: _isMirrored,
  );

  // The largest part of the image as it was.
  void _start() {
    _center = _size.center(Offset.zero);
    _wanted = _size;
    _angle = 0;
    _turns = 0;
    _isMirrored = false;
  }

  void _take(RawImageCrop? crop) {
    _reported = crop;
    _shape = widget.shapes.contains(_shape) ? _shape : widget.shapes.first;
    if (crop == null) return _start();
    // A pixel may be missing from a ratio.
    bool fits(RawImageCropShape shape) => switch (shape.aspectRatio) {
      null => true,
      final ratio =>
        (crop.size.width - crop.size.height * ratio).abs() <=
            math.max(1.0, ratio) + 1e-6,
    };
    if (!fits(_shape)) {
      _shape = widget.shapes.firstWhere(fits, orElse: () => _shape);
    }
    _angle = crop.angle;
    _turns = crop.quarterTurns;
    _isMirrored = crop.isMirrored;
    _wanted = crop.rect.size;
    _makeRoom(crop.rect.center);
  }

  // Keeps the size, as far as the image has it, and moves the middle for it.
  void _makeRoom([Offset? center]) {
    final part = _shaped, growth = _room.growth(part);
    _center = _room.hold(center ?? _center, growth < 1 ? part * growth : part);
  }

  void _report() {
    final crop = _crop;
    if (crop == _reported) return;
    _reported = crop;
    widget.onChanged?.call(crop);
  }

  bool get _isStart =>
      _angle == 0 &&
      _turns % 4 == 0 &&
      !_isMirrored &&
      (_center - _size.center(Offset.zero)).distance < 1 &&
      _room.growth(_part) < 1.002;

  // The view of it.

  final _Scene _scene = _Scene();
  late final AnimationController _run = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(_moved);
  CropView? _from, _to;

  Size _space = Size.zero;
  // The frame that a handle left, until it fills its space again.
  Rect? _held;
  Timer? _frames;

  Rect get _inside {
    final inside = widget.padding.deflateRect(Offset.zero & _space);
    return inside.isEmpty ? Offset.zero & _space : inside;
  }

  Rect get _frame => _held ?? fitInside(_turned(_part), _inside);

  CropView get _rest {
    final frame = _frame;
    return CropView(
      frame: frame,
      center: _center,
      unit: _turned(_part).width / math.max(1, frame.width),
      turn: _turns * math.pi / 2 + _angle * _degree,
      flip: _isMirrored ? -1 : 1,
    );
  }

  void _moved() {
    final from = _from, to = _to;
    if (from == null || to == null) return;
    _scene.show(CropView.lerp(from, to, _run.value));
  }

  void _stop() => _run.stop();

  // Shows the area as it is, at once or on its way there.
  void _show({bool animates = false, Offset velocity = Offset.zero}) {
    final to = _rest, from = _scene.view;
    _stop();
    if (!animates || from == null || rawReduceMotionOf(context)) {
      _from = _to = null;
      return _scene.show(to);
    }
    _from = from;
    _to = to;
    final way = to.center - from.center;
    final length = way.distanceSquared;
    _run.value = 0;
    unawaited(
      _run.springTo(
        1,
        RawMotionPolicy.of(context).springOf(widget.motion),
        velocity: length == 0
            ? 0
            : (velocity.dx * way.dx + velocity.dy * way.dy) / length,
      ),
    );
  }

  // The pixels in a logical pixel when the image is as large as it gets. At most
  // three times the whole, or so that its pixels can just be seen.
  double _leastUnit(Size part) {
    final width = fitInside(_turned(part), _inside).width;
    final whole = _turned(part).width * _room.growth(part) / width;
    return math.min(whole / 3, 1 / 1.6);
  }

  bool get _canZoomIn {
    final part = _part;
    return _rest.unit > _leastUnit(part) * 1.01;
  }

  bool get _canZoomOut => _room.growth(_part) > 1.002;

  // Changing it.

  void _change(VoidCallback act, {bool animates = true}) {
    if (!_isEnabled) return;
    setState(act);
    _show(animates: animates);
    _report();
  }

  // [part], no larger than the image and no smaller than the largest zoom.
  Size _limited(Size part) {
    final growth = _room.growth(part);
    if (growth < 1) return part * growth;
    final unit = _turned(part).width / _frame.width, least = _leastUnit(part);
    return unit < least ? part * math.min(least / unit, growth) : part;
  }

  // Zooms with the point [at] staying where it is.
  void _zoomBy(double factor, {Offset? at, bool animates = true}) {
    final view = _rest, point = at ?? view.frame.center;
    final part = _limited(_part / factor);
    final unit = _turned(part).width / view.frame.width;
    final center =
        view.imageAt(point) -
        view.copyWith(unit: unit).across(point - view.frame.center);
    _stir();
    _change(() {
      _wanted = part;
      _center = _room.hold(center, part);
    }, animates: animates);
  }

  // Moves the area, or the image the other way.
  void _panBy(Offset distance, {bool animates = false}) {
    _stir();
    _change(() {
      final part = _part;
      _wanted = part;
      _center = _room.hold(_center + _rest.across(distance), part);
    }, animates: animates);
  }

  void _turnBy(int by) => _change(() {
    _turns += _isMirrored ? -by : by;
    _makeRoom();
    _letFrameGo();
  });

  void _mirror() => _change(() => _isMirrored = !_isMirrored);

  void _reset() => _change(() {
    // The short way round.
    final quarters = _turns % 4,
        round = _turns - (quarters == 3 ? -1 : quarters);
    if (_scene.view case final view?) {
      _scene.put(view.copyWith(turn: view.turn - round * math.pi / 2));
    }
    _start();
    _letFrameGo();
  });

  void _choose(RawImageCropShape shape) => _change(() {
    _shape = shape;
    _makeRoom();
    _letFrameGo();
  });

  double get _shownAngle => _isMirrored && _angle != 0 ? -_angle : _angle;

  void _turnTo(double degrees) =>
      _change(() => _putAngle(degrees), animates: false);

  void _putAngle(double degrees) {
    final shown = (degrees.clamp(-45.0, 45.0) * 10).roundToDouble() / 10;
    if (shown == _shownAngle) return;
    _angling?.cancel();
    _angling = Timer(_restsAfter, () => setState(() => _isTurning = false));
    _isTurning = true;
    _angle = _isMirrored ? 0 - shown : shown;
  }

  void _letFrameGo() {
    _frames?.cancel();
    _held = null;
  }

  // Whether it moves, or did a moment ago.

  bool _isMoving = false, _isTurning = false;
  Timer? _stirring, _angling;

  void _stir() {
    _stirring?.cancel();
    _stirring = Timer(_restsAfter, () => setState(() => _isMoving = false));
    if (!_isMoving) setState(() => _isMoving = true);
  }

  // Handles.

  List<Alignment> get _handles => _shape.isCircle
      ? const []
      : _shape.aspectRatio == null
      ? const [..._corners, ..._sides]
      : _corners;

  Alignment? _handleAt(Offset at, PointerDeviceKind kind) {
    if (!_isEnabled) return null;
    final frame = _scene.view?.frame ?? _frame;
    final reach = kind == PointerDeviceKind.mouse ? _mouseReach : _fingerReach;
    for (final handle in _handles) {
      final place = handle.withinRect(frame);
      final isNear =
          ((at.dx - place.dx).abs() <= reach ||
              handle.x == 0 && at.dx > frame.left && at.dx < frame.right) &&
          ((at.dy - place.dy).abs() <= reach ||
              handle.y == 0 && at.dy > frame.top && at.dy < frame.bottom);
      if (isNear) return handle;
    }
    return null;
  }

  // Moves [handle] of [start] by [distance] of the widget.
  void _moveHandle(CropView start, Alignment handle, Offset distance) {
    final frame = start.frame;
    // Half the padding is for a frame that is pulled out.
    final bounds = (widget.padding / 2).deflateRect(Offset.zero & _space);
    // Past that the image gets smaller, in large steps: a finger has little way
    // left at the edge of a screen.
    double pulled(double at, double low, double high) => at < low
        ? low + (at - low) * 4
        : at > high
        ? high + (at - high) * 4
        : at;
    final place = handle.withinRect(frame) + distance;
    final to = Offset(
      pulled(place.dx, bounds.left, bounds.right),
      pulled(place.dy, bounds.top, bounds.bottom),
    );
    (Offset, Size) partOf(Rect frame) =>
        (start.imageAt(frame.center), _turned(frame.size * start.unit));
    bool isEnough(Rect frame) {
      final part = _turned(frame.size * start.unit);
      return _turned(part).width / fitInside(_turned(part), _inside).width >=
          _leastUnit(part) * .999;
    }

    final wasEnough = isEnough(frame);
    bool isGood(Rect frame) {
      final (center, part) = partOf(frame);
      return _room.growthAt(part, center) >= 1 - 1e-6 &&
          (!wasEnough || isEnough(frame));
    }

    // As far towards [to] as it goes.
    Rect toward(Rect from, Rect to) {
      if (isGood(to)) return to;
      var low = 0.0, high = 1.0;
      for (var i = 0; i < 24; i++) {
        final t = (low + high) / 2;
        isGood(Rect.lerp(from, to, t)!) ? low = t : high = t;
      }
      return Rect.lerp(from, to, low)!;
    }

    Rect next;
    if (_shape.aspectRatio == null) {
      final side = math.min(_leastSide, frame.shortestSide);
      next = toward(
        frame,
        Rect.fromLTRB(
          handle.x < 0 ? math.min(to.dx, frame.right - side) : frame.left,
          frame.top,
          handle.x > 0 ? math.max(to.dx, frame.left + side) : frame.right,
          frame.bottom,
        ),
      );
      next = toward(
        next,
        Rect.fromLTRB(
          next.left,
          handle.y < 0 ? math.min(to.dy, frame.bottom - side) : frame.top,
          next.right,
          handle.y > 0 ? math.max(to.dy, frame.top + side) : frame.bottom,
        ),
      );
    } else {
      final anchor = Alignment(-handle.x, -handle.y).withinRect(frame);
      final way = handle.withinRect(frame) - anchor, by = to - anchor;
      final t = math.max(
        math.min(1.0, _leastSide / frame.shortestSide),
        (by.dx * way.dx + by.dy * way.dy) / way.distanceSquared,
      );
      next = toward(frame, Rect.fromPoints(anchor, anchor + way * t));
    }
    final (center, part) = partOf(next);
    final scale = math.min(
      1.0,
      math.min(bounds.width / next.width, bounds.height / next.height),
    );
    final shown = next.size * scale;
    _change(() {
      _wanted = part;
      _center = center;
      _held =
          Offset(
            (next.center.dx - shown.width / 2).clamp(
              bounds.left,
              math.max(bounds.left, bounds.right - shown.width),
            ),
            (next.center.dy - shown.height / 2).clamp(
              bounds.top,
              math.max(bounds.top, bounds.bottom - shown.height),
            ),
          ) &
          shown;
    }, animates: false);
  }

  // The frame fills its space again, a moment after a handle is let go.
  void _fillSoon() {
    _frames?.cancel();
    if (_held == null) return;
    _frames = Timer(_framesAfter, () {
      setState(() => _held = null);
      _show(animates: true);
    });
  }

  // Fingers, a mouse that drags, and a trackpad.

  final TakenPointer _finger = TakenPointer();
  Alignment? _grip;
  Alignment? _focusedSide;
  CropView? _first;
  Offset _focal = Offset.zero, _pressedAt = Offset.zero;
  double _firstAngle = 0;
  // How far two fingers have turned, in degrees, and from where that counts.
  double _spun = 0;
  double? _turnedFrom;
  bool _gives = false;

  void _pressed(PointerDownEvent event) {
    if (!_isEnabled) return;
    _node.requestFocus();
    if (_first != null) return;
    _pressedAt = event.localPosition;
    _grip = _handleAt(_pressedAt, event.kind);
  }

  // Puts all back as it was before a drag, whose finger the system takes away.
  VoidCallback? _undo;

  void _dragStarts(ScaleStartDetails details) {
    if (!_isEnabled) return;
    final center = _center, wanted = _wanted, angle = _angle, held = _held;
    _undo ??= () {
      _center = center;
      _wanted = wanted;
      _angle = angle;
      _held = held;
    };
    _frames?.cancel();
    _stirring?.cancel();
    final grip = details.pointerCount == 1 ? _grip : null;
    _grip = grip;
    // The image is taken as it goes, but not while the frame changes with it.
    final from = _scene.view, to = _rest;
    if (grip != null ||
        from?.frame != to.frame ||
        from?.turn != to.turn ||
        from?.flip != to.flip) {
      _show();
    }
    _stop();
    _first = _scene.view;
    // A handle and a mouse are where they were pressed, and not a step behind.
    _focal = grip != null || details.kind == PointerDeviceKind.mouse
        ? _pressedAt
        : details.localFocalPoint;
    _firstAngle = _shownAngle;
    _spun = 0;
    _turnedFrom = null;
    _gives = details.kind == PointerDeviceKind.touch;
    setState(() => _isMoving = true);
  }

  void _dragMoves(ScaleUpdateDetails details) {
    final first = _first;
    if (first == null || !_isEnabled) return;
    final at = details.localFocalPoint;
    if (_grip case final grip?) return _moveHandle(first, grip, at - _focal);
    // The rotation jumps by a full circle where the fingers are side by side.
    _spun += (details.rotation / _degree - _spun + 180) % 360 - 180;
    if (_turnedFrom == null && _spun.abs() > _turnsPast) _turnedFrom = _spun;
    if (_turnedFrom case final from?) {
      var angle = _firstAngle + _spun - from;
      // It rests for a moment where the image is straight.
      if (angle.abs() < 1.5) angle = 0;
      if (angle == 0 && _shownAngle != 0) {
        RawHaptics.of(context).selectionChanged?.call();
      }
      _putAngle(angle);
    }
    final frame = first.frame, point = first.imageAt(_focal);
    final wanted = _turned(frame.size * (first.unit / details.scale));
    final part = _limited(wanted);
    final unit = _turned(part).width / frame.width;
    final turn = _turns * math.pi / 2 + _angle * _degree;
    CropView view(double unit) {
      final view = first.copyWith(unit: unit, turn: turn);
      return view.copyWith(center: point - view.across(at - frame.center));
    }

    setState(() {
      _wanted = part;
      _center = _room.hold(view(unit).center, part);
    });
    if (_gives) {
      // A finger pulls it a little past its edges.
      final asked = first.unit / details.scale;
      final over = view(unit + (asked - unit) * .35);
      final held = _room.hold(over.center, part);
      _scene.show(over.copyWith(center: held + (over.center - held) * .35));
    } else {
      _scene.show(_rest);
    }
    _report();
  }

  void _dragEnds(ScaleEndDetails details) {
    // Of two fingers one goes on.
    if (details.pointerCount == 0) _letGo(details.velocity.pixelsPerSecond);
  }

  void _letGo([Offset speed = Offset.zero]) {
    if (_first == null) return;
    final wasGrip = _grip != null, undo = _undo;
    _first = null;
    _grip = null;
    _undo = null;
    setState(() => _isMoving = false);
    if (!_isEnabled) return;
    var velocity = Offset.zero;
    if (_finger.isTaken) {
      // For a gesture of its own, such as the one that goes back.
      undo?.call();
    } else if (!wasGrip && _gives) {
      velocity = Offset.zero - _rest.across(speed);
      _center = _room.hold(_center + velocity * .17, _part);
    }
    _show(animates: true, velocity: velocity);
    _report();
    _fillSoon();
  }

  Offset _tapped = Offset.zero;

  void _doubleTap() {
    if (!_isEnabled) return;
    final growth = _room.growth(_part);
    _zoomBy(growth < 1.05 ? _doubleTapZoom : 1 / growth, at: _tapped);
  }

  // A wheel and, on the web, a trackpad.
  void _signal(PointerSignalEvent event) {
    if (!_isEnabled) return;
    final resolver = GestureBinding.instance.pointerSignalResolver;
    if (event is PointerScaleEvent) {
      resolver.register(event, (_) {
        _zoomBy(event.scale, at: event.localPosition, animates: false);
      });
    } else if (event is PointerScrollEvent) {
      resolver.register(event, (_) {
        if (event.kind == PointerDeviceKind.trackpad) {
          _panBy(event.scrollDelta);
        } else {
          _zoomBy(
            math.exp(-event.scrollDelta.dy.clamp(-60, 60) * .0045),
            at: event.localPosition,
            animates: false,
          );
        }
      });
    }
  }

  // Keys.

  late final RawFocusShown _focus;
  bool _isFocused = false;
  FocusNode? _own;
  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());
  Timer? _saying;

  static Offset? _directionOf(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowLeft => const Offset(-1, 0),
    LogicalKeyboardKey.arrowRight => const Offset(1, 0),
    LogicalKeyboardKey.arrowUp => const Offset(0, -1),
    LogicalKeyboardKey.arrowDown => const Offset(0, 1),
    _ => null,
  };

  // A hundredth of the image, or a tenth, in the space of the widget.
  Offset _step(Offset direction, {required bool isLarge}) {
    final size = _turned(_size) * (isLarge ? .1 : .01) / _rest.unit;
    return Offset(direction.dx * size.width, direction.dy * size.height);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || isShortcutHeld || !_isEnabled) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isShift = HardwareKeyboard.instance.isShiftPressed;
    if (_directionOf(key) case final direction?) {
      _panBy(_step(direction, isLarge: isShift));
    } else {
      final VoidCallback? act = switch (key) {
        LogicalKeyboardKey.numpadAdd => () => _zoomBy(_stepZoom),
        LogicalKeyboardKey.numpadSubtract => () => _zoomBy(1 / _stepZoom),
        _ => switch (event.character) {
          // Without Shift, where the plus needs it.
          '+' || '=' => () => _zoomBy(_stepZoom),
          '-' => () => _zoomBy(1 / _stepZoom),
          '[' => () => _turnBy(-1),
          ']' => () => _turnBy(1),
          _ => null,
        },
      };
      if (act == null) return KeyEventResult.ignored;
      act();
    }
    _sayLater();
    return KeyEventResult.handled;
  }

  void _sayLater() {
    _saying?.cancel();
    _saying = Timer(_restsAfter, () => rawAnnounce(context, _edges));
  }

  // Moves the side [handle] of a free shape out or in.
  void _moveSide(Alignment handle, Offset direction, {required bool isLarge}) {
    _show();
    _stir();
    _moveHandle(_rest, handle, _step(direction, isLarge: isLarge));
    _fillSoon();
  }

  // For a screen reader: the area in the image as it is turned by 90 degrees,
  // from 0 to 1.
  Rect get _share {
    final size = _turned(_size), part = _turned(_part);
    final c = _center - _size.center(Offset.zero);
    final quarter = switch (_turns % 4) {
      1 => Offset(-c.dy, c.dx),
      2 => -c,
      3 => Offset(c.dy, -c.dx),
      _ => c,
    };
    final middle = _isMirrored ? Offset(-quarter.dx, quarter.dy) : quarter;
    final rect = Rect.fromCenter(
      center: size.center(middle),
      width: part.width,
      height: part.height,
    );
    return Rect.fromLTRB(
      (rect.left / size.width).clamp(0, 1),
      (rect.top / size.height).clamp(0, 1),
      (rect.right / size.width).clamp(0, 1),
      (rect.bottom / size.height).clamp(0, 1),
    );
  }

  String _sideLabel(Alignment side) {
    final words = RawWidgetsLocalizations.of(context);
    return side.x < 0
        ? words.leftEdgeLabel
        : side.x > 0
        ? words.rightEdgeLabel
        : side.y < 0
        ? words.topEdgeLabel
        : words.bottomEdgeLabel;
  }

  double _sideShare(Alignment side) {
    final share = _share;
    return side.x < 0
        ? share.left
        : side.x > 0
        ? share.right
        : side.y < 0
        ? share.top
        : share.bottom;
  }

  String get _edges {
    final words = RawWidgetsLocalizations.of(context);
    return [
      for (final side in _sides)
        '${_sideLabel(side)} ${words.formatPercent(_sideShare(side))}',
    ].join(words.listSeparator);
  }

  // The widget.

  @override
  void initState() {
    super.initState();
    _shape = widget.shapes.first;
    _focus = RawFocusShown((shown) => setState(() => _isFocused = shown));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_source != null) return;
    _isBuilding = true;
    _load();
    _isBuilding = false;
  }

  @override
  void didUpdateWidget(RawImageCropper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) {
      _isBuilding = true;
      _unload();
      _letFrameGo();
      _load();
      _isBuilding = false;
      return;
    }
    if (widget.focusNode != null) {
      _own?.dispose();
      _own = null;
    }
    if (!_isLoaded) return;
    final isNew = widget.value != oldWidget.value && widget.value != _reported;
    if (!isNew && widget.shapes.contains(_shape)) return;
    _first = null;
    _letFrameGo();
    _take(isNew ? widget.value : _reported);
    _refresh = true;
    _whenBuilt(_report);
  }

  @override
  void dispose() {
    _unload();
    for (final timer in [_frames, _stirring, _angling, _saying]) {
      timer?.cancel();
    }
    _focus.dispose();
    _own?.dispose();
    _run.dispose();
    _scene.dispose();
    super.dispose();
  }

  bool _refresh = false;
  (bool, bool) _zooms = (false, false);

  void _measure(Size space) {
    if (!_isLoaded) return _scene.put(null);
    if (space != _space || _refresh || _scene.view == null) {
      if (space != _space) _letFrameGo();
      _space = space;
      _refresh = false;
      _stop();
      _from = _to = null;
      _scene.put(_rest);
    }
    // The buttons round the image were built before its size was known.
    if ((_canZoomIn, _canZoomOut) != _zooms) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  RawImageCropDetails _details() {
    final can = _isEnabled, hasSpace = can && !_space.isEmpty;
    _zooms = hasSpace ? (_canZoomIn, _canZoomOut) : (false, false);
    final (zoomsIn, zoomsOut) = _zooms;
    return RawImageCropDetails(
      crop: _isLoaded ? _crop : null,
      frame: _scene.view?.frame ?? Rect.zero,
      handles: can ? _handles : const [],
      activeHandle: _grip ?? _focusedSide,
      shape: _shape,
      shapes: widget.shapes,
      angle: _shownAngle,
      isMoving: _isMoving,
      isTurning: _isTurning,
      isFocused: _isFocused,
      turnLeft: can ? () => _turnBy(-1) : null,
      turnRight: can ? () => _turnBy(1) : null,
      mirror: can ? _mirror : null,
      zoomIn: zoomsIn ? () => _zoomBy(_stepZoom) : null,
      zoomOut: zoomsOut ? () => _zoomBy(1 / _stepZoom) : null,
      reset: can && !_isStart ? _reset : null,
      onAngleChanged: can ? _turnTo : null,
      onShapeChanged: can ? _choose : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = LayoutBuilder(
      builder: (context, constraints) {
        _measure(constraints.biggest);
        return _buildImage(context);
      },
    );
    return widget.layoutBuilder?.call(context, _details(), image) ?? image;
  }

  MouseCursor _cursor = SystemMouseCursors.grab;

  void _hovered(PointerHoverEvent event) {
    final cursor = switch (_handleAt(event.localPosition, event.kind)) {
      null => SystemMouseCursors.grab,
      Alignment(x: 0) => SystemMouseCursors.resizeUpDown,
      Alignment(y: 0) => SystemMouseCursors.resizeLeftRight,
      Alignment(:final x, :final y) when x == y =>
        SystemMouseCursors.resizeUpLeftDownRight,
      _ => SystemMouseCursors.resizeUpRightDownLeft,
    };
    if (cursor != _cursor) setState(() => _cursor = cursor);
  }

  Widget _buildImage(BuildContext context) {
    final info = _info;
    if (info == null) {
      return Center(
        child: _error != null
            ? widget.errorBuilder?.call(context, _retry) ??
                  Text(RawWidgetsLocalizations.of(context).imageErrorLabel)
            : _waits
            ? widget.loadingBuilder?.call(context, _progress)
            : null,
      );
    }
    final words = RawWidgetsLocalizations.of(context);
    final can = _isEnabled;
    final isDragged = _first != null && _grip == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          image: true,
          label: widget.semanticLabel ?? words.cropImageLabel,
          value: _edges,
          customSemanticsActions: {
            if (can) ...{
              if (_canZoomIn)
                CustomSemanticsAction(label: words.zoomInTooltip): () =>
                    _zoomBy(_stepZoom),
              if (_canZoomOut)
                CustomSemanticsAction(label: words.zoomOutTooltip): () =>
                    _zoomBy(1 / _stepZoom),
              CustomSemanticsAction(label: words.turnLeftTooltip): () =>
                  _turnBy(-1),
              CustomSemanticsAction(label: words.turnRightTooltip): () =>
                  _turnBy(1),
            },
          },
          child: RawArrowKeyControl(
            child: Focus(
              focusNode: _node,
              autofocus: widget.autofocus,
              canRequestFocus: can,
              onFocusChange: _focus.onFocusChange,
              onKeyEvent: _onKey,
              child: MouseRegion(
                cursor: !can
                    ? MouseCursor.defer
                    : isDragged
                    ? SystemMouseCursors.grabbing
                    : _cursor,
                onHover: _hovered,
                child: _buildGestures(
                  CustomPaint(
                    size: Size.infinite,
                    painter: _ImagePainter(info.image, _size, _scene),
                  ),
                ),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: ListenableBuilder(
            listenable: _scene,
            builder: (context, _) => widget.frameBuilder(context, _details()),
          ),
        ),
        if (can && _shape.aspectRatio == null)
          for (final side in _sides) _buildSide(side)
        else if (can)
          ..._buildSliders(words),
      ],
    );
  }

  Widget _buildGestures(Widget child) => Listener(
    onPointerDown: _pressed,
    onPointerSignal: _signal,
    onPointerCancel: _finger.onCancel,
    child: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        if (_isEnabled) ...{
          DoubleTapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
                () => DoubleTapGestureRecognizer(debugOwner: this),
                (tap) => tap
                  ..onDoubleTapDown = ((details) =>
                      _tapped = details.localPosition)
                  ..onDoubleTap = _doubleTap,
              ),
          _CropRecognizer:
              GestureRecognizerFactoryWithHandlers<_CropRecognizer>(
                () => _CropRecognizer(
                  debugOwner: this,
                  leaves: (at) => swipesBack(context, at),
                  onGone: _letGo,
                ),
                (scale) => scale
                  ..gestureSettings = const DeviceGestureSettings(
                    touchSlop: kTouchSlop / 2,
                  )
                  ..onStart = _dragStarts
                  ..onUpdate = _dragMoves
                  ..onEnd = _dragEnds,
              ),
        },
      },
      child: child,
    ),
  );

  // A side of a free shape: with the keyboard and a screen reader it moves by
  // itself.
  Widget _buildSide(Alignment side) {
    final isAcross = side.x != 0;
    final way = isAcross ? const Offset(5, 0) : const Offset(0, 5);
    return _buildSlider(
      side,
      label: _sideLabel(side),
      share: _sideShare(side),
      onIncrease: () => _moveSide(side, way, isLarge: false),
      onDecrease: () => _moveSide(side, -way, isLarge: false),
      child: RawArrowKeyControl(
        axis: isAcross ? Axis.horizontal : Axis.vertical,
        child: Focus(
          onFocusChange: (has) => setState(() {
            if (has) _focusedSide = side;
            if (!has && _focusedSide == side) _focusedSide = null;
          }),
          onKeyEvent: (node, event) {
            final direction = _directionOf(event.logicalKey);
            if (event is KeyUpEvent ||
                isShortcutHeld ||
                direction == null ||
                isAcross != (direction.dx != 0)) {
              return KeyEventResult.ignored;
            }
            _moveSide(
              side,
              direction,
              isLarge: HardwareKeyboard.instance.isShiftPressed,
            );
            return KeyEventResult.handled;
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  // A slider for a screen reader, in a strip along [side] of the frame.
  Widget _buildSlider(
    Alignment side, {
    required String label,
    required double share,
    required VoidCallback? onIncrease,
    required VoidCallback? onDecrease,
    Widget child = const SizedBox.expand(),
  }) {
    final words = RawWidgetsLocalizations.of(context);
    String percent(double share) => words.formatPercent(math.max(0, share));
    return ListenableBuilder(
      key: ValueKey(side),
      listenable: _scene,
      builder: (context, child) {
        final frame = _scene.view?.frame ?? Rect.zero;
        final width = math.max(0.0, frame.width - _leastSide),
            height = math.max(0.0, frame.height - _leastSide);
        return Positioned.fromRect(
          rect: Rect.fromCenter(
            center: side.withinRect(frame),
            width: side.x == 0 ? width : _leastSide,
            height: side.y == 0 ? height : _leastSide,
          ),
          child: child!,
        );
      },
      child: Semantics(
        container: true,
        slider: true,
        label: label,
        value: percent(share),
        increasedValue: onIncrease == null ? null : percent(share + .05),
        decreasedValue: onDecrease == null ? null : percent(share - .05),
        onIncrease: onIncrease,
        onDecrease: onDecrease,
        child: child,
      ),
    );
  }

  // The sides of a ratio don't move by themselves: the place of the area, and how
  // large the image is.
  List<Widget> _buildSliders(RawWidgetsLocalizations words) {
    final share = _share, zoom = _room.growth(_part);
    VoidCallback? pans(bool can, double x, double y) => can
        ? () => _panBy(_step(Offset(x, y), isLarge: false), animates: true)
        : null;
    return [
      if (share.width < 1)
        _buildSlider(
          Alignment.bottomCenter,
          label: words.horizontalPositionLabel,
          share: share.left,
          onIncrease: pans(share.right < 1, 5, 0),
          onDecrease: pans(share.left > 0, -5, 0),
        ),
      if (share.height < 1)
        _buildSlider(
          Alignment.centerRight,
          label: words.verticalPositionLabel,
          share: share.top,
          onIncrease: pans(share.bottom < 1, 0, 5),
          onDecrease: pans(share.top > 0, 0, -5),
        ),
      _buildSlider(
        Alignment.center,
        label: words.zoomLabel,
        share: zoom,
        onIncrease: _canZoomIn ? () => _zoomBy(_stepZoom) : null,
        onDecrease: _canZoomOut ? () => _zoomBy(1 / _stepZoom) : null,
      ),
    ];
  }
}

// A drag and a zoom that leave the edge of the page to the finger that swipes it
// back.
class _CropRecognizer extends ScaleGestureRecognizer {
  _CropRecognizer({
    super.debugOwner,
    required this.leaves,
    required this.onGone,
  });

  final bool Function(Offset at) leaves;

  // Called without the last finger. There is no [onEnd] for the second of two
  // when it doesn't move by itself.
  final VoidCallback onGone;

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    onGone();
  }

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) &&
      (event.kind != PointerDeviceKind.touch ||
          pointerCount > 0 ||
          !leaves(event.position));
}

class _ImagePainter extends CustomPainter {
  _ImagePainter(this.image, this.size, this.scene) : super(repaint: scene);

  final ui.Image image;
  final Size size;
  final _Scene scene;

  @override
  void paint(Canvas canvas, Size space) {
    final view = scene.view;
    if (view == null) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & space);
    view.applyTo(canvas);
    canvas
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }

  @override
  bool? hitTest(Offset position) => true;

  @override
  bool shouldRepaint(_ImagePainter old) =>
      old.image != image || old.size != size || old.scene != scene;
}
