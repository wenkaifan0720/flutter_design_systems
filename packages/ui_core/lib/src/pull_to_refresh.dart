/// Refreshes a list when it is pulled down ([RawRefreshIndicator]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'internal/announce.dart';
import 'localizations.dart';
import 'motion.dart';
import 'web_semantics_actions.dart';

/// The state of a [RawRefreshIndicator].
///
/// {@category Controls}
enum RawRefreshIndicatorMode {
  /// Nothing happens.
  inactive,

  /// The list is pulled, but not far enough yet.
  drag,

  /// The list is pulled far enough: it refreshes when it is released.
  armed,

  /// It is refreshing.
  refresh,

  /// It has finished, and the indicator goes away.
  done,
}

/// What [RawRefreshIndicator.indicatorBuilder] gets to draw the indicator.
///
/// {@category Controls}
@immutable
class RawRefreshIndicatorDetails {
  /// Made by the [RawRefreshIndicator].
  const RawRefreshIndicatorDetails({
    required this.mode,
    required this.progress,
    required this.extent,
  });

  /// The state.
  final RawRefreshIndicatorMode mode;

  /// How far the list is pulled: at 1 it refreshes when released. It can be
  /// more than 1.
  final double progress;

  /// The height of the indicator.
  final double extent;
}

/// Refreshes a list when it is pulled down at its top.
///
/// A screen reader can refresh it too. For a button or a shortcut, call
/// [RawRefreshIndicatorState.refresh] with a [GlobalKey].
///
/// ```dart
/// RawRefreshIndicator(
///   onRefresh: () async {},
///   indicatorBuilder: (context, details) => const SizedBox(height: 40),
///   child: ListView(),
/// )
/// ```
///
/// {@category Controls}
class RawRefreshIndicator extends StatefulWidget {
  /// Refreshes [child] when it is pulled down.
  const RawRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.indicatorBuilder,
    required this.child,
    this.triggerDistance = 80,
    this.restExtent = 56,
    this.refreshLabel,
    this.refreshingMessage,
    this.doneMessage,
  }) : assert(triggerDistance > 0 && restExtent >= 0);

  /// Loads the new data. The indicator shows until the future completes.
  final Future<void> Function() onRefresh;

  /// Builds the indicator at the top.
  final Widget Function(
    BuildContext context,
    RawRefreshIndicatorDetails details,
  )
  indicatorBuilder;

  /// The list, or another vertical scroll view.
  final Widget child;

  /// How far to pull until it refreshes: a quarter of the list's height at the
  /// most, as a bouncing list gives way by a share of its height only.
  final double triggerDistance;

  /// The height of the indicator while it refreshes.
  final double restExtent;

  /// The label of the screen reader's action; null uses
  /// [RawWidgetsLocalizations.refreshLabel].
  final String? refreshLabel;

  /// Said by a screen reader when a refresh starts; null uses
  /// [RawWidgetsLocalizations.refreshingMessage].
  final String? refreshingMessage;

  /// Said by a screen reader when a refresh ends; null uses
  /// [RawWidgetsLocalizations.refreshedMessage].
  final String? doneMessage;

  @override
  State<RawRefreshIndicator> createState() => RawRefreshIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawRefreshIndicatorDetails details,
          )
        >.has('indicatorBuilder', indicatorBuilder),
      )
      ..add(
        DoubleProperty('triggerDistance', triggerDistance, defaultValue: 80),
      )
      ..add(DoubleProperty('restExtent', restExtent, defaultValue: 56))
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(
        StringProperty(
          'refreshingMessage',
          refreshingMessage,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('doneMessage', doneMessage, defaultValue: null));
  }
}

