/// A viewer that shows images over the page, and the thumbnail that opens it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/announce.dart';
import 'internal/quiet_focus.dart';
import 'internal/route_spring.dart';
import 'internal/taken_pointer.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';

/// An image for a [RawImageViewerRoute], with its name and caption.
///
/// ```dart
/// const RawViewerImage(
///   NetworkImage('https://example.com/bison.jpg'),
///   title: 'Bison calf',
///   caption: 'Yellowstone',
/// )
/// ```
///
/// {@category Overlays & routes}
@immutable
class RawViewerImage {
  /// The image from [imageProvider].
  const RawViewerImage(
    ImageProvider this.imageProvider, {
    this.title,
    this.caption,
    this.semanticLabel,
    this.thumbnail,
  }) : builder = null,
       size = null;

  /// An image that [builder] draws at [size], such as a map.
  ///
  /// Use a method or a top-level function as the builder, not one written in
  /// `build`. The viewer finds the thumbnail of an image by comparing the
  /// builders.
  const RawViewerImage.builder(
    WidgetBuilder this.builder, {
    required Size this.size,
    this.title,
    this.caption,
    this.semanticLabel,
    this.thumbnail,
  }) : imageProvider = null;

  /// Loads the image; null with [RawViewerImage.builder].
  final ImageProvider? imageProvider;

  /// Draws the image; null when [imageProvider] loads it.
  final WidgetBuilder? builder;

  /// The size of what [builder] draws.
  final Size? size;

  /// The name; null for none.
  final String? title;

  /// A line about the image; null for none.
  final String? caption;

  /// The description for a screen reader; null uses the [title].
  final String? semanticLabel;

  /// A small copy, for the thumbnail and until the large image has loaded; null
  /// uses the image itself.
  final ImageProvider? thumbnail;

  @override
  bool operator ==(Object other) =>
      other is RawViewerImage &&
      other.imageProvider == imageProvider &&
      other.builder == builder &&
      other.size == size &&
      other.title == title &&
      other.caption == caption &&
      other.semanticLabel == semanticLabel &&
      other.thumbnail == thumbnail;

  @override
  int get hashCode => Object.hash(
    imageProvider,
    builder,
    size,
    title,
    caption,
    semanticLabel,
    thumbnail,
  );
}

/// Builds a [RawThumbnail] round its [picture], which fills the space it gets.
///
/// {@category Overlays & routes}
typedef RawThumbnailBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget picture,
);

/// A small image that opens the viewer when it is pressed.
///
/// The viewer opens from the thumbnail with an animation, and closes into the
/// thumbnail of the image shown last. It finds that one by [images] and
/// [index].
///
/// ```dart
/// RawThumbnail(
///   images: const [RawViewerImage(NetworkImage('https://example.com/a.jpg'))],
///   index: 0,
///   onPressed: () {},
///   builder: (context, states, picture) =>
///       SizedBox.square(dimension: 80, child: picture),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawThumbnail extends StatefulWidget {
  /// The thumbnail of the image [index] of [images].
  const RawThumbnail({
    super.key,
    required this.images,
    required this.index,
    required this.builder,
    required this.onPressed,
    this.child,
    this.borderRadius = BorderRadius.zero,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(index >= 0);

  /// All images of the viewer.
  final List<RawViewerImage> images;

  /// Which of the [images] this is.
  final int index;

  /// Builds the thumbnail.
  final RawThumbnailBuilder builder;

  /// Called when it is pressed, to open the viewer; null disables it.
  final VoidCallback? onPressed;

  /// Shown in place of the image; null shows the image, cropped to the space.
  final Widget? child;

  /// The corners of the thumbnail, for the animation to and from the viewer.
  final BorderRadius borderRadius;

  /// The name for a screen reader; null uses that of the image, or else its
  /// place among them.
  final String? semanticLabel;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<RawThumbnail> createState() => _RawThumbnailState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(IntProperty('images', images.length))
      ..add(ObjectFlagProperty<RawThumbnailBuilder>.has('builder', builder))
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<BorderRadius>(
          'borderRadius',
          borderRadius,
          defaultValue: BorderRadius.zero,
        ),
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

// The small pictures on the pages, for the viewer to open out of.
final Set<_RawThumbnailState> _thumbnails = {};

class _RawThumbnailState extends State<RawThumbnail> {
  FocusNode? _ownNode;
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'RawThumbnail'));

  // The viewer has the picture: its place is empty.
  bool _away = false;
  set away(bool value) {
    if (mounted && value != _away) setState(() => _away = value);
  }

  RawViewerImage get _image => widget.images[widget.index];

  @override
  void initState() {
    super.initState();
    _thumbnails.add(this);
  }

  @override
  void dispose() {
    _thumbnails.remove(this);
    _ownNode?.dispose();
    super.dispose();
  }

  // The one on the page that shows `images[index]`: of the same row where the
  // picture stands on the page twice.
  static _RawThumbnailState? of(List<RawViewerImage> images, int index) {
    _RawThumbnailState? found;
    for (final thumbnail in _thumbnails) {
      if (thumbnail.widget.index >= thumbnail.widget.images.length ||
          thumbnail._image != images[index]) {
        continue;
      }
      if (listEquals(thumbnail.widget.images, images)) return thumbnail;
      found ??= thumbnail;
    }
    return found;
  }

  /// Where it is on the screen; null when none of it shows.
  Rect? get rect {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    var shown = rect;
    RenderObject child = box;
    for (var parent = child.parent; parent != null; parent = child.parent) {
      if (!parent.paintsChild(child)) return null;
      if (parent.describeApproximatePaintClip(child) case final clip?) {
        shown = shown.intersect(
          MatrixUtils.transformRect(parent.getTransformTo(null), clip),
        );
        if (shown.width <= 0 || shown.height <= 0) return null;
      }
      child = parent;
    }
    return rect.isEmpty ? null : rect;
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final image = _image;
    return Visibility.maintain(
      visible: !_away,
      child: RawButton(
        focusNode: _node,
        autofocus: widget.autofocus,
        enabled: widget.onPressed != null,
        onPressed: widget.onPressed,
        semanticLabel:
            widget.semanticLabel ??
            image.semanticLabel ??
            image.title ??
            words.positionLabel(widget.index + 1, widget.images.length),
        excludeSemantics: true,
        builder: (context, states, _) => widget.builder(
          context,
          states,
          widget.child ?? _SmallPicture(image),
        ),
      ),
    );
  }
}

