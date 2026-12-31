part of '../stint_sketch.dart';

const _signs = {
  StudioSign.add: LucideIcons.plus,
  StudioSign.back: LucideIcons.arrowLeftDir,
  StudioSign.close: LucideIcons.x,
  StudioSign.check: LucideIcons.check,
  StudioSign.again: LucideIcons.rotateCcw,
  StudioSign.more: LucideIcons.ellipsis,
  StudioSign.edit: LucideIcons.pencil,
  StudioSign.delete: LucideIcons.trash2,
  StudioSign.move: LucideIcons.folderInput,
  StudioSign.complete: LucideIcons.circleCheck,
  StudioSign.selectSeveral: LucideIcons.listChecks,
  StudioSign.picked: LucideIcons.squareCheck,
  StudioSign.notPicked: LucideIcons.square,
  StudioSign.filters: LucideIcons.listFilter,
  StudioSign.play: LucideIcons.play,
  StudioSign.pause: LucideIcons.pause,
  StudioSign.printer: LucideIcons.printer,
  StudioSign.tour: LucideIcons.signpost,
  StudioSign.chat: LucideIcons.messageSquare,
  StudioSign.project: LucideIcons.folderPlus,
  StudioSign.task: LucideIcons.listPlus,
  StudioSign.entry: LucideIcons.clock3,
  StudioSign.write: LucideIcons.squarePen,
  StudioSign.talks: LucideIcons.messagesSquare,
  StudioSign.folder: LucideIcons.folder,
  StudioSign.text: LucideIcons.fileText,
  StudioSign.map: LucideIcons.map,
  StudioSign.picture: LucideIcons.image,
  StudioSign.sheet: LucideIcons.fileSpreadsheet,
  StudioSign.today: LucideIcons.calendarDays,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folder,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messageSquare,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.circleDashed,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Sketch's parts: what is written stands on the page under a
/// line, without boxes; a box in dashes is an agent's suggestion.
class _SketchKit extends StudioKit {
  const _SketchKit();

  // Room.

  @override
  double get gutter => 28;
  @override
  double get bare => 0;
  @override
  double get columnGap => SketchSpacing.regular;
  // Parts without boxes need more room between them.
  @override
  double apart(double gap) => math.max(gap, 26);

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.sketchTheme.textTheme, c = context.inks;
    final small = t.bodySmall.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return StudioText(
      title: t.headline,
      name: t.strong,
      row: t.body,
      body: t.body,
      reading: t.body,
      quiet: t.bodySmall,
      small: small,
      heading: t.title,
      faint: c.textMuted,
      good: c.success,
      goodGround: c.success.withValues(alpha: .14),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      SketchIcon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Box(_signs[sign]!);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, small: small);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) =>
      _Swatch(_pencilOf(context, who));

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      SketchWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => SketchCounter(
    value: value,
    format: context.words.number,
    textStyle: text(context).title,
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
    mark: mark,
    title: title,
    facts: facts,
    back: back,
    acts: [?act],
    // One view is no choice.
    views: views.names.length < 2 ? null : this.views(context, views),
    scroll: scroll,
    bleeds: true,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      SketchPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _Page.marginsOf(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Tabs<int>(
        label: views.label,
        value: views.open,
        onChanged: views.onChanged,
        tabs: [
          for (final (i, name) in views.names.indexed)
            (
              i,
              context.isPhone || views.counts == null
                  ? name
                  : '$name\u{a0}${views.counts![i]}',
              views.badges[i],
            ),
        ],
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    // What stands on the page itself, or in its margin.
    StudioCard.facts || StudioCard.form => child,
    StudioCard.message => _Sheet(
      pencilled: true,
      // Kept, it has been gone over in pen.
      kept: switch (context.widget) {
        MessageCard(:final message) => message.answer == Answer.kept,
        _ => false,
      },
      child: child,
    ),
    StudioCard.agent ||
    StudioCard.offer => _Sheet(pencilled: true, child: child),
    StudioCard.picked => _Sheet(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: child,
    ),
    StudioCard.file => _Sheet(child: child),
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _Section(
    title,
    end: switch (trailing) {
      // A sign ends where the line under the heading does.
      final _IconAct act => _ToEdge(child: act),
      _ => trailing,
    },
    child: child,
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null) _Heading(title, end: stintText(aside)),
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const SketchDivider(),
        row,
      ],
    ],
  );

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
  }) => _Row(
    key: key,
    // Part of the row to a screen reader, as its words are.
    leading: onHold == null
        ? leading
        : Semantics(onLongPress: onHold, child: leading),
    selected: selected,
    onPressed: onPressed,
    act: act,
    trailing: trailing,
    child: _TwoLines(title, facts, lines: titleLines, under: factLines),
  );

  @override
  Widget line(BuildContext context) => const SketchDivider();

  /// Each question is a sheet of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : SketchSpacing.regular),
    child: child,
  );

  @override
  double underMark(BuildContext context) =>
      _Question._faceSize + SketchSpacing.medium;

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) =>
      _Question(who: who, says: question, facts: facts, act: open, child: body);

  /// On the loose sheet beside the plan, whose words begin after a grip and a box.
  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) => _Row(
    onPressed: onPressed,
    leading: context.isPhone
        ? _Face(who)
        : SizedBox(
            width: _PlanRow.lead,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _Face(who),
            ),
          ),
    trailing: time,
    child: _TwoLines(title, facts),
  );

  /// What belongs to a page stands in its margin.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Margined(page: page(body), side: side);

  @override
  bool get chatsHaveSide => true;

  /// Words stand where the others of their sheet do; a sign alone keeps its room.
  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => padding.left == 0 ? Padding(padding: padding, child: child) : child;

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Terms(terms);

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => _Unfolding(
    child: SketchAccordion<int>(
      children: [
        for (final (i, fold) in folds.indexed)
          SketchDisclosure(
            value: i,
            style: _Unfolding.style,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fold.title, style: text(context).row),
                Text(fold.facts, style: text(context).quiet),
              ],
            ),
            child: fold.child,
          ),
      ],
    ),
  );

  @override
  Widget empty(
    BuildContext context, {
    required String title,
    String? body,
    String? act,
    StudioSign? sign,
    VoidCallback? onAct,
  }) => SketchStatusView(
    status: SketchStatus.empty,
    icon: sign == null ? null : this.sign(sign),
    title: Text(title),
    message: stintText(body),
    actions: [if (act != null) button(context, act, onAct)],
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.medium,
      children: [for (var i = 0; i < 4; i++) const SketchSkeleton(height: 56)],
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => SketchStatusView(
    status: SketchStatus.error,
    title: Text(title),
    message: Text(help),
    actions: [
      button(
        context,
        RawWidgetsLocalizations.of(context).retryButtonLabel,
        onRetry,
        sign: sign(StudioSign.again),
      ),
    ],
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
    // In a line of words, a way on has their size and their hand.
    if (act == StudioAct.quiet && small) {
      return SketchLink(
        Text(label),
        onPressed: onPressed,
        style: SketchStyle(
          textStyle: WidgetStatePropertyAll(text(context).quiet),
        ),
      );
    }
    // The words say it.
    final leading = sign == null ? null : ExcludeSemantics(child: sign);
    // What one may ask an agent is never cut on a small phone.
    final words = Text(label, maxLines: small ? 2 : null);
    return switch (act) {
      StudioAct.main => SketchButton.primary(
        icon: leading,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => SketchButton.text(
        icon: leading,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      _ => SketchButton(
        icon: leading,
        expand: wide,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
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
  }) => _IconAct(
    icon: _signs[sign]!,
    label: label,
    hint: hint,
    act: onPressed,
    badge: badge,
  );

  @override
  Widget run(List<Widget> buttons) => RawChipGroup(
    spacing: SketchSpacing.small,
    runSpacing: SketchSpacing.small,
    children: buttons,
  );

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.isPhone;
    final no = button(context, other.$1, other.$2, wide: phone);
    final yes = button(
      context,
      main.$1,
      main.$2,
      act: StudioAct.main,
      wide: phone,
    );
    return phone
        ? StintPair(first: no, second: yes)
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: SketchSpacing.small,
            runSpacing: SketchSpacing.small,
            children: [no, yes],
          );
  }

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => _Press(
    onPressed: onPressed,
    label: label,
    expanded: open,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: SketchSpacing.tight),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: SketchSpacing.tight,
        children: [
          Text(label, style: text(context).quiet),
          SketchIcon(
            open ? LucideIcons.chevronDown : LucideIcons.chevronRightDir,
            size: 16,
            color: context.inks.textMuted,
          ),
        ],
      ),
    ),
  );

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => _Press(onPressed: onPressed, label: label, child: child);

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return Builder(
      builder: (anchor) => _Press(
        label: '$label: $name',
        onPressed: () async {
          final chosen = await menu<int>(
            anchor,
            label: label,
            choices: [
              for (final (i, (option, name)) in options.indexed)
                StudioChoice(i, name, chosen: option == value),
            ],
          );
          if (chosen != null) onChanged(options[chosen].$1);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SketchSpacing.small),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: SketchSpacing.tight,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text(context).row,
                ),
              ),
              SketchIcon(
                LucideIcons.chevronsUpDown,
                size: 16,
                color: context.inks.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget choice<T extends Object>(
    BuildContext context, {
    required String label,
    required T? value,
    required List<(T, String)> options,
    bool wide = false,
    bool clears = false,
    required ValueChanged<T?> onChanged,
  }) => SketchSegmentedButton<T>(
    semanticLabel: label,
    expand: wide,
    emptySelectionAllowed: clears,
    segments: [
      for (final (value, name) in options)
        SketchSegment(
          value: value,
          label: name,
          // The tick of the chosen one takes its sign's place: nothing moves.
          icon: switch (value) {
            Arrangement.board => const SketchIcon(LucideIcons.columns3),
            Arrangement.list => const SketchIcon(LucideIcons.list),
            _ => null,
          },
        ),
    ],
    selected: {?value},
    onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
  );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: SketchSpacing.medium,
      children: [
        Expanded(child: ExcludeSemantics(child: _TwoLines(label, note))),
        SketchSwitch(
          value: value,
          semanticLabel: [label, ?note].join(context.words.listSeparator),
          onChanged: onChanged,
        ),
      ],
    ),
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
  }) => SketchSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    valueText: say,
    // A whole one at a time.
    divisions: (max - min).round(),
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
      ? on == null
            ? button(context, label, onPressed)
            : SketchChip(
                label: Text(label),
                selected: on,
                onSelected: onPressed == null ? null : (_) => onPressed(),
              )
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: SketchChip(
            label: Text(label),
            selected: true,
            icon: const SketchIcon(LucideIcons.x),
            onSelected: (_) => remove.$2(),
          ),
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
  }) => _Field(
    label: label,
    hint: hint,
    error: error,
    unit: unit,
    controller: controller,
    value: value,
    lines: lines,
    most: most,
    wraps: wraps,
    autofocus: autofocus,
    onChanged: onChanged,
  );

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
  }) => open
      ? SketchField(
          labelText: label,
          errorText: error,
          mergeSemantics: false,
          child: choice<T>(
            context,
            label: label,
            value: value,
            options: options,
            wide: true,
            onChanged: (value) => onChanged(value!),
          ),
        )
      : SketchSelect<T>(
          labelText: label,
          hintText: hint,
          errorText: error,
          value: value,
          items: [
            for (final (value, name) in options)
              SketchSelectItem(value: value, label: name),
          ],
          onChanged: onChanged,
        );

  @override
  StudioSeveral get several => StudioSeveral.chips;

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
    void turn(T value) => onChanged(
      values.contains(value)
          ? [...values.where((v) => v != value)]
          : [...values, value],
    );
    if (open) {
      final names = {for (final (value, name) in options) value: name};
      return SketchCheckboxGroup<T>(
        labelText: label,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        value: values.toSet(),
        onChanged: (chosen) => onChanged([...chosen]),
      );
    }
    return SketchField(
      labelText: label,
      errorText: error,
      mergeSemantics: false,
      child: run([
        for (final (value, name) in options)
          SketchChip(
            label: Text(name),
            selected: values.contains(value),
            onSelected: (_) => turn(value),
          ),
      ]),
    );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => SketchDatePicker(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    onChanged: (day) => onChanged(calendarDay(day!)),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => SketchDateRangePicker(
    labelText: label,
    value: SketchDateRange(start: value.start, end: value.end ?? value.start),
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    onChanged: (range) => onChanged(RawDateRange(range!.start, range.end)),
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => SketchTimeField(
    labelText: label,
    value: SketchTime(hour: minute ~/ 60, minute: minute % 60),
    alwaysUse24HourFormat: true,
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) {
    // Two times, from and to, stand beside each other: each is short.
    if (fields case [final SketchTimeField from, final SketchTimeField to]) {
      return StintPair(first: from, second: to, spacing: SketchSpacing.medium);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.regular,
      children: fields,
    );
  }

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => SketchField(
    labelText: label,
    mergeSemantics: parts ? false : null,
    child: child,
  );

  /// The switch, the search and the filters stand in one row, as high as a button.
  @override
  Widget controls(BuildContext context, Widget child) {
    final t = context.sketchTheme;
    return SketchTheme(
      data: t.copyWith(
        textFieldStyle: (t.textFieldStyle ?? const SketchStyle()).copyWith(
          minimumSize: WidgetStatePropertyAll(Size(0, t.controlHeight)),
        ),
        metrics: t.metrics.copyWith(segmentedHeight: t.controlHeight),
      ),
      child: child,
    );
  }

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => SketchSearchField(
    semanticLabel: label,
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
  }) => SketchPopover(
    semanticLabel: label,
    width: 420,
    alignEnd: true,
    builder: (context, toggle, open) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context, close) =>
        _Ground(_GroundKind.margin, child: Builder(builder: builder)),
  );

  // A talk.

  @override
  double get talkWidth => 780;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      _Sides.of(context).copyWith(top: SketchSpacing.regular, bottom: 20);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: Builder(
      builder: (context) => ClipRect(
        clipper: const _PastEdges(),
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          padding: _Sides.of(context).copyWith(bottom: 20),
          child: form,
        ),
      ),
    ),
    field: field,
  );

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => SketchFollowEnd(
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
  }) => _Writes(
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
  }) =>
      _Speaks(level: level, length: length, onCancel: onCancel, onSend: onSend);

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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconAct(
          icon: playing ? LucideIcons.pause : LucideIcons.play,
          label: playing ? w.pause : w.play,
          act: onPlay,
        ),
        SizedBox(
          width: 170,
          child: SketchSoundBars(
            levels: levels,
            position: position,
            duration: length,
            onSeek: onSeek,
            semanticLabel: w.voiceMessage,
          ),
        ),
        const SizedBox(width: SketchSpacing.small),
        Text(w.playLength(length), style: text(context).small),
      ],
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
  }) => SketchMessageBubble(
    text: text,
    outgoing: own,
    position: position,
    sender: sender,
    time: time,
    status: status,
    alwaysUse24HourFormat: true,
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) =>
      SketchArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  /// What comes is drawn onto the page: its words and its line at once would jump.
  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => _Says(message.who, child: words);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      SketchCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: SketchStyle(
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
  }) => _HoursBar(
    label: label,
    say: say,
    left: left,
    legend: legend,
    parts: [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: switch (share) {
            StudioShare(:final who?) => _pencilOf(context, who),
            StudioShare(:final project?) => _projectOf(context, project).$2,
            _ => _pencilAt(context, i),
          },
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) =>
      _Figures(figures);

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
    return SketchTable(
      // Its words begin and end where the line over them does.
      style: const SketchStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 9)),
      ),
      columns: [
        SketchTableColumn(w.name, flex: 2),
        for (final project in projects)
          SketchTableColumn(c.projectName(project), numeric: true),
        SketchTableColumn(w.total, numeric: true),
      ],
      rows: [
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
      ],
    );
  }

  @override
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  }) => _DayBars(label: label, names: names, minutes: minutes, lit: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => _Steps(names, now: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      SketchThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => SketchSlideToConfirm(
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
  }) => SketchFileUpload(
    labelText: label,
    buttonLabel: Text(context.words.addFiles),
    message: Text(hint),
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
    builder: (context, box) => SketchBoard<Task>(
      semanticLabel: label,
      columns: columns,
      padding: EdgeInsets.zero,
      columnWidth: _columnOf(context, box.maxWidth, columns),
      keyOf: (task) => task.id,
      labelOf: (task) => context.words.text(task.title),
      canMove: canMove,
      onMove: onMove,
      onActivate: onOpen,
      itemBuilder: (_, task) => card(task),
    ),
  );

  /// How wide a board's column is: all of them if they fit, else fewer with the
  /// next one's heading in sight.
  double _columnOf(
    BuildContext context,
    double room,
    List<RawBoardColumn<Task>> columns,
  ) {
    const gap = SketchSpacing.medium;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final stages = columns.length, least = 188 * scale;
    final all = (room - gap * (stages - 1)) / stages;
    if (all >= least) return all.floorToDouble();
    for (var across = stages - 1; across > 0; across--) {
      final next = columns[across];
      final heading = widthOfAll(context, [
        TextSpan(
          text: '${next.label} ${context.words.number(next.items.length)}',
        ),
      ], context.sketchTheme.textTheme.title);
      final wide = (room - gap * across - heading - 36) / across;
      if (wide >= least) return wide.floorToDouble();
    }
    return room;
  }

  @override
  Widget lifted(BuildContext context, Widget child) =>
      _Sheet(padding: const EdgeInsets.all(12), child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.sketchTheme, c = t.colors;
    return CustomPaint(
      painter: SketchDashedBox(
        color: over
            ? c.accent
            : shut
            ? c.disabledLine
            : c.pencil,
        stroke: t.stroke,
        roughness: t.effects.line,
        fill: over ? SketchColors.mix(c.accent, .15, c.surface) : c.surface,
        radii: _sheetCornersOf(context),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: t.textTheme.label.copyWith(
            color: shut ? c.disabledText : c.text,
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
    final t = context.sketchTheme;
    // The row lies on the page, not on a sheet of its own.
    return SketchTheme(
      data: t.copyWith(colors: t.colors.copyWith(surface: t.colors.paper)),
      child: SketchSwipeRow(
        key: key,
        endActions: [
          SketchSwipeAction(
            label: label,
            icon: sign(StudioSign.delete),
            isDestructiveAction: true,
            onPressed: onDelete,
          ),
        ],
        child: SketchTheme(data: t, child: child),
      ),
    );
  }

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => SketchSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => SketchAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showSketchToast(
    context,
    text,
    actionLabel: act?.$1,
    onAction: act?.$2,
    duration: Duration(seconds: act == null ? 4 : 10),
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    T? chosen;
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => SketchMenu(
        semanticLabel: label,
        items: [
          for (final choice in choices)
            SketchMenuItem(
              label: choice.label,
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        alignEnd: menuAlign(anchor) == RawPopoverAlign.end,
        builder: (context, toggle, open) => builder(
          context,
          RawOverlayAnchor(
            controller: _unused,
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

  // Sketch's menu keeps its own.
  static final _unused = MenuController();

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
      children: builder(context),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showSketchDialog<T>(
    context: context,
    builder: (dialog) => SketchDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          button(context, label, () => Navigator.pop(dialog, value), act: act),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showSketchImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.host.c;
    showSketchDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}

/// A field that starts with a value and keeps it itself.
class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.error,
    required this.unit,
    required this.controller,
    required this.value,
    required this.lines,
    required this.most,
    required this.wraps,
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines;
  final int? most;
  final bool wraps, autofocus;
  final ValueChanged<String> onChanged;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final own = widget.controller == null
      ? TextEditingController(text: widget.value)
      : null;

  @override
  void dispose() {
    own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SketchTextField(
    labelText: widget.label,
    hintText: widget.hint,
    errorText: widget.error,
    controller: widget.controller ?? own,
    keyboardType: widget.unit == null ? null : TextInputType.number,
    trailing: widget.unit == null
        ? null
        : Text(widget.unit!, style: context.kit.text(context).quiet),
    minLines: widget.lines > 1
        ? widget.lines
        : widget.wraps
        ? 1
        : null,
    maxLines: widget.lines > 1
        ? widget.most ?? 8
        : widget.wraps
        ? 3
        : 1,
    textInputAction: widget.wraps ? TextInputAction.done : null,
    inputFormatters: widget.wraps
        ? [FilteringTextInputFormatter.singleLineFormatter]
        : null,
    autofocus: widget.autofocus,
    onChanged: widget.onChanged,
  );
}
