import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'beside_all.dart';
import 'faces.dart';
import 'kit.dart';
import 'names_rows.dart';
import 'plates.dart';
import 'studio.dart';

/// What an agent (or a person) put under a message. The same card stands on
/// Today as long as it waits for an answer.
class MessageCard extends StatelessWidget {
  const MessageCard(this.message, {super.key, this.bare = false});

  final Message message;

  /// Without a card of its own: on Today the row's card is around it, and an
  /// answer takes it away.
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final card = switch (message.card!) {
      CardKind.names => _NamesCard(message, leaves: bare),
      CardKind.plates => const _PlatesCard(),
      CardKind.print => _PrintCard(message),
      CardKind.intro => _IntroCard(message, leaves: bare),
      CardKind.brief => _BriefCard(message, leaves: bare),
      CardKind.hours => HoursOf(_projectOf(context, message)),
      CardKind.week => const _WeekCard(),
      CardKind.plan => _PlanCard(message, leaves: bare),
      CardKind.entries => _EntriesCard(message, leaves: bare),
      CardKind.reminder => _ReminderCard(message, leaves: bare),
    };
    return bare || message.card == CardKind.plates
        ? card
        : context.kit.card(context, StudioCard.message, card);
  }

  // The hours a card shows are the project's whose room it is in.
  static String _projectOf(BuildContext context, Message message) {
    for (final room in context.crew.rooms.values) {
      if (room.messages.contains(message)) return room.project!;
    }
    return 'guide';
  }
}

/// The question of an agent with its answers: a card from a talk, or what the
/// agent came back with.
class NeedBody extends StatelessWidget {
  const NeedBody(this.need, {super.key, this.onDone});

  final Need need;

  /// Called once a task was accepted.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => switch (need) {
    CardNeed(:final message) => MessageCard(message, bare: true),
    TaskNeed(:final task) => Builder(
      builder: (context) {
        final kit = context.kit, crew = context.crew, w = context.words;
        final outcome = crew.outcomeOf(task);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kit.down(12),
          children: [
            KitText(w.text(outcome.words), style: kit.text(context).body),
            kit.answers(context, [
              (
                w.text(outcome.button),
                () {
                  crew.accept(task);
                  context.host.say(
                    context,
                    w.text(outcome.done),
                    undo: () => crew.reopen(task),
                  );
                  onDone?.call();
                },
              ),
            ]),
          ],
        );
      },
    ),
  };
}

/// Answers a question. On Today the question [leaves] with its answer, so the
/// way back comes in the message at the foot.
void _answer(
  BuildContext context,
  Message message,
  Answer answer,
  String said, {
  required bool leaves,
}) {
  final crew = context.crew..answer(message, answer);
  if (!leaves) return;
  context.host.say(context, said, undo: () => crew.askAgain(message));
}

/// The two answers to a question, or the one that was given.
class _YesNo extends StatelessWidget {
  const _YesNo(
    this.message, {
    required this.leaves,
    required this.yes,
    required this.kept,
    this.no,
    this.undone,
  });

  final Message message;
  final bool leaves;

  /// The main button's words, and what is said once it was pressed.
  final String yes, kept;
  final String? no, undone;

  @override
  Widget build(BuildContext context) => context.kit.swap<String?>(
    switch (message.answer) {
      Answer.kept => kept,
      Answer.undone => undone,
      _ => null,
    },
    (context, given) => given == null
        ? context.kit.answers(context, [
            (
              yes,
              () =>
                  _answer(context, message, Answer.kept, kept, leaves: leaves),
            ),
            if (no != null)
              (
                no!,
                () => _answer(
                  context,
                  message,
                  Answer.undone,
                  undone!,
                  leaves: leaves,
                ),
              ),
          ])
        : Settled(given, onUndo: () => context.host.crew.askAgain(message)),
  );
}