/// The state of a [RawRefreshIndicator], with [refresh] to start one from your
/// code.
///
/// {@category Controls}
class RawRefreshIndicatorState extends State<RawRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _extent = AnimationController.unbounded(
    vsync: this,
  );
  RawRefreshIndicatorMode _mode = RawRefreshIndicatorMode.inactive;
  double _pull = 0;
  late double _trigger = widget.triggerDistance;

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  void _go(double to) {
    if (rawReduceMotionOf(context)) {
      _extent.value = to;
    } else {
      _extent.animateTo(
        to,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Refreshes, and shows the indicator until it is done. Does nothing if a
  /// refresh is running.
  Future<void> refresh() async {
    if (_mode == RawRefreshIndicatorMode.refresh) return;
    setState(() => _mode = RawRefreshIndicatorMode.refresh);
    _go(widget.restExtent);
    rawAnnounce(
      context,
      widget.refreshingMessage ??
          RawWidgetsLocalizations.of(context).refreshingMessage,
    );
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _mode = RawRefreshIndicatorMode.done);
        rawAnnounce(
          context,
          widget.doneMessage ??
              RawWidgetsLocalizations.of(context).refreshedMessage,
        );
        _go(0);
        Timer(const Duration(milliseconds: 200), () {
          if (mounted && _mode == RawRefreshIndicatorMode.done) {
            setState(() => _mode = RawRefreshIndicatorMode.inactive);
          }
        });
      }
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (_mode == RawRefreshIndicatorMode.refresh ||
        _mode == RawRefreshIndicatorMode.done) {
      return false;
    }
    // How far past its top it is, less than 0 below it. In a reversed list the
    // top is the far end.
    final m = n.metrics;
    final up = m.axisDirection == AxisDirection.up;
    final past = up
        ? m.pixels - m.maxScrollExtent
        : m.minScrollExtent - m.pixels;
    if (n is ScrollStartNotification) {
      _pull = 0;
      _trigger = math.min(widget.triggerDistance, m.viewportDimension / 4);
    } else if (n is OverscrollNotification && n.dragDetails != null) {
      // A clamping list: the overscroll is the pull.
      final by = up ? n.overscroll : -n.overscroll;
      if (by > 0 && past >= 0) _pullBy(by);
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      final delta = n.scrollDelta ?? 0;
      final back = up ? -delta : delta;
      if (past > 0) {
        // A bouncing list.
        _pullTo(past);
      } else if (_pull > 0 && back > 0) {
        _pullBy(-back);
      }
    } else if (n is ScrollEndNotification ||
        (n is ScrollUpdateNotification && n.dragDetails == null)) {
      if (SchedulerBinding.instance.schedulerPhase !=
          SchedulerPhase.persistentCallbacks) {
        _release();
      } else {
        // A list that changed under the finger ends its scroll during layout.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _release();
        });
      }
    }
    return false;
  }

  void _pullBy(double delta) => _pullTo(_pull + delta);

  void _pullTo(double pull) {
    _pull = pull < 0 ? 0 : pull;
    // The indicator follows the finger at half its speed.
    _extent.value = _pull / 2;
    final mode = _pull == 0
        ? RawRefreshIndicatorMode.inactive
        : _pull >= _trigger
        ? RawRefreshIndicatorMode.armed
        : RawRefreshIndicatorMode.drag;
    if (mode != _mode) setState(() => _mode = mode);
  }

  void _release() {
    if (_mode == RawRefreshIndicatorMode.armed) {
      _pull = 0;
      unawaited(refresh());
    } else if (_mode == RawRefreshIndicatorMode.drag) {
      _pull = 0;
      setState(() => _mode = RawRefreshIndicatorMode.inactive);
      _go(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A node of its own around the list: the action sits there, not on
    // whatever node is above it.
    final actions = {
      CustomSemanticsAction(
        label:
            widget.refreshLabel ??
            RawWidgetsLocalizations.of(context).refreshLabel,
      ): () =>
          unawaited(refresh()),
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      customSemanticsActions: actions,
      child: RawWebSemanticsActions(
        actions: actions,
        before: true,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Stack(
            // As large as without the indicator: a short page fills its room,
            // and a pull below its content counts.
            fit: StackFit.passthrough,
            children: [
              widget.child,
              AnimatedBuilder(
                animation: _extent,
                builder: (context, _) {
                  final extent = _extent.value < 0 ? 0.0 : _extent.value;
                  if (extent == 0 &&
                      _mode == RawRefreshIndicatorMode.inactive) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: extent,
                    child: ClipRect(
                      child: widget.indicatorBuilder(
                        context,
                        RawRefreshIndicatorDetails(
                          mode: _mode,
                          progress: switch (_mode) {
                            RawRefreshIndicatorMode.refresh ||
                            RawRefreshIndicatorMode.done => 1,
                            _ => _pull / _trigger,
                          },
                          extent: extent,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
