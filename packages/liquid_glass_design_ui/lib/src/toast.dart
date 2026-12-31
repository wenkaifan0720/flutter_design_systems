import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'change.dart';
import 'glass.dart';
import 'group.dart';
import 'hover.dart' show hoverShown;
import 'laws.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'unfold.dart';

/// Marks what a toast can come out of: put it round the button that causes the toast, and name it in [GlassToaster.show].
///
/// While the toast's glass flows out of it, and back into it after the toast's action (Undo), its [child] lies over the page, joined to that
/// glass, as a menu's button is to its menu; its place keeps its size meanwhile.
///
/// ```dart
/// GlassToastAnchor(
///   tag: 'archive',
///   child: GlassButton(
///     onPressed: () => GlassToaster.show(context, RawToast(message: 'Archived', actionLabel: 'Undo', onAction: unarchive), from: 'archive'),
///     child: const Text('Archive'),
///   ),
/// )
/// ```
class GlassToastAnchor extends StatefulWidget {
  /// Marks [child] as [tag].
  const GlassToastAnchor({super.key, required this.tag, required this.child});

  /// What [GlassToaster.show] names it by.
  final Object tag;

  /// Usually a [GlassButton].
  final Widget child;

  @override
  State<GlassToastAnchor> createState() => _AnchorState();
}

class _AnchorState extends State<GlassToastAnchor> {
  final _key = GlobalKey(debugLabel: 'GlassToastAnchor');
  GlassToasterState? _toaster;
  Size? _away;

  void _join() {
    final toaster = context.findAncestorStateOfType<GlassToasterState>();
    if (toaster != _toaster) _leaveToaster();
    _toaster = toaster;
    toaster?._anchors[widget.tag] = this;
  }

  void _leaveToaster() {
    final toaster = _toaster;
    if (toaster == null) return;
    toaster._lost(this);
    _toaster = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _join();
  }

  @override
  void didUpdateWidget(GlassToastAnchor old) {
    super.didUpdateWidget(old);
    if (old.tag != widget.tag) {
      _toaster?._anchors.remove(old.tag);
      _toaster?._anchors[widget.tag] = this;
    }
  }

  @override
  void dispose() {
    _leaveToaster();
    super.dispose();
  }

  // Where it lies on the screen, when it is laid out.
  Rect? get _rect {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // Its child, as the stage shows it: with the styles and direction it has here.
  late Widget Function(Widget child) _dressed;

  void _go() {
    final box = context.findRenderObject()! as RenderBox,
        way = Directionality.of(context);
    final themes = InheritedTheme.capture(from: context, to: _toaster!.context);
    _dressed = (child) =>
        Directionality(textDirection: way, child: themes.wrap(child));
    setState(() => _away = box.size);
  }

  void _home() {
    if (mounted) setState(() => _away = null);
  }

  Widget get _flying => KeyedSubtree(key: _key, child: widget.child);

  @override
  Widget build(BuildContext context) => switch (_away) {
    final size? => SizedBox.fromSize(size: size),
    null => _flying,
  };
}

// A toast that came out of an anchor: how its glass moves, and where it is.
class _Flight {
  _Flight(this.toast, this.icon, this.anchor, this.motion, this.touch);

  final RawToast toast;
  final Widget? icon;
  _AnchorState? anchor;
  final UnfoldMotion motion;
  final GlassMotion touch;
  Rect from = Rect.zero, to = Rect.zero;
  bool back = false, landed = false;
  // When it set off, out and back: stamped in the first frame after.
  Duration? start, turned;

  // Seconds since it set off, out or back.
  double get _t {
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    final from = back ? turned ??= now : start ??= now;
    return (now - from).inMicroseconds / 1e6;
  }

  static double _smooth(double x) {
    final z = x.clamp(0.0, 1.0);
    return z * z * (3 - 2 * z);
  }

  // How far the two pieces run into each other. The button stays whole and the toast rests near it, so they part on the way out, as glass
  // in a group does, before the toast's own glass takes over; on the way back they join again as it comes near.
  double get melt =>
      motion.melt * (back ? _smooth(_t / .12) : 1 - _smooth((_t - .12) / .3));

  // Whether its glass is on the stage rather than in the toast's own place.
  bool get flying => back || !landed;

