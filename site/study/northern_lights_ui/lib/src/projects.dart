part of '../stint_northern_lights.dart';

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

/// A project at a glance: whose it is, how much of its budget is used, how far it
/// is and who is on it. The sky comes up in it while an agent is at work there, or
/// Maya.
class _ProjectPanel extends StatelessWidget {
  const _ProjectPanel(this.plan, {required this.beside});

  final ProjectPlan plan;

  /// Whether the faces stand beside the stage, not under it.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final colors = context.aurora.colors;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final over = used > plan.budget;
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
        w.stageName(plan.stage),
        '${w.due} ${w.shortDate(plan.end)}',
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => _Pressed(
        states,
        child: _Panel(
          sky: _skyOver(context, (task) => task.project == id),
          low: true,
          padding: const EdgeInsets.all(_panelInset),
          states: states,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: AuroraIcon(
                      _signOf(context, id),
                      size: 24,
                      color: colors.inkMuted,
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
                style: text.quiet.copyWith(color: over ? colors.danger : null),
              ),
              const SizedBox(height: 24),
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
