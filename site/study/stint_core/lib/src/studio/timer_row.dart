import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'kit.dart';
import 'studio.dart';

/// The task Maya's timer runs on, for how long, and the button that stops it.
/// Nothing while no timer runs.
///
/// Time begins with it, and Today has the look's own. No other page shows the
/// timer: Time is one press away from everywhere.
class TimerRow extends StatelessWidget {
  const TimerRow({super.key});

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, host = context.host;
    final c = context.crew.c, w = c.words, phone = context.isPhone;
    // Large letters need all of a phone's width: the button stands under them.
    final under = largeText(context) && (phone || context.isLow);
    return kit.rows<({Task task, DateTime start})>(
      [
        if ((c.data.timer, host.timer.task) case (final timer?, final task?))
          (task: task, start: timer.start),
      ],
      keyOf: (run) => run.task.id,
      builder: (context, run) => Padding(
        padding: EdgeInsets.only(bottom: kit.apart(16)),
        child: StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(seconds: 1)),
          initialData: c.repository.now(),
          builder: (context, now) {
            final elapsed = w.elapsed(now.data!.difference(run.start));
            final project = c.projectName(run.task.project);
            final stop = kit.button(
              context,
              w.stopTimer,
              () => _stop(c),
              act: StudioAct.main,
              small: !under,
              wide: under,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: kit.between(8),
              children: [
                kit.list(
                  context,
                  rows: [
                    kit.row(
                      context,
                      leading: kit.projectMark(
                        context,
                        run.task.project,
                        small: true,
                      ),
                      title: w.text(run.task.title),
                      // Beside the button a phone has no room for the time.
                      facts: phone || under
                          ? [elapsed, project].join(w.dot)
                          : project,
                      factLines: under ? 3 : null,
                      trailing: phone || under
                          ? null
                          : KitText(
                              elapsed,
                              style: kit
                                  .text(context)
                                  .row
                                  .copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                              semanticsLabel: w.elapsedLabel(elapsed),
                            ),
                      act: under ? null : stop,
                      onPressed: () => host.open(run.task),
                    ),
                  ],
                ),
                if (under) stop,
              ],
            );
          },
        ),
      ),
    );
  }

  // The button goes with the row: the keyboard goes on to what stands under it.
  void _stop(StintController c) {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<TimerRow>() != null) {
      focus!.nextFocus();
    }
    c.stopTimer();
  }
}
