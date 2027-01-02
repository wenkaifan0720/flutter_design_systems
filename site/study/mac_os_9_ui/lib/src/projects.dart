part of '../stint_mac_os_9.dart';

extension _Projects on _WorkspaceState {
  /// The projects as folders, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        _IconAct(
          icon: MacOs9Icons.add,
          label: w.newProject,
          act: newProject,
          bare: true,
        )
      else
        kit.button(
          context,
          w.newProject,
          newProject,
          sign: kit.sign(StudioSign.add),
        ),
      ?searchAct,
    ],
    views: StudioViews(
      label: w.projects,
      names: [w.projects, w.team],
      open: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _Folders(),
    ),
  );
}

/// The projects under way as folders in an icon view, the ones delivered in a
/// list under them.
class _Folders extends StatelessWidget {
  const _Folders();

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
        final width = box.maxWidth / StintTextSize.of(context);
        final across = math.min(
          under.length,
          width >= 560
              ? 3
              : width >= 400
              ? 2
              : 1,
        );
        final gap = context.px(10);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.px(14),
          children: [
            if (under.isNotEmpty)
              Wrap(
                runSpacing: gap,
                children: [
                  // The folders of a row are all as high as the highest.
                  for (var first = 0; first < under.length; first += across)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: gap,
                        children: [
                          for (final plan in under.skip(first).take(across))
                            SizedBox(
                              width:
                                  ((box.maxWidth - gap * (across - 1)) / across)
                                      .floorToDouble(),
                              child: _Project(plan),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            if (delivered.isNotEmpty)
              kit.list(
                context,
                title: w.stageName(ProjectStage.delivered),
                rows: [for (final plan in delivered) ProjectRow(plan)],
              ),
          ],
        );
      },
    );
  }
}

/// A project as a folder, its name under it as an icon's is, then how full it is
/// and who is on it.
class _Project extends StatelessWidget {
  const _Project(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.look.textTheme, colors = context.look.colors;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final name = c.projectName(id), over = used > plan.budget;
    final quiet = t.caption.copyWith(color: colors.secondaryText);
    return RawButton(
      onPressed: () => context.host.openRoom(id),
      mouseCursor: SystemMouseCursors.basic,
      semanticLabel: [
        name,
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      child: const SizedBox.shrink(),
      builder: (context, states, _) {
        final pressed = states.contains(WidgetState.pressed);
        return ExcludeSemantics(
          child: MacOs9Paint(
            painter: (canvas) {
              final width = canvas.width, height = canvas.height;
              canvas
                ..rect(
                  0,
                  0,
                  width,
                  height,
                  pressed ? colors.selection : colors.list,
                )
                ..outline(
                  0,
                  0,
                  width,
                  height,
                  states.contains(WidgetState.focused)
                      ? colors.focus
                      : colors.shades[8],
                );
            },
            child: Padding(
              padding: EdgeInsets.all(context.px(12)),
              child: Column(
                spacing: context.px(8),
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _Folder(id),
                      if (needs > 0)
                        PositionedDirectional(
                          top: -context.px(4),
                          end: -context.px(12),
                          child: _Count(needs),
                        ),
                    ],
                  ),
                  Column(
                    spacing: context.px(1),
                    children: [
                      KitText(
                        name,
                        textAlign: TextAlign.center,
                        style: t.body.copyWith(color: colors.text),
                      ),
                      KitText(
                        [
                          c.clientName(plan.client),
                          w.stageName(plan.stage),
                        ].join(w.dot),
                        textAlign: TextAlign.center,
                        style: quiet,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: context.px(4),
                    children: [
                      MacOs9ProgressBar(
                        value: (used / math.max(1, plan.budget)).clamp(0, 1),
                      ),
                      KitText(
                        w.usedOfBudget(used, plan.budget),
                        textAlign: TextAlign.center,
                        style: over
                            ? quiet.copyWith(color: colors.error)
                            : quiet,
                      ),
                    ],
                  ),
                  TeamFaces(
                    ['maya', ...crew.roomOf(id).members],
                    size: context.px(24),
                    gap: context.px(4),
                    face: (who) => _Face(who, size: 24),
                    more: (count) => _Face.more(count, size: 24),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
