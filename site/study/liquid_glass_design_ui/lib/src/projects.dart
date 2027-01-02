part of '../stint_liquid_glass_design.dart';

extension _Projects on _WorkspaceState {
  /// The projects as Reminders lists its lists, or the team; on a Mac each with its facts in columns.
  Widget overview() {
    final team = c.projectView == ProjectView.team, table = GlassDevice.of(context) == GlassDevice.desktop && !largeText(context);
    return _Page(
      title: w.projects,
      most: table ? 1200 : 760,
      acts: [_SignKey(StudioSign.add, label: w.newProject, onPressed: newProject), ?searchAct],
      switches: StudioViews(
        label: w.projects,
        names: [w.projects, w.team],
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
      ),
      body: WhenReady(
        this,
        builder: (context) => switch ((team, table)) {
          (true, true) => const _TeamTable(),
          (true, false) => const TeamList(),
          (false, true) => const _ProjectTable(),
          (false, false) => const _ProjectList(),
        },
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  const _ProjectList();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [for (final project in c.everyProject) ?c.data.plans[project.id]];
    if (plans.isEmpty) {
      return kit.empty(context, title: w.nothingHere, act: w.newProject, sign: StudioSign.projects, onAct: context.host.newProject);
    }
    final under = plans.where((plan) => !plan.delivered).toList(), delivered = plans.where((plan) => plan.delivered).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kit.list(context, rows: [for (final plan in under) _ProjectLine(plan)]),
        if (delivered.isNotEmpty) kit.list(context, title: w.stageName(ProjectStage.delivered), rows: [for (final plan in delivered) ProjectRow(plan)]),
      ],
    );
  }
}

/// A project in the list: whose it is and how far, its hours against its budget in a thin bar, and how much in it waits for Maya.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final (_, hue) = _projectSign(context, id);
    return GlassListRow(
      leading: kit.projectMark(context, id),
      title: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(c.projectName(id))),
          if (needs > 0) _Count(needs, label: w.waitingForYou(needs)),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          Text(w.metaLine([w.stageName(plan.stage), w.usedOfBudget(used, plan.budget)])),
          ExcludeSemantics(
            child: SizedBox(
              height: 4,
              child: CustomPaint(
                painter: _Share(plan.budget == 0 ? 0 : used / plan.budget, _Ink.fill.at(context), (used > plan.budget ? _Ink.red : hue).at(context), Directionality.of(context)),
              ),
            ),
          ),
        ],
      ),
      accessory: GlassRowAccessory.chevron,
      onTap: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
    );
  }
}

/// The projects of a Mac's window: which stage each is in, until when it runs, who is on it, and its hours against its budget.
class _ProjectTable extends StatelessWidget {
  const _ProjectTable();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final plans = [for (final project in c.everyProject) ?c.data.plans[project.id]];
    if (plans.isEmpty) return const _ProjectList();
    return _InColumns(
      titles: [w.name, w.stage, w.due, w.people, w.budget],
      rows: [
        // What is delivered comes last, until the reader sorts them.
        for (final plan in [...plans.where((plan) => !plan.delivered), ...plans.where((plan) => plan.delivered)])
          (
            GlassTableRow(key: ValueKey(plan.project), onActivate: () => context.host.openRoom(plan.project), cells: _cells(context, plan)),
            by: [
              c.projectName(plan.project).toLowerCase(),
              plan.stage.index,
              plan.end,
              null,
              plan.budget == 0 ? 0.0 : c.minutesOn(plan.project) / plan.budget,
            ],
          ),
      ],
    );
  }

  static List<Widget> _cells(BuildContext context, ProjectPlan plan) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final (sign, hue) = _projectSign(context, id);
    final used = c.minutesOn(id), needs = crew.needsIn(id), over = used > plan.budget;
    return [
      _Named(_Disc(sign, hue.at(context), size: 24), c.projectName(id), end: needs > 0 ? _Count(needs, label: w.waitingForYou(needs)) : null),
      Text(w.stageName(plan.stage)),
      Text(w.dueDate(plan.end), semanticsLabel: [w.due, w.dueDate(plan.end)].join(w.listSeparator)),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: GlassAvatarGroup(
          size: 24,
          semanticLabel: [for (final who in plan.members) c.personName(who)].join(w.listSeparator),
          children: [for (final who in plan.members) _Face(who, size: 24)],
        ),
      ),
      _Used(
        plan,
        painter: _Share(plan.budget == 0 ? 0 : used / plan.budget, _Ink.fill.at(context), (over ? _Ink.red : hue).at(context), Directionality.of(context)),
      ),
    ];
  }
}

/// A project's hours against its budget, a bar before them. Where the column is narrow the figures stay whole: how far over it is goes, which the red
/// bar says too, and the bars are shorter, in every row alike.
class _Used extends StatelessWidget {
  const _Used(this.plan, {required this.painter});

  final ProjectPlan plan;
  final CustomPainter painter;

  static const _bar = 64.0, _least = 20.0, _gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.crew.c, w = c.words;
      String all(ProjectPlan plan) => w.usedOfBudget(c.minutesOn(plan.project), plan.budget);
      String short(ProjectPlan plan) => w.hoursOfBudget(c.minutesOn(plan.project), plan.budget);
      // The widest row decides.
      double roomBy(String Function(ProjectPlan plan) words) =>
          box.maxWidth - _gap - 1 - [for (final plan in c.data.plans.values) textWidth(context, words(plan), const TextStyle())].fold(0.0, math.max);
      final whole = roomBy(all) >= _bar, bar = whole ? _bar : math.min(_bar, roomBy(short));
      return Row(
        spacing: _gap,
        children: [
          if (bar >= _least) ExcludeSemantics(child: CustomPaint(size: Size(bar, 4), painter: painter)),
          Flexible(child: Text(whole ? all(plan) : short(plan), semanticsLabel: all(plan), overflow: TextOverflow.ellipsis)),
        ],
      );
    },
  );
}

