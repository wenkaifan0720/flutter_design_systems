import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawMotion,
        RawPopoverPlacement,
        RawTour,
        RawTourDetails,
        RawPartWords,
        RawTourStep,
        RawWidgetsLocalizations;

import 'button.dart';
import 'change.dart' show clearTurnsDark, GlassPanel;
import 'glass.dart';
import 'laws.dart';
import 'popover.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'solid.dart';
import 'tone.dart';
import 'tones.dart';

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// One step of a [GlassTour]: the part it points at, and what it says about it.
///
/// ```dart
/// GlassTourStep(target: shareKey, title: 'Share', message: 'Send the whole album to someone.')
/// ```
@immutable
class GlassTourStep {
  /// Creates it.
  const GlassTourStep({
    required this.target,
    required this.title,
    this.message,
    this.padding = EdgeInsets.zero,
  });

  /// The key of the part. It is scrolled into view.
  final GlobalKey target;

  /// What the step is about, in bold; a screen reader hears it with "Step 2 of 3".
  final String title;

  /// More about it, in the secondary tone.
  final String? message;

  /// The room between the part and the tip of the arrow; none, as on iPhone.
  final EdgeInsets padding;
}

/// A walk over the parts of a screen, one tip at a time, as iPhone shows a group of tips: a popover points at a part and says what it is, with a
/// close button in its corner and Next under the words. Next closes the tip into its part, and the next one opens out of the next part; on the
/// last it says Done. Nothing else marks the part.
///
/// Drive [index]: null while no tour runs, 0 to start; [onChanged] hears every move Next or a key asks for, and null as it ends, after
/// [onFinish] or [onSkip]. The close button, Escape and a tap beside the tip skip; the tap goes no further, so the page takes no pointer while it
/// runs. The keyboard stays in the tip, a screen reader reaches only the tip and hears each step as it comes, and the focus goes back where it was
/// when the tour ends.
///
/// ```dart
/// GlassTour(
///   steps: [GlassTourStep(target: mapKey, title: 'Your walks', message: 'Every walk you saved, on a map.')],
///   index: step,
///   onChanged: (next) => setState(() => step = next),
///   child: page,
/// )
/// ```
class GlassTour extends StatefulWidget {
  /// Creates a tour of [steps] over [child].
  const GlassTour({
    super.key,
    required this.steps,
    required this.index,
    required this.onChanged,
    this.onFinish,
    this.onSkip,
    this.nextLabel,
    this.doneLabel,
    this.kind = GlassKind.regular,
    this.brightness,
    this.margin = 10,
    this.feel = const GlassPopoverFeel(),
    required this.child,
  });

  /// The steps, in order.
  final List<GlassTourStep> steps;

  /// The step shown; null: no tour.
  final int? index;

  /// Called with the step asked for; null as the tour ends.
  final ValueChanged<int?> onChanged;

  /// Called when Done on the last step ends the tour.
  final VoidCallback? onFinish;

  /// Called when Escape ends the tour before its last step.
  final VoidCallback? onSkip;

  /// The words that go on; "Next" in the reader's language when null.
  final String? nextLabel;

  /// The words on the last step; "Done" when null.
  final String? doneLabel;

  /// Regular or clear.
  final GlassKind kind;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// How far the tip stays away from the sides and from what covers those, such as a notch: 10 points, as on iPhone. What covers them is the
  /// [MediaQueryData.padding] where the tour stands, so an app with a bar over the page can keep the tips clear of it.
  final double margin;

  /// How the popover comes and goes.
  final GlassPopoverFeel feel;

  /// The screen the tour walks over.
  final Widget child;

  @override
  State<GlassTour> createState() => _GlassTourState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index, defaultValue: null))
      ..add(IntProperty('steps', steps.length));
  }
}

class _GlassTourState extends State<GlassTour> {
  // The step ui_core's tour shows: the app's, or the last one while the glass goes back.
  late int? _shown = widget.index;

  @override
  void didUpdateWidget(GlassTour old) {
    super.didUpdateWidget(old);
    if (widget.index != null) _shown = widget.index;
  }

  void _gone() {
    if (mounted && widget.index == null && _shown != null) {
      setState(() => _shown = null);
    }
  }

