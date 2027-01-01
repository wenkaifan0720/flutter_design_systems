import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'cards.dart';
import 'edges.dart';
import 'faces.dart';
import 'kit.dart';
import 'places.dart';
import 'plates.dart';
import 'studio.dart';
import 'talk.dart';

enum RoomView { talk, tasks, files, about }

/// The rooms of the projects, over the [overview] of them all.
Widget roomsPlace(StudioHost host, {required Widget Function() overview}) =>
    PlaceThatOpens(
      key: const ValueKey(Place.projects),
      host: host,
      opened: () => host.c.openedProject,
      close: () => host.c.openProject(null),
      list: overview,
      page: (id, back) => RoomPage(id, onBack: back),
    );

/// A project is a room: the talk of the people and agents on it, its tasks, its
/// files, and what it is about.
class RoomPage extends StatefulWidget {
  const RoomPage(this.project, {super.key, this.onBack});

  final String project;
  final VoidCallback? onBack;

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  late RoomView view = context.host.roomViews[widget.project] ?? RoomView.talk;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final id = widget.project;
    if (c.data.plans[id] == null) return const SizedBox.shrink();
    final plan = c.planOf(id), room = crew.roomOf(id);
    final needs = crew.needsIn(id);
    return LayoutBuilder(
      builder: (context, box) {
        // Where there is room, what the project is about stands beside the
        // talk; elsewhere it is a view of its own.
        final beside = kit.hasRoomBeside(
          context,
          box.maxWidth,
          fits: box.maxWidth >= 920 && !largeText(context),
        );
        final views = [
          for (final view in RoomView.values)
            if (view != RoomView.about || !beside) view,
        ];
        final view = views.contains(this.view) ? this.view : RoomView.talk;
        Widget page(Widget body) => PageEdges(
          child: kit.talkPage(
            context,
            mark: kit.projectMark(context, id),
            title: c.projectName(id),
            facts: [c.clientName(plan.client), w.stageName(plan.stage)],
            back: widget.onBack,
            act: view == RoomView.tasks && kit.newTaskInBar
                ? kit.signButton(
                    context,
                    StudioSign.add,
                    w.newTask,
                    () => context.host.create(project: id),
                  )
                : null,
            views: StudioViews(
              label: c.projectName(id),
              names: [
                for (final view in views)
                  switch (view) {
                    RoomView.talk => w.talk,
                    RoomView.tasks => w.tasks,
                    RoomView.files => w.files,
                    RoomView.about => w.aboutIt,
                  },
              ],
              open: views.indexOf(view),
              onChanged: (i) => setState(
                () => this.view = context.host.roomViews[id] = views[i],
              ),
              badges: {
                // It stays as its view opens: what stands after it would move.
                if (needs > 0 && !context.isPhone)
                  1: (needs, w.waitingForYou(needs)),
              },
            ),
            scroll: view != RoomView.talk,
            body: body,
          ),
        );
        // One call for every view, so that its tabs stay as it changes.
        return kit.sided(
          context,
          page: page,
          together: (talk, facts) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: PagePart(child: talk)),
              SizedBox(
                width: 328,
                child: PagePart(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.only(
                      start: kit.along(24),
                      top: kit.down(4),
                      bottom: kit.down(32),
                    ),
                    clipBehavior: Clip.none,
                    child: facts,
                  ),
                ),
              ),
            ],
          ),
          body: switch (view) {
            RoomView.talk => TalkView(
              room,
              key: ValueKey(room.id),
              beside: beside,
            ),
            RoomView.tasks => _RoomTasks(id),
            RoomView.files => _RoomFiles(id),
            RoomView.about => Measured(child: RoomFacts(id, whole: true)),
          },
          side: beside && (view == RoomView.talk || kit.sideStays)
              ? RoomFacts(id)
              : null,
        );
      },
    );
  }
}

/// What a project is about: its brief, how far it is, and whose hours went into
/// it. The pencil changes it.
class RoomFacts extends StatelessWidget {
  const RoomFacts(this.project, {super.key, this.whole = false});

  final String project;

  /// Whether the brief stands in full rather than in its first lines.
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words;
    final plan = c.planOf(project), next = plan.stage.next;
    final brief = c.briefOf(project).trim();
    final until = c.budgetUntil(project);
    final short = until != null && until.isBefore(plan.end);
    final helped = crew
        .agentsHoursOn(project)
        .fold(0, (sum, agent) => sum + agent.$2);
    void move() {
      c.advanceStage(project);
      context.host.say(
        context,
        '${c.projectName(project)}: ${w.stageName(next!)}',
        undo: () => c.setPlan(plan),
      );
    }

