part of '../stint_carbon.dart';

const _icons = {
  StudioSign.add: CarbonIcons.add,
  StudioSign.back: CarbonIcons.arrowLeft,
  StudioSign.close: CarbonIcons.close,
  StudioSign.check: CarbonIcons.checkmark,
  StudioSign.again: CarbonIcons.renew,
  StudioSign.more: CarbonIcons.overflowMenuVertical,
  StudioSign.edit: CarbonIcons.edit,
  StudioSign.delete: CarbonIcons.trashCan,
  StudioSign.move: CarbonIcons.folderMoveTo,
  StudioSign.complete: CarbonIcons.checkmarkOutline,
  StudioSign.selectSeveral: CarbonIcons.listChecked,
  StudioSign.picked: CarbonIcons.checkboxChecked,
  StudioSign.notPicked: CarbonIcons.checkbox,
  StudioSign.filters: CarbonIcons.filter,
  StudioSign.play: CarbonIcons.play,
  StudioSign.pause: CarbonIcons.pause,
  StudioSign.printer: CarbonIcons.printer,
  StudioSign.tour: CarbonIcons.help,
  StudioSign.chat: CarbonIcons.chat,
  StudioSign.project: CarbonIcons.folder,
  StudioSign.task: CarbonIcons.task,
  StudioSign.entry: CarbonIcons.time,
  StudioSign.write: CarbonIcons.edit,
  StudioSign.talks: CarbonIcons.chat,
  StudioSign.folder: CarbonIcons.folder,
  StudioSign.text: CarbonIcons.document,
  StudioSign.map: CarbonIcons.location,
  StudioSign.picture: CarbonIcons.image,
  StudioSign.sheet: CarbonIcons.dataTable,
  StudioSign.today: CarbonIcons.dashboard,
  StudioSign.tasks: CarbonIcons.task,
  StudioSign.projects: CarbonIcons.folder,
  StudioSign.time: CarbonIcons.time,
  StudioSign.chats: CarbonIcons.chat,
  StudioSign.settings: CarbonIcons.settings,
  StudioSign.open: CarbonIcons.radioButton,
  StudioSign.light: CarbonIcons.light,
  StudioSign.dark: CarbonIcons.asleep,
};

/// Stint's pages in Carbon's parts: tables and tiles on its layers, square, with
/// a line where two things meet.
class _CarbonKit extends StudioKit {
  const _CarbonKit();

  // Room.

