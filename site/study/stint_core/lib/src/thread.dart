import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawChatRunPosition;

import 'controller.dart';
import 'models.dart';

/// A task's comments, oldest first, each in the look's own [bubble] and the
/// first of a day under its [day] line. One that joins the end is brought
/// into view.
class TaskThread extends StatefulWidget {
  const TaskThread({
    super.key,
    required this.model,
    required this.task,
    required this.day,
    required this.bubble,
    required this.motion,
    this.gaps = (run: 4, turn: 12, day: 20),
  });

  final StintController model;

  /// The task's id.
  final String task;

  /// The line over a day's first comment.
  final Widget Function(BuildContext context, String name) day;

  final Widget Function(BuildContext context, ThreadComment comment) bubble;

  /// How long the scroll to a new comment takes.
  final Duration motion;

  /// Between comments of one run, before another teammate's, and before a
  /// day's line.
  final ({double run, double turn, double day}) gaps;

  @override
  State<TaskThread> createState() => _TaskThreadState();
}

class _TaskThreadState extends State<TaskThread> {
  final _latest = GlobalKey();
  late var _count = _thread.length;

  List<ThreadComment> get _thread => widget.model.thread(widget.task);

  @override
  void didUpdateWidget(TaskThread old) {
    super.didUpdateWidget(old);
    final joined = old.task == widget.task && _thread.length > _count;
    _count = _thread.length;
    if (!joined) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_latest.currentContext case final comment?) {
        Scrollable.ensureVisible(
          comment,
          alignment: 1,
          duration: widget.motion,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.model, gaps = widget.gaps, thread = _thread;
    final now = c.repository.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in thread.indexed) ...[
          if (item.opensDay)
            Padding(
              padding: EdgeInsets.only(
                top: i == 0 ? 0 : gaps.day,
                bottom: gaps.turn,
              ),
              child: widget.day(
                context,
                c.words.commentDay(item.comment.at, now),
              ),
            )
          else
            SizedBox(
              height: switch (item.position) {
                RawChatRunPosition.first ||
                RawChatRunPosition.single => gaps.turn,
                _ => gaps.run,
              },
            ),
          KeyedSubtree(
            key: i == thread.length - 1 ? _latest : null,
            child: widget.bubble(context, item),
          ),
        ],
      ],
    );
  }
}