// Fills the room there is. In a row without a width, or a column without a
// height, it is as large there as its picture is for the other side.
class _Filling extends SingleChildRenderObjectWidget {
  const _Filling({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFilling();
}

class _RenderFilling extends RenderProxyBox {
  static BoxConstraints _filled(BoxConstraints room) => room.copyWith(
    minWidth: room.hasBoundedWidth ? room.maxWidth : null,
    minHeight: room.hasBoundedHeight ? room.maxHeight : null,
  );

  @override
  void performLayout() {
    child!.layout(_filled(constraints), parentUsesSize: true);
    size = child!.size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child!.getDryLayout(_filled(constraints));
}

// A picture small, cut to the box it is given.
class _SmallPicture extends StatelessWidget {
  const _SmallPicture(this.image);

  final RawViewerImage image;

  @override
  Widget build(BuildContext context) {
    final provider = image.thumbnail ?? image.imageProvider;
    if (provider == null) {
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox.fromSize(
            size: image.size,
            child: Builder(builder: image.builder!),
          ),
        ),
      );
    }
    return _Filling(
      child: Image(
        image: provider,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        // The place stays empty; the viewer says what is wrong.
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// What [RawImageViewerRoute.layoutBuilder] gets to draw the background and the
/// buttons.
///
/// {@category Overlays & routes}
@immutable
class RawImageViewerDetails {
  /// Made by the viewer.
  const RawImageViewerDetails({
    required this.images,
    required this.index,
    required this.presence,
    required this.showsControls,
    required this.hasMouse,
    required this.previous,
    required this.next,
    required this.zoomIn,
    required this.zoomOut,
    required this.goTo,
    required this.close,
  });

  /// The images.
  final List<RawViewerImage> images;

  /// The image shown, from 0.
  final int index;

  /// How far the viewer covers the page, from 0 to 1, for the opacity of the
  /// background.
  final Animation<double> presence;

  /// Whether to show the buttons; fade them out when this is false. The user
  /// hides and shows them with a tap.
  final bool showsControls;

  /// Whether there is a mouse. A mouse needs buttons for the image before and
  /// after, and a finger swipes.
  final bool hasMouse;

  /// Goes to the image before; null when there is none.
  final VoidCallback? previous;

  /// Goes to the image after; null when there is none.
  final VoidCallback? next;

  /// Zooms in; null when it can't be larger.
  final VoidCallback? zoomIn;

  /// Zooms out; null when the whole image shows.
  final VoidCallback? zoomOut;

  /// Goes to an image, such as from a row of thumbnails.
  final ValueChanged<int> goTo;

  /// Closes the viewer.
  final VoidCallback close;

  /// The image shown.
  RawViewerImage get image => images[index];

  /// The number of images.
  int get count => images.length;

  /// The thumbnail of the image [index], cropped to the space it gets.
  Widget thumbnail(int index) => _SmallPicture(images[index]);
}

/// Lays out a viewer: the background, the [pictures], which fill the screen,
/// and the buttons over them.
///
/// {@category Overlays & routes}
typedef RawImageViewerLayoutBuilder = Widget Function(
  BuildContext context,
  RawImageViewerDetails details,
  Widget pictures,
);

/// Builds what shows while an image loads. [progress] goes from 0 to 1, or is
/// null when it is unknown.
///
/// {@category Overlays & routes}
typedef RawImageLoadingBuilder = Widget Function(
  BuildContext context,
  double? progress,
);

/// Builds what shows when an image couldn't be loaded. [retry] loads it again.
///
/// {@category Overlays & routes}
typedef RawImageErrorBuilder = Widget Function(
  BuildContext context,
  VoidCallback retry,
);

// What a swipe, a pull, a double tap and a zoom button go by.
const double _turnsPast = .42, _turnsAt = 350, _closesAt = 600;
const double _doubleTapScale = 2.5, _stepScale = 1.6;
const Duration _loadingAfter = Duration(milliseconds: 300);

/// A viewer that shows images over the page, one at a time. Open it with
/// `Navigator.push`, which returns the index of the image shown last.
///
/// The user swipes to another image, zooms with two fingers, a double tap or
/// the mouse wheel, and closes it with a swipe up or down, or Escape. The arrow
/// keys work too.
///
/// [layoutBuilder] draws the background and the buttons, and [paddingOf] keeps
/// space for them round the image.
///
/// ```dart
/// RawImageViewerRoute(
///   images: const [RawViewerImage(NetworkImage('https://example.com/a.jpg'))],
///   layoutBuilder: (context, details, pictures) => Stack(
///     children: [
///       Positioned.fill(
///         child: FadeTransition(
///           opacity: details.presence,
///           child: const ColoredBox(color: Color(0xFF000000)),
///         ),
///       ),
///       pictures,
///       GestureDetector(onTap: details.close, child: const Text('Close')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawImageViewerRoute extends PopupRoute<int> {
  /// A viewer of [images] that starts at [initialIndex].
  RawImageViewerRoute({
    required this.images,
    this.initialIndex = 0,
    required this.layoutBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.paddingOf,
    this.onIndexChanged,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 330),
    this.closeMotion,
    this.turnMotion,
    this.zoomMotion,
    this.spacing = 26,
    this.doubleTapScale = _doubleTapScale,
    this.pullShrink = .45,
    this.closesPast = .14,
    super.settings,
  }) : assert(images.isNotEmpty),
       assert(initialIndex >= 0 && initialIndex < images.length),
       assert(spacing >= 0),
       assert(doubleTapScale == null || doubleTapScale > 1),
       assert(pullShrink >= 0 && pullShrink < 1),
       assert(closesPast > 0 && closesPast <= 1),
       _spring = RouteSpring(
         motion: motion,
         closeMotion: closeMotion,
         dampingRatio: 1,
         stiffness: 330,
       );

  /// The images.
  final List<RawViewerImage> images;

  /// The image shown first.
  final int initialIndex;

  /// Builds the background and the buttons.
  final RawImageViewerLayoutBuilder layoutBuilder;

  /// Builds what shows while an image loads; null for nothing.
  final RawImageLoadingBuilder? loadingBuilder;

  /// Builds what shows when an image couldn't be loaded; null shows
  /// [RawWidgetsLocalizations.imageErrorLabel].
  final RawImageErrorBuilder? errorBuilder;

  /// The space to keep free round a whole image, for the buttons; null for
  /// none.
  final EdgeInsets Function(BuildContext context, Size size)? paddingOf;

  /// Called when another image shows.
  final ValueChanged<int>? onIndexChanged;

  /// How the viewer opens, and how an image moves back when the user releases
  /// it.
  final RawMotion motion;

  /// How the viewer closes; null uses [motion].
  final RawMotion? closeMotion;

  /// How it goes from one image to the next; null uses [motion].
  final RawMotion? turnMotion;

  /// How an image zooms after a double tap or a button; null uses [motion].
  final RawMotion? zoomMotion;

  /// The space between two images.
  final double spacing;

  /// How much a double tap zooms in, compared with the whole image; null fills
  /// the screen.
  final double? doubleTapScale;

  /// How much smaller an image gets while the user drags it away to close the
  /// viewer, from 0 to 1.
  final double pullShrink;

  /// How far the user must drag an image to close the viewer, as a share of the
  /// height of the screen. A fast drag closes it sooner.
  final double closesPast;

  final RouteSpring _spring;
  final RouteFocusReturn _focus = RouteFocusReturn();
  late int _index = initialIndex;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  TraversalEdgeBehavior get traversalEdgeBehavior =>
      TraversalEdgeBehavior.closedLoop;

  /// Not the real time, which depends on [motion].
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  int? get currentResult => _index;

  @override
  void install() {
    _focus.capture();
    super.install();
    _spring.attach(controller!);
  }

  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  bool didPop(int? result) {
    final popped = super.didPop(result);
    final node = _RawThumbnailState.of(images, _index)?._node;
    if (node != null && node.context != null && node.canRequestFocus) {
      RawQuietFocus.restore(node);
    } else {
      _focus.giveBack();
    }
    return popped;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: _Viewer(route: this),
  );
}

// A picture as it loads: its frames, and what came instead of them.
class _Picture extends ChangeNotifier {
  _Picture(this.image);

  final RawViewerImage image;

  ImageStream? _large, _small;
  ImageStreamListener? _largeListener, _smallListener;
  ImageInfo? _largeInfo, _smallInfo;
  ImageConfiguration _configuration = ImageConfiguration.empty;
  Timer? _wait;

  Object? error;
  double? progress;

  /// Whether it has loaded for so long that this should show.
  bool waits = false;

  bool get isLoaded => _largeInfo != null || image.builder != null;

  ImageInfo? get info => _largeInfo ?? _smallInfo;

  /// The size of the image; null until it is known.
  Size? get size {
    if (image.size case final size?) return size;
    final info = this.info;
    if (info == null) return null;
    return Size(info.image.width / info.scale, info.image.height / info.scale);
  }

  void load(ImageConfiguration configuration) {
    if (image.imageProvider == null || _large != null) return;
    _configuration = configuration;
    final large = image.imageProvider!.resolve(configuration);
    _largeListener = ImageStreamListener(
      (info, _) {
        _largeInfo?.dispose();
        _largeInfo = info;
        _settled();
      },
      onChunk: (chunk) {
        final all = chunk.expectedTotalBytes;
        progress = all == null ? null : chunk.cumulativeBytesLoaded / all;
        if (waits) notifyListeners();
      },
      onError: (error, _) {
        this.error = error;
        _settled();
      },
    );
    _wait = Timer(_loadingAfter, () {
      waits = true;
      notifyListeners();
    });
    _large = large..addListener(_largeListener!);
    if (_largeInfo != null) return;
    if (image.thumbnail case final thumbnail?) {
      _smallListener = ImageStreamListener(
        (info, _) {
          _smallInfo?.dispose();
          _smallInfo = info;
          notifyListeners();
        },
        // The large one is what counts.
        onError: (_, _) {},
      );
      _small = thumbnail.resolve(configuration)..addListener(_smallListener!);
    }
  }

  void _settled() {
    _wait?.cancel();
    waits = false;
    notifyListeners();
  }

  Future<void> retry() async {
    error = null;
    progress = null;
    notifyListeners();
    _stop();
    await image.imageProvider!.evict(configuration: _configuration);
    if (!_disposed) load(_configuration);
  }

  void _stop() {
    _wait?.cancel();
    if (_largeListener case final listener?) _large?.removeListener(listener);
    if (_smallListener case final listener?) _small?.removeListener(listener);
    _large = _small = null;
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _stop();
    _largeInfo?.dispose();
    _smallInfo?.dispose();
    super.dispose();
  }
}

// The way between a small picture and the large one.
class _Flight {
  _Flight(this.thumbnail, this.rect, this.corners);

  final _RawThumbnailState thumbnail;
  final Rect rect;
  final BorderRadius corners;
}

enum _Drag { pinch, pan, turn, pull }

class _Viewer extends StatefulWidget {
  const _Viewer({required this.route});

  final RawImageViewerRoute route;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> with TickerProviderStateMixin {
  RawImageViewerRoute get _route => widget.route;
  List<RawViewerImage> get _images => _route.images;
  int get _index => _route._index;

  final FocusNode _node = FocusNode(debugLabel: 'RawImageViewer');
  final Map<int, _Picture> _pictures = {};

  // Which picture is in the middle; the one shown: its size against the whole
  // one, and how far its corner is from that one's.
  late final AnimationController _page = AnimationController.unbounded(
    vsync: this,
    value: _index.toDouble(),
  );
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _x = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _y = AnimationController.unbounded(
    vsync: this,
  );
  // How much of the page a pulled picture covers.
  late final AnimationController _cover = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _presence = _Product(_route.animation!, _cover);
  late final Listenable _moves = Listenable.merge([
    _page,
    _scale,
    _x,
    _y,
    _route.animation,
  ]);

  Size _screen = Size.zero;
  EdgeInsets _padding = EdgeInsets.zero;

  // The ones beside the picture shown load once it stands: they would hold its
  // opening up.
  bool _started = false, _stands = false;
  bool _closing = false;
  _Flight? _flight;
  _RawThumbnailState? _hidden;

  // A picture that stands at a place it does not have, as a jump goes past the
  // ones between.
  (int, int)? _standIn;

  // Tapped away, and gone for the moment.
  bool _quiet = false, _busy = true;
  bool _hasMouse = false;
  (bool, bool) _zooms = (true, false);

  bool get _isFull => RawMotionScope.of(context) == RawMotionMode.full;
  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    _route.animation!.addStatusListener(_routeChanged);
    _scale.addListener(_zoomed);
    final mouse = RendererBinding.instance.mouseTracker
      ..addListener(_mouseChanged);
    _hasMouse = mouse.mouseIsConnected;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hide(_flight?.thumbnail);
      setState(() => _busy = false);
      _say();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // With motion off the route has opened before it is first built.
    if (!_started) _stands = _route.animation!.isCompleted;
    _load();
    if (_started) return;
    _started = true;
    _flight = _flightNow();
  }

  @override
  void dispose() {
    _route.animation!.removeStatusListener(_routeChanged);
    RendererBinding.instance.mouseTracker.removeListener(_mouseChanged);
    final hidden = _hidden;
    if (hidden != null) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => hidden.away = false)
        ..ensureVisualUpdate();
    }
    _tapTimer?.cancel();
    _node.dispose();
    for (final controller in [_page, _scale, _x, _y, _cover]) {
      controller.dispose();
    }
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    super.dispose();
  }

  void _mouseChanged() {
    final has = RendererBinding.instance.mouseTracker.mouseIsConnected;
    // The tracker may say so while a frame is under way.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && has != _hasMouse) setState(() => _hasMouse = has);
      })
      ..ensureVisualUpdate();
  }

  void _routeChanged(AnimationStatus status) {
    switch (status) {
      case AnimationStatus.reverse:
        _closing = true;
        _stop();
        _flight = _flightNow();
        if (_flight == null) _hide(null);
        setState(() => _busy = true);
      case AnimationStatus.completed:
        _stand();
      case AnimationStatus.dismissed:
        _hide(null);
      case AnimationStatus.forward:
        break;
    }
  }

  // The picture has come out of its small one.
  void _stand() {
    setState(() {
      _flight = null;
      _stands = true;
    });
    _load();
  }

  // Leaves the place of [thumbnail] empty, and no other.
  void _hide(_RawThumbnailState? thumbnail) {
    if (identical(thumbnail, _hidden)) return;
    _hidden?.away = false;
    thumbnail?.away = true;
    _hidden = thumbnail;
  }

  // The way from or to the small picture; null: there is none to go to.
  _Flight? _flightNow() {
    if (_route._spring.reduced || _pictures[_index]?.size == null) return null;
    final thumbnail = _RawThumbnailState.of(_images, _index);
    final rect = thumbnail?.rect;
    final overlay = _route.navigator?.overlay?.context.findRenderObject();
    if (thumbnail == null || rect == null || overlay is! RenderBox) return null;
    return _Flight(
      thumbnail,
      rect.shift(-overlay.localToGlobal(Offset.zero)),
      thumbnail.widget.borderRadius,
    );
  }

  // Loads the picture shown and the ones beside it, and lets go of the others.
  void _load() {
    final beside = _stands ? 1 : 0;
    final configuration = createLocalImageConfiguration(context);
    final stays = {
      for (final i in {_index, _index + beside, _index - beside})
        if (i >= 0 && i < _images.length) i,
      if (_standIn case (_, final from)) from,
    };
    for (final i in stays) {
      (_pictures[i] ??= _Picture(_images[i])).load(configuration);
    }
    final gone = [
      for (final i in _pictures.keys)
        if (!stays.contains(i)) i,
    ];
    for (final i in gone) {
      final picture = _pictures.remove(i)!;
      // Its widgets still listen until the next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => picture.dispose());
    }
  }

  // Where picture [i] stands when it shows whole.
  Rect _whole(int i) {
    final size = _pictures[i]?.size;
    final room = _padding.deflateRect(Offset.zero & _screen);
    if (size == null || size.isEmpty || room.isEmpty) return room;
    final fitted = applyBoxFit(BoxFit.contain, size, room.size).destination;
    return Alignment.center.inscribe(fitted, room);
  }

  // Where the picture shown stands now.
  Rect get _now {
    final whole = _whole(_index);
    return whole.topLeft.translate(_x.value, _y.value) &
        whole.size * _scale.value;
  }

  double get _maxScale {
    final width = _pictures[_index]?.size?.width ?? 0;
    final most = math.max(3.0, width / math.max(1, _whole(_index).width) * 1.6);
    return _route.doubleTapScale == null ? math.max(most, _fillScale) : most;
  }

  // At which the picture shown leaves no room at any side.
  double get _fillScale {
    final whole = _whole(_index);
    if (whole.isEmpty) return 1;
    return math.max(_screen.width / whole.width, _screen.height / whole.height);
  }

  double get _tapScale {
    if (_route.doubleTapScale case final scale?) return scale;
    final fill = _fillScale;
    return fill < 1.2 ? _doubleTapScale : fill;
  }

  // The corner nearest to [corner] at which a picture [scale] large leaves no
  // room at a side it reaches past, and stands in the middle of the others.
  Offset _within(Offset corner, double scale) {
    if (scale <= 1.001) return Offset.zero;
    final whole = _whole(_index);
    double along(double at, double start, double extent, double screen) {
      final size = extent * scale;
      return size > screen
          ? at.clamp(screen - size - start, -start)
          : (screen - size) / 2 - start;
    }

    return Offset(
      along(corner.dx, whole.left, whole.width, _screen.width),
      along(corner.dy, whole.top, whole.height, _screen.height),
    );
  }

  // Movement.

  void _stop() {
    for (final controller in [_page, _scale, _x, _y, _cover]) {
      controller.stop();
    }
  }

  TickerFuture _run(
    AnimationController controller,
    double to, {
    double velocity = 0,
    SpringDescription? spring,
    RawMotion? motion,
  }) {
    if (!_isFull) {
      controller.value = to;
      return TickerFuture.complete();
    }
    return controller.animateWith(
      rawSpringSimulation(
        spring ?? RawMotionPolicy.of(context).springOf(motion ?? _route.motion),
        from: controller.value,
        to: to,
        velocity: velocity,
      ),
    );
  }

  void _settle({
    double scale = 1,
    Offset corner = Offset.zero,
    Offset velocity = Offset.zero,
    SpringDescription? spring,
  }) {
    _target = scale;
    _run(_scale, scale);
    _run(_x, corner.dx, velocity: velocity.dx, spring: spring);
    _run(_y, corner.dy, velocity: velocity.dy, spring: spring);
    _uncover();
  }

  // As [_settle], for a double tap, a button or a key: size and place run
  // alike, so the point it zooms to stays where it is.
  void _zoom([double scale = 1, Offset corner = Offset.zero]) {
    final motion = _route.zoomMotion ?? _route.motion;
    final out = scale < _scale.value;
    _target = scale;
    for (final (controller, to) in [
      (_scale, scale),
      (_x, corner.dx),
      (_y, corner.dy),
    ]) {
      if (_isFull && motion is RawTimedMotion) {
        controller.animateTo(
          to,
          duration: out
              ? motion.reverseDuration ?? motion.duration
              : motion.duration,
          curve: out
              ? (motion.reverseCurve ?? motion.curve).flipped
              : motion.curve,
        );
      } else {
        _run(controller, to, motion: motion);
      }
    }
    _uncover();
  }

  // The page goes behind the picture again.
  void _uncover() {
    if (_cover.value < 1) {
      if (_isFull) {
        _cover.animateTo(1, duration: const Duration(milliseconds: 180));
      } else {
        _cover.value = 1;
      }
    }
  }

  // Zooms to [scale], the point [at] of the screen staying where it is: at
  // once, as fingers let go, or as a double tap does.
  void _zoomTo(
    double scale,
    Offset at, {
    bool now = false,
    bool letGo = false,
  }) {
    final to = scale.clamp(1.0, _maxScale);
    final whole = _whole(_index);
    final by = to / _scale.value;
    final corner = _within(
      at -
          (at - whole.topLeft - Offset(_x.value, _y.value)) * by -
          whole.topLeft,
      to,
    );
    if (now) {
      _stop();
      _target = to;
      _scale.value = to;
      _x.value = corner.dx;
      _y.value = corner.dy;
    } else if (letGo) {
      _settle(scale: to, corner: corner);
    } else {
      _zoom(to, corner);
    }
  }

  void _zoomBy(double factor) =>
      _zoomTo(_target * factor, _screen.center(Offset.zero));

  // The size it is on its way to.
  double _target = 1;

  void _zoomed() {
    final now = _zoomsNow;
    if (now != _zooms) setState(() => _zooms = now);
  }

  (bool, bool) get _zoomsNow =>
      (_scale.value < _maxScale - .02, _scale.value > 1.01);

  void _goTo(int index, {double velocity = 0}) {
    final to = index.clamp(0, _images.length - 1);
    final from = _index;
    if (to != from) {
      if ((to - _page.value).abs() > 1.5) {
        // Past the ones between: the picture shown makes way beside the new.
        final beside = to > from ? to - 1 : to + 1;
        _standIn = (beside, from);
        _page.value = beside + (_page.value - from).clamp(-.5, .5);
      }
      _stopZoom();
      setState(() => _route._index = to);
      _load();
      if (_hidden != null) _hide(_RawThumbnailState.of(_images, to));
      _route.onIndexChanged?.call(to);
      _say();
    } else {
      _settle();
    }
    _run(
      _page,
      to.toDouble(),
      velocity: velocity,
      motion: _route.turnMotion,
    ).whenCompleteOrCancel(() {
      if (!mounted || _standIn == null || _page.isAnimating) return;
      setState(() => _standIn = null);
      _load();
    });
  }

  // The new picture shows whole at once, unseen: the one left was whole or
  // makes way.
  void _stopZoom() {
    _target = 1;
    _scale.value = 1;
    _x.value = 0;
    _y.value = 0;
    if (_cover.value < 1) _cover.value = 1;
  }

  void _step(int by) {
    final to = _index + by;
    if (to < 0 || to >= _images.length) {
      _run(
        _page,
        _index.toDouble(),
        velocity: by * 1.6,
        motion: _route.turnMotion,
      );
    } else {
      _goTo(to);
    }
  }

  void _say() {
    final image = _images[_index];
    final name = image.semanticLabel ?? image.title;
    final words = RawWidgetsLocalizations.of(context);
    rawAnnounce(
      context,
      [
        ?name,
        words.positionLabel(_index + 1, _images.length),
      ].join(words.listSeparator),
      ownRegion: true,
    );
  }

  Future<void> _close() async {
    if (_closing) return;
    final closes = await Navigator.of(context).maybePop(_index);
    // Somebody refused: the picture goes back to its place.
    if (mounted && (!closes || !_closing)) {
      setState(() => _busy = false);
      _settle();
    }
  }

  // Fingers, a mouse that drags, and a trackpad.

  _Drag? _drag;
  bool _ignores = false;
  Offset _from = Offset.zero;
  Rect _start = Rect.zero;
  double _startScale = 1, _startPage = 0;

  void _dragStarts(ScaleStartDetails details) {
    _tapTimer?.cancel();
    _drag = null;
    _ignores =
        _closing ||
        _flight != null && _route.animation!.value < .98 ||
        // On its way back from a pinch or a pull.
        details.pointerCount == 1 && _scale.isAnimating && _scale.value < .99;
    if (_ignores) return;
    if (!_stands) _stand();
    _stop();
    _from = details.localFocalPoint;
    _start = _now;
    _startScale = _scale.value;
    _startPage = _page.value;
    if (details.pointerCount > 1 &&
        details.kind != PointerDeviceKind.trackpad) {
      _drag = _Drag.pinch;
    }
  }

  void _dragMoves(ScaleUpdateDetails details) {
    if (_ignores || _closing) return;
    final at = details.localFocalPoint;
    final by = at - _from;
    if (_drag == null) {
      if ((details.scale - 1).abs() > .02) {
        _drag = _Drag.pinch;
      } else if (by == Offset.zero) {
        return;
      } else if (_startScale > 1.01) {
        _drag = _Drag.pan;
      } else {
        _drag = by.dx.abs() > by.dy.abs() ? _Drag.turn : _Drag.pull;
      }
      if (_drag == _Drag.pull) setState(() => _busy = true);
    }
    final whole = _whole(_index);
    switch (_drag!) {
      case _Drag.pinch:
        var scale = _startScale * details.scale;
        if (scale < 1) scale = 1 - (1 - scale) * .5;
        final most = _maxScale;
        if (scale > most) scale = most + (scale - most) * .3;
        final corner = at - (_from - _start.topLeft) * (scale / _startScale);
        _page.value = _index.toDouble();
        _scale.value = scale;
        _x.value = corner.dx - whole.left;
        _y.value = corner.dy - whole.top;
      case _Drag.pan:
        final corner = _start.topLeft + by - whole.topLeft;
        final held = _within(corner, _scale.value);
        _x.value = held.dx + (corner.dx - held.dx) * .35;
        _y.value = held.dy + (corner.dy - held.dy) * .35;
      case _Drag.turn:
        final last = _images.length - 1.0;
        var page =
            _startPage +
            (_isRtl ? by.dx : -by.dx) / (_screen.width + _route.spacing);
        if (page < 0) page *= .35;
        if (page > last) page = last + (page - last) * .35;
        _page.value = page;
      case _Drag.pull:
        final far = (by.dy.abs() / _screen.height).clamp(0.0, 1.0);
        final scale = 1 - far * _route.pullShrink;
        _scale.value = scale;
        _x.value = by.dx + (_from.dx - whole.left) * (1 - scale);
        _y.value = by.dy + (_from.dy - whole.top) * (1 - scale);
        _cover.value = 1 - far * 1.5;
    }
    _last = at;
  }

  Offset _last = Offset.zero;
  final TakenPointer _finger = TakenPointer();

  void _dragEnds(ScaleEndDetails details) {
    final drag = _drag;
    _drag = null;
    if (drag == null || _closing) return;
    // A call that takes the finger turns no page and closes nothing.
    final isTaken = _finger.isTaken;
    final velocity = isTaken ? Offset.zero : details.velocity.pixelsPerSecond;
    switch (drag) {
      case _Drag.pinch:
        final scale = _scale.value;
        if (scale <= 1) return _settle();
        // Back to the largest it gets, round the fingers.
        _zoomTo(scale, _last, letGo: true);
      case _Drag.pan:
        _settle(
          scale: _scale.value,
          corner: _within(
            Offset(_x.value, _y.value) + velocity * .17,
            _scale.value,
          ),
          velocity: velocity,
          spring: const SpringDescription(mass: 1, stiffness: 170, damping: 26),
        );
      case _Drag.turn:
        final by = _page.value - _index;
        final speed = _isRtl ? velocity.dx : -velocity.dx;
        final turns =
            !isTaken &&
            (by.abs() > _turnsPast || speed.abs() > _turnsAt && by * speed > 0);
        _goTo(
          turns ? _index + (by == 0 ? speed : by).sign.toInt() : _index,
          velocity: speed / (_screen.width + _route.spacing),
        );
      case _Drag.pull:
        // Under a route that came over it meanwhile it stays: that one is on
        // top.
        if (!isTaken &&
            _route.isCurrent &&
            ((_last.dy - _from.dy).abs() > _screen.height * _route.closesPast ||
                velocity.dy.abs() > _closesAt)) {
          unawaited(_close());
        } else {
          setState(() => _busy = false);
          _settle();
        }
    }
  }

  Timer? _tapTimer;
  Offset _tapped = Offset.zero;

  void _tap(TapUpDetails details) {
    if (_closing || _flight != null) return;
    final at = details.localPosition;
    final again = _tapTimer?.isActive ?? false;
    _tapTimer?.cancel();
    final mouse = details.kind == PointerDeviceKind.mouse;
    if (again && (at - _tapped).distance < 40) {
      final zooms = _scale.value <= 1.05;
      zooms ? _zoomTo(_tapScale, at) : _zoom();
      // The whole screen for what it zooms to.
      if (!mouse) setState(() => _quiet = zooms);
      return;
    }
    if (mouse && _scale.value <= 1.01 && !_now.contains(at)) {
      unawaited(_close());
      return;
    }
    _tapped = at;
    // A second tap may follow.
    _tapTimer = Timer(kDoubleTapTimeout, () {
      if (!mouse && mounted) setState(() => _quiet = !_quiet);
    });
  }

  // A wheel and, on the web, a trackpad.

  _Drag? _wheel;
  Duration _wheelAt = Duration.zero;
  double _wheelBy = 0;
  bool _wheelTurned = false;

  void _signal(PointerSignalEvent event) {
    if (_closing || _flight != null) return;
    if (event is PointerScaleEvent) {
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {
        _zoomTo(_scale.value * event.scale, event.localPosition, now: true);
      });
      return;
    }
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final by = event.scrollDelta;
      if (_wheel == null ||
          event.timeStamp - _wheelAt > const Duration(milliseconds: 170)) {
        final trackpad = event.kind == PointerDeviceKind.trackpad;
        _wheel = trackpad && _scale.value > 1.01
            ? _Drag.pan
            : by.dx.abs() > by.dy.abs()
            ? _Drag.turn
            : _Drag.pinch;
        _wheelBy = 0;
        _wheelTurned = false;
      }
      _wheelAt = event.timeStamp;
      switch (_wheel!) {
        case _Drag.pan:
          _stop();
          final corner = _within(Offset(_x.value, _y.value) - by, _scale.value);
          _x.value = corner.dx;
          _y.value = corner.dy;
        case _Drag.turn:
          _wheelBy += by.dx;
          // One turn to a sweep, however long it runs on.
          if (_wheelTurned || _wheelBy.abs() < 46) return;
          _wheelTurned = true;
          _step(_wheelBy.sign.toInt() * (_isRtl ? -1 : 1));
        case _Drag.pinch || _Drag.pull:
          _zoomTo(
            _scale.value * math.exp(-by.dy.clamp(-60, 60) * .0045),
            event.localPosition,
            now: true,
          );
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    // A button that has the focus takes Space for itself. Held on from the
    // small picture it closes nothing.
    if (key == LogicalKeyboardKey.space) {
      if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
      if (event is KeyDownEvent) unawaited(_close());
      return KeyEventResult.handled;
    }
    final on = _isRtl ? -1 : 1;
    final VoidCallback? act = switch (key) {
      LogicalKeyboardKey.arrowRight => () => _step(on),
      LogicalKeyboardKey.arrowLeft => () => _step(-on),
      LogicalKeyboardKey.home => () => _goTo(0),
      LogicalKeyboardKey.end => () => _goTo(_images.length - 1),
      LogicalKeyboardKey.add ||
      LogicalKeyboardKey.equal ||
      LogicalKeyboardKey.numpadAdd => () => _zoomBy(_stepScale),
      LogicalKeyboardKey.minus ||
      LogicalKeyboardKey.numpadSubtract => () => _zoomBy(1 / _stepScale),
      LogicalKeyboardKey.digit0 || LogicalKeyboardKey.numpad0 => _zoom,
      _ => switch (event.character) {
        '+' => () => _zoomBy(_stepScale),
        '-' => () => _zoomBy(1 / _stepScale),
        _ => null,
      },
    };
    if (act == null) return KeyEventResult.ignored;
    if (!_closing && _flight == null) act();
    return KeyEventResult.handled;
  }

  // Building.

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final last = _images.length - 1;
    final (zoomsIn, zoomsOut) = _zooms;
    return escapeCloses(
      context,
      Focus(
        focusNode: _node,
        autofocus: true,
        onKeyEvent: _onKey,
        includeSemantics: false,
        child: AnimatedBuilder(
          animation: route.animation!,
          builder: (context, child) => Opacity(
            opacity: _fades ? route.animation!.value.clamp(0, 1) : 1,
            child: child,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              _measure(context, constraints.biggest);
              return route.layoutBuilder(
                context,
                RawImageViewerDetails(
                  images: _images,
                  index: _index,
                  presence: _presence,
                  showsControls:
                      !_busy &&
                      (!_quiet || MediaQuery.accessibleNavigationOf(context)),
                  hasMouse: _hasMouse,
                  previous: _index > 0 ? () => _step(-1) : null,
                  next: _index < last ? () => _step(1) : null,
                  zoomIn: zoomsIn ? () => _zoomBy(_stepScale) : null,
                  zoomOut: zoomsOut ? () => _zoomBy(1 / _stepScale) : null,
                  goTo: _goTo,
                  close: _close,
                ),
                _buildPictures(context),
              );
            },
          ),
        ),
      ),
      onEscape: _close,
    );
  }

  // Whether the whole viewer fades in and out: there is no small picture to
  // open out of.
  bool get _fades => _flight == null;

  void _measure(BuildContext context, Size size) {
    final padding = _route.paddingOf?.call(context, size) ?? EdgeInsets.zero;
    final changed = size != _screen || padding != _padding;
    _screen = size;
    _padding = padding;
    if (changed && _scale.value != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_closing) _stopZoom();
      });
    }
  }

  Widget _buildPictures(BuildContext context) => Positioned.fill(
    child: Listener(
      onPointerSignal: _signal,
      onPointerCancel: _finger.onCancel,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(debugOwner: this),
                (tap) => tap.onTapUp = _tap,
              ),
          ScaleGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<ScaleGestureRecognizer>(
                () => ScaleGestureRecognizer(debugOwner: this),
                (scale) => scale
                  // As soon as a page turns: half of what a zoom waits for.
                  ..gestureSettings = const DeviceGestureSettings(
                    touchSlop: kTouchSlop / 2,
                  )
                  ..onStart = _dragStarts
                  ..onUpdate = _dragMoves
                  ..onEnd = _dragEnds,
              ),
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final i in _pictures.keys.toList()..sort())
              if (i != _standIn?.$2 || i == _index)
                KeyedSubtree(key: ValueKey(i), child: _slide(context, i, i)),
            if (_standIn case (final at, final i) when i != _index)
              KeyedSubtree(key: ValueKey(i), child: _slide(context, at, i)),
          ],
        ),
      ),
    ),
  );

  // Picture [i] at the place of the [at]th.
  Widget _slide(BuildContext context, int at, int i) {
    final picture = _pictures[i]!;
    final content = RepaintBoundary(
      child: _PictureView(picture: picture, route: _route),
    );
    final slide = AnimatedBuilder(
      animation: Listenable.merge([_moves, picture]),
      builder: (context, content) {
        final away = at - _page.value;
        if (i != _index && (away.abs() >= 1 || _standIn?.$1 == i)) {
          return const SizedBox.shrink();
        }
        final whole = _whole(i);
        final flight = _flight;
        var rect = whole;
        _CutOut? cut;
        if (i == _index) {
          rect = _now;
          if (flight != null) {
            final t = _route.animation!.value;
            // The picture as the small one cuts it.
            final least = math.max(
              flight.rect.width / math.max(1, whole.width),
              flight.rect.height / math.max(1, whole.height),
            );
            final cover = Rect.fromCenter(
              center: flight.rect.center,
              width: whole.width * least,
              height: whole.height * least,
            );
            rect = Rect.lerp(cover, rect, t)!;
            final scale = rect.width / math.max(1, whole.width);
            cut = _CutOut(
              insets: EdgeInsets.symmetric(
                horizontal: (cover.width - flight.rect.width) / 2 / least,
                vertical: (cover.height - flight.rect.height) / 2 / least,
              ),
              corners: flight.corners / scale,
              share: 1 - t.clamp(0, 1),
            );
          }
        }
        final aside =
            (_isRtl ? -away : away) * (_screen.width + _route.spacing);
        return Transform(
          transform: Matrix4.translationValues(rect.left + aside, rect.top, 0)
            ..scaleByDouble(
              rect.width / math.max(1, whole.width),
              rect.width / math.max(1, whole.width),
              1,
              1,
            ),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox.fromSize(
              size: whole.size,
              child: ClipRRect(
                clipper: cut,
                clipBehavior: cut == null ? Clip.none : Clip.antiAlias,
                child: content,
              ),
            ),
          ),
        );
      },
      child: content,
    );
    final image = _images[i];
    final words = RawWidgetsLocalizations.of(context);
    // The others are out of sight, or on their way there.
    return ExcludeSemantics(
      excluding: i != _index,
      child: Semantics(
        container: true,
        image: true,
        namesRoute: true,
        liveRegion: !(MediaQuery.maybeSupportsAnnounceOf(context) ?? false),
        label: image.semanticLabel ?? image.title,
        value: words.positionLabel(i + 1, _images.length),
        onDismiss: _close,
        onScrollLeft: _canStep(1) ? () => _step(_isRtl ? -1 : 1) : null,
        onScrollRight: _canStep(-1) ? () => _step(_isRtl ? 1 : -1) : null,
        customSemanticsActions: {
          if (i > 0)
            CustomSemanticsAction(label: words.previousImageTooltip): () =>
                _step(-1),
          if (i < _images.length - 1)
            CustomSemanticsAction(label: words.nextImageTooltip): () =>
                _step(1),
        },
        child: slide,
      ),
    );
  }

  bool _canStep(int by) {
    final to = _index + (_isRtl ? -by : by);
    return to >= 0 && to < _images.length;
  }
}

