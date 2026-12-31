/// An icon that shows how far a piece of work is, such as an upload.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'loop.dart';
import 'motion.dart';

/// How far a piece of work is.
///
/// {@category Data display}
enum RawWorkState {
  /// It hasn't started.
  waiting,

  /// It is going on.
  working,

  /// It waits for an answer from the user.
  needsYou,

  /// The user has paused it.
  paused,

  /// It is finished.
  done,

  /// It has failed.
  failed,
}

/// What a [RawWorkMark]'s builder gets to draw it.
///
/// The values change with every frame of an animation. Read them while
/// painting, and repaint with [repaint].
///
/// {@category Data display}
abstract interface class RawWorkMarkDetails {
  /// The state.
  RawWorkState get state;

  /// How much of the icon for [state] to show, from 0 to 1, so that one icon
  /// can change into the next. A spring can go past 1 for a moment.
  double shareOf(RawWorkState state);

  /// How far the icon for [RawWorkState.working] has turned, from 0 to 1.
  /// Always 0 with Reduce Motion. It turns while you read this as you paint,
  /// and stands still while the icon is out of sight.
  double get turn;

  /// The question mark in the user's language, for [RawWorkState.needsYou].
  String get questionMark;

  /// Tells when to repaint.
  Listenable get repaint;
}

/// Builds a [RawWorkMark].
///
/// {@category Data display}
typedef RawWorkMarkBuilder = Widget Function(
  BuildContext context,
  RawWorkMarkDetails details,
);

/// An icon that shows how far a piece of work is, such as an upload. [builder]
/// draws it for each [RawWorkState].
///
/// When the [state] changes, one icon changes into the next
/// ([RawWorkMarkDetails.shareOf]).
///
/// A screen reader reads the state. Beside a text that already says it, give an
/// empty [semanticLabel].
///
/// ```dart
/// RawWorkMark(
///   state: RawWorkState.done,
///   builder: (context, details) => Text(details.state.name),
/// )
/// ```
///
/// {@category Data display}
class RawWorkMark extends StatefulWidget {
  /// An icon for [state].
  const RawWorkMark({
    super.key,
    required this.state,
    required this.builder,
    this.semanticLabel,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.turnTime = const Duration(seconds: 1),
  });

  /// How far the work is.
  final RawWorkState state;

  /// Builds the icon.
  final RawWorkMarkBuilder builder;

  /// What a screen reader reads; null uses
  /// [RawWidgetsLocalizations.workStateLabel], and an empty text reads nothing.
  final String? semanticLabel;

  /// How one icon changes into the next.
  final RawMotion motion;

  /// The time of one turn while the work goes on.
  final Duration turnTime;

  @override
  State<RawWorkMark> createState() => _RawWorkMarkState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(ObjectFlagProperty<RawWorkMarkBuilder>.has('builder', builder))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(DiagnosticsProperty<Duration>('turnTime', turnTime));
  }
}

class _RawWorkMarkState extends State<RawWorkMark>
    with TickerProviderStateMixin
    implements RawWorkMarkDetails {
  // How far the change has gone, from the shares it set out from.
  late final AnimationController _change = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final RawLoop _turn = RawLoop(vsync: this, time: widget.turnTime);
  late List<double> _from = _only(widget.state);
  bool _still = false;

  @override
  String questionMark = '?';

  @override
  late final Listenable repaint = Listenable.merge([_change, _turn]);

  static const Set<String> _arabicScript = {
    'ar', 'ckb', 'fa', 'ps', 'sd', 'ug', 'ur', //
  };

  static List<double> _only(RawWorkState state) => [
    for (final s in RawWorkState.values) s == state ? 1 : 0,
  ];

  @override
  void initState() {
    super.initState();
    _change.addListener(_followTurn);
  }

  @override
  RawWorkState get state => widget.state;

  @override
  double shareOf(RawWorkState state) {
    final to = state == widget.state ? 1.0 : 0.0;
    final from = _from[state.index];
    return math.max(0, from + (to - from) * _change.value);
  }

  @override
  double get turn => _still ? 0 : _turn.value;

  @override
  void didUpdateWidget(RawWorkMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turn.time = widget.turnTime;
    if (widget.state == oldWidget.state) return;
    // The shares as they are now, still told by the old state.
    final at = _change.value;
    final to = _only(oldWidget.state);
    _from = [
      for (final (i, from) in _from.indexed)
        math.max(0, from + (to[i] - from) * at),
    ];
    final mode = RawMotionScope.of(context);
    _change.value = 0;
    widget.motion.drive(
      _change,
      1,
      mode: mode,
      effects: mode != RawMotionMode.full,
    );
  }

  // Turns while anything of the working state shows, unless paused.
  void _followTurn() {
    final turns =
        !_still &&
        (widget.state == RawWorkState.working ||
            (widget.state != RawWorkState.paused &&
                shareOf(RawWorkState.working) > 0));
    turns ? _turn.start() : _turn.stop();
  }

  @override
  void dispose() {
    _change.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read in build: iOS's Reduce Motion changes with a build alone.
    _still = rawReduceMotionOf(context);
    _followTurn();
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    questionMark = _arabicScript.contains(language) ? '؟' : '?';
    final label =
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).workStateLabel(widget.state);
    return Semantics(
      label: label.isEmpty ? null : label,
      child: ExcludeSemantics(
        child: _Across(_turn, child: widget.builder(context, this)),
      ),
    );
  }
}

// Tells the clock how large the icon is.
class _Across extends SingleChildRenderObjectWidget {
  const _Across(this.turn, {super.child});

  final RawLoop turn;

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderAcross(turn);
}

class _RenderAcross extends RenderProxyBox {
  _RenderAcross(this.turn);

  final RawLoop turn;

  @override
  void performLayout() {
    super.performLayout();
    turn.across = size.longestSide;
  }
}