  @override
  Widget build(BuildContext context) => RawTour(
    steps: [
      for (final s in widget.steps)
        // The card is as large as the overlay, and the popover lays its glass out in it.
        RawTourStep(
          target: s.target,
          semanticLabel: s.title,
          padding: s.padding,
          placement: const RawPopoverPlacement(
            gap: 0,
            margin: 0,
            flip: false,
            matchAnchorWidth: false,
            maxWidth: double.infinity,
          ),
        ),
    ],
    step: _shown,
    onStepChanged: widget.onChanged,
    onFinish: widget.onFinish,
    onSkip: widget.onSkip,
    // Nothing over the page and nothing round the part.
    // The glass comes and goes by itself (see [_Card]).
    motion: RawMotion.none,
    barrierBuilder: (context, hole, radius) => const SizedBox.expand(),
    // The room the tip keeps is the page's where the tour stands, as an app's bar at the foot says it: the overlay the tip lies in has its own.
    cardBuilder: (_, details) => _Card(
      tour: widget,
      details: details,
      closing: widget.index == null,
      onGone: _gone,
      safe: MediaQuery.paddingOf(context),
    ),
    child: widget.child,
  );
}

class _Card extends StatefulWidget {
  const _Card({
    required this.tour,
    required this.details,
    required this.closing,
    required this.onGone,
    required this.safe,
  });

  final GlassTour tour;
  final RawTourDetails details;
  final bool closing;
  final VoidCallback onGone;
  final EdgeInsets safe;

  @override
  State<_Card> createState() => _CardState();
}

// Measured on an iPhone 16e (390 points wide) in TipKit's popover tip, light and dark: the glass 10 from the
// sides, 169 high under 12.7 of arrow, its corners 33 round. The title, 17 points semibold, its line's top 18.2 under the glass and 22 in; the
// message, 15 points in the secondary tone on lines of 19, 4.33 under the title; Next 21.67 under the words, 50.3 high, 16 from the sides and 16.2
// from the foot. The close button, a circle 26 across, 14.3 from the end and 14.8 from the top, level with the title's line.
class _Tip {
  const _Tip._({
    required this.top,
    required this.inset,
    required this.words,
    required this.under,
    required this.side,
    required this.foot,
    required this.round,
    required this.line,
    required this.wide,
    required this.next,
    required this.close,
  });

  static const _touch = _Tip._(
    top: 18.2,
    inset: 22,
    words: 4.33,
    under: 21.67,
    side: 16,
    foot: 16.2,
    round: 33,
    line: 1.194,
    // Not yet measured on an iPad: as wide as on this iPhone there.
    wide: 370,
    next: GlassButtonSize.large,
    close: (across: 26, end: 14.3, top: 14.8, gap: 8, room: 44),
  );

  // With a Mac's sizes: words on lines of 16 and an answer of 28 as in AppKit's alert, the rest three quarters of a phone's: ours.
  static const _desktop = _Tip._(
    top: 14,
    inset: 16,
    words: 2,
    under: 14,
    side: 12,
    foot: 12,
    round: 24,
    line: macLineHeight,
    wide: 280,
    next: GlassButtonSize.medium,
    close: (across: 20, end: 12, top: 12, gap: 6, room: 28),
  );

  static _Tip of(BuildContext context) =>
      GlassSizes.isDesktopOf(context) ? _desktop : _touch;

  final double top, inset, words, under, side, foot, round, line, wide;
  final GlassButtonSize next;

  // The close button's circle, how far it is from the end and the top, the room before it, and what a finger or a pointer has for it.
  final ({double across, double end, double top, double gap, double room})
  close;
}

// Next and Done in TipKit's tip: their own blue, not the page's accent (0, 122, 255; 70, 147, 255 in the dark).
const _act = Tones(
  Color(0xFF007AFF),
  Color(0xFF4693FF),
  Color(0xFF007AFF),
  Color(0xFF4693FF),
);
// Next on the first of an ordered TipGroup: the tip has closed into its part by 200 ms, and the next opens out of its own from 550 ms.
const _between = Duration(milliseconds: 550);