/// The team of a Mac's window: what each does, is at, and has done this week. A press writes to them.
class _TeamTable extends StatelessWidget {
  const _TeamTable();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    _SortedRow row(String who, String now, [String? said]) => (
      GlassTableRow(
        key: ValueKey(who),
        onActivate: who == 'maya' ? null : () => host.message(who),
        cells: [
          _Named(_Face(who, size: 24), c.personName(who)),
          // Heard each says what its column's title says.
          Text(c.roleOf(who)),
          Text(now, semanticsLabel: said, overflow: TextOverflow.ellipsis),
          Text(w.duration(crew.weekOf(who)), semanticsLabel: w.weekHours(crew.weekOf(who))),
        ],
      ),
      by: [c.personName(who).toLowerCase(), c.roleOf(who).toLowerCase(), null, crew.weekOf(who)],
    );
    Task taskOf(AtWork run) => c.data.tasks.firstWhere((task) => task.id == run.task);
    final titles = [w.name, w.role, w.now, w.thisWeek];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InColumns(
          title: w.people,
          titles: titles,
          rows: [
            for (final person in team)
              switch (c.currentTask(person.id)) {
                final task? => row(person.id, w.text(task.title), w.nowOn(w.text(task.title))),
                null => row(person.id, w.noTimerRunning),
              },
          ],
        ),
        _InColumns(
          title: w.agentsTitle,
          titles: titles,
          rows: [
            for (final agent in agents)
              switch (crew.atWork.where((run) => run.who == agent.id).firstOrNull) {
                final run? => row(agent.id, w.text(taskOf(run).title), w.nowOn(w.text(taskOf(run).title))),
                null => row(agent.id, w.agentState(crew.stateOf(agent.id))),
              },
          ],
        ),
      ],
    );
  }
}

/// A row of a table, and what each of its columns sorts by; null where a column doesn't sort.
typedef _SortedRow = (GlassTableRow row, {List<Comparable<Object>?> by});

/// A table on a card, as the hours of the report are. A click on a title sorts the rows by it, another one the other way round.
class _InColumns extends StatefulWidget {
  const _InColumns({this.title, required this.titles, required this.rows});

  final String? title;
  final List<String> titles;
  final List<_SortedRow> rows;

  @override
  State<_InColumns> createState() => _InColumnsState();
}

class _InColumnsState extends State<_InColumns> {
  int? _by;
  bool _up = true;

  List<GlassTableRow> get _rows {
    final by = _by, rows = widget.rows.indexed.toList();
    if (by != null) {
      rows.sort((a, b) {
        final way = a.$2.by[by]!.compareTo(b.$2.by[by]!);
        // Rows that are alike keep their order.
        return way == 0 ? a.$1 - b.$1 : (_up ? way : -way);
      });
    }
    return [for (final (_, (row, by: _)) in rows) row];
  }

  void _sort(int column, bool up) => setState(() {
    _by = column;
    _up = up;
  });

  @override
  Widget build(BuildContext context) => GlassListSection(
    margin: EdgeInsets.zero,
    header: stintText(widget.title),
    children: [
      Padding(
        // Its rows keep a card's room beside their words themselves.
        padding: EdgeInsets.symmetric(vertical: _inset(context).top),
        child: LayoutBuilder(
          builder: (context, box) {
            final share = box.maxWidth / widget.titles.length;
            // Beside its sign a name needs more room than the rest where a window is narrow.
            final names = math.min(share * 1.4, MediaQuery.textScalerOf(context).scale(210));
            return GlassTable(
              background: false,
              sortColumnIndex: _by,
              sortAscending: _up,
              columns: [
                for (final (i, title) in widget.titles.indexed)
                  GlassTableColumn(
                    label: _ColumnTitle(title, sorted: i == _by),
                    width: i == 0 && names > share ? names : null,
                    onSort: widget.rows.every((row) => row.by[i] != null) ? _sort : null,
                  ),
              ],
              rows: _rows,
            );
          },
        ),
      ),
    ],
  );
}

/// What a table's column is called: with a Mac's sizes as large as what stands under it, and told from that by its grey.
class _ColumnTitle extends StatelessWidget {
  const _ColumnTitle(this.title, {this.sorted = false});

  final String title;
  final bool sorted;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: GlassDevice.of(context) == GlassDevice.desktop ? TextStyle(fontSize: 13, fontWeight: sorted ? FontWeight.w600 : FontWeight.w500, color: _Ink.secondary.at(context)) : null,
  );
}

/// A sign and a name, the first of a table's row.
class _Named extends StatelessWidget {
  const _Named(this.sign, this.name, {this.end});

  final Widget sign;
  final String name;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      ExcludeSemantics(child: sign),
      Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
      ?end,
    ],
  );
}

/// How much of something is used, as a thin line.
class _Share extends CustomPainter {
  const _Share(this.share, this.track, this.ink, this.way);

  final double share;
  final Color track, ink;
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) {
    final all = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)), wide = math.max(size.height, size.width * share.clamp(0, 1));
    canvas.drawRRect(all, Paint()..color = track);
    if (share <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(way == TextDirection.rtl ? size.width - wide : 0, 0, wide, size.height), Radius.circular(size.height / 2)),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_Share old) => old.share != share || old.ink != ink || old.track != track || old.way != way;
}