class _NamesCard extends StatelessWidget {
  const _NamesCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context), w = context.words;
    final undone = message.answer == Answer.undone;
    Widget name(String name, {required bool gone, required Color ink}) =>
        KitText(
          name,
          style: text.quiet.copyWith(
            fontStyle: FontStyle.italic,
            color: gone ? text.faint : ink,
            decoration: gone ? TextDecoration.lineThrough : null,
          ),
        );
    Widget old(String s) => name(s, gone: !undone, ink: text.row.color!);
    Widget fresh(String s) => name(s, gone: undone, ink: text.good);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NamesRows(
          columns: kit.namesInColumns(context),
          gap: kit.columnGap,
          underSpacing: kit.down(2),
          beside: kit.along(10),
          between: kit.between(9),
          rule: kit.rule(context),
          lines: [
            for (final (plant, was, isNow) in plantNames)
              (KitText(w.text(plant), style: text.row), old(was), fresh(isNow)),
          ],
        ),
        SizedBox(height: kit.down(15)),
        _YesNo(
          message,
          leaves: leaves,
          yes: w.keep,
          kept: w.newNamesStay,
          no: w.putBack,
          undone: w.oldNamesBack,
        ),
      ],
    );
  }
}

/// Three pictures to open, and the choice of one for the cover.
class _PlatesCard extends StatelessWidget {
  const _PlatesCard();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final text = kit.text(context);
    final plates = platesIn(w);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.down(12),
        children: [
          Row(
            spacing: kit.along(10),
            children: [
              for (var i = 0; i < plates.length; i++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: kit.picture(context, plates, i),
                  ),
                ),
            ],
          ),
          Wrap(
            spacing: kit.along(10),
            runSpacing: kit.down(6),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // As large as the names one chooses from.
              KitText(
                w.cover,
                style: text.reading.copyWith(color: text.quiet.color),
              ),
              kit.choice<int>(
                context,
                label: w.cover,
                value: crew.cover,
                clears: true,
                options: [
                  for (var i = 0; i < plates.length; i++) (i, w.plate(7 + i)),
                ],
                onChanged: crew.chooseCover,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The files for the printer: a step that can't be taken back is slid, not
/// pressed.
class _PrintCard extends StatefulWidget {
  const _PrintCard(this.message);

  final Message message;

  @override
  State<_PrintCard> createState() => _PrintCardState();
}

class _PrintCardState extends State<_PrintCard> {
  bool sending = false, onItsWay = false;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, w = context.words, m = widget.message;
    final step = switch (m.answer) {
      Answer.sent => 'sent',
      Answer.waiting => 'waiting',
      _ when sending => 'sending',
      Answer.approved => 'approved',
      _ => 'asked',
    };
    return kit.swap<String>(
      step,
      (context, step) => switch (step) {
        'sent' => Settled(w.sentToThePrinter),
        'waiting' => Row(
          spacing: kit.along(10),
          children: [
            kit.state(RawWorkState.waiting, size: 18),
            Expanded(child: KitText(w.askedTheTrust, style: text.quiet)),
          ],
        ),
        'sending' => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.down(12),
          children: [
            KitText(w.goesToThePrinter, style: text.quiet),
            kit.slide(
              context,
              label: w.slideToSend,
              working: w.sending,
              done: w.sent,
              sign: StudioSign.printer,
              onConfirm: () async {
                setState(() => onItsWay = true);
                await Future<void>.delayed(const Duration(milliseconds: 1400));
                crew.answer(m, Answer.sent);
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: kit.button(
                context,
                w.notYet,
                onItsWay ? null : () => setState(() => sending = false),
                act: StudioAct.quiet,
                small: true,
              ),
            ),
          ],
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kit.down(12),
          children: [
            Row(
              // Of large words the mark is beside the first line, as a list's.
              crossAxisAlignment: largeText(context)
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                // From the edge its words begin where the question's do. Set in
                // under the question it has done so already.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: kit.bodyAtEdge(context)
                        ? kit.underMark(context)
                        : 0,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: kit.along(10)),
                      child: kit.signMark(
                        context,
                        StudioSign.printer,
                        who: 'pin',
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KitText(w.pagesAndMap, style: text.row),
                      KitText(
                        w.plateApproved(approved: step == 'approved'),
                        style: text.quiet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            kit.answers(context, [
              (w.sendNow, () => setState(() => sending = true)),
              if (step == 'asked') (w.askTrustFirst, () => crew.askTheTrust(m)),
            ]),
          ],
        ),
      },
    );
  }
}

/// The introduction, with what goes and what comes in its place.
class _IntroCard extends StatelessWidget {
  const _IntroCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context), w = context.words;
    final (:before, :after) = introductionLength(w);
    final settled = message.answer != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: kit.along(10),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            KitText(w.introductionTitle, style: text.name),
            KitText(w.wordsNow(before, after), style: text.quiet),
          ],
        ),
        SizedBox(height: kit.down(10)),
        KitText.rich(
          TextSpan(
            style: kit.open(text.body, 1.55),
            children: [
              for (final (cut, part) in introductionIn(w.language))
                if (!settled ||
                    cut == Cut.same ||
                    (cut == Cut.fresh) == (message.answer == Answer.kept))
                  TextSpan(
                    text: part,
                    style: settled
                        ? null
                        : switch (cut) {
                            Cut.same => null,
                            Cut.gone => TextStyle(
                              color: text.faint,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: text.faint,
                            ),
                            Cut.fresh => TextStyle(
                              color: text.good,
                              backgroundColor: text.goodGround,
                            ),
                          },
                  ),
            ],
          ),
        ),
        SizedBox(height: kit.down(14)),
        _YesNo(
          message,
          leaves: leaves,
          yes: w.keep,
          kept: w.shortTextStays,
          no: w.putBack,
          undone: w.oldTextBack,
        ),
      ],
    );
  }
}

