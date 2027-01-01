part of '../stint_comic.dart';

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

/// Stint's pages in Comic's parts: a page of panels. What somebody says stands
/// in a balloon that points at them, what an agent is at in a cloud, and the
/// narrator's box is kept for when and where.
class _ComicKit extends StudioKit {
  const _ComicKit();

  // Room.

  @override
  double get gutter => ComicSpace.gap;
  @override
  double get bare => 0;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.comicTheme, c = t.colors;
    return StudioText(
      title: _lettered(context, context.words.today, 24),
      name: t.type.title.copyWith(fontWeight: FontWeight.w800),
      row: t.type.title,
      body: t.type.body,
      reading: t.type.body,
      quiet: t.type.meta,
      small: t.type.small.tabular,
      heading: t.type.title,
      // On a balloon every word has the paper's ink, a quiet one its quieter one.
      faint: c.textSecondary == c.onPaper
          ? c.onPaperSecondary
          : c.textSecondary,
      good: c.tones.success,
      goodGround: c.tones.success.withValues(alpha: .16),
      bad: c.tones.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(_signs[sign]!, color: who == null ? null : _printOf(context, who));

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
      _Swatch(_printOf(context, who));

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      ComicWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => ComicCounter(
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
    title: title,
    // Beside the name, as a panel is captioned.
    note: context.isPhone || largeText(context)
        ? null
        : facts.join(context.words.dot),
    back: back,
    acts: [?act],
    // One view is no choice.
    under: views.names.length < 2 ? null : _tabs(context, views),
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      ComicPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _Page.marginsOf(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _tabs(context, views);

  // On a phone they are as wide as the page, elsewhere as their words.
  Widget _tabs(BuildContext context, StudioViews views) {
    final t = context.comicTheme;
    Widget bar({required bool counted}) => ComicTabBar(
      semanticLabel: views.label,
      // Four share a phone's width.
      style: context.isPhone && views.names.length > 3
          ? const ComicStyle(
              textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            )
          : null,
      tabs: views.names,
      selectedIndex: views.open,
      onTap: views.onChanged,
      semanticLabels: [
        for (final (i, name) in views.names.indexed)
          switch (views.badges[i]) {
            (_, final said) => '$name${context.words.listSeparator}$said',
            null => name,
          },
      ],
      tabWidgets: [
        for (final (i, name) in views.names.indexed)
          switch ((views.badges[i], counted ? (views.counts?[i]) : null)) {
            ((final count, _), _) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(child: Text(name, maxLines: 1)),
                _Count(count),
              ],
            ),
            (_, final count?) => Text('$name\u{a0}$count', maxLines: 1),
            _ => Text(name, maxLines: 1),
          },
      ],
    );
    final counts = views.counts;
    if (counts == null) return bar(counted: false);
    return LayoutBuilder(
      builder: (context, box) {
        final widest = [
          for (final (i, name) in views.names.indexed)
            widthOfAll(context, [
              TextSpan(text: '$name\u{a0}${counts[i]}'),
            ], t.type.title),
        ].reduce(math.max);
        return bar(counted: (widest + 22) * views.names.length <= box.maxWidth);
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
  }) => _Part(
    padding: kind == StudioCard.picked
        ? const EdgeInsets.symmetric(
            horizontal: ComicSpace.gap,
            vertical: ComicSpace.close,
          )
        : null,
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
  }) => ComicPanel(
    padding: const EdgeInsets.symmetric(
      horizontal: ComicSpace.gap,
      vertical: ComicSpace.tight,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              top: ComicSpace.near,
              bottom: ComicSpace.close,
            ),
            child: _Heading(title, end: stintText(aside)),
          ),
        for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
      ],
    ),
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
  }) => _InkRow(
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
      spacing: ComicSpace.fine,
      children: [
        Builder(
          builder: (context) => Text(
            title,
            maxLines: titleLines,
            overflow: TextOverflow.ellipsis,
            style: context.comicTheme.type.title,
          ),
        ),
        if (facts != null)
          Builder(
            builder: (context) => Text(
              facts,
              maxLines: factLines ?? 3,
              overflow: TextOverflow.ellipsis,
              style: context.comicTheme.type.meta,
            ),
          ),
      ],
    ),
  );

  @override
  Widget line(BuildContext context) => const _Rule();

  /// Each question is a panel of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : ComicSpace.gap),
    child: ComicPanel(bleed: true, child: child),
  );

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => _Scene(
    who: who,
    says: question,
    caption: facts.join(context.words.dot),
    act: open,
    child: body,
  );

  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) => _AtTask(
    who: who,
    title: title,
    facts: facts,
    time: time,
    onPressed: onPressed,
  );

  /// What belongs to a page stands on a sheet of its own beside it.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Workbench(page: page(body), side: side);

  @override
  bool get chatsHaveSide => true;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => ComicWell(padding: padding, child: child);

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Part(
    padding: const EdgeInsets.symmetric(
      horizontal: ComicSpace.gap,
      vertical: ComicSpace.tight,
    ),
    child: _Terms(terms),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => ComicAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        ComicDisclosure(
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
  }) => ComicPanel(
    child: ComicEmptyState(
      title: Text(title),
      body: stintText(body),
      action: act == null ? null : button(context, act, onAct),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: const ComicPanel(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(child: ComicLoadingState()),
      ),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => ComicPanel(
    child: ComicErrorState(
      title: Text(title),
      message: Text(help),
      onRetry: onRetry,
    ),
  );

  @override
  double get columnGap => ComicSpace.gap;

  @override
  double get faceOverMarks => 26;

  // What a person presses.

  /// A button as wide as its words, as far as there is room.
  static const _asWide = ComicStyle(
    maximumSize: WidgetStatePropertyAll(Size.infinite),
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
    // In a line of words, a way on has their size and their hand.
    if (act == StudioAct.quiet && small) return _Link(label, act: onPressed);
    final size = small ? ComicButtonSize.small : ComicButtonSize.medium;
    // The words say it.
    final leading = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label);
    return switch (act) {
      StudioAct.main => ComicButton.filled(
        icon: leading,
        size: size,
        style: _asWide,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => ComicButton.text(
        icon: leading,
        size: size,
        style: _asWide,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      _ => ComicButton(
        icon: leading,
        size: size,
        style: _asWide,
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
    bare: small || sign == StudioSign.more,
    badge: badge,
  );

  @override
  Widget run(List<Widget> buttons) => RawChipGroup(
    spacing: ComicSpace.near,
    runSpacing: ComicSpace.near,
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
            spacing: ComicSpace.near,
            runSpacing: ComicSpace.near,
            children: [no, yes],
          );
  }

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) {
    final t = context.comicTheme;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: ComicPressable(
          onPressed: onPressed,
          semanticLabel: label,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ComicSpace.tight,
                children: [
                  Flexible(child: Text(label, style: t.type.meta)),
                  Icon(
                    open
                        ? LucideIcons.chevronDown
                        : LucideIcons.chevronRightDir,
                    size: 16,
                    color: t.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => ComicPressable(
    onPressed: onPressed,
    semanticLabel: label,
    radius: 40,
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
    final t = context.comicTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return Builder(
      builder: (anchor) => ComicPressable(
        semanticLabel: '$label: $name',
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
            padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ComicSpace.tight,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.type.title,
                  ),
                ),
                const Icon(LucideIcons.chevronDown, size: 18),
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
      return ComicToggleGroup<T>(
        semanticLabel: label,
        emptySelectionAllowed: true,
        // As large as the words beside them.
        style: const ComicStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 16)),
        ),
        values: [...names.keys],
        labelOf: (value) => names[value]!,
        selected: {?value},
        onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
      );
    }
    return ComicSegmentedButton<T>(
      semanticLabel: label,
      expandedInsets: wide ? EdgeInsets.zero : null,
      // As wide as the longest name asks, at any size of text.
      rowSegmentWidth: math.max(
        104,
        [
              for (final (_, name) in options)
                widthOfAll(context, [
                  TextSpan(text: name),
                ], context.comicTheme.type.title),
            ].reduce(math.max) +
            40,
      ),
      segments: [
        for (final (value, name) in options) ComicButtonSegment(value, name),
      ],
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => ComicSwitchRow(
    label: Text(label),
    note: stintText(note),
    isFirst: true,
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
  }) => ComicSlider(
    label: label,
    quiet: true,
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
      ? ComicChip(Text(label), selected: on ?? false, onPressed: onPressed)
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: ComicChip(
            Text(label),
            selected: true,
            icon: const Icon(LucideIcons.x),
            onPressed: remove.$2,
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
  }) => ComicTextField(
    labelText: label,
    hintText: hint,
    errorText: error,
    controller: controller,
    initialValue: value,
    keyboardType: unit == null ? null : TextInputType.number,
    trailing: unit == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(end: ComicSpace.near),
            child: Text(unit, style: text(context).quiet),
          ),
    minLines: lines > 1
        ? lines
        : wraps
        ? 1
        : null,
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

  // One kind of field for one of several, short list or long: its arrow stands
  // at every field's end.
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
      ? ComicRadioGroup<T>(
          labelText: label,
          groupValue: value,
          errorText: error,
          options: [
            for (final (value, name) in options) ComicRadio(value, name),
          ],
          onChanged: onChanged,
        )
      : ComicSelect<T>(
          labelText: label,
          hintText: hint,
          errorText: error,
          value: value,
          options: [
            for (final (value, name) in options) ComicSelectOption(value, name),
          ],
          onChanged: onChanged,
        );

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
        ? ComicCheckboxGroup<T>(
            label: Text(label),
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : ComicMultiSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            values: values,
            onChanged: onChanged,
          );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => ComicSelectField(
    labelText: label,
    value: context.words.dueDate(value),
    onPressed: () async {
      final chosen = await showComicDatePicker(
        context,
        value: value,
        firstDate: DateTime(2020),
        lastDate: DateTime(2040, 12, 31),
        currentDate: studyToday,
        title: label,
        cancelText: context.host.w.cancel,
      );
      if (chosen != null) onChanged(calendarDay(chosen));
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
  }) => ComicSelectField(
    labelText: label,
    value: switch (value.end) {
      final end? => rangeWords(
        context,
        context.words.dueDate(value.start),
        context.words.dueDate(end),
      ),
      null => context.words.dueDate(value.start),
    },
    maxLines: 4,
    onPressed: () async {
      final chosen = await showComicDateRangePicker(
        context,
        value: value,
        firstDate: first,
        lastDate: last,
        currentDate: studyToday,
        title: label,
        cancelText: context.host.w.cancel,
      );
      if (chosen != null) onChanged(chosen);
    },
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => ComicSelectField(
    labelText: label,
    value: context.words.clock(minute),
    onPressed: () async {
      final chosen = await showComicTimePicker(
        context,
        value: ComicTime(minute ~/ 60, minute % 60),
        use24hFormat: true,
        title: label,
        cancelText: context.host.w.cancel,
      );
      if (chosen != null) onChanged(chosen.hour * 60 + chosen.minute);
    },
  );

  // Fields have edges of their own: room between them, no rule.
  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ComicSpace.near,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => ComicFormField(Text(label), group: parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => ComicSearchField(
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
  }) => ComicPopover(
    semanticLabel: label,
    width: 440,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    anchorBuilder: (context, anchor) =>
        // Beside an open task the list has little room: the search needs it more.
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? signButton(context, sign, button, anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    builder: (context, _) => _InPanel(child: Builder(builder: builder)),
  );

  // A talk.

  /// A balloon's line is as long as a line of a book.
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
      _Inset.of(context).copyWith(top: ComicSpace.gap, bottom: ComicSpace.room);

  @override
  bool get talkBarRunsOn => true;

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => Builder(
    // In its page, which knows its own room at the sides.
    builder: (context) => _TalkFrame(
      talk: SingleChildScrollView(
        padding: _Inset.of(context)
            .copyWith(top: ComicSpace.wide, bottom: ComicSpace.wide),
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
  }) => ComicFollowEnd(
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
    return ComicPanel(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ComicSpace.close,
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
            child: ComicSoundBars(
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
  }) => ComicMessageBubble(
    text: text,
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
    position: position,
    sender: sender,
    time: time,
    status: status,
    child: Builder(builder: (context) => Text(text, style: _handOf(context))),
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => _Arrives(span, isNew: isNew);

  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => _Says(message.who, follows: follows, child: words);

  @override
  Widget thinks(BuildContext context, Widget line, {required bool working}) =>
      working ? _Thinks(child: line) : line;

  /// A panel pops onto the page, at full ink.
  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? .92 : 1, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : context.comicTheme.motion.raise,
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(
        scale: v,
        alignment: AlignmentDirectional.topStart.resolve(
          Directionality.of(context),
        ),
        child: child,
      ),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      ComicCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: ComicStyle(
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
            StudioShare(:final who?) => _printOf(context, who),
            StudioShare(:final project?) => _projectOf(context, project).$2,
            _ => _printAt(context, i),
          },
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final t = context.comicTheme, w = context.words;
    return ComicTier(
      children: [
        for (final figure in figures)
          MergeSemantics(
            child: ComicPanel(
              caption: Text(figure.label),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RawStatValue(
                    fit: true,
                    child: Text(
                      figure.value ?? w.duration(figure.minutes!),
                      maxLines: 1,
                      style: t.type.number(40),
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
    final c = context.crew.c, w = c.words, type = context.comicTheme.type;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Widget figure(int minutes, {bool strong = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style:
          (strong
                  ? type.title.copyWith(fontWeight: FontWeight.w800)
                  : type.body)
              .tabular,
    );
    return ComicTable(
      columns: [
        Text(w.name),
        for (final project in projects) Text(c.projectName(project)),
        Text(w.total),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Text(c.personName(who), style: type.title),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), strong: true),
          ],
        [
          Text(w.everybody, style: type.title),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              strong: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            strong: true,
          ),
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
      ComicThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => ComicSlideToConfirm(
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
  }) => ComicFileUpload(
    labelText: label,
    hintText: hint,
    dragging: over,
    onChoose: onPressed,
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
    builder: (context, box) => ComicBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 3 * ComicSpace.gap) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) =>
      ComicPanel(padding: const EdgeInsets.all(ComicSpace.near), child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.comicTheme, c = t.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: over ? c.caption : c.card,
        border: Border.fromBorderSide(
          _ink(context, 2.5).copyWith(color: shut ? c.divider : null),
        ),
        borderRadius: _cornersOf(context),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: t.type.label.copyWith(
            color: over
                ? c.onCaption
                : shut
                ? c.textSecondary
                : c.text,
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
  }) => ComicSwipeActions(
    key: key,
    endActions: [
      RawSwipeAction(
        label: label,
        data: _signs[StudioSign.delete],
        isDestructiveAction: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => ComicSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => ComicAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final shown = showComicSnackBar(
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
    return showComicMenu<T>(
      anchor,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      // What opens one stands at the end of its line.
      align: menuAlign(anchor),
      items: [
        for (final choice in choices)
          ComicMenuItem(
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
  }) => showComicDialog<T>(
    context,
    builder: (dialog) => ComicDialog(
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
  ) => showComicImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.host.c;
    showComicDialog<void>(
      context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