    return kit.card(
      context,
      StudioCard.facts,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          kit.factsHead(
            context,
            w.aboutIt,
            act: kit.signButton(
              context,
              StudioSign.edit,
              w.editProject,
              () => context.host.editProject(project),
              small: true,
            ),
          ),
          SizedBox(height: kit.down(6)),
          KitText(
            brief.isEmpty ? w.noBriefYet : brief,
            style: text.quiet.copyWith(color: text.faint),
            maxLines: whole ? null : 9,
            overflow: whole ? null : TextOverflow.ellipsis,
          ),
          SizedBox(height: kit.down(20)),
          kit.steps(
            context,
            names: [
              for (final stage in ProjectStage.values) w.stageName(stage),
            ],
            now: plan.stage.index,
          ),
          SizedBox(height: kit.down(6)),
          Facts([w.daySpan(plan.start, plan.end)]),
          if (next != null) ...[
            SizedBox(height: kit.down(12)),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: kit.button(context, w.moveTo(next), move, small: true),
            ),
          ],
          SizedBox(height: kit.between(18)),
          kit.factsHead(context, w.hoursSeries, next: true),
          SizedBox(height: kit.down(10)),
          HoursOf(project, people: true),
          if (helped > 0)
            Padding(
              padding: EdgeInsets.only(top: kit.down(8)),
              child: Facts([w.agentsHelped(helped)]),
            ),
          if (until != null && !plan.delivered)
            Padding(
              padding: EdgeInsets.only(top: kit.down(8)),
              child: KitText(
                w.budgetUntil(until, short: short),
                style: short ? text.late(text.quiet) : text.quiet,
              ),
            ),
        ],
      ),
    );
  }
}

/// A project's tasks by their state, what waits for Maya first.
class _RoomTasks extends StatelessWidget {
  const _RoomTasks(this.project);

  final String project;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words;
    final tasks = {
      for (final stage in const [
        Stage.needsYou,
        Stage.working,
        Stage.todo,
        Stage.done,
      ])
        stage: [
          for (final task in c.data.tasks)
            if (task.project == project && crew.stageOf(task) == stage) task,
        ]..sort((a, b) => a.due.compareTo(b.due)),
    };
    Widget told(Stage stage, Widget list) =>
        stage == Stage.done ? kit.settled(list) : list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.apart(20),
      children: [
        if (!kit.newTaskInBar)
          kit.over(
            KitText(
              w.openTaskCount(c.openTasksIn(project)),
              style: text.small.copyWith(color: text.faint),
            ),
            kit.button(
              context,
              w.newTask,
              () => context.host.create(project: project),
              sign: kit.sign(StudioSign.add),
            ),
          ),
        if (tasks.values.every((of) => of.isEmpty))
          kit.empty(context, title: w.noTasks)
        else
          for (final MapEntry(key: stage, value: of) in tasks.entries)
            if (of.isNotEmpty)
              told(
                stage,
                kit.list(
                  context,
                  title: w.taskStage(stage),
                  aside: w.number(of.length),
                  rows: [
                    for (final task in of)
                      SaysHowFar(
                        task.id,
                        builder: (context) => kit.row(
                          context,
                          leading: kit.state(workOf(stage)),
                          title: w.text(task.title),
                          facts: crew.doingOf(task.id) ?? w.shortDate(task.due),
                          act: GiveTo(task),
                          onPressed: () =>
                              context.host.open(task, from: project),
                        ),
                      ),
                  ],
                ),
              ),
      ],
    );
  }
}

/// A project in a list: how far it is, or when it was delivered, and its hours.
class ProjectRow extends StatelessWidget {
  const ProjectRow(this.plan, {super.key});

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final id = plan.project, unread = crew.roomOf(id).unread;
    return kit.row(
      context,
      leading: kit.projectMark(context, id, small: true),
      title: c.projectName(id),
      facts: w.metaLine([
        if (plan.delivered) w.shortDate(plan.end) else w.stageName(plan.stage),
        w.usedOfBudget(c.minutesOn(id), plan.budget),
      ]),
      trailing: unread > 0 ? kit.badge(unread, w.unreadCount(unread)) : null,
      onPressed: () => context.host.openRoom(id),
    );
  }
}

/// The mark of a task in [stage].
RawWorkState workOf(Stage stage) => switch (stage) {
  Stage.todo => RawWorkState.waiting,
  Stage.working => RawWorkState.working,
  Stage.needsYou => RawWorkState.needsYou,
  Stage.done => RawWorkState.done,
};

