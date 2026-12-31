import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'cards.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// The questions nobody has answered, each to be answered on the spot.
class NeedsYou extends StatelessWidget {
  const NeedsYou({super.key, this.spot});

  /// Put on the first question, or on the line that says there is none.
  final GlobalKey? spot;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, needs = context.host.needs, w = context.words;
    return kit.section(
      context,
      title: w.needsYou,
      trailing: needs.isEmpty ? null : kit.count(context, needs.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kit.rows<Need>(
            needs,
            keyOf: (need) => need.id,
            builder: (context, need) => KeyedSubtree(
              key: need.id == needs.firstOrNull?.id ? spot : null,
              child: _NeedRow(
                need,
                first: needs.isEmpty || needs.first.id == need.id,
                last: needs.isEmpty || needs.last.id == need.id,
              ),
            ),
          ),
          if (needs.isEmpty)
            Padding(
              key: spot,
              padding: EdgeInsets.symmetric(vertical: kit.down(10)),
              child: Settled(w.nothingNeedsYou),
            ),
        ],
      ),
    );
  }
}

/// Who is at work, for which project and how far an agent is.
String factsOfWork(StintCrew crew, AtWork now) {
  final c = crew.c, w = c.words;
  final task = c.data.tasks.where((t) => t.id == now.task).firstOrNull;
  return [
    crew.shortName(now.who),
    if (task != null) c.projectName(task.project),
    if (now.of case final of?) w.countOf(now.done!, of),
  ].join(w.dot);
}

/// Everybody at work right now, people and agents in one list; a press opens
/// what they are at.
class AtWorkNow extends StatelessWidget {
  const AtWorkNow({super.key});

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    return kit.section(
      context,
      title: w.atWorkNow,
      child: kit.rows<AtWork>(
        crew.atWork,
        keyOf: (now) => now.who,
        builder: (context, now) {
          final task = c.data.tasks.where((t) => t.id == now.task).firstOrNull;
          // Deleted, it has no row to leave with.
          if (task == null) return const SizedBox.shrink();
          return SaysHowFar(
            task.id,
            builder: (context) => kit.atWork(
              context,
              who: now.who,
              title: w.text(task.title),
              facts: factsOfWork(crew, now),
              time: ValueListenableBuilder(
                valueListenable: crew.seconds,
                builder: (context, _, _) => KitText(
                  w.duration(
                    math.max(1, crew.now.difference(now.since).inMinutes),
                  ),
                  style: kit.text(context).small,
                ),
              ),
              onPressed: () => context.host.open(task),
            ),
          );
        },
      ),
    );
  }
}

/// What an agent asks, in its words or by the task it came back with.
String askOf(StintWords w, Need need) => switch (need) {
  TaskNeed(:final task) => w.text(task.title),
  CardNeed(:final message) => w.questionOn(message.card!),
};

class _NeedRow extends StatelessWidget {
  const _NeedRow(this.need, {required this.first, required this.last});

  final Need need;
  final bool first, last;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final need = this.need;
    final talk = switch (need) {
      CardNeed(:final talk) => talk,
      TaskNeed(:final task) => crew.roomOf(task.project),
    };
    return kit.need(
      context,
      first: first,
      last: last,
      kit.asks(
        context,
        who: need.agent,
        question: askOf(w, need),
        facts: [
          crew.shortName(need.agent),
          // A chat is called by the agent's own name.
          if (talk.isRoom) crew.titleOf(talk),
          crew.stamp(need.at),
        ],
        open: kit.signButton(
          context,
          StudioSign.talks,
          w.openTheTalkIn(crew.titleOf(talk)),
          () => switch (talk.project) {
            final project? => context.host.openRoom(project),
            null => context.host.openTalk(talk.id),
          },
          hint: w.openTheTalk,
          small: true,
        ),
        body: NeedBody(need),
      ),
    );
  }
}