  @override
  double get gutter => 32;
  @override
  double get bare => 16;
  @override
  double get columnGap => 16;
  @override
  double get markGap => 16;
  @override
  double underMark(BuildContext context) => 48;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.type, c = context.colors;
    return StudioText(
      title: t.heading04,
      name: t.headingCompact01,
      row: t.bodyCompact01,
      body: t.body01,
      reading: t.body01,
      quiet: t.label01,
      small: t.label01.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.headingCompact01,
      faint: c.textHelper,
      good: c.tagColorGreen,
      goodGround: c.tagBackgroundGreen,
      bad: c.textError,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      CarbonIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      Builder(
        builder: (context) => _Square(
          _icons[sign]!,
          ground: context.colors.layerAccent01,
          ink: context.colors.iconPrimary,
        ),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      // Carbon's pictures are 24, 32, 48 and 64 wide.
      _Face(
        who,
        size: size >= 30 && size < 40
            ? 32
            : size < 30
            ? 24
            : size,
      );

  /// Two of them have the room of one.
  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => super.faces(context, members, size: size == 36 ? 32 : size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, size: small ? 24 : 32);

  @override
  double get faceOverMarks => 24;

  /// The room beside a sign in its key: at a line's end the sign ends there.
  @override
  double get signInset => 12;

  /// The room beside a face in its slot.
  @override
  double get faceInset => 8;

  @override
  Color? nameColor(BuildContext context, String who) => null;

  /// Carbon's AI label stands beside the name over what an agent has written.
  @override
  Widget wrote(BuildContext context, String who, Widget name) =>
      agentOf(who) == null
      ? name
      : Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 8,
          children: [
            Flexible(child: name),
            const _AiLabel(),
          ],
        );

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: ColoredBox(color: _faceColor(context, who)),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      CarbonWorkMark(state: state, size: size ?? 16, semanticLabel: label);

  @override
  Widget badge(int count, String label) => Semantics(
    label: label,
    excludeSemantics: true,
    child: CarbonBadge(count: count),
  );

  @override
  Widget count(BuildContext context, int value) => CarbonCounter(
    value: value,
    format: (value) => context.words.number(value.round()),
    textStyle: text(context).small,
  );

  // A page.

  @override
  Widget page(
    BuildContext context, {
    required String title,
    VoidCallback? back,
    List<Widget> acts = const [],
    bool whole = false,
    bool scroll = true,
    Widget? footer,
    required Widget body,
  }) => _Page(
    title: title,
    back: back,
    acts: acts,
    scroll: scroll,
    footer: footer,
    body: body,
  );

  @override
  Widget talkPage(
    BuildContext context, {
    required Widget mark,
    required String title,
    required List<String> facts,
    required StudioViews views,
    Widget? act,
    VoidCallback? back,
    required bool scroll,
    required Widget body,
  }) => _Page(
    title: title,
    facts: context.isPhone ? facts.lastOrNull : facts.join(context.words.dot),
    mark: mark,
    back: back,
    acts: [?act],
    views: views.names.length > 1
        ? this.views(context, views, wide: true)
        : null,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      CarbonPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  /// The views of a page are tabs.
  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words, type = context.type.headingCompact01;
    final named = [
      for (final (i, name) in views.names.indexed)
        switch ((views.badges[i], views.counts)) {
          ((final count, _), _) => '$name (${w.number(count)})',
          (null, final counts?) => '$name ${counts[i]}',
          _ => name,
        },
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final count = named.length, room = box.maxWidth;
        double least(List<String> names) =>
            names.fold(0, (sum, name) => sum + textWidth(context, name, type));
        // A phone's fill the line: with one width where all of them have room, else
        // each as wide as its name needs, and the narrowest phones leave the counts
        // out. What doesn't fit then scrolls.
        var names = named;
        CarbonStyle? style;
        if (context.isPhone) {
          final each = (room / count).floorToDouble();
          if (names.every(
            (name) => textWidth(context, name, type) + 33 <= each,
          )) {
            style = CarbonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(each, context.look.fieldHeight),
              ),
            );
          } else {
            double beside(List<String> names) =>
                (room - least(names) - .1) / (2 * count);
            if (beside(names) < 8) names = views.names;
            if (beside(names) >= 8) {
              style = CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: beside(names), vertical: 4),
                ),
              );
            } else {
              names = named;
            }
          }
        }
        return CarbonTabBar<int>(
          semanticLabel: views.label,
          value: views.open,
          onChanged: views.onChanged,
          style: style,
          tabs: [
            for (final (i, name) in names.indexed)
              CarbonSegment(
                value: i,
                label: name,
                semanticLabel: switch (views.badges[i]) {
                  (_, final said) => [
                    views.names[i],
                    said,
                  ].join(w.listSeparator),
                  null => named[i],
                },
              ),
          ],
        );
      },
    );
  }

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    StudioCard.message => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SizedBox(
        width: double.infinity,
        child: _Tile(child: child),
      ),
    ),
    _ => _Tile(child: child),
  };

  @override
  bool get chatsHaveSide => false;

  /// The questions are rows of one table, each open on its answers.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const _Rule(),
      _AiLight(
        // Its room hears a press beside a sign that ends on the edge.
        child: StintRoom(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: child,
        ),
      ),
    ],
  );

  /// In the register who asks, the question, where and when stand in its
  /// columns; the answers under the question.
  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => LayoutBuilder(
    builder: (context, box) {
      if (!_WorkCells.fit(context, box.maxWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 16,
              children: [
                face(context, who),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(question, style: this.text(context).name),
                      Facts(facts),
                    ],
                  ),
                ),
                toEdge(context, signInset, open),
              ],
            ),
            const SizedBox(height: 12),
            CarbonLayer(level: 1, child: _On(_Ground.card, child: body)),
          ],
        );
      }
      final text = this.text(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WorkCells(
            who: who,
            what: Text(question, style: text.name),
            where: Text(
              facts.length > 2 ? facts[1] : '',
              style: text.row,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            time: Text(facts.last, style: text.small),
            end: toEdge(context, signInset, open),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: _WorkCells.before,
              top: 8,
            ),
            child: CarbonLayer(level: 1, child: _On(_Ground.card, child: body)),
          ),
        ],
      );
    },
  );

  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) => LayoutBuilder(
    builder: (context, box) {
      final [_, project, ...done] = facts.split(context.words.dot);
      final text = this.text(context), agent = agentOf(who) != null;
      final row = _WorkCells.fit(context, box.maxWidth - 32)
          ? CarbonListTile(
              onTap: onPressed,
              showChevron: false,
              style: const CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ),
              title: _WorkCells(
                who: who,
                what: Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (done.firstOrNull case final done?)
                      Text(done, style: text.small),
                  ],
                ),
                where: Text(
                  project,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                time: time,
                // An agent works, a person is on the clock.
                end: agent
                    ? CarbonIcon(
                        CarbonIcons.inProgress,
                        size: 16,
                        color: context.colors.interactive,
                      )
                    : CarbonIcon(
                        CarbonIcons.time,
                        size: 16,
                        color: context.colors.iconSecondary,
                      ),
              ),
            )
          : this.row(
              context,
              leading: face(context, who),
              title: title,
              facts: facts,
              trailing: time,
              onPressed: onPressed,
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (context.crew.atWork.firstOrNull?.who != who) const _Rule(),
          agent ? _AiLight(child: row) : row,
        ],
      );
    },
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    if (context.widget is NeedsYou || context.widget is AtWorkNow) {
      return _Part(
        title: title,
        end: trailing,
        child: _Group([child], ruled: false),
      );
    }
    // Under a teammate's name nothing says it again.
    if (child is _Terms && context.isPhone) return _Tile(child: child);
    // A table has a head of its own under its name.
    if (child is CarbonTable) {
      return _Part(title: title, end: trailing, plain: true, child: child);
    }
    // A talk and lines that unfold bring grounds of their own.
    final bare =
        child is CarbonAccordion ||
        context.findAncestorWidgetOfExactType<TaskPage>() != null;
    return _Part(
      title: title,
      end: trailing,
      child: switch (child) {
        Lines(:final lines) => _Group([
          for (final line in lines)
            switch (line) {
              Builder() || CarbonListTile() => line,
              SettingLine(:final name, :final control) => _SettingRow(
                name,
                control,
              ),
              _ => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: line,
              ),
            },
        ]),
        _ when bare => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: child,
        ),
        _ => _Tile(child: child),
      },
    );
  }

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final group = _Group(rows);
    if (rows.firstOrNull case TaskRow(:final host, :final task)
        when !context.isPhone) {
      return LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // One head over all groups of the table.
            if (host.c.visible.firstOrNull?.id == task.id)
              _TaskTable(box.maxWidth).head(context, host),
            if (title != null) ...[
              _Band(title, end: stintText(aside), plain: true),
              const _Rule(),
            ],
            group,
          ],
        ),
      );
    }
    return title == null
        ? group
        : _Part(title: title, end: stintText(aside), child: group);
  }

  @override
  Widget row(
    BuildContext context, {
    Key? key,
    Widget? leading,
    required String title,
    int titleLines = 2,
    String? facts,
    int? factLines,
    Widget? trailing,
    Widget? act,
    bool selected = false,
    bool opensHere = false,
    VoidCallback? onPressed,
    VoidCallback? onHold,
  }) {
    // A task among tasks is a row of a table.
    final ofTask = switch (context.widget) {
      final TaskRow row => row,
      _ => null,
    };
    // Part of the row to a screen reader, as its words are.
    final mark = onHold == null
        ? leading
        : Semantics(onLongPress: onHold, child: leading);
    final name = Text(
      title,
      maxLines: titleLines,
      overflow: TextOverflow.ellipsis,
    );
    // In a table where [width] is given: the table's.
    Widget tile(BuildContext context, [double width = 0]) {
      final cells = width > 0;
      final onTile = _On.of(context) == _Ground.card;
      final tile = CarbonListTile(
        showChevron: false,
        leading: cells ? null : mark,
        title: cells
            ? _TaskTable(width).cells(context, ofTask!, mark, name)
            : name,
        subtitle: cells || facts == null
            ? null
            : Text(
                facts,
                maxLines: factLines ?? 3,
                overflow: TextOverflow.ellipsis,
              ),
        // Carbon's row is 48 high; on a tile it stands in line with what is there.
        style: cells
            ? const CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              )
            : onTile
            ? CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.fromSTEB(
                    0,
                    12,
                    act == null ? 0 : faceInset,
                    12,
                  ),
                ),
              )
            : null,
        trailing: switch ([?trailing, if (act != null) const StintRowSpace()]) {
          _ when cells => null,
          [] => null,
          [final one] => one,
          final several => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: several,
          ),
        },
        selected: selected || _IsOpen.of(context),
        onTap: onPressed,
      );
      if (act == null) return tile;
      // A face and three dots end 8 inside their slots: on the edge of the words.
      return StintRow(
        reach: EdgeInsetsDirectional.only(end: onTile ? faceInset : 0),
        past: onTile ? faceInset : 0,
        row: tile,
        control: Padding(
          padding: EdgeInsetsDirectional.only(end: onTile ? 0 : 16 - faceInset),
          child: act,
        ),
      );
    }

    return Builder(
      key: key,
      builder: (context) {
        final ground = _On.of(context);
        final row = ofTask != null && !context.isPhone
            ? LayoutBuilder(
                builder: (context, box) => tile(context, box.maxWidth),
              )
            : tile(context);
        return ground == null
            ? ColoredBox(color: context.colors.layer01, child: row)
            : row;
      },
    );
  }

  /// The words begin where those on the cards do.
  @override
  Widget over(Widget words, Widget act) => super.over(
    Builder(
      builder: (context) => Text(
        (words as KitText).data!,
        // As large as the button in its line.
        style: context.type.bodyCompact01.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ),
    act,
  );

  @override
  Widget line(BuildContext context) => const CarbonDivider();

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: fields,
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => ColoredBox(
    // One layer up from what it stands on.
    color: _On.of(context) == null
        ? context.colors.layer01
        : context.colors.layer02,
    child: Padding(padding: padding, child: child),
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => context.findAncestorWidgetOfExactType<TaskPage>() == null
      ? _Terms(terms)
      : _Tile(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: _Terms(terms),
        );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => CarbonAccordion(
    children: [
      for (final (i, fold) in folds.indexed)
        CarbonDisclosure(
          value: i,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(fold.title),
              Text(fold.facts, style: text(context).quiet),
            ],
          ),
          child: fold.child,
        ),
    ],
  );

  @override
  Widget empty(
    BuildContext context, {
    required String title,
    String? body,
    String? act,
    StudioSign? sign,
    VoidCallback? onAct,
  }) => Center(
    child: CarbonStatusView(
      status: sign == null && act == null
          ? CarbonStatus.success
          : CarbonStatus.empty,
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          CarbonButton.primary(onPressed: onAct, child: Text(act)),
      ],
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          CarbonSkeleton(height: 183),
          CarbonSkeleton(height: 96),
          CarbonSkeleton(height: 96),
        ],
      ),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => Center(
    child: CarbonStatusView(
      status: CarbonStatus.error,
      title: Text(title),
      message: Text(help),
      actions: [
        CarbonButton(
          icon: const Icon(CarbonIcons.renew),
          onPressed: onRetry,
          child: Text(context.words.retry),
        ),
      ],
    ),
  );

  // What a person presses.

  @override
  Widget button(
    BuildContext context,
    String label,
    VoidCallback? onPressed, {
    StudioAct act = StudioAct.plain,
    Widget? sign,
    bool small = false,
    bool wide = false,
  }) {
    // In a line of words it is one of them.
    if (small && act == StudioAct.quiet && sign == null) {
      return _Word(label, onPressed: onPressed);
    }
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    // Only a phone's button is as wide as its page.
    final whole = wide && context.isPhone, words = Text(label);
    // Carbon keeps 64 free after the words of a key that has room; two that
    // share a line have less. On a phone what one may ask stands in a row that is
    // pulled sideways, each on one line.
    final style = whole || icon != null
        ? small && context.isPhone
              ? const CarbonStyle(
                  maximumSize: WidgetStatePropertyAll(Size.infinite),
                )
              : null
        : _close;
    // What begins something is the first action of its page.
    final begins =
        act == StudioAct.plain &&
        sign is CarbonIcon &&
        sign.icon == CarbonIcons.add;
    final button = switch (begins ? StudioAct.main : act) {
      StudioAct.main => CarbonButton.primary(
        icon: icon,
        style: style,
        expand: whole,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
      StudioAct.quiet => CarbonButton.text(
        icon: icon,
        expand: whole,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
      StudioAct.danger => CarbonButton.primary(
        icon: icon,
        style: style,
        expand: whole,
        isDestructiveAction: true,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
      _ => CarbonButton.tertiary(
        icon: icon,
        style: style,
        expand: whole,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
    };
    return !wide || whole
        ? button
        : Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: button,
          );
  }

  @override
  Widget signButton(
    BuildContext context,
    StudioSign sign,
    String label,
    VoidCallback? onPressed, {
    String? hint,
    bool small = false,
    (int, String)? badge,
  }) {
    final button = _Tool(
      _icons[sign]!,
      label: switch (badge) {
        (final count, final said) when count > 0 => [
          label,
          said,
        ].join(context.words.listSeparator),
        _ => label,
      },
      hint: hint ?? label,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, _) when count > 0 => _Counted(
        context.words.number(count),
        child: button,
      ),
      _ => button,
    };
  }

  /// The room beside the words of a button that shares its line.
  static const _close = CarbonStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
  );

  @override
  Widget rowMenu(
    BuildContext context,
    String label, {
    required Future<void> Function(BuildContext anchor) open,
  }) => StintRowMenu(
    open: open,
    builder: (context, isOpen, open) => StintRowDots(
      open: isOpen,
      dots: sign(StudioSign.more, size: 16, color: context.colors.iconPrimary),
      // As narrow as its face: so the dots end on the row's edge.
      child: _Tool(
        CarbonIcons.overflowMenuVertical,
        label: label,
        hint: label,
        narrow: true,
        onPressed: open,
      ),
    ),
  );

  /// Two answers share the line of a phone, so that a thumb finds both.
  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) {
    // A single one is as wide as two under each other.
    if (context.isPhone && answers.length == 1) {
      final [(label, answer)] = answers;
      return button(context, label, answer, act: StudioAct.main, wide: true);
    }
    if (context.isPhone && answers.length == 2) {
      final [(yes, onYes), (no, onNo)] = answers;
      return StintPair(
        first: CarbonButton.primary(
          expand: true,
          onPressed: onYes,
          child: Text(yes),
        ),
        second: CarbonButton.tertiary(
          expand: true,
          onPressed: onNo,
          child: Text(no),
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, (label, answer)) in answers.indexed)
          button(
            context,
            label,
            answer,
            act: i == 0 ? StudioAct.main : StudioAct.plain,
          ),
      ],
    );
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => _Ways(other, main);

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => _Fold(label, open: open, onPressed: onPressed);

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => Semantics(
    // A control of its own on a card that is one too.
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) =>
          // One width on every device, so that a face ends where others do.
          RawTapTargetPadding(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: faceInset),
              // The ring keeps off the picture, which may be as blue as it.
              child: _Lit(states, ring: const EdgeInsets.all(-4), child: child),
            ),
          ),
    ),
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) => _Pick(
    label: label,
    value: options.indexWhere((option) => option.$1 == value),
    names: [for (final (_, name) in options) name],
    onChanged: (i) => onChanged(options[i].$1),
  );

  @override
  Widget choice<T extends Object>(
    BuildContext context, {
    required String label,
    required T? value,
    required List<(T, String)> options,
    bool wide = false,
    bool clears = false,
    required ValueChanged<T?> onChanged,
  }) => clears
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (option, name) in options)
                CarbonChip(
                  label: Text(name),
                  selected: option == value,
                  onSelected: (on) => onChanged(on ? option : null),
                  style: _chip(context),
                ),
            ],
          ),
        )
      : CarbonSegmentedButton<T>(
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (option, name) in options)
              CarbonSegment(value: option, label: name),
          ],
          // Only a choice that clears may have none.
          selected: {value ?? options.first.$1},
          onSelectionChanged: (chosen) => onChanged(chosen.first),
        );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Builder(
    builder: (context) {
      final ground = _On.of(context);
      final row = CarbonSwitchListTile(
        title: Text(label),
        subtitle: stintText(note),
        value: value,
        onChanged: onChanged,
        // On a tile it stands in line with what is there.
        style: CarbonStyle(
          padding: ground == _Ground.card
              ? const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4))
              : null,
          // As high as the rows of settings beside it.
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        ),
      );
      return ground == null ? _Group([row]) : row;
    },
  );

  @override
  Widget slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required String Function(double value) say,
    required ValueChanged<double> onChanged,
  }) => CarbonSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
    showInput: false,
    valueText: say,
    onChanged: onChanged,
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => remove == null
      ? CarbonChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
          style: _chip(context),
        )
      // A press takes it away: it says so to a screen reader.
      : Semantics(
          label: remove.$1,
          button: true,
          excludeSemantics: true,
          onTap: remove.$2,
          child: CarbonChip(
            selected: true,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(child: Text(label)),
                const Icon(CarbonIcons.close, size: 14),
              ],
            ),
            onSelected: (_) => remove.$2(),
            style: _chip(context),
          ),
        );

  /// Carbon's large tag, its words as large as those it stands among.
  CarbonStyle _chip(BuildContext context) => CarbonStyle(
    textStyle: WidgetStatePropertyAll(context.type.bodyCompact01),
    minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  );

  // What a person fills in.

  @override
  Widget write(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    String? unit,
    TextEditingController? controller,
    String? value,
    int lines = 1,
    int? most,
    bool wraps = false,
    bool autofocus = false,
    required ValueChanged<String> onChanged,
  }) {
    if (value != null) {
      return _StartsWith(
        value,
        builder: (context, controller) => write(
          context,
          label: label,
          hint: hint,
          error: error,
          unit: unit,
          controller: controller,
          lines: lines,
          most: most,
          onChanged: onChanged,
        ),
      );
    }
    return CarbonTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      trailing: unit == null
          ? null
          : Text(unit, style: context.kit.text(context).small),
      keyboardType: unit == null ? null : TextInputType.number,
      controller: controller,
      minLines: lines > 1 || wraps ? lines : null,
      maxLines: lines > 1
          ? most ?? 8
          : wraps
          ? 3
          : 1,
      textInputAction: wraps ? TextInputAction.done : null,
      inputFormatters: wraps
          ? [FilteringTextInputFormatter.singleLineFormatter]
          : null,
      autofocus: autofocus,
      onChanged: onChanged,
    );
  }

  @override
  Widget choose<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required T? value,
    required List<(T, String)> options,
    bool open = false,
    bool type = false,
    required ValueChanged<T> onChanged,
  }) {
    final names = {for (final (value, name) in options) value: name};
    if (open) {
      return CarbonField(
        labelText: label,
        child: CarbonRadioGroup<T>(
          semanticLabel: label,
          errorText: error,
          options: [...names.keys],
          labelOf: (value) => names[value]!,
          groupValue: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? CarbonCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            onSelected: onChanged,
          )
        : CarbonSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                CarbonSelectItem(value: value, label: name),
            ],
            value: value,
            onChanged: onChanged,
          );
  }

  @override
  Widget chooseSeveral<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required List<T> values,
    required List<(T, String)> options,
    bool open = false,
    required ValueChanged<List<T>> onChanged,
  }) {
    final names = {for (final (value, name) in options) value: name};
    return open
        ? CarbonCheckboxOptions<T>(
            legendText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : CarbonField(
            labelText: label,
            errorText: error,
            child: CarbonTagInput<T>(
              hintText: hint,
              options: [...names.keys],
              displayStringForOption: (value) => names[value]!,
              values: values,
              onChanged: onChanged,
            ),
          );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => CarbonDatePicker(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (day) {
      if (day != null) onChanged(day);
    },
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => CarbonDateRangePicker(
    labelText: label,
    value: CarbonDateRange(start: value.start, end: value.end ?? value.start),
    firstDate: first,
    lastDate: last,
    onChanged: (span) {
      if (span != null) {
        onChanged(RawDateRange(span.start, span.end));
      }
    },
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => CarbonTimeField(
    labelText: label,
    alwaysUse24HourFormat: true,
    value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) {
    final field = CarbonField(labelText: label, child: child);
    return parts ? field : MergeSemantics(child: field);
  }

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => CarbonSearchField(
    hintText: hint,
    controller: controller,
    onChanged: onChanged,
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => CarbonPopover(
    semanticLabel: label,
    // It ends with its button, on the edge of the page.
    align: RawPopoverAlign.end,
    width: 448,
    builder: (context, toggle, _) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context, _) => _On(_Ground.card, child: builder(context)),
  );

  // A talk.

  @override
  bool get talkBarRunsOn => true;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field, beside: beside);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) {
    final side = _PageSide.of(context);
    return EdgeInsetsDirectional.fromSTEB(
      side,
      16,
      beside ? 0 : side,
      16,
    ).resolve(Directionality.of(context));
  }

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => Builder(
    // In its page, which knows its own room at the sides.
    builder: (context) => _TalkFrame(
      talk: SingleChildScrollView(
        padding: talkPadding(
          context,
          beside: false,
        ).copyWith(top: 0, bottom: 24),
        child: form,
      ),
      field: field,
    ),
  );

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => CarbonFollowEnd(
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget field(
    BuildContext context, {
    required TextEditingController controller,
    FocusNode? focusNode,
    required String hint,
    List<RawMentionTrigger> triggers = const [],
    required ValueChanged<String> onSend,
    VoidCallback? onVoice,
  }) => _Field(
    controller: controller,
    focusNode: focusNode,
    hint: hint,
    triggers: triggers,
    onSend: onSend,
    onVoice: onVoice,
  );

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.field01,
      border: Border(bottom: BorderSide(color: context.colors.borderStrong01)),
    ),
    child: Row(
      spacing: 12,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: CarbonSoundBars.recording(level)),
        Text(length, style: text(context).small),
        CarbonIconButton(
          icon: const CarbonIcon(CarbonIcons.send),
          semanticLabel: context.words.send,
          onPressed: onSend,
          style: CarbonStyle(
            fixedSize: WidgetStatePropertyAll(
              Size.square(context.look.fieldHeight),
            ),
            iconColor: WidgetStatePropertyAll(context.colors.interactive),
          ),
        ),
      ],
    ),
  );

  @override
  Widget voice(
    BuildContext context, {
    required List<double> levels,
    required Duration position,
    required Duration length,
    required bool playing,
    required VoidCallback onPlay,
    required ValueChanged<Duration> onSeek,
  }) {
    final w = context.words;
    return CarbonCard(
      style: const CarbonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(6, 6, 16, 6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          signButton(
            context,
            playing ? StudioSign.pause : StudioSign.play,
            playing ? w.pause : w.play,
            onPlay,
          ),
          SizedBox(
            width: 170,
            child: CarbonSoundBars(
              levels: levels,
              position: position,
              duration: length,
              onSeek: onSeek,
              semanticLabel: w.voiceMessage,
            ),
          ),
          Text(w.playLength(length), style: text(context).small),
        ],
      ),
    );
  }

  @override
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  }) => CarbonMessageBubble(
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) =>
      CarbonArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      CarbonCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: CarbonStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
        ),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => Semantics(
    container: true,
    label: label,
    child: CarbonMeter.parts(
      [
        for (final (i, share) in shares.indexed)
          RawMeterPart(
            share.name,
            share.minutes.toDouble(),
            color: _shadeOf(context, share, i),
          ),
      ],
      total: left == null
          ? null
          : shares.fold<double>(0, (sum, share) => sum + share.minutes) +
                left.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
      // The page says it over the bar.
      label: const SizedBox.shrink(),
    ),
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: 150,
      spacing: 1,
      children: [
        for (final figure in figures)
          CarbonStat(
            label: Text(figure.label),
            value: Text(figure.value ?? w.duration(figure.minutes!)),
            change: figure.change == 0 ? null : w.duration(figure.change.abs()),
            trend: figure.change == 0
                ? null
                : figure.change > 0
                ? RawStatTrend.up
                : RawStatTrend.down,
            // One line under every figure.
            comparison: figure.change == 0 ? figure.note : figure.beside,
            // The narrowest phones have room for all of them at one size.
            style: MediaQuery.sizeOf(context).width < 390
                ? CarbonStyle(
                    textStyle: WidgetStatePropertyAll(
                      context.type.heading04.copyWith(fontSize: 24),
                    ),
                  )
                : null,
          ),
      ],
    );
  }

  @override
  Widget hoursTable(
    BuildContext context, {
    required String label,
    required List<String> projects,
    required List<(String, List<int>)> rows,
  }) {
    final c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    String figure(int minutes) => minutes == 0 ? '–' : w.duration(minutes);
    final strong = text(context).name;
    final cells = [
      for (final (who, minutes) in rows)
        [
          c.personName(who),
          for (final minutes in minutes) figure(minutes),
          figure(sum(minutes)),
        ],
      [
        w.everybody,
        for (final i in projects.indexed)
          figure(sum([for (final (_, minutes) in rows) minutes[i.$1]])),
        figure(sum([for (final (_, minutes) in rows) sum(minutes)])),
      ],
    ];
    return CarbonTable(
      columns: [
        CarbonTableColumn(w.name, flex: 2),
        for (final project in projects)
          CarbonTableColumn(c.projectName(project), numeric: true),
        CarbonTableColumn(w.total, numeric: true),
      ],
      rows: cells,
      cellBuilder: (context, row, column) {
        final isSum = row == rows.length || column == projects.length + 1;
        final words = Text(cells[row][column], style: isSum ? strong : null);
        return column > 0 || row == rows.length
            ? words
            : Row(
                spacing: 12,
                children: [
                  ExcludeSemantics(child: _Face(rows[row].$1, size: 24)),
                  Expanded(child: words),
                ],
              );
      },
    );
  }

  @override
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  }) => _Days(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => LayoutBuilder(
    // Under each other where their names have no room side by side.
    builder: (context, box) => CarbonStepProgress(
      steps: [for (final name in names) Text(name)],
      currentStep: now,
      vertical:
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
          120 * names.length,
    ),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      CarbonThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => CarbonSlideToConfirm(
    label: label,
    workingLabel: working,
    doneLabel: done,
    icon: this.sign(sign),
    onConfirm: onConfirm,
  );

  // Files.

  @override
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  }) => CarbonFileUpload(
    helperText: takesDrops ? null : hint,
    buttonLabel: Text(takesDrops ? context.words.dropFiles : label),
    dragging: over,
    onPressed: onPressed,
  );

  @override
  Widget fileMark(BuildContext context, Attachment file) => _FileMark(file);

  @override
  Widget files(
    BuildContext context,
    List<ProjectFile> files, {
    required ProjectFile chosen,
    required ValueChanged<ProjectFile> onChosen,
  }) => _FileTree(files, chosen: chosen, onChosen: onChosen);

  // Tasks.

  @override
  Widget board(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required Widget Function(Task task) card,
  }) => LayoutBuilder(
    builder: (context, box) => CarbonBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 48) / 4).floorToDouble(),
      ),
      keyOf: (task) => task.id,
      labelOf: (task) => context.words.text(task.title),
      canMove: canMove,
      onMove: onMove,
      onActivate: onOpen,
      itemBuilder: (_, task) => card(task),
    ),
  );

  @override
  Widget lifted(BuildContext context, Widget child) => DecoratedBox(
    decoration: RawBoxDecoration(
      color: context.colors.layer01,
      border: Border.all(width: 2, color: context.colors.focus),
      boxShadow: [
        BoxShadow(
          color: context.colors.shadow,
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: over ? c.buttonPrimary : c.layer01,
        border: Border.all(
          color: over
              ? c.buttonPrimary
              : shut
              ? c.borderDisabled
              : c.borderStrong01,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: StintTitle(
            label,
            alignment: Alignment.center,
            style: context.type.headingCompact01.copyWith(
              color: over
                  ? c.textOnColor
                  : shut
                  ? c.textDisabled
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget swipe(
    BuildContext context, {
    Key? key,
    required String label,
    required VoidCallback onDelete,
    required Widget child,
  }) {
    final open = _OpenRow.of(context);
    return CarbonSwipeRow(
      key: key,
      endActions: [
        CarbonSwipeAction(
          label: label,
          icon: sign(StudioSign.delete),
          isDestructiveAction: true,
          onPressed: onDelete,
        ),
      ],
      child: switch (key) {
        ObjectKey(value: Talk(:final id)) when id == open => _IsOpen(
          child: child,
        ),
        _ => child,
      },
    );
  }

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => CarbonSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => CarbonAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  void notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showCarbonToast(
    context,
    text,
    duration: Duration(seconds: act == null ? 4 : 6),
    actionLabel: act?.$1,
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    T? chosen;
    final isChoice = choices.any((choice) => choice.chosen);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => CarbonMenu(
        // As what opens it does, at the end of a row or a page.
        alignEnd: standsAtEnd(anchor),
        semanticLabel: label,
        items: [
          for (final choice in choices)
            CarbonMenuItem(
              label: choice.label,
              // The words say it.
              icon: choice.leading == null
                  ? null
                  : ExcludeSemantics(child: choice.leading),
              checked: isChoice ? choice.chosen : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        builder: (context, toggle, open) => builder(
          context,
          RawOverlayAnchor(
            controller: MenuController(),
            isOpen: open,
            open: toggle,
            close: toggle,
            toggle: toggle,
          ),
        ),
      ),
    );
    return chosen;
  }

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => _raise<T>(
    context,
    title: title,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 1,
      children: builder(context),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showCarbonDialog<T>(
    context: context,
    builder: (dialog) => CarbonDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          button(dialog, label, () => Navigator.pop(dialog, value), act: act),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showCarbonImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showCarbonDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