/// The workshops' brief, line by line.
class _BriefCard extends StatelessWidget {
  const _BriefCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final old = w
        .text(message.before ?? c.planOf('workshops').brief)
        .split('\n');
    final next = w.text(shorterWorkshopBrief).split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: kit.down(14),
      children: [
        kit.change(context, [
          for (var i = 0; i < old.length; i++)
            if (i >= next.length || old[i] == next[i])
              RawCodeLine(old[i])
            else ...[
              RawCodeLine(old[i], change: RawLineChange.removed),
              RawCodeLine(next[i], change: RawLineChange.added),
            ],
        ]),
        _YesNo(
          message,
          leaves: leaves,
          yes: w.keep,
          kept: w.shortBriefStays,
          no: w.leaveIt,
          undone: w.briefLeft,
        ),
      ],
    );
  }
}

/// A project's hours: the bar in the teammates' colours, and who has how many.
class HoursOf extends StatelessWidget {
  const HoursOf(this.project, {super.key, this.people = false});

  final String project;

  /// Whether the teammates are listed with their pictures.
  final bool people;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words;
    final budget = c.planOf(project).budget, used = c.minutesOn(project);
    final left = budget - used, by = crew.hoursBy(project);
    final parts = kit.partsOf([for (final (_, minutes) in by) minutes]);
    final hours = [for (final (i, (who, _)) in by.indexed) (who, parts[i])];
    final figure = text.quiet.copyWith(color: text.faint);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final gap = kit.along(6);
            final free = KitText(
              w.budgetLeft(left),
              style: left >= 0 ? text.quiet : text.late(text.quiet),
            );
            final fits =
                textWidth(context, w.wholeHours(used), text.title) +
                    textWidth(context, w.ofBudget(budget), text.quiet) +
                    textWidth(context, w.budgetLeft(left), text.quiet) +
                    2 * gap <
                box.maxWidth;
            final line = Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: gap,
              children: [
                KitText(w.wholeHours(used), style: text.title),
                Expanded(child: Facts([w.ofBudget(budget)])),
                if (fits) free,
              ],
            );
            return fits
                ? line
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [line, free],
                  );
          },
        ),
        SizedBox(height: kit.down(10)),
        kit.hours(
          context,
          label: w.hoursUsed,
          say: w.wholeHours,
          shares: [
            for (final (who, minutes) in hours)
              StudioShare(crew.shortName(who), minutes, who: who),
          ],
          left: left > 0 ? (left, w.leftOver) : null,
        ),
        SizedBox(height: kit.down(12)),
        if (people)
          for (final (at, (who, minutes)) in hours.indexed)
            Padding(
              padding: EdgeInsets.symmetric(vertical: kit.down(5)),
              child: Row(
                spacing: kit.along(10),
                children: [
                  kit.quietFace(context, who, size: 28),
                  Expanded(
                    child: KitText(
                      c.personName(who),
                      style: text.quiet.copyWith(color: text.row.color),
                    ),
                  ),
                  kit.share(context, who, at),
                  SizedBox(
                    width: widestOf(
                      context,
                      [for (final (_, minutes) in hours) w.wholeHours(minutes)],
                      figure,
                      least: 34,
                    ),
                    child: KitText(
                      w.wholeHours(minutes),
                      textAlign: TextAlign.end,
                      style: figure,
                    ),
                  ),
                ],
              ),
            )
        else
          Wrap(
            spacing: kit.along(16),
            runSpacing: kit.down(6),
            children: [
              for (final (at, (who, minutes)) in hours.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: kit.along(6),
                  children: [
                    kit.share(context, who, at),
                    KitText(
                      '${crew.shortName(who)} ${w.wholeHours(minutes)}',
                      style: figure,
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// Maya's week, day by day.
class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = crew.c.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.down(12),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: kit.along(6),
          children: [
            KitText(
              w.duration(crew.weekOf('maya')),
              style: kit.text(context).title,
            ),
            Expanded(child: Facts([w.thisWeekSoFar])),
          ],
        ),
        kit.days(
          context,
          label: w.hoursThisWeek,
          names: [
            for (var i = 0; i < 5; i++)
              w.weekdayShort(addDays(mondayOf(studyToday), i)),
          ],
          minutes: crew.daysOf('maya').take(5).toList(),
          today: studyToday.weekday - 1,
        ),
      ],
    );
  }
}