  // Out: once what lies on it is plain again (after half a second) and it is within a fraction of a point of its place, the toast's own
  // glass takes over; what the springs still have to go can't be seen.
  bool get home {
    final now = SchedulerBinding.instance.currentFrameTimeStamp,
        from = start ??= now,
        r = motion.rect;
    if (melt > .05) return false;
    bool near(double a, double b) => (a - b).abs() < .3;
    return !motion.moving ||
        now - from > const Duration(milliseconds: 550) &&
            motion.there &&
            near(r.left, to.left) &&
            near(r.top, to.top) &&
            near(r.right, to.right) &&
            near(r.bottom, to.bottom);
  }

  void dispose() {
    motion.dispose();
    touch.dispose();
  }
}

class _From {
  const _From(this.tag, this.icon, this.data);

  final Object? tag;
  final Widget? icon;
  final Object? data;
}

/// Shows toasts: plain pieces of regular glass (as menus, popovers and sheets are, even where the page uses clear glass, so that their
/// words can be read) at the bottom of the page (or the top), one at a time, with words and, when they have one, an action (Undo).
///
/// A toast named after a [GlassToastAnchor] comes out of it, as a menu comes out of its button, and goes back into it when its action runs;
/// otherwise it fades in and out. Each stays its [RawToast.duration], longer while a pointer is on it or the keyboard is in it; F6 takes the
/// keyboard to it, Escape or a swipe down sends it away, and a screen reader hears it as it comes.
///
/// A toast is as wide as its words need, up to 440 points and with a Mac's sizes 340, and stands in the middle of the page: beside the
/// sidebar of a [GlassSplitView] and the column of a [GlassInspector], not of the window.
///
/// Put it inside the [GlassScope], round what the toasts float over:
///
/// ```dart
/// GlassScope(
///   child: GlassToaster(child: page),
/// )
/// // Then, in the archive button's onPressed:
/// GlassToaster.show(context, RawToast(message: 'Archived', actionLabel: 'Undo', onAction: unarchive), from: 'archive');
/// ```
class GlassToaster extends StatefulWidget {
  /// Shows toasts over [child].
  const GlassToaster({
    super.key,
    required this.child,
    this.brightness,
    this.alignment = Alignment.bottomCenter,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 24),
  });

  /// What the toasts float over.
  final Widget child;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// Where the toasts lie: at the bottom, or under a bar at the top, where a swipe up sends them away.
  final Alignment alignment;

  /// Room between the toasts and the sides of [child], inside the safe area and over the keyboard.
  final EdgeInsetsGeometry padding;

  /// Shows [toast] from the nearest [GlassToaster]; it comes out of the [GlassToastAnchor] tagged [from] when there is one on the screen.
  /// [icon] lies before its words.
  static RawToastController show(
    BuildContext context,
    RawToast toast, {
    Object? from,
    Widget? icon,
  }) {
    final toaster = context.findAncestorStateOfType<GlassToasterState>();
    assert(
      toaster != null,
      'GlassToaster.show needs a GlassToaster above the context it is given.',
    );
    return toaster!.show(toast, from: from, icon: icon);
  }

  @override
  State<GlassToaster> createState() => GlassToasterState();
}

