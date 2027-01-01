import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawButtonRole,
        RawMotion,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger;

import 'change.dart' show GlassPanel;
import 'concentric.dart';
import 'glass.dart';
import 'ground.dart';
import 'hover.dart';
import 'laws.dart';
import 'over_all.dart';
import 'popover.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart' show GlassSizes;

/// A card that comes out of a link while a pointer rests on it, and points at it with its tail: the glass and the spring of a [GlassPopover].
///
/// On a desktop a faint wash lies under the link while the pointer is on it. The card follows after [openDelay]. The keyboard's ring on the link opens it
/// too, and so does a long press. It goes [closeDelay] after the pointer has left both the link and the card, at once when the keyboard leaves
/// the link, on Escape, and after a tap beside it. A tap, Enter or Space on the link runs [onPressed].
///
/// It takes neither the keyboard nor a screen reader away from the page: put what can be seen in it, and nothing that has to be done there.
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     text: 'Up on ',
///     children: [
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         // A span scales what is in it with the text already: the words in it don't scale again.
///         child: GlassHoverCard(content: (context) => const Text('1,598 m'), child: const Text('Hurricane Ridge', textScaler: TextScaler.noScaling)),
///       ),
///       const TextSpan(text: ' at dawn'),
///     ],
///   ),
/// )
/// ```
class GlassHoverCard extends StatefulWidget {
  /// Creates it.
  const GlassHoverCard({
    super.key,
    required this.content,
    required this.child,
    this.onPressed,
    this.openDelay = const Duration(milliseconds: 500),
    this.closeDelay = const Duration(milliseconds: 300),
    this.kind = GlassKind.regular,
    this.shape,
    this.brightness,
    this.margin = 7,
    this.feel = const GlassPopoverFeel(),
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// What lies on the card. It is as large as it wants to be, up to the room there is (the safe area less [margin]); past that it scrolls.
  final WidgetBuilder content;

  /// The link's words, semibold.
  final Widget child;

  /// What following the link does; nothing when null.
  final VoidCallback? onPressed;

  /// How long a pointer rests on the link before the card comes; then [feel]'s [GlassPopoverFeel.delay] passes before it moves.
  final Duration openDelay;

  /// How long after the pointer has left the link and the card the card goes; then [feel]'s [GlassPopoverFeel.closeDelay] passes before
  /// it moves.
  final Duration closeDelay;

  /// Regular or clear.
  final GlassKind kind;

  /// The outline of the glass without its tail; as a [GlassPopover]'s when null.
  final GlassShape? shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// How far the card stays away from the sides of the overlay and from what covers those, such as a notch.
  final double margin;

  /// How the card comes and goes.
  final GlassPopoverFeel feel;

  /// What a screen reader calls the card.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassHoverCard> createState() => _GlassHoverCardState();
}

class _GlassHoverCardState extends State<GlassHoverCard>
    with TickerProviderStateMixin, Hovers {
  // ui_core's popover holds the card's place, a tap beside it and what a screen reader hears; the glass moves by itself, and the card goes
  // once the glass has gone back.
  final _menu = MenuController();
  late final _motion = PopoverMotion(this)..addListener(_moved);
  final _tail = ValueNotifier<GlassTail?>(null);
  Offset _inset = Offset
      .zero; // where the safe area starts, which is where the glass is laid out
  Timer? _timer;
  bool _onLink = false, _onCard = false, _keys = false; // a pointer on the link or on the card, the keyboard's ring on the link
  bool _open = false; // whether the card is wanted
  bool _there = false; // whether the card is built
  bool _ring = false;

  // A pointer came to the link or the card, or the keyboard to the link: the card comes after a while, or stays.
  void _rest() {
    _timer?.cancel();
    if (!_open) _timer = Timer(widget.openDelay, () => _set(true));
  }

  // Something left: the card goes after a while once nothing holds it.
  void _leave() {
    _timer?.cancel();
    if (_open && !_onLink && !_onCard && !_keys) {
      _timer = Timer(widget.closeDelay, () => _set(false));
    }
  }

  void _set(bool open) {
    _timer?.cancel();
    if (!mounted || open == _open) return;
    setState(() => _open = open);
    if (open) {
      final safe = paddingOver(context) + insetsOver(context),
          more = RawPopoverPadding.of(context);
      _inset = Offset(safe.left + more.left, safe.top + more.top);
      if (_menu.isOpen) {
        // Back out while it went home.
        _there = true;
      } else {
        // An overlay may not open while widgets are built: it opens in the next frame, while the glass still waits to set off.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_open) return;
          _menu.open();
          setState(() => _there = true);
        });
      }
    }
    _motion
      ..feel = widget.feel
      ..go(open: open, moves: Moves.of(context));
  }

