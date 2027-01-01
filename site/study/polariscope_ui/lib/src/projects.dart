part of '../stint_polariscope.dart';

extension _Projects on _WorkspaceState {
  /// The projects, a panel for each, or the team.
  Widget overview() => _Page(
    bar: _Bar(
      title: w.projects,
      acts: [
        ?searchAct,
        // A phone begins one beside its bar.
        if (!context.isPhone)
          kit.button(
            context,
            w.newProject,
            newProject,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: KeyedSubtree(
        key: projectTabs,
        child: kit.views(
          context,
          StudioViews(
            label: w.projects,
            names: [w.projects, w.team],
            open: c.projectView.index,
            onChanged: (i) => c.showProjects(ProjectView.values[i]),
          ),
        ),
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectPanels(),
    ),
  );
}

/// The room round what stands in a project's panel.
const _panelInset = 24.0;

/// The projects under way, side by side; the ones delivered in a list under them.
class _ProjectPanels extends StatelessWidget {
  const _ProjectPanels();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    if (plans.isEmpty) {
      return kit.empty(
        context,
        title: w.nothingHere,
        act: w.newProject,
        sign: StudioSign.project,
        onAct: context.host.newProject,
      );
    }
    final under = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth ~/ (290 * scale)).clamp(1, 3);
        // The faces stand beside the stage in every panel, or under it in all.
        final text = kit.text(context);
        final beside = besideInAll(
          context,
          room: (box.maxWidth - 20 * (across - 1)) / across - 2 * _panelInset,
          spacing: 12,
          cards: [
            for (final plan in under)
              (
                words: [
                  (w.stageName(plan.stage), text.row),
                  ('${w.due} ${w.shortDate(plan.end)}', text.quiet),
                ],
                end: _handsOf(context, plan.project).widthFor(4),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            for (var from = 0; from < under.length; from += across)
              StintColumns(
                minWidth: 1,
                spacing: 20,
                children: [
                  for (var i = from; i < from + across; i++)
                    i < under.length
                        ? _ProjectPanel(under[i], beside: beside)
                        : const SizedBox.shrink(),
                ],
              ),
            if (delivered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: kit.list(
                  context,
                  title: w.stageName(ProjectStage.delivered),
                  rows: [for (final plan in delivered) ProjectRow(plan)],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// How much is asked of a project's budget: at 1 it won't last to the project's
/// end at the pace of the last weeks, or is gone.
double _strainOf(StintController c, ProjectPlan plan) {
  if (c.overBudget(plan.project)) return 1;
  final until = c.budgetUntil(plan.project);
  if (until == null) return 0;
  final lasts = until.difference(studyToday).inDays;
  final needed = plan.end.difference(studyToday).inDays;
  // With two fifths to spare it bears nothing.
  return lasts <= 0 ? 1 : (2.5 * needed / lasts - 1.5).clamp(0, 1);
}

/// A project at a glance: whose it is, how much of its budget is used, how long
/// that lasts, how far it is and who is on it. The bands in it are the strain on
/// its budget.
class _ProjectPanel extends StatelessWidget {
  const _ProjectPanel(this.plan, {required this.beside});

  final ProjectPlan plan;

  /// Whether the faces stand beside the stage, not under it.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final colors = context.polar.colors;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final over = used > plan.budget, until = c.budgetUntil(id);
    final lasts = until == null
        ? null
        : w.budgetUntil(until, short: until.isBefore(plan.end));
    final stage = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(w.stageName(plan.stage), style: text.row),
        Text('${w.due} ${w.shortDate(plan.end)}', style: text.quiet),
      ],
    );
    return RawButton(
      onPressed: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        c.clientName(plan.client),
        w.usedOfBudget(used, plan.budget),
        ?lasts,
        w.stageName(plan.stage),
        '${w.due} ${w.shortDate(plan.end)}',
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => _Pressed(
        states,
        child: _Piece(
          load: _strainOf(c, plan),
          focused: states.contains(WidgetState.focused),
          padding: const EdgeInsets.all(_panelInset),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: PolariscopeIcon(
                          _signOf(context, id),
                          size: 24,
                          color: colors.inkSoft,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.projectName(id), style: text.title),
                            Text(c.clientName(plan.client), style: text.quiet),
                          ],
                        ),
                      ),
                      if (needs > 0) _Count(needs),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _Track(
                    spent: used.toDouble(),
                    estimate: math.max(used, plan.budget).toDouble(),
                    mark: over ? plan.budget.toDouble() : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    w.usedOfBudget(used, plan.budget),
                    style: text.quiet.copyWith(
                      color: over ? colors.danger : null,
                    ),
                  ),
                  if (lasts != null) Text(lasts, style: text.quiet),
                  const SizedBox(height: 24),
                ],
              ),
              if (beside)
                WordsAndTeam(words: stage, team: _handsOf(context, id))
              else ...[
                stage,
                const SizedBox(height: 12),
                _handsOf(context, id),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Who works on [project].
TeamFaces _handsOf(BuildContext context, String project) {
  final size = 28 * context.kit.faceGrowth(context);
  return TeamFaces(
    ['maya', ...context.crew.roomOf(project).members],
    size: size,
    gap: 6,
    face: (who) => _Face(who, size: size),
    more: (count) => _Face.more(count, size: size),
  );
}
