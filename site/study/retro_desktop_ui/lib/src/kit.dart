part of '../stint_retro_desktop.dart';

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

/// Stint's pages in Retro Desktop's parts: windows of the machine's grey, what
/// is in them in sunken boxes on paper, a question in an alert.
class _DeskKit extends StudioKit {
  const _DeskKit();

  @override
  double get gutter => 16;

  @override
  double get bare => 0;

  @override
  StudioText text(BuildContext context) {
    final t = context.desk.textTheme, c = context.desk.colors;
    return StudioText(
      title: t.sub,
      name: t.chrome,
      row: t.row,
      body: t.body,
      reading: t.read,
      quiet: t.meta,
      small: t.caption,
      heading: t.sub,
      faint: c.textSecondary,
      // The machine has no green and no red: what counts is said in words.
      good: c.text,
      goodGround: _tintOf(c),
      bad: c.text,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(_signs[sign]!);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  /// As wide as a folder.
  @override
  double get faceOverMarks => 24;

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _FolderMark(project, size: small ? 24 : 40);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) =>
      _Lamp(on: _toneOf(context, who));

  /// In one ink the dots are all the same, and the bar has its hatches.
  @override
  Widget share(BuildContext context, String who, int at) =>
      context.desk.colors.chartTones.toSet().length == 1
      ? _Hatch(at)
      : dot(context, who);

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      RetroDesktopWorkMark(
        state: state,
        size: size ?? 18,
        semanticLabel: label,
      );

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => RetroDesktopCounter(
    value: value,
    format: context.words.number,
    textStyle: text(context).title,
  );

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
  }) {
    // The tasks have a line of controls, and what can be done stands at its end:
    // a line of tools for one key is a line too many.
    final beside = !context.inHand && title == context.words.tasks;
    return _Page(
      title: title,
      // The board keeps the empty scroll bar of the list: it is the same window.
      track: beside && !scroll,
      back: back,
      acts: beside ? const [] : acts,
      scroll: scroll,
      footer: footer,
      body: beside ? _Acts(acts, child: body) : body,
    );
  }

  @override
  Widget controls(BuildContext context, Widget all) {
    final acts = _Acts.besideControls(context);
    if (acts.isEmpty) return all;
    final large = largeText(context);
    return LayoutBuilder(
      builder: (context, box) {
        // The controls are on one line as the page has two panes' room: its
        // margins, and a scroll bar where it scrolls, are not in [box].
        final least = PaneNotices.sideBySideAt(box.maxWidth + 32),
            most = PaneNotices.sideBySideAt(box.maxWidth + 60);
        final keys = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: acts,
        );
        if (least && !large) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(child: all),
              keys,
            ],
          );
        }
        // On two lines, the first has only the views, at its start.
        return !most || large
            ? Stack(
                children: [
                  all,
                  PositionedDirectional(top: 0, end: 0, child: keys),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 12,
                children: [keys, all],
              );
      },
    );
  }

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
    // In the hand the title has the whole line.
    facts: context.inHand ? const [] : facts,
    back: back,
    acts: [?act],
    // One view is no choice.
    views: views.names.length < 2 ? null : this.views(context, views),
    scroll: scroll,
    talk: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      RetroDesktopPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _Page.marginsOf(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words;
    String nameOf(int i) => switch (views.badges[i]) {
      (final count, _) => '${views.names[i]} (${w.number(count)})',
      null => views.names[i],
    };
    return _Views(
      label: views.label,
      names: [for (var i = 0; i < views.names.length; i++) nameOf(i)],
      spoken: [
        for (final (i, name) in views.names.indexed)
          switch (views.badges[i]) {
            (_, final said) => '$name${w.listSeparator}$said',
            null => name,
          },
      ],
      counts: views.counts,
      open: views.open,
      onChanged: views.onChanged,
    );
  }

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => _Plate(
    padding: kind == StudioCard.picked
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
        : const EdgeInsets.all(14),
    child: child,
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _Section(title, end: trailing, child: child);

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final box = _Box(rows: rows);
    return title == null
        ? box
        : _Ground(
            _GroundOf.none,
            child: _Section(title, end: stintText(aside), child: box),
          );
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Builder(
          builder: (context) => Text(
            title,
            maxLines: titleLines,
            overflow: TextOverflow.ellipsis,
            style: context.desk.textTheme.row,
          ),
        ),
        if (facts != null)
          Builder(
            builder: (context) => Text(
              facts,
              maxLines: factLines ?? 3,
              overflow: TextOverflow.ellipsis,
              style: context.desk.textTheme.meta,
            ),
          ),
      ],
    ),
  );

  @override
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 12),
    child: child,
  );

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => _Alert(who: who, says: question, facts: facts, act: open, child: body);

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
    leading: _Face(who, size: 32),
    trailing: time,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text(context).row),
        Text(facts, style: text(context).quiet),
      ],
    ),
  );

  @override
  bool get sideStays => true;

  /// What belongs to a page stands in a window of its own beside it.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Pair(page: page(body), title: context.words.details, side: side);

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => RetroDesktopWell(padding: padding, child: child);

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => card(context, StudioCard.facts, _Terms(terms));

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => RetroDesktopAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        RetroDesktopDisclosure(
          value: i,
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
  );

  @override
  Widget empty(
    BuildContext context, {
    required String title,
    String? body,
    String? act,
    StudioSign? sign,
    VoidCallback? onAct,
  }) => RetroDesktopWell(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
    child: RetroDesktopEmptyState(
      title: Text(title),
      message: stintText(body),
      action: act == null ? null : button(context, act, onAct),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Center(child: RetroDesktopLoadingState()),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => RetroDesktopErrorState(
    title: Text(title),
    message: Text(help),
    onRetry: onRetry,
  );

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
    // All keys have one height.
    const size = RetroDesktopButtonSize.medium;
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final button = act == StudioAct.quiet
        ? RetroDesktopButton.text(
            Text(label),
            icon: icon,
            size: size,
            wide: true,
            onPressed: onPressed,
          )
        : RetroDesktopButton(
            Text(label),
            icon: icon,
            size: size,
            wide: true,
            isDefaultAction: act == StudioAct.main,
            isDestructiveAction: act == StudioAct.danger,
            onPressed: onPressed,
          );
    // As wide as its words, as far as there is room: by itself it breaks them at
    // half a phone.
    return wide ? button : IntrinsicWidth(child: button);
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
    bare: small || sign == StudioSign.more,
    badge: badge,
  );

  @override
  Widget run(List<Widget> buttons) =>
      RawChipGroup(spacing: 10, runSpacing: 10, children: buttons);

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.inHand;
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
            spacing: 10,
            runSpacing: 10,
            children: [no, yes],
          );
  }

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RetroDesktopPressable(
        onPressed: onPressed,
        label: label,
        alignment: AlignmentDirectional.centerStart,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Icon(
                  open ? LucideIcons.chevronDown : LucideIcons.chevronRightDir,
                  size: 14,
                  color: context.desk.colors.textSecondary,
                ),
                Text(label, style: text(context).quiet),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => RetroDesktopPressable(
    onPressed: onPressed,
    label: label,
    alignment: AlignmentDirectional.centerStart,
    child: ExcludeSemantics(child: child),
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final t = context.desk;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return Builder(
      builder: (anchor) => RetroDesktopPressable(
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
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.row,
                  ),
                ),
                const Icon(LucideIcons.chevronsUpDown, size: 15),
              ],
            ),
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
  }) {
    if (clears) {
      final names = {for (final (value, name) in options) value: name};
      return RetroDesktopToggleGroup<T>(
        semanticLabel: label,
        allowEmpty: true,
        values: [...names.keys],
        labelOf: (value) => names[value]!,
        selected: {?value},
        onChanged: (chosen) => onChanged(chosen.firstOrNull),
      );
    }
    // What can be done stands at the end of its line: it keeps to its words.
    final alone = _Acts.besideControls(context).isEmpty;
    final views = _Views(
      label: label,
      names: [for (final (_, name) in options) name],
      wide: wide && alone,
      open: options.indexWhere((option) => option.$1 == value),
      onChanged: (i) => onChanged(options[i].$1),
      choice: true,
    );
    return !wide || alone
        ? views
        : Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: views,
          );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => RetroDesktopSwitchRow(
    label: Text(label),
    subtitle: note,
    value: value,
    onChanged: onChanged,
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
  }) => RetroDesktopSlider(
    label: Text(label),
    showLabel: false,
    value: value,
    min: min,
    max: max,
    valueLabel: say,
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
      ? RetroDesktopChip(
          Text(label),
          filter: on != null,
          selected: on ?? false,
          onPressed: onPressed,
        )
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: RetroDesktopChip(
            Text(label),
            selected: true,
            icon: const Icon(LucideIcons.x),
            onPressed: remove.$2,
          ),
        );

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
  }) => wraps && lines == 1 && context.inHand
      ? RetroDesktopTextField(
          labelText: label,
          hintText: hint,
          errorText: error,
          controller: controller,
          initialValue: value,
          maxLines: 4,
          // A title has no line breaks of its own.
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          autofocus: autofocus,
          onChanged: onChanged,
        )
      : lines > 1
      ? RetroDesktopTextArea(
          labelText: label,
          hintText: hint,
          errorText: error,
          controller: controller,
          initialValue: value,
          lines: lines,
          autofocus: autofocus,
          onChanged: onChanged,
        )
      : RetroDesktopTextField(
          labelText: label,
          hintText: hint,
          errorText: error,
          controller: controller,
          initialValue: value,
          keyboardType: unit == null ? null : TextInputType.number,
          trailing: unit == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: Text(unit, style: text(context).quiet),
                ),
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
      ? RetroDesktopFormField(
          labelText: label,
          errorText: error,
          mergeSemantics: false,
          child: _Views(
            label: label,
            names: [for (final (_, name) in options) name],
            open: options.indexWhere((option) => option.$1 == value),
            onChanged: (i) => onChanged(options[i].$1),
            choice: true,
          ),
        )
      : RetroDesktopSelect<T>(
          labelText: label,
          prompt: hint,
          errorText: error,
          value: value,
          options: [
            for (final (value, name) in options)
              RetroDesktopOption(value, name),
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
    final names = {for (final (value, name) in options) value: name};
    if (open) {
      return RetroDesktopCheckboxGroup<T>(
        labelText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        value: values.toSet(),
        onChanged: (chosen) => onChanged([...chosen]),
      );
    }
    // Everybody at once, each a key that stays in: quicker than a list to open.
    return RetroDesktopFormField(
      labelText: label,
      errorText: error,
      mergeSemantics: false,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawChipGroup(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final MapEntry(key: value, value: name) in names.entries)
              chip(
                context,
                name,
                on: values.contains(value),
                onPressed: () => onChanged(
                  values.contains(value)
                      ? [...values.where((v) => v != value)]
                      : [...values, value],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => RetroDesktopDateField(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (day) => onChanged(calendarDay(day)),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => RetroDesktopDateRangeField(
    labelText: label,
    value: value,
    firstDate: first,
    lastDate: last,
    onChanged: onChanged,
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => RetroDesktopTimeField(
    labelText: label,
    value: RetroDesktopTime(minute ~/ 60, minute % 60),
    use24Hour: true,
    onChanged: (time) => onChanged(time.hour * 60 + time.minute),
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => RetroDesktopFormField(
    labelText: label,
    mergeSemantics: parts ? false : null,
    child: child,
  );

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => RetroDesktopSearchField(
    name: label,
    hintText: hint,
    clearLabel: clear,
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
  }) => RetroDesktopPopover(
    semanticLabel: label,
    width: 460,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    anchorBuilder: (context, toggle, _) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context) => _InWindow(child: Builder(builder: builder)),
  );

  @override
  double get columnGap => 14;

  @override
  double get talkWidth => 760;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      const EdgeInsets.all(14);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    paper: false,
    talk: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: form,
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
  }) => _Followed(
    controller: controller,
    newCount: newCount,
    onFollowing: onFollowing,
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
    return RetroDesktopSurface(
      padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          signButton(
            context,
            playing ? StudioSign.pause : StudioSign.play,
            playing ? w.pause : w.play,
            onPlay,
            small: true,
          ),
          SizedBox(
            width: 170,
            child: RetroDesktopSoundBars(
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
  }) => RetroDesktopMessageBubble(
    text: text,
    outgoing: own,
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
  }) => RetroDesktopArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  /// What is new stands there at once, as all did on this machine.
  @override
  Widget appear({required bool isNew, required Widget child}) => child;

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      RetroDesktopCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: RetroDesktopStyle(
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
  }) {
    final sum = shares.fold(0, (sum, share) => sum + share.minutes);
    return RetroDesktopMeter.parts(
      [
        for (final share in shares)
          RawMeterPart(
            share.name,
            share.minutes.toDouble(),
            color: switch (share.who) {
              final who? => _toneOf(context, who),
              null => null,
            },
          ),
      ],
      label: Text(label),
      total: left == null ? null : (sum + left.$1).toDouble(),
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
    );
  }

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final t = context.desk, w = context.words;
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
            170 * figures.length;
        final plates = [
          for (final figure in figures)
            MergeSemantics(
              child: RetroDesktopSurface(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(figure.label, style: t.textTheme.meta),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        figure.value ?? w.duration(figure.minutes!),
                        maxLines: 1,
                        style: t.textTheme.big,
                      ),
                    ),
                    if (figure.change != 0)
                      Facts([
                        [
                          figure.change > 0 ? '+' : '−',
                          w.duration(figure.change.abs()),
                          if (figure.beside case final beside?) ' $beside',
                        ].join(),
                      ])
                    else if (figure.note case final note?)
                      Facts([note]),
                  ],
                ),
              ),
            ),
        ];
        return wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gutter,
                  children: [
                    for (final plate in plates) Expanded(child: plate),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: plates,
              );
      },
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
    String say(int minutes) => minutes == 0 ? '–' : w.duration(minutes);
    return RetroDesktopTable(
      columns: [
        RetroDesktopTableColumn(w.name, flex: 1.6),
        for (final project in projects)
          RetroDesktopTableColumn(c.projectName(project), end: true),
        RetroDesktopTableColumn(w.total, end: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            c.personName(who),
            for (final minutes in minutes) say(minutes),
            say(sum(minutes)),
          ],
      ],
      total: [
        w.everybody,
        for (final i in projects.indexed)
          say(sum([for (final (_, minutes) in rows) minutes[i.$1]])),
        say(sum([for (final (_, minutes) in rows) sum(minutes)])),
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
  }) => RetroDesktopStepProgress(
    count: names.length,
    currentStep: now,
    name: names[now],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      RetroDesktopThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => RetroDesktopSlideToConfirm(
    label: label,
    workingLabel: working,
    doneLabel: done,
    icon: this.sign(sign),
    onConfirm: onConfirm,
  );

  @override
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  }) => RetroDesktopFormField(
    labelText: label,
    mergeSemantics: false,
    child: RetroDesktopFileUpload(
      semanticLabel: label,
      hint: hint,
      active: over,
      onChoose: onPressed,
    ),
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
    builder: (context, box) => RetroDesktopBoard<Task>(
      semanticLabel: label,
      columns: columns,
      // All four stand side by side in a window of 1,280.
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 3 * 12) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) => RetroDesktopSurface(
    padding: const EdgeInsets.all(12),
    floating: true,
    child: child,
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.desk, c = t.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: over ? c.highlight : c.platinum,
        border: Border.all(color: shut ? c.divider : c.outline),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: t.textTheme.caption.copyWith(
            color: over
                ? c.onHighlight
                : shut
                ? c.textTertiary
                : c.text,
          ),
        ),
      ),
    );
  }

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => RetroDesktopSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => RetroDesktopAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
  );

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final shown = showRetroDesktopSnackBar(
      context,
      text,
      actionLabel: act?.$1,
      onAction: act?.$2,
    );
    return StudioNotice(shown.closed, shown.dismiss);
  }

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) {
    final box = anchor.findRenderObject()! as RenderBox;
    return showRetroDesktopMenu<T>(
      anchor,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      // What opens one stands at the end of its line.
      align: RawPopoverAlign.end,
      items: [
        for (final choice in choices)
          RetroDesktopMenuItem(
            choice.value,
            choice.label,
            // The words say it.
            icon: switch (choice.leading) {
              final leading? => ExcludeSemantics(child: leading),
              null => null,
            },
            selected: choice.chosen,
          ),
      ],
    );
  }

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => _raise<T>(
    context,
    title: Text(title),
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
  }) => showRetroDesktopDialog<T>(
    context,
    builder: (dialog) => RetroDesktopDialog(
      title: Text(title),
      message: stintText(message),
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
  ) => showRetroDesktopImageViewer(
    context,
    images: pictures,
    initialIndex: first,
  );

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.host.c;
    showRetroDesktopDialog<void>(
      context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