  void _moved() {
    if (!_motion.gone || !_there) return;
    setState(() => _there = false);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && !_open && _menu.isOpen ? _menu.close() : null,
    );
  }

  void _states(Set<WidgetState> states) {
    // A pointer resting on the link opens the card on an iPad too, as it shows a tooltip; only a desktop washes the link.
    final keys = states.contains(WidgetState.focused),
        over =
            states.contains(WidgetState.hovered) && !presentsAsPhone(context);
    follow(states);
    if (keys != _ring) setState(() => _ring = keys);
    if (keys != _keys) {
      _keys = keys;
      keys ? _rest() : _set(false);
    }
    if (over != _onLink) {
      _onLink = over;
      over ? _rest() : _leave();
    }
  }

  // What the card points at: with a Mac's sizes the wash under the link and the keyboard's ring round that, not into them.
  Rect _box(Rect link) => !GlassSizes.isDesktopOf(context)
      ? link
      : _Wash.box(link.size).shift(link.topLeft).inflate(_ring ? Ring.wide : 0);

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape || !_open) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _set(false);
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _motion.dispose();
    _tail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    return RawPopover(
      controller: _menu,
      useRootOverlay: goesOver(context),
      trigger: RawPopoverTrigger.manual,
      motion: RawMotion.none,
      focusOnOpen: false,
      blockSemantics: false,
      semanticLabel: widget.semanticLabel,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        margin: 0,
        flip: false,
      ),
      positionDelegate: (_) => _inset,
      // A tap beside it: the glass goes back first.
      onOpenChangeRequested: (request) {
        if (!request.open) _set(false);
        return false;
      },
      // Closed by the popover itself, as when a route covers it or the page scrolls under it: the glass is gone with it.
      onOpenChanged: (on) {
        if (on) return;
        _timer?.cancel();
        _open = false;
        if (_there) {
          _motion.go(open: false, moves: Moves.none);
          setState(() => _there = false);
        }
      },
      overlayBuilder: (context, info) => !_there
          ? const SizedBox.shrink()
          : IgnorePointer(
              ignoring: !_open,
              child: SizedBox.expand(
                child: Stack(
                  children: [
                    // A press beside the card and the link puts it away, and still reaches the page under it.
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerDown: (event) =>
                            info.anchorRect
                                .shift(-_inset)
                                .contains(event.localPosition)
                            ? null
                            : _set(false),
                      ),
                    ),
                    Positioned.fill(
                      child: PopoverPlace(
                        motion: _motion,
                        tail: _tail,
                        at: _box(info.anchorRect).shift(-_inset),
                        margin: EdgeInsets.all(widget.margin),
                        child: MouseRegion(
                          onEnter: (_) {
                            _onCard = true;
                            _rest();
                          },
                          onExit: (_) {
                            _onCard = false;
                            _leave();
                          },
                          child: GlassPanel(
                            thin: 1,
                            child: Glass(
                              kind: widget.kind,
                              shape:
                                  alone(widget.shape) ??
                                  popoverShapeAt(context),
                              brightness: widget.brightness,
                              tail: _tail,
                              // Taller than the room there is, it scrolls.
                              child: RepaintBoundary(
                                child: SingleChildScrollView(
                                  primary: false,
                                  child: ShapeHolder(
                                    shape:
                                        alone(widget.shape) ??
                                        popoverShapeAt(context),
                                    child: Ground.glass(
                                      child: Builder(builder: widget.content),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      anchorBuilder: (context, _) => RawButton(
        role: RawButtonRole.link,
        onPressed: widget.onPressed,
        onLongPress: () => _set(true),
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: _key,
        onStatesChanged: _states,
        builder: (context, states, child) => CustomPaint(
          painter: _Wash(
            hover,
            dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          ),
          child: Ring.along(
            shown: _ring,
            // Drawn within its outline it is wider by itself, so that it lies beside the words there too.
            outline: (size, {required round}) =>
                const GlassShape.rounded(8).path(
                  EdgeInsets.symmetric(horizontal: round ? 0 : Ring.within)
                      .inflateRect(_Wash.box(size)),
                ),
            child: child,
          ),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontWeight: FontWeight.w600),
          child: widget.child,
        ),
      ),
    );
  }
}

// Under the link, a faint wash as far as a pointer is on it. It reaches a little past the words, and keeps off the letters beside them.
class _Wash extends CustomPainter {
  _Wash(this.over, this.ink) : super(repaint: over);

  final Animation<double> over;
  final Color ink;

  static Rect box(Size size) =>
      Rect.fromLTRB(-3, -4, size.width + 3, size.height + 4);

  @override
  void paint(Canvas canvas, Size size) {
    if (over.value == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(box(size), const Radius.circular(8)),
      Paint()..color = ink.withValues(alpha: .07 * over.value),
    );
  }

  @override
  bool shouldRepaint(_Wash old) => old.over != over || old.ink != ink;
}