/// Where toasts are shown; see [GlassToaster.show].
class GlassToasterState extends State<GlassToaster>
    with TickerProviderStateMixin {
  final _raw = GlobalKey<RawToasterState>(), _stage = GlobalKey();
  final _anchors = <Object, _AnchorState>{};
  final _flights = <Object, _Flight>{};
  final _dying = <_Flight>{};
  final _changed = ValueNotifier(0);
  // One key for each toast: its piece keeps its state while the toaster wraps it differently as it leaves.
  final _keys = Expando<GlobalKey>();

  /// Shows [toast]; see [GlassToaster.show].
  RawToastController show(RawToast toast, {Object? from, Widget? icon}) =>
      _raw.currentState!.show(
        RawToast(
          message: toast.message,
          title: toast.title,
          actionLabel: toast.actionLabel,
          onAction: toast.onAction,
          duration: toast.duration,
          id: toast.id,
          titleWidget: toast.titleWidget,
          messageWidget: toast.messageWidget,
          actionWidget: toast.actionWidget,
          data: _From(from, icon, toast.data),
        ),
      );

  Offset _local(Offset global) =>
      (_stage.currentContext!.findRenderObject()! as RenderBox).globalToLocal(
        global,
      );
  Rect _onStage(Rect global) => _local(global.topLeft) & global.size;

  // A toast has its place: if it names an anchor that is on the screen, its glass comes out of it.
  void _launch(Object id, RawToast toast, Rect place) {
    final from = toast.data as _From,
        anchor = from.tag == null ? null : _anchors[from.tag];
    final at = anchor?._rect;
    if (anchor == null ||
        at == null ||
        _stage.currentContext == null ||
        Moves.of(context) != Moves.all ||
        _flights.values.any((f) => f.anchor == anchor)) {
      return;
    }
    final motion = UnfoldMotion(this),
        flight =
            _Flight(
                toast,
                from.icon,
                anchor,
                motion,
                GlassMotion(this, OpenTouchLaws.new),
              )
              ..from = _onStage(at)
              ..to = _onStage(place);
    _flights[id] = flight;
    motion
      ..addListener(() => _moved(id))
      ..unfold(flight.from, Moves.all)
      ..place(flight.to);
    anchor._go();
    _changed.value++;
  }

  // Its action ran: its glass goes back into the anchor it came out of, when that is still on the screen.
  bool _fold(Object id, Rect place) {
    final flight = _flights[id], at = flight?.anchor?._rect;
    if (flight == null || at == null || Moves.of(context) != Moves.all) {
      return false;
    }
    flight
      ..back = true
      ..turned = null
      ..from = _onStage(at)
      ..to = _onStage(place);
    flight.motion
      ..place(flight.to)
      ..fold(Moves.all);
    flight.anchor!._go();
    _changed.value++;
    return true;
  }

  void _moved(Object id) {
    final flight = _flights[id];
    if (flight == null) return;
    // Out: it has come to rest in the toast's place, which shows it from now on. Back: nothing of it is left.
    if (!flight.back && !flight.landed && flight.home) {
      flight.landed = true;
      flight.anchor?._home();
      _changed.value++;
    } else if (flight.back && flight.motion.gone) {
      _end(id);
    } else {
      _changed.value++;
    }
  }

  void _end(Object id) {
    final flight = _flights.remove(id);
    if (flight == null) return;
    flight.anchor?._home();
    // Not in the middle of its own notice.
    _dying.add(flight);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_dying.remove(flight)) flight.dispose();
    });
    _changed.value++;
  }

  // The toast has left without its action: what is left of its flight goes with it.
  void _left(Object id) {
    final flight = _flights[id];
    if (flight != null && !flight.back) _end(id);
  }

  void _lost(_AnchorState anchor) {
    if (_anchors[anchor.widget.tag] == anchor) {
      _anchors.remove(anchor.widget.tag);
    }
    for (final MapEntry<Object, _Flight>(:key, :value) in [
      ..._flights.entries,
    ]) {
      if (value.anchor != anchor) continue;
      value.anchor = null;
      // The anchor is leaving the tree: what is left of the flight goes after this frame.
      if (value.flying) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => mounted ? _end(key) : null,
        );
      }
    }
  }

  @override
  void dispose() {
    for (final flight in [..._flights.values, ..._dying]) {
      flight.dispose();
    }
    _flights.clear();
    _dying.clear();
    _changed.dispose();
    super.dispose();
  }

  Widget _stageOf(BuildContext context) {
    final look = lookOf(context, GlassKind.regular, widget.brightness),
        dpr = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: Stack(
        key: _stage,
        fit: StackFit.expand,
        children: [
          for (final flight in _flights.values)
            if (flight.flying)
              Positioned.fill(
                child: GlassGroup.melting(
                  melt: flight.melt,
                  child: Stack(
                    children: [
                      if (flight.anchor case final anchor?
                          when anchor._away != null)
                        Positioned.fromRect(
                          rect: flight.from,
                          child: anchor._dressed(anchor._flying),
                        ),
                      if (flight.motion.there)
                        Positioned.fromRect(
                          rect: flight.motion.rect,
                          child: _drop(context, flight, look, dpr),
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _drop(
    BuildContext context,
    _Flight flight,
    GlassLook look,
    double dpr,
  ) {
    final motion = flight.motion,
        radius = motion.radius(flight.to.shortestSide / 2),
        size = flight.to.size;
    return GlassPane(
      look: look,
      shape: GlassShape.rounded(radius),
      dpr: dpr,
      motion: flight.touch,
      drop: motion.moving ? motion.drop(dark: look.dark) : null,
      share: motion.share,
      child: UnfoldWords(
        motion: motion,
        look: motion.words,
        dpr: dpr,
        radius: radius,
        child: OverflowBox(
          minWidth: size.width,
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
          child: ExcludeSemantics(
            child: ExcludeFocus(
              child: _Inside(
                toast: flight.toast,
                icon: flight.icon,
                brightness: widget.brightness,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Over the keyboard too, which covers the foot of the page.
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(
          bottom: math.max(media.padding.bottom, media.viewInsets.bottom),
        ),
      ),
      child: _raws(MediaQuery(data: media, child: widget.child)),
    );
  }

  Widget _raws(Widget page) => RawToaster(
    key: _raw,
    maxVisible: 1,
    padding: widget.padding,
    constraints: BoxConstraints(
      maxWidth: GlassSizes.isDesktopOf(context) ? 340 : 440,
    ),
    alignment: widget.alignment,
    swipeDirection: widget.alignment.y < 0
        ? DismissDirection.up
        : DismissDirection.down,
    // Each as wide as it is.
    stackBuilder: (context, toasts) =>
        Column(mainAxisSize: MainAxisSize.min, children: toasts),
    toastBuilder: (context, details) => _Piece(
      key: _keys[details.toast] ??= GlobalKey(),
      toaster: this,
      details: details,
    ),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        page,
        Positioned.fill(
          child: ValueListenableBuilder(
            valueListenable: _changed,
            builder: (context, _, _) => _stageOf(context),
          ),
        ),
      ],
    ),
  );
}

// One toast in its own place: a plain piece of glass, hidden while its glass is on the stage.
class _Piece extends StatefulWidget {
  const _Piece({super.key, required this.toaster, required this.details});

  final GlassToasterState toaster;
  final RawToastDetails details;

  @override
  State<_Piece> createState() => _PieceState();
}

class _PieceState extends State<_Piece> {
  final _place = GlobalKey();
  late final Object _id = widget.details.toast.id ?? Object();
  bool _shown = false;

  GlassToasterState get _toaster => widget.toaster;

  Rect? get _rect {
    final box = _place.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void initState() {
    super.initState();
    // Once it has a place: out of its anchor, or a fade.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final at = _rect;
      if (at != null) _toaster._launch(_id, widget.details.toast, at);
      setState(() => _shown = true);
    });
  }

  @override
  void didUpdateWidget(_Piece old) {
    super.didUpdateWidget(old);
    if (!widget.details.exiting || old.details.exiting) return;
    // Told to go while it still comes out of its anchor, it goes back into it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = mounted ? _rect : null, flight = _toaster._flights[_id];
      if (at != null && flight != null && flight.flying && !flight.back) {
        _toaster._fold(_id, at);
      }
    });
  }

  @override
  void dispose() {
    // Gone from the toaster for good (its key keeps it while the toaster only wraps it anew): its flight, unless on its way back, goes too.
    final toaster = _toaster, id = _id;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => toaster.mounted ? toaster._left(id) : null,
    );
    super.dispose();
  }

  void _act() {
    final at = _rect;
    if (at != null) _toaster._fold(_id, at);
    widget.details.runAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.details, from = d.toast.data as _From;
    // The toast's own node, which F6 takes the keyboard to: its ring shows while it holds the focus itself, not while its action does.
    final node = Focus.maybeOf(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_toaster._changed, ?node]),
      builder: (context, _) {
        final flight = _toaster._flights[_id],
            away = flight != null && flight.flying;
        // Hidden, it keeps its place and what a screen reader hears, but takes no finger.
        return Visibility(
          visible: !away,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          maintainSemantics: true,
          child: Ring(
            shown: d.focused && (node?.hasPrimaryFocus ?? false),
            child: Glass(
              key: _place,
              brightness: _toaster.widget.brightness,
              // Told to go, one that came out of its anchor fades as any other does.
              shown: !d.exiting && (flight != null || _shown),
              child: _Inside(
                toast: d.toast,
                icon: from.icon,
                brightness: _toaster.widget.brightness,
                act: d.runAction == null || d.exiting ? null : _act,
              ),
            ),
          ),
        );
      },
    );
  }
}

// What lies on a toast: its icon, its words and its action.
class _Inside extends StatelessWidget {
  const _Inside({required this.toast, this.icon, this.brightness, this.act});

  final RawToast toast;
  final Widget? icon;
  final Brightness? brightness;
  final VoidCallback? act;

  @override
  Widget build(BuildContext context) {
    final dark =
            (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark,
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final title =
            toast.titleWidget ??
            (toast.title == null ? null : Text(toast.title!)),
        action = toast.hasAction
            ? toast.actionWidget ?? Text(toast.actionLabel!)
            : null;
    // On a Mac as high as a bar's glass, words of 13: ours.
    final desk = GlassSizes.isDesktopOf(context), side = desk ? 14.0 : 22.0;
    final size = desk ? 13.0 : 15.0,
        line =
            MediaQuery.textScalerOf(context).scale(size) *
            (desk ? 16 / 13 : 1.25);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: desk ? 36 : 52),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: icon == null ? side : side - 4,
          end: action == null ? side : (desk ? 4 : 6),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: size,
            height: desk ? macLineHeight : 1.25,
            leadingDistribution: TextLeadingDistribution.even,
            color: ink,
            decoration: TextDecoration.none,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: desk ? 16 : 20,
              color: ink,
              applyTextScaling: true,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final icon?)
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: desk ? 8 : 10),
                    child: icon,
                  ),
                // No wider than its words, up to the most a toast may be; the action right after them.
                Flexible(
                  child: _WordsAndAction(
                    // Half a line more than one.
                    tall: 16 + 1.5 * line,
                    children: [
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (title != null)
                                DefaultTextStyle.merge(
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  child: title,
                                ),
                              toast.messageWidget ?? Text(toast.message),
                            ],
                          ),
                        ),
                      ),
                      if (action != null)
                        _Action(
                          label: toast.actionLabel!,
                          dark: dark,
                          ink: ink,
                          act: act,
                          child: action,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A toast's words and its action: on one line where the words have one, whatever their script or size, and beside the middle of several.
class _WordsAndAction extends Row {
  const _WordsAndAction({required this.tall, required super.children})
    : super(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 10,
      );

  // Words higher than this have several lines.
  final double tall;

  @override
  _RenderWordsAndAction createRenderObject(BuildContext context) =>
      _RenderWordsAndAction(tall, getEffectiveTextDirection(context)!, spacing);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWordsAndAction renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.tall = tall;
  }
}

class _RenderWordsAndAction extends RenderFlex {
  _RenderWordsAndAction(this._tall, TextDirection way, double spacing)
    : super(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        textDirection: way,
        spacing: spacing,
      );

  double _tall;
  set tall(double value) {
    if (value == _tall) return;
    _tall = value;
    markNeedsLayout();
  }

  bool _several = false;

  @override
  CrossAxisAlignment get crossAxisAlignment =>
      _several ? CrossAxisAlignment.center : super.crossAxisAlignment;

  @override
  void performLayout() {
    _several = false;
    super.performLayout();
    if (firstChild!.size.height <= _tall) return;
    _several = true;
    super.performLayout();
  }

  // As it will be laid out, for whoever asks before.
  void _foresee(BoxConstraints constraints) {
    final words = firstChild!, action = lastChild!;
    final beside = identical(words, action)
        ? 0.0
        : spacing +
              action
                  .getDryLayout(
                    BoxConstraints(maxHeight: constraints.maxHeight),
                  )
                  .width;
    final height = words
        .getDryLayout(
          BoxConstraints(
            maxWidth: math.max(constraints.maxWidth - beside, 0),
            maxHeight: constraints.maxHeight,
          ),
        )
        .height;
    _several = height > _tall;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    _foresee(constraints);
    return super.computeDryLayout(constraints);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    _foresee(constraints);
    return super.computeDryBaseline(constraints, baseline);
  }
}

// The toast's action: semibold words in the words' ink, a keyboard stop with its ring.
class _Action extends StatefulWidget {
  const _Action({
    required this.label,
    required this.dark,
    required this.ink,
    required this.act,
    required this.child,
  });

  final String label;
  final bool dark;

  // The words' own ink: a tint on glass can't be read on every backdrop, so the action is told by its weight.
  final Color ink;
  final VoidCallback? act;
  final Widget child;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _ringed = false;
  late final _focus = RawFocusShown((shown) => setState(() => _ringed = shown));

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    child: RawButton(
      onPressed: widget.act,
      semanticLabel: widget.label,
      onStatesChanged: (states) =>
          _focus.onFocusChange(states.contains(WidgetState.focused)),
      builder: (context, states, _) => Ring(
        shown: _ringed,
        // Under a pointer a faint capsule lies behind the words, as behind a chip.
        child: AnimatedContainer(
          duration: Moves.of(context) == Moves.none
              ? Duration.zero
              : const Duration(milliseconds: 150),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color:
                (widget.dark
                        ? const Color(0xFFFFFFFF)
                        : const Color(0xFF000000))
                    .withValues(alpha: hoverShown(context, states) ? .07 : 0),
          ),
          padding: GlassSizes.isDesktopOf(context)
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: widget.ink.withValues(
                alpha: states.contains(WidgetState.pressed) ? .55 : 1,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}