/// Who does a task; a press gives it to somebody else.
class GiveTo extends StatelessWidget {
  const GiveTo(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final who = task.assignee;
    return Builder(
      builder: (anchor) => kit.press(
        context,
        label: w.whoDoesIt(c.personName(who)),
        onPressed: () async {
          final to = await kit.menu<String>(
            anchor,
            label: w.giveTo,
            choices: [
              for (final (group, ids) in [
                (w.agentsTitle, [for (final agent in agents) agent.id]),
                (w.people, [for (final person in team) person.id]),
              ])
                for (final id in ids)
                  StudioChoice(
                    id,
                    c.personName(id),
                    leading: kit.quietFace(context, id, size: 24),
                    chosen: id == who,
                    group: id == ids.first ? group : null,
                  ),
            ],
          );
          if (to != null) await crew.give(task, to);
        },
        child: kit.face(context, who, size: 28),
      ),
    );
  }
}

/// A project's files in their folders, and the one chosen beside them.
class _RoomFiles extends StatefulWidget {
  const _RoomFiles(this.project);

  final String project;

  @override
  State<_RoomFiles> createState() => _RoomFilesState();
}

class _RoomFilesState extends State<_RoomFiles> {
  late final files = context.host.crew.filesOf(widget.project);
  late ProjectFile? chosen = files.firstOrNull;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, w = context.words;
    if (files.isEmpty) {
      return kit.empty(context, title: w.noAttachments, body: w.noFilesHelp);
    }
    if (MediaQuery.sizeOf(context).width < 900 || largeText(context)) {
      return _list(context);
    }
    final tree = kit.along(360);
    return LayoutBuilder(
      builder: (context, box) {
        // Beside a list of projects a window may leave the file no room to be read
        // in.
        if (box.maxWidth < tree + kit.gutter + 280) return _list(context);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kit.gutter,
          children: [
            SizedBox(
              width: tree,
              child: PagePart(
                child: kit.files(
                  context,
                  files,
                  chosen: chosen!,
                  onChosen: (file) => setState(() => chosen = file),
                ),
              ),
            ),
            Expanded(
              child: PagePart(child: FileCard(chosen!, key: ValueKey(chosen))),
            ),
          ],
        );
      },
    );
  }

  /// The files by their folders; a press opens one.
  Widget _list(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.apart(20),
      children: [
        for (final folder in {for (final file in files) file.folder})
          kit.list(
            context,
            title: w.text(folder),
            rows: [
              for (final file in files)
                if (file.folder == folder)
                  kit.row(
                    context,
                    leading: kit.signMark(context, fileSign(file.kind)),
                    title: w.text(file.name),
                    facts: [
                      crew.shortName(file.who),
                      crew.stamp(file.at),
                    ].join(w.dot),
                    opensHere: true,
                    onPressed: () => _open(context, file),
                  ),
            ],
          ),
      ],
    );
  }

  static void _open(BuildContext context, ProjectFile file) {
    final kit = context.kit, w = context.host.w;
    if (plateOf(file) case final i?) {
      kit.showPictures(context, platesIn(w), i);
      return;
    }
    kit.sheet<void>(
      context,
      title: w.text(file.name),
      builder: (_) => [FileCard(file, bare: true)],
    );
  }
}

StudioSign fileSign(FileKind kind) => switch (kind) {
  FileKind.text => StudioSign.text,
  FileKind.map => StudioSign.map,
  FileKind.plate => StudioSign.picture,
  FileKind.sheet => StudioSign.sheet,
};

/// A file: what it shows, who added it and when.
class FileCard extends StatelessWidget {
  const FileCard(this.file, {super.key, this.bare = false});

  final ProjectFile file;

  /// Without its name and a card of its own: in a sheet.
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, w = context.words, plate = plateOf(file);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.down(16),
      children: [
        if (plate != null)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: kit.picture(context, platesIn(w), plate),
          )
        else if (file.name == introductionFile)
          kit.well(
            context,
            KitText(
              introductionText(w.language),
              style: kit.open(text.reading, 1.55),
            ),
            padding: const EdgeInsets.all(18),
          )
        else
          kit.well(
            context,
            kit.sign(fileSign(file.kind), size: 40, color: text.faint),
            padding: const EdgeInsets.symmetric(vertical: 44),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kit.down(2),
          children: [
            if (!bare)
              Semantics(
                header: true,
                child: KitText(w.text(file.name), style: text.title),
              ),
            Facts([
              w.fileFrom(crew.c.personName(file.who)),
              crew.stamp(file.at),
            ]),
          ],
        ),
      ],
    );
    return bare ? content : kit.card(context, StudioCard.file, content);
  }
}