/// Tasks an agent suggests: what, who and when, and one press to add them.
class _PlanCard extends StatelessWidget {
  const _PlanCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context), w = context.words;
    final plan = message.plan;
    final near = plan.every(
      (p) => p.due.difference(studyToday).inDays.abs() < 12,
    );
    String day(PlannedTask p) => near ? w.weekday(p.due) : w.shortDate(p.due);
    final width = widestOf(
      context,
      plan.map(day),
      text.quiet,
      least: near ? 44 : 60,
      gap: kit.along(12),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, planned) in plan.indexed) ...[
          if (i > 0) ?kit.rule(context),
          Padding(
            padding: EdgeInsets.only(
              top: i == 0 ? 0 : kit.between(8),
              bottom: i == plan.length - 1 ? 0 : kit.between(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: width,
                  child: KitText(day(planned), style: text.quiet),
                ),
                Expanded(
                  child: KitText(w.text(planned.title), style: text.row),
                ),
                SizedBox(width: kit.along(10)),
                kit.face(context, planned.who, size: 28),
              ],
            ),
          ),
        ],
        SizedBox(height: kit.down(14)),
        _YesNo(
          message,
          leaves: leaves,
          yes: w.addTasks(plan.length),
          kept: w.tasksAdded(plan.length),
        ),
      ],
    );
  }
}

/// Tuesday's two entries without a project: an agent's guess, to correct.
class _EntriesCard extends StatelessWidget {
  const _EntriesCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PickColumn(
          names: [for (final id in crew.entryProjects) c.projectName(id)],
          child: BesideAll(
            spacing: kit.along(10),
            underSpacing: kit.down(6),
            between: kit.between(8),
            rule: kit.rule(context),
            lines: [
              for (final (i, entry) in looseEntries.indexed)
                (
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KitText(w.text(entry.note), style: text.row),
                      KitText(
                        w.fromUntil(entry.start, entry.end),
                        style: text.quiet,
                      ),
                    ],
                  ),
                  message.answer == null
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: kit.pick<String>(
                            context,
                            label: w.projectOf(w.text(entry.note)),
                            value: crew.entryProjects[i],
                            options: [
                              for (final p in c.projects)
                                (p.id, c.projectName(p.id)),
                            ],
                            onChanged: (id) => crew.setEntry(i, id),
                          ),
                        )
                      : KitText(
                          c.projectName(crew.entryProjects[i]),
                          style: text.quiet,
                        ),
                ),
            ],
          ),
        ),
        SizedBox(height: kit.down(14)),
        _YesNo(message, leaves: leaves, yes: w.saveBoth, kept: w.bothSaved),
      ],
    );
  }
}

/// A reminder to a teammate, to read and change before it goes.
class _ReminderCard extends StatelessWidget {
  const _ReminderCard(this.message, {required this.leaves});

  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.down(12),
      children: [
        if (message.answer == null)
          kit.write(
            context,
            label: w.toSam,
            value: crew.reminder,
            lines: 2,
            onChanged: (text) => crew.reminder = text,
          )
        else
          KitText(crew.reminder, style: kit.text(context).reading),
        _YesNo(
          message,
          leaves: leaves,
          yes: w.send,
          kept: w.reminderSent,
          no: w.dontSend,
          undone: w.notSent,
        ),
      ],
    );
  }
}