// What stands at a picture's place: the picture, or why it is not there.
class _PictureView extends StatelessWidget {
  const _PictureView({required this.picture, required this.route});

  final _Picture picture;
  final RawImageViewerRoute route;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: picture,
    builder: (context, _) {
      final image = picture.image;
      if (image.builder case final builder?) {
        return FittedBox(
          child: SizedBox.fromSize(
            size: image.size,
            child: Builder(builder: builder),
          ),
        );
      }
      final info = picture.info;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (info != null)
            RawImage(image: info.image, scale: info.scale, fit: BoxFit.fill),
          if (picture.error != null)
            Center(
              child:
                  route.errorBuilder?.call(context, picture.retry) ??
                  Text(RawWidgetsLocalizations.of(context).imageErrorLabel),
            )
          else if (picture.waits)
            Center(
              child: route.loadingBuilder?.call(context, picture.progress),
            ),
        ],
      );
    },
  );
}

// The part of a picture its small one shows, opening to all of it.
class _CutOut extends CustomClipper<RRect> {
  const _CutOut({
    required this.insets,
    required this.corners,
    required this.share,
  });

  final EdgeInsets insets;
  final BorderRadius corners;
  final double share;

  @override
  RRect getClip(Size size) => (corners * share).toRRect(
    (insets * share).deflateRect(Offset.zero & size),
  );

  @override
  bool shouldReclip(_CutOut oldClipper) =>
      oldClipper.share != share ||
      oldClipper.insets != insets ||
      oldClipper.corners != corners;
}

class _Product extends CompoundAnimation<double> {
  _Product(Animation<double> first, Animation<double> next)
    : super(first: first, next: next);

  @override
  double get value => (first.value * next.value).clamp(0, 1);
}