class _CardState extends State<_Card> with TickerProviderStateMixin {
  late final _motion = PopoverMotion(this)..addListener(_moved);
  late final _wait = AnimationController(vsync: this, duration: _between)
    ..addStatusListener((_) => _turn());
  final _tail = ValueNotifier<GlassTail?>(null);
  // The step shown, and the part it points at; the step asked for while the one shown closes.
  late int _step = widget.details.step;
  late Rect? _at = widget.details.targetRect;
  int? _next;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _motion
      ..feel = widget.tour.feel
      ..go(open: !widget.closing, moves: Moves.of(context));
  }

  @override
  void didUpdateWidget(_Card old) {
    super.didUpdateWidget(old);
    final d = widget.details;
    if (widget.closing) {
      _wait.stop();
      _next = null;
      if (!old.closing) {
        if (_motion.gone) {
          SchedulerBinding.instance.addPostFrameCallback(
            (_) => mounted ? widget.onGone() : null,
          );
        } else {
          _motion
            ..feel = widget.tour.feel
            ..go(open: false, moves: Moves.of(context));
        }
      }
    } else if (d.step != (_next ?? _step)) {
      if (Moves.of(context) == Moves.none) {
        // Where nothing is to move, the next tip is there at once.
        _wait.stop();
        _next = null;
        _step = d.step;
        _at = d.targetRect;
      } else {
        // Next: this tip closes into its part, and the next opens out of its own once it is gone and the time has come.
        if (_next == null) {
          _wait.forward(from: 0);
          _motion
            ..feel = widget.tour.feel
            ..go(open: false, moves: Moves.of(context));
        }
        _next = d.step;
      }
    } else if (_next == null) {
      // The part moved, as when the page scrolls: the tip follows it.
      _at = d.targetRect;
    }
  }

  void _moved() {
    if (!_motion.gone) return;
    if (widget.closing) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => mounted ? widget.onGone() : null,
      );
    } else {
      _turn();
    }
  }

  void _turn() {
    final next = _next;
    if (next == null || !_motion.gone || _wait.isAnimating || !mounted) return;
    setState(() {
      _step = next;
      _next = null;
      _at = widget.details.targetRect;
    });
    _motion
      ..feel = widget.tour.feel
      ..go(open: true, moves: Moves.of(context));
  }

  @override
  void dispose() {
    _wait.dispose();
    _motion.dispose();
    _tail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = _at,
        d = widget.details,
        tour = widget.tour,
        step = tour.steps[_step],
        safe = widget.safe;
    if (at == null) return const SizedBox.expand();
    final l = RawWidgetsLocalizations.of(context),
        m = tour.margin,
        scaler = MediaQuery.textScalerOf(context);
    final margin = EdgeInsets.fromLTRB(
      m + safe.left,
      m + safe.top,
      m + safe.right,
      m + safe.bottom,
    );
    final tip = _Tip.of(context),
        sizes = Sizes.of(context),
        shape = GlassShape.rounded(tip.round);
    final last = _step == d.count - 1,
        phone = MediaQuery.sizeOf(context).shortestSide < 600;
    return LayoutBuilder(
      builder: (context, box) {
        // No taller than the room above or below the part, whichever is more, so it never covers it; the words scroll in it.
        final room = margin.deflateRect(Offset.zero & box.biggest);
        double most(Rect at) => math.max(
          0.0,
          math.max(at.top - room.top, room.bottom - at.bottom) -
              GlassTail.height,
        );
        // The least it can be: its insets, a line of the title and Next. A part so tall that neither side has that much room (a card at the
        // largest text sizes) is pointed at by its top edge, and the tip lies over the rest of it.
        final line = scaler.scale(sizes.body) * tip.line,
            least =
                tip.top +
                line +
                tip.under +
                line +
                tip.next.at(context).padding.vertical +
                tip.foot,
            aim = most(at) >= least
                ? at
                : Rect.fromLTWH(at.left, at.top, at.width, 0),
            high = most(aim);
        return SizedBox.expand(
          child: Stack(
            children: [
              // A tap beside the tip closes it, as one on iPhone does, and goes no further.
              Positioned.fill(
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.closing || _next != null ? null : d.skip,
                  ),
                ),
              ),
              Positioned.fill(
                child: PopoverPlace(
                  motion: _motion,
                  tail: _tail,
                  at: aim,
                  margin: margin,
                  // Under the part where it fits, as a tip's arrow is on its top edge unless the app says otherwise (TipKit's popoverTip).
                  under: true,
                  child: GlassPanel(
                    thin: 1,
                    child: Glass(
                      kind: tour.kind,
                      shape: shape,
                      brightness: tour.brightness,
                      tail: _tail,
                      // A tap on it stays in it, between its words and Next too.
                      child: GlassSolid(
                        shape: shape,
                        child: TonesChange(
                          brightness: clearTurnsDark(context, tour.kind)
                              ? Brightness.dark
                              : tour.brightness,
                          builder: (context, dark, strong) {
                            final ink = _ink.at(dark, strong);
                            return SizedBox(
                              width: phone
                                  ? room.width
                                  : math.min(room.width, tip.wide),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxHeight: high),
                                child: Stack(
                                  fit: StackFit.passthrough,
                                  children: [
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Where the tip can't be as tall as its words, they scroll, the title with them.
                                        Flexible(
                                          child: SingleChildScrollView(
                                            primary: false,
                                            // Clear of the close button at the end.
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                  tip.inset,
                                                  tip.top,
                                                  tip.close.end +
                                                      tip.close.across +
                                                      tip.close.gap,
                                                  0,
                                                ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Semantics(
                                                  container: true,
                                                  header: true,
                                                  child: Text(
                                                    step.title,
                                                    style: TextStyle(
                                                      fontSize: sizes.body,
                                                      height: tip.line,
                                                      leadingDistribution:
                                                          TextLeadingDistribution
                                                              .even,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: ink,
                                                      decoration:
                                                          TextDecoration.none,
                                                    ),
                                                  ),
                                                ),
                                                if (step.message
                                                    case final message?)
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                      top: tip.words,
                                                    ),
                                                    child: DefaultGlassTextTone(
                                                      tone: GlassTextTone
                                                          .secondary,
                                                      child: Text(
                                                        message,
                                                        style: TextStyle(
                                                          fontSize: sizes.words,
                                                          height:
                                                              sizes.words == 15
                                                              ? 19 / 15
                                                              : tip.line,
                                                          leadingDistribution:
                                                              TextLeadingDistribution
                                                                  .even,
                                                          decoration:
                                                              TextDecoration
                                                                  .none,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.fromLTRB(
                                            tip.side,
                                            tip.under,
                                            tip.side,
                                            tip.foot,
                                          ),
                                          child: GlassButton(
                                            onPressed: d.next,
                                            size: tip.next,
                                            tint: _act.at(dark, strong),
                                            autofocus: true,
                                            child: Text(
                                              last
                                                  ? tour.doneLabel ??
                                                        l.doneButtonLabel
                                                  : tour.nextLabel ??
                                                        l.tourNextButtonLabel,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    // In the corner, level with the title's line: it ends the tour from any step, as Escape does.
                                    PositionedDirectional(
                                      top:
                                          tip.close.top -
                                          (tip.close.room - tip.close.across) /
                                              2,
                                      end:
                                          tip.close.end -
                                          (tip.close.room - tip.close.across) /
                                              2,
                                      child: _Close(
                                        label: l.closeButtonLabel,
                                        ink: ink,
                                        dark: dark,
                                        strong: strong,
                                        onPressed: d.skip,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// A cross in a round of the words' colour, in a target a finger can find; a press dims it. A screen reader hears its label. On the light tip the
// round is a 10 % black and the cross a 40.5 % one, on the dark an 8.5 % and a 34.5 % white, the cross 11 points across.
class _Close extends StatefulWidget {
  const _Close({
    required this.label,
    required this.ink,
    required this.dark,
    required this.strong,
    required this.onPressed,
  });

  final String label;
  final Color ink;
  final double dark, strong;
  final VoidCallback onPressed;

  @override
  State<_Close> createState() => _CloseState();
}

class _CloseState extends State<_Close> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final moves = Moves.of(context),
        more = 1 + .6 * widget.strong,
        close = _Tip.of(context).close;
    return SizedBox.square(
      dimension: close.room,
      child: RawButton(
        onPressed: widget.onPressed,
        semanticLabel: widget.label,
        onStatesChanged: (states) {
          final pressed = states.contains(WidgetState.pressed);
          if (pressed != _pressed) setState(() => _pressed = pressed);
        },
        builder: (context, states, _) => Center(
          child: Ring(
            shown: states.contains(WidgetState.focused),
            child: AnimatedOpacity(
              opacity: _pressed ? .35 : 1,
              duration: _pressed || moves == Moves.none
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: CustomPaint(
                size: Size.square(close.across),
                painter: _Cross(
                  widget.ink,
                  (.10 - .015 * widget.dark) * more,
                  math.min(1, (.405 - .06 * widget.dark) * more),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cross extends CustomPainter {
  const _Cross(this.ink, this.round, this.cross);

  final Color ink;
  final double round, cross;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      size.shortestSide / 2,
      Paint()..color = ink.withValues(alpha: round),
    );
    // One path, so the strokes' crossing is no darker than the rest.
    final by = size.shortestSide / 26, d = 4.4 * by;
    final path = Path()
      ..moveTo(c.dx - d, c.dy - d)
      ..lineTo(c.dx + d, c.dy + d)
      ..moveTo(c.dx + d, c.dy - d)
      ..lineTo(c.dx - d, c.dy + d);
    canvas.drawPath(
      path,
      Paint()
        ..color = ink.withValues(alpha: cross)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * by
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Cross old) =>
      old.ink != ink || old.round != round || old.cross != cross;
}
