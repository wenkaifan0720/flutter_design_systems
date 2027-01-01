part of '../stint_terminal.dart';

/// Stint's pages in Terminal's parts, on its grid: everything stands on whole
/// cells and lines, what belongs together has a frame with its name on it, and
/// a talk is a log.
class _TerminalKit extends StudioKit {
  const _TerminalKit(this.grid);

  /// The grid at the reader's text size.
  final TermGrid grid;

  // Room.

  /// One empty line, or none: the lines keep themselves apart.
  @override
  double down(double gap) => gap < 12 ? 0 : grid.lineHeight;

  /// None: a frame has half a line round it, and a rule stands on a line of its
  /// own.
  @override
  double between(double gap) => 0;

  /// Whole cells.
  @override
  double along(double gap) =>
      gap < 3 ? 0 : grid.cols(math.max(1, (gap / 9).round()));

  @override
  double get gutter => grid.cols(2);
  @override
  Widget beside(Widget first, Widget second, {(int, int) shares = (1, 1)}) =>
      _Beside([first, second], shares: [shares.$1, shares.$2]);
  @override
  double get fieldsWidth => grid.cols(38);
  @override
  double get columnGap => grid.cellWidth;
  @override
  double get bare => 18;

  /// A bracket and the cell before it.
  @override
  double get actionFrame => grid.cols(2);

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final ink = context.termTheme;
    return StudioText(
      title: ink.boldStyle,
      name: ink.boldStyle,
      row: ink.textStyle,
      body: ink.textStyle,
      reading: ink.textStyle,
      quiet: ink.dimStyle,
      small: ink.dimStyle,
      heading: ink.boldStyle,
      faint: ink.dim,
      good: ink.success,
      goodGround: ink.success.withValues(alpha: .12),
      bad: ink.danger,
    );
  }

  /// The lines of a longer text are a line of the grid apart, as all are.
  @override
  TextStyle open(TextStyle style, double height) => style;

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) => SizedBox(
    width: grid.widthOf(_signs[sign]!),
    child: Builder(
      builder: (context) => ExcludeSemantics(
        child: Text(
          _signIn(context, sign),
          softWrap: false,
          style: TextStyle(color: color),
        ),
      ),
    ),
  );

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      this.sign(sign, color: who == null ? null : _inkOf(context, who));

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      SizedBox(width: grid.cols(_Face.cols), child: _Face(who));

  /// It is letters on the grid, and grows as they do.
  @override
  double faceGrowth(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(36) / 36;

  /// Its box outside, by which a row knows how wide it is.
  @override
  Widget quietFace(BuildContext context, String who, {double size = 36}) =>
      SizedBox(
        width: grid.cols(_Face.cols),
        child: ExcludeSemantics(child: _Face(who)),
      );

  /// A few: how many they are.
  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => SizedBox(
    width: grid.cols(_Face.cols),
    child: ExcludeSemantics(
      child: Text(
        '[${context.words.number(members.length)}]',
        style: context.termTheme.boldStyle,
      ),
    ),
  );

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => SizedBox(width: grid.cellWidth, child: _ProjectMark(project));

  @override
  Color? nameColor(BuildContext context, String who) => _inkOf(context, who);

  @override
  Widget dot(BuildContext context, String who) => ExcludeSemantics(
    child: Text('■', style: TextStyle(color: _inkOf(context, who))),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      TermWorkMark(state: state, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      TermBadge(count: count, tone: TermTone.warning, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => TermCounter(
    value: value,
    format: context.words.number,
    textStyle: context.termTheme.dimStyle,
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
  }) => RawRoutePresentationScope(
    presentation: back == null
        ? RawRoutePresentation.root
        : RawRoutePresentation.pushed,
    child: _Page(
      title: title,
      back: back,
      acts: acts,
      scroll: scroll,
      footer: footer,
      body: body,
    ),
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
    back: back,
    acts: [?act],
    views: this.views(context, views),
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      TermPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: grid.cellWidth);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final ink = context.termTheme;
    // How wide all of them are, a cell between two and [round] at either side of
    // each one's words.
    double width({required int round, bool counted = false}) => [
      for (final (i, name) in views.names.indexed)
        grid.widthOf(counted ? '$name ${views.counts![i]}' : name) +
            grid.cols(2 * round + 1),
    ].fold(-grid.cellWidth, (sum, one) => sum + one);
    Widget bar({bool counted = false, bool close = false}) => TermTabBar(
      showNumbers: false,
      style: close
          ? const TermStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero))
          : null,
      selectedIndex: views.open,
      onTap: views.onChanged,
      tabs: [
        for (final (i, name) in views.names.indexed)
          Text.rich(
            TextSpan(
              text: name,
              children: [
                if (views.badges[i] case (final count, final label))
                  TextSpan(
                    text: '\u00a0${context.words.number(count)}',
                    semanticsLabel: '${context.words.listSeparator}$label',
                    style: TextStyle(color: ink.warning),
                  )
                else if (counted)
                  TextSpan(
                    text: '\u00a0${views.counts![i]}',
                    style: TextStyle(color: ink.dim),
                  ),
              ],
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: views.label,
      child: views.counts == null
          ? bar()
          : LayoutBuilder(
              builder: (context, box) {
                // The bar keeps a cell at either side for its arrows.
                final room = box.maxWidth - grid.cols(2);
                return bar(
                  counted: width(round: 1, counted: true) <= room,
                  close: width(round: 1) > room && width(round: 0) <= room,
                );
              },
            ),
    );
  }

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => kind == StudioCard.form
      // Its fields have a frame each.
      ? child
      : TermPane(
          focused: kind == StudioCard.picked ? true : null,
          child: child,
        );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => TermPane(title: Text(title), trailing: trailing, child: child);

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => TermPane.list(
    title: stintText(title),
    trailing: stintText(aside),
    children: rows,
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
  }) => _row(
    key: key,
    leading: leading,
    title: title,
    facts: facts,
    factLines: factLines,
    trailing: trailing,
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  // Where one of [all], the facts of a list whose rows stand alike, has no room beside
  // its title, each stands under its own.
  Widget _row({
    Key? key,
    Widget? leading,
    required String title,
    String? facts,
    int? factLines,
    Widget? trailing,
    Widget? act,
    bool selected = false,
    VoidCallback? onPressed,
    VoidCallback? onHold,
    List<String> all = const [],
  }) => LayoutBuilder(
    key: key,
    builder: (context, box) {
      final cols = grid.colsIn(box.maxWidth);
      final oneLine = cols >= TermListTile.besideCols;
      // A person's or an agent's: a short name, and longer facts.
      final several = facts?.contains('\n') ?? false;
      // The tile reads how wide plain words at its end are.
      final end = switch (trailing) {
        KitText(:final data?, :final style) => Text(data, style: style),
        _ => trailing,
      };
      // What a short name takes with its sign, and what the facts have beside it.
      const short = 25;
      // Facts of several lines have none: a list of them stands under its names.
      final besideShort =
          (trailing != null || act != null || (factLines ?? 1) == 1) &&
          grid.widthOf(title) + (leading == null ? 0 : grid.cols(2)) <=
              grid.cols(short) &&
          facts != null &&
          !several &&
          grid.widthOf(facts) <=
              grid.cols(cols - short - 3) -
                  switch (end) {
                    null => 0,
                    Text(:final data?) => grid.widthOf(data) + grid.cellWidth,
                    // A face or a count, and the cell before it.
                    _ => grid.cols(5),
                  };
      // Facts begin in one column down a list, near the titles.
      final titleCols = several && cols >= 72
          ? 18
          : cols >= 100
          ? 56
          : cols >= 72
          ? 40
          : besideShort
          ? short
          : null;
      // On half a page there is no room for longer ones beside the title: they
      // stand under it. So do several, all rows alike, where the longest
      // wouldn't fit.
      // What the margins, the cells between the words and a time at the end leave.
      final beside = cols - (titleCols ?? cols * 3 ~/ 5) - 16;
      final under =
          all.any((facts) => grid.widthOf(facts) > grid.cols(beside)) ||
          oneLine &&
              facts != null &&
              (several
                  ? cols < 104
                  : cols < 72 &&
                        !besideShort &&
                        grid.widthOf(facts) >
                            box.maxWidth * .4 - grid.cols(6)) &&
              (end == null || several && end is Text) &&
              act == null;
      // Beside the task it opened a list is there to find the next one by: its
      // rows keep to one line, so that the one that was pressed stays.
      final open = context.terminal.c;
      final finds =
          !context.isPhone &&
          !oneLine &&
          open.place == Place.tasks &&
          open.draft != null;
      // Part of the row to a screen reader, as its words are.
      final lead = onHold == null || leading == null
          ? leading
          : SizedBox(
              width: leading is SizedBox ? leading.width : null,
              child: Semantics(onLongPress: onHold, child: leading),
            );
      final pane = context.findAncestorWidgetOfExactType<TermPane>();
      final row = TermListTile(
        leading: lead,
        title: Text(title),
        subtitle: stintText(
          finds
              ? null
              : oneLine && !under
              ? facts?.replaceAll('\n', context.words.dot)
              : facts,
        ),
        semanticLabel: finds
            ? [title, ?facts].join(context.words.listSeparator)
            : null,
        titleCols: titleCols,
        stacked: under ? true : null,
        trailing: end,
        action: act,
        selected: selected,
        // Under other things in a frame it has the frame's own inset.
        style: pane != null && pane.padding == null
            ? const TermStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero))
            : null,
        onTap: onPressed,
      );
      // Its words a cell in, as in a frame.
      return pane != null
          ? row
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: grid.cellWidth),
              child: row,
            );
    },
  );

  /// A row reads how wide plain words at its end are, so that how far an agent is
  /// isn't cut beside them.
  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) {
    final crew = context.crew;
    final since = crew.atWork.where((now) => now.who == who).firstOrNull?.since;
    Widget row(Widget time) => _row(
      leading: face(context, who),
      title: title,
      facts: facts,
      factLines: 5,
      trailing: time,
      onPressed: onPressed,
      all: [for (final now in crew.atWork) factsOfWork(crew, now)],
    );
    if (since == null) return row(time);
    return ValueListenableBuilder(
      valueListenable: crew.seconds,
      builder: (context, _, _) => row(
        KitText(
          context.words.duration(
            math.max(1, crew.now.difference(since).inMinutes),
          ),
          style: text(context).small,
        ),
      ),
    );
  }

  @override
  Widget over(Widget words, Widget act) =>
      _OnKeyline(child: super.over(words, act));

  /// A row's end is one line high.
  @override
  Widget ends(List<Widget> parts) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: grid.cellWidth,
      children: parts,
    ),
  );

  @override
  Widget line(BuildContext context) => const TermDivider();
  @override
  Widget? rule(BuildContext context) => null;

  /// A row is one line on a wide page, and a list has the whole page then; a
  /// tablet has two lists beside each other, their rows of two lines.
  @override
  bool halves(BuildContext context) =>
      !context.isPhone &&
      !largeText(context) &&
      MediaQuery.sizeOf(context).width < _WorkspaceState._sideFrom;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => ColoredBox(
    color: context.termTheme.surface,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: along(padding.left),
        vertical: down(padding.top),
      ),
      child: child,
    ),
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _OnKeyline(child: _Terms(terms));

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => TermAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        TermDisclosure(
          value: i,
          title: Text('${fold.title}${context.words.dot}${fold.facts}'),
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
  }) => TermEmptyState(
    title: Text(title),
    message: stintText(body),
    glyph: sign == null ? const Text('∅') : Text(_signIn(context, sign)),
    action: act == null
        ? null
        : _Key(TermButton(label: Text(act), onPressed: onAct)),
  );

  @override
  Widget loading(BuildContext context, String label) =>
      TermSkeleton(lines: 6, semanticLabel: label);

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => TermStatusView(
    status: TermStatus.error,
    title: Text(title),
    message: Text(help),
    action: _Key(
      TermButton(
        label: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        onPressed: onRetry,
      ),
    ),
  );

  // What a person presses.

  /// Words in brackets need no sign beside them.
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
    final button = act == StudioAct.main
        ? _Key(TermButton.filled(label: Text(label), onPressed: onPressed))
        : _Key(
            TermButton(
              label: Text(label),
              isDestructiveAction: act == StudioAct.danger,
              onPressed: onPressed,
            ),
          );
    // Only a phone has buttons as wide as the page.
    return wide && !context.isPhone
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: button,
          )
        : button;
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
  }) => _SignKey(
    _signIn(context, sign),
    label: label,
    hint: hint,
    badge: badge,
    onPressed: onPressed,
  );

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => Wrap(
    alignment: WrapAlignment.end,
    spacing: grid.cellWidth,
    children: [
      button(context, other.$1, other.$2),
      button(context, main.$1, main.$2, act: StudioAct.main),
    ],
  );

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) {
    final glyphs = context.termGlyphs;
    final shut = Directionality.of(context) == TextDirection.ltr
        ? glyphs.collapsed
        : glyphs.collapsedRtl;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: _Press(
          label: label,
          onPressed: onPressed,
          builder: (context, color) => Text(
            '${open ? glyphs.expanded : shut} $label',
            style: context.termTheme.textStyle.copyWith(
              color: color ?? context.termTheme.dim,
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
  }) => _Press(label: label, onPressed: onPressed, builder: (_, _) => child);

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return TermMenu(
      semanticLabel: label,
      items: [
        for (final (option, name) in options)
          TermMenuItem(
            label: Text(name),
            checked: option == value,
            onPressed: () => onChanged(option),
          ),
      ],
      // At a large text size it leaves the words beside it their room.
      anchorBuilder: (context, anchor) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width / 2,
          minHeight: context.termTheme.brackets.button.isNone
              ? grid.lines(2)
              : 0,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _Key(
            TermButton(
              label: Text.rich(
                TextSpan(
                  text: '$name ${context.termGlyphs.dropdown}',
                  semanticsLabel: '$label: $name',
                ),
              ),
              // A block is one line high: under each other they keep apart.
              style: context.termTheme.brackets.button.isNone
                  ? TermStyle.from(minimumSize: Size(0, grid.lineHeight))
                  : null,
              onPressed: anchor.toggle,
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
    final names = {for (final (value, name) in options) value: name};
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: wide ? null : 1,
      heightFactor: 1,
      child: TermToggleGroup<T>(
        semanticLabel: label,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        selected: {?value},
        emptySelectionAllowed: clears,
        onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
      ),
    );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => _OnKeyline(
    child: Row(
      spacing: grid.cols(2),
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Text(label)),
              if (note != null) Text(note, style: context.termTheme.dimStyle),
            ],
          ),
        ),
        TermSwitch(value: value, onChanged: onChanged, semanticLabel: label),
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
  }) => TermSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    step: 1,
    semanticFormatterCallback: say,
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
      ? TermChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : _Key(
          TermButton(
            label: Text.rich(
              TextSpan(
                text: '$label ${context.termGlyphs.close}',
                semanticsLabel: remove.$1,
              ),
            ),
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
  }) => value != null
      ? _StartsWith(
          value,
          builder: (context, controller) => write(
            context,
            label: label,
            hint: hint,
            error: error,
            controller: controller,
            lines: lines,
            onChanged: onChanged,
          ),
        )
      : TermTextField(
          controller: controller,
          labelText: label,
          hintText: hint,
          errorText: error,
          suffixText: unit,
          keyboardType: unit == null ? null : TextInputType.number,
          lines: lines,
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
  }) {
    if (open) {
      return RadioGroup<T>(
        groupValue: value,
        onChanged: (v) => onChanged(v!),
        child: RawRadioGroupTraversal<T>(
          child: TermFieldset(
            labelText: label,
            children: [
              for (final (option, name) in options)
                TermRadio<T>(value: option, label: Text(name)),
            ],
          ),
        ),
      );
    }
    final names = {for (final (value, name) in options) value: name};
    return type
        ? TermCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            onSelected: onChanged,
          )
        : TermSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                TermSelectItem(value: value, label: name),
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
        ? Padding(
            // It has no frame to part it from the next.
            padding: EdgeInsets.only(bottom: grid.lineHeight),
            child: TermCheckboxGroup<T>(
              labelText: label,
              options: [...names.keys],
              labelOf: (value) => names[value]!,
              value: values.toSet(),
              onChanged: (chosen) => onChanged([...chosen]),
            ),
          )
        : TermTagInput<T>(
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
  }) => TermDatePicker(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    onChanged: onChanged,
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => TermDateRangePicker(
    labelText: label,
    value: value,
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    onChanged: onChanged,
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => TermTimeField(
    labelText: label,
    value: TermTime(hour: minute ~/ 60, minute: minute % 60),
    helperText: null,
    onChanged: (time) => onChanged(time.hour * 60 + time.minute),
  );

  /// In a frame with its name on it, as every field has one.
  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => TermPane(title: Text(label), child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => TermTextField(
      controller: controller,
      prompt: const Text('/'),
      hintText: hint,
      textInputAction: TextInputAction.search,
      suffix: controller.text.isEmpty
          ? null
          : _SignKey(
              context.termGlyphs.close,
              label: clear,
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            ),
      onChanged: onChanged,
    ),
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => TermPopover(
    semanticLabel: label,
    title: Text(label),
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    cols: 52,
    anchorBuilder: (context, anchor) =>
        this.button(context, button, anchor.toggle),
    builder: builder,
  );

  // A talk.

  @override
  double get talkWidth => grid.cols(96);

  @override
  bool get talkBarRunsOn => true;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      field,
      SizedBox(height: MediaQuery.paddingOf(context).bottom),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      EdgeInsets.fromLTRB(grid.cellWidth, 0, grid.cellWidth, grid.lineHeight);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: grid.lineHeight),
          child: form,
        ),
      ),
      field,
      SizedBox(height: MediaQuery.paddingOf(context).bottom),
    ],
  );

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => TermFollowEnd(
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
  }) {
    final prompt = _Prompt(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    return triggers.isEmpty
        ? prompt
        : TermMentions(
            triggers: triggers,
            colorOf: (mention) => switch (mention.value) {
              final String who => _inkOf(context, who),
              _ => context.termTheme.accent,
            },
            child: prompt,
          );
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => TermPane(
    focused: true,
    child: Row(
      spacing: grid.cellWidth,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: TermSoundBars.recording(level)),
        Text(length, style: text(context).small),
        _SignKey(_sendSign, label: context.words.send, onPressed: onSend),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: grid.cellWidth,
      children: [
        signButton(
          context,
          playing ? StudioSign.pause : StudioSign.play,
          playing ? w.pause : w.play,
          onPlay,
        ),
        SizedBox(
          width: grid.cols(20),
          child: TermSoundBars(
            levels: levels,
            position: position,
            duration: length,
            onSeek: onSeek,
            semanticLabel: w.voiceMessage,
          ),
        ),
        Text(w.playLength(length), style: text(context).small),
      ],
    );
  }

  @override
  Widget message(BuildContext context, MessageLine line) => _LogEntry(line);

  /// A comment, as a line of the log.
  @override
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  }) => _OnKeyline(
    child: _Comment(
      text,
      own: own,
      follows:
          position == RawChatRunPosition.middle ||
          position == RawChatRunPosition.last,
      sender: sender,
      time: time,
      status: status,
    ),
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => TermArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : context.termTheme.motion.screen,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      TermCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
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
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: share.who == null
              ? _projectInk(context, share.project)
              : _inkOf(context, share.who!),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) =>
      LayoutBuilder(
        builder: (context, box) {
          final across = box.maxWidth >= grid.cols(20 * figures.length);
          // What a change is beside is said where it has room, so that all
          // figures are one height.
          final room = box.maxWidth >= grid.cols(36 * figures.length);
          final w = context.words;
          Widget one(StudioFigure figure) => TermStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            valueParts: figure.minutes == null
                ? null
                : w.durationParts(figure.minutes!),
            delta: figure.change == 0 ? null : w.duration(figure.change.abs()),
            deltaUp: figure.change > 0,
            detail: figure.change == 0
                ? figure.note ?? ' '
                : room
                ? figure.beside
                : null,
          );
          return across
              ? _Beside([for (final figure in figures) one(figure)])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final figure in figures) one(figure)],
                );
        },
      );

  @override
  Widget hoursTable(
    BuildContext context, {
    required String label,
    required List<String> projects,
    required List<(String, List<int>)> rows,
  }) {
    final c = context.crew.c, w = c.words, strong = context.termTheme.boldStyle;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Widget figure(int minutes, {bool all = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: all ? strong : null,
    );
    int cells(Iterable<String> words) => words
        .map((said) => (grid.widthOf(said) / grid.cellWidth).ceil())
        .reduce(math.max);
    // A column is as wide as its widest word, and the names have the rest; where
    // there is none, the table is pulled along.
    final names = cells([
      w.name,
      w.everybody,
      for (final (who, _) in rows) c.personName(who),
    ]);
    final widths = [
      for (final (i, project) in projects.indexed)
        cells([
          c.projectName(project),
          for (final (_, minutes) in rows) w.duration(minutes[i]),
          w.duration(sum([for (final (_, minutes) in rows) minutes[i]])),
        ]),
      cells([
        w.total,
        w.duration(sum([for (final (_, minutes) in rows) sum(minutes)])),
      ]),
    ];
    Widget table({required bool fits}) => TermTable(
      semanticLabel: label,
      columns: [
        TermColumn(label: w.name, cols: fits ? null : names),
        for (final (i, project) in projects.indexed)
          TermColumn(
            label: c.projectName(project),
            cols: widths[i],
            numeric: true,
          ),
        TermColumn(label: w.total, cols: widths.last, numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Text(
              c.personName(who),
              style: TextStyle(color: _inkOf(context, who)),
            ),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), all: true),
          ],
        [
          Text(w.everybody, style: strong),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              all: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            all: true,
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => table(
        fits:
            grid.colsIn(box.maxWidth) >=
            names + sum(widths) + 2 * widths.length,
      ),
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
  }) => TermSteps(
    steps: [
      for (final (i, name) in names.indexed)
        (
          label: name,
          state: i < now
              ? TermStepState.done
              : i == now
              ? TermStepState.current
              : TermStepState.upcoming,
        ),
    ],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      TermThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => TermSlideToConfirm(
    label: label,
    workingLabel: working,
    doneLabel: done,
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
  }) => _Upload(
    label: label,
    hint: takesDrops ? '$hint ${context.words.dropFiles}' : hint,
    over: over,
    onPressed: onPressed,
  );

  @override
  Widget fileMark(BuildContext context, Attachment file) =>
      SizedBox(width: grid.cols(_Face.cols), child: _FileMark(file));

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
  }) => TermBoard<Task>(
    semanticLabel: label,
    columns: columns,
    // All four stand in a laptop's window.
    columnCols: 24,
    keyOf: (task) => task.id,
    labelOf: (task) => context.words.text(task.title),
    canMove: canMove,
    onMove: onMove,
    onActivate: onOpen,
    itemBuilder: (_, task) => card(task),
  );

  @override
  Widget lifted(BuildContext context, Widget child) =>
      TermPane(raised: true, focused: true, child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final ink = context.termTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: over ? ink.accent : ink.background,
        border: Border.all(
          color: over ? ink.accent : ink.rule,
          width: termStrokeWidth(ink, grid),
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            softWrap: false,
            style: ink.textStyle.copyWith(
              color: over
                  ? ink.onAccent
                  : shut
                  ? ink.dim
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => TermSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => TermAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showTermToast(
    context,
    message: text,
    tone: TermTone.success,
    actionLabel: act?.$1,
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    final several = choices.any((choice) => choice.chosen);
    T? chosen;
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => TermMenu(
        semanticLabel: label,
        align: standsAtEnd(anchor)
            ? RawPopoverAlign.end
            : RawPopoverAlign.start,
        anchorBuilder: builder,
        items: [
          for (final choice in choices)
            TermMenuItem(
              label: Text(choice.label),
              leading: choice.leading,
              checked: several ? choice.chosen : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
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
    title: Text(title),
    label: title,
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
  }) => _raise<T>(
    context,
    title: Text(title),
    label: title,
    isAlert: true,
    actions: (context) => [
      for (final (value, label, act) in answers.reversed)
        button(context, label, () => Navigator.pop(context, value), act: act),
    ],
    builder: message == null ? null : (_) => Text(message),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showTermImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showTermDialog<void>(
    context: context,
    builder: (_) => _Viewer(
      c: context.crew.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  );
}
