part of '../stint_pixel_art.dart';

const _signs = {
  StudioSign.add: PixelIcons.add,
  StudioSign.back: PixelIcons.back,
  StudioSign.close: PixelIcons.close,
  StudioSign.check: PixelIcons.check,
  StudioSign.again: PixelIcons.refresh,
  StudioSign.more: PixelIcons.more,
  StudioSign.edit: PixelIcons.edit,
  StudioSign.delete: PixelIcons.trash,
  StudioSign.move: PixelIcons.folder,
  StudioSign.complete: PixelIcons.success,
  StudioSign.selectSeveral: PixelIcons.tasks,
  StudioSign.picked: _Glyphs.ticked,
  StudioSign.notPicked: _Glyphs.box,
  StudioSign.filters: PixelIcons.filter,
  StudioSign.play: PixelIcons.play,
  StudioSign.pause: PixelIcons.pause,
  StudioSign.printer: _Glyphs.printer,
  StudioSign.tour: PixelIcons.flag,
  StudioSign.chat: PixelIcons.comment,
  StudioSign.project: PixelIcons.folder,
  StudioSign.task: PixelIcons.tasks,
  StudioSign.entry: PixelIcons.clock,
  StudioSign.write: PixelIcons.edit,
  StudioSign.talks: PixelIcons.comment,
  StudioSign.folder: PixelIcons.folder,
  StudioSign.text: PixelIcons.document,
  StudioSign.map: _Glyphs.map,
  StudioSign.picture: PixelIcons.image,
  StudioSign.sheet: PixelIcons.chart,
  StudioSign.today: PixelIcons.home,
  StudioSign.tasks: PixelIcons.tasks,
  StudioSign.projects: PixelIcons.folder,
  StudioSign.time: PixelIcons.clock,
  StudioSign.chats: PixelIcons.comment,
  StudioSign.settings: PixelIcons.settings,
  StudioSign.open: _Glyphs.ring,
  StudioSign.light: PixelIcons.sun,
  StudioSign.dark: PixelIcons.moon,
};

/// Stint's pages in Pixel's parts: windows of a game on its ground, lists in
/// wells, a question in a dialogue box. Everything stands on [grid].
class _PixelKit extends StudioKit {
  const _PixelKit(this.grid);

  final PixelGrid grid;

  int _art(double gap) => gap <= 0 ? 0 : math.max(1, grid.round(gap));

  @override
  double down(double gap) => grid.art(_art(gap));

  @override
  double along(double gap) => grid.art(_art(gap));

  @override
  double get gutter => grid.art(8);

  @override
  double get columnGap => grid.art(6);

  @override
  double get bare => 0;

  @override
  Widget set(Text text) {
    // The letters have one weight: a heavier one would be smeared.
    final style = text.style?.copyWith(fontWeight: FontWeight.w400);
    return PixelDeviceBox(
      style: style,
      child: Text.rich(
        TextSpan(text: text.data, children: [?text.textSpan]),
        style: style,
        textAlign: text.textAlign,
        textDirection: text.textDirection,
        softWrap: text.softWrap,
        overflow: text.overflow,
        maxLines: text.maxLines,
        semanticsLabel: text.semanticsLabel,
      ),
    );
  }

  /// The letters keep the lines they are drawn for.
  @override
  TextStyle open(TextStyle style, double height) => style;

  @override
  StudioText text(BuildContext context) {
    final t = context.px.textTheme, c = context.px.colors;
    final quiet = t.caption.copyWith(color: c.textMuted);
    return StudioText(
      title: t.title,
      name: t.title,
      row: t.body.copyWith(color: c.text),
      body: t.body.copyWith(color: c.text),
      reading: t.body.copyWith(color: c.text),
      quiet: quiet,
      small: quiet,
      heading: t.title,
      faint: c.textMuted,
      good: c.isDark ? c.success.light : c.success.shade,
      goodGround: c.selection,
      bad: c.isDark ? c.danger.light : c.danger.shade,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      PixelIcon(_signs[sign]!, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Slot(_signs[sign]!);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _Emblem(project, art: small ? 16 : 20);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) {
    final c = context.px.colors, tone = _toneOf(context, who);
    return PixelPaint(
      size: (6, 6),
      painter: (canvas) => canvas
        ..rect(0, 0, 6, 6, c.edge)
        ..rect(1, 1, 4, 4, tone),
    );
  }

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      PixelWorkMark(state: state, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => PixelCounter(
    value: value,
    format: (value) => context.words.number(value.toInt()),
    textStyle: context.px.textTheme.title,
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
  }) => _Page(
    title: title,
    back: back,
    acts: acts,
    scroll: scroll,
    bleeds: title == context.words.newChat,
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
    // On a phone the title has the whole line.
    facts: context.isPhone ? const [] : facts,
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
      PixelPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _Page.marginsOf(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final phone = context.isPhone;
    // Four share a phone's width: their names alone, close to each other.
    final close = phone && views.names.length > 3;
    final names = widthOfAll(context, [
      for (final name in views.names) TextSpan(text: name),
    ], context.px.textTheme.body);
    // Too long for the line, in large type or in a wide script, they are in a
    // list that opens, as wide as the page.
    final spare =
        MediaQuery.sizeOf(context).width - margins(context).horizontal - names;
    if (close && spare < grid.art(3 * views.names.length + 4)) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: views.label,
        child: PixelSelect<int>(
          value: views.open,
          items: [
            for (final (i, name) in views.names.indexed)
              PixelSelectItem(value: i, label: name),
          ],
          onChanged: views.onChanged,
        ),
      );
    }
    // In large type two names and a count beside one are too, with their own
    // room round them.
    final counted =
        widthOfAll(context, [
          for (final (count, _) in views.badges.values)
            TextSpan(text: context.words.number(count)),
        ], context.px.textTheme.body) +
        grid.art(9 * views.badges.length);
    final tight = !close && spare - counted < grid.art(13 * views.names.length);
    return PixelTabBar(
      semanticLabel: views.label,
      expand: phone || wide,
      style: tight
          ? PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(
                  grid.art(2),
                  grid.art(2),
                  grid.art(2),
                  grid.art(3),
                ),
              ),
            )
          : close
          ? PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(
                  horizontal: grid.art(
                    spare < grid.art(5 * views.names.length + 4) ? 1 : 2,
                  ),
                  vertical: grid.art(3),
                ),
              ),
            )
          : null,
      selectedIndex: views.open,
      onChanged: views.onChanged,
      tabs: [
        for (final (i, name) in views.names.indexed)
          PixelTab(
            label: Text(name),
            badge: switch ((views.badges[i], views.counts?[i])) {
              ((final count, final said), _) => _Count(count, label: said),
              (_, final count?) when !close => Text(count),
              _ => null,
            },
          ),
      ],
    );
  }

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => _Plate(padding: kind == StudioCard.picked ? 4 : 7, child: child);

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    final section = _Section(title, end: trailing, child: child);
    // What teammates say stands on the ground, as in a chat.
    return title == context.words.comments ? _On.bare(child: section) : section;
  }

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
        : _On.bare(
            child: _Section(
              title,
              end: aside == null ? null : KitText(aside),
              child: box,
            ),
          );
  }

  /// The button goes under the words where the line is too short for both.
  @override
  Widget over(Widget words, Widget act) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: along(12),
    runSpacing: down(8),
    children: [words, act],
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
    leading: leading,
    selected: selected,
    onPressed: onPressed,
    act: act,
    trailing: trailing,
    // Part of the row to a screen reader, as its words are.
    child: Semantics(
      onLongPress: onHold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _set(title, text(context).row, lines: titleLines),
          if (facts != null) ...[
            const PixelGapY(1),
            _set(facts, text(context).quiet, lines: factLines ?? 3),
          ],
        ],
      ),
    ),
  );

  @override
  Widget line(BuildContext context) => const PixelDivider();

  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : grid.art(7)),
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
  }) =>
      _Dialogue(who: who, says: question, facts: facts, act: open, child: body);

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
    leading: _Face(who, size: grid.art(20)),
    trailing: time,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitText(title, style: text(context).row),
        const PixelGapY(1),
        KitText(facts, style: text(context).quiet),
      ],
    ),
  );

  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Sheeted(page: page(body), side: side);

  @override
  bool get chatsHaveSide => true;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Well(padding: 3, child: child);

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => card(context, StudioCard.facts, _Terms(terms));

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => PixelAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        PixelDisclosure(
          value: i,
          title: _TwoLines(fold.title, fold.facts),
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
  }) => _Well(
    padding: 12,
    child: PixelStatusView(
      icon: sign == null ? null : _signs[sign],
      title: Text(title),
      message: stintText(body),
      compact: true,
      actions: [if (act != null) button(context, act, onAct)],
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const PixelGapY(6),
          const PixelSkeleton(height: 30),
        ],
      ],
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => PixelStatusView(
    icon: PixelIcons.offline,
    tone: PixelTone.danger,
    title: Text(title),
    message: Text(help),
    actions: [
      button(
        context,
        RawWidgetsLocalizations.of(context).retryButtonLabel,
        onRetry,
      ),
    ],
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
    // The words say it. It is a pixel higher than they are, and a key with one no
    // higher than a key without.
    final icon = sign == null
        ? null
        : ExcludeSemantics(
            child: Align(
              alignment: Alignment.topCenter,
              widthFactor: 1,
              heightFactor: 11 / 12,
              child: sign,
            ),
          );
    return switch (act) {
      StudioAct.main => PixelButton.primary(
        icon: icon,
        onPressed: onPressed,
        child: Text(label),
      ),
      StudioAct.quiet => PixelButton.text(
        // Its words begin where those over it do.
        style: PixelStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: grid.art(3)),
          ),
        ),
        icon: icon,
        onPressed: onPressed,
        child: Text(label),
      ),
      _ => PixelButton(
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        // What one may ask an agent is never cut on a small phone.
        child: Text(label, maxLines: small ? 2 : null),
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
    flat: small || sign == StudioSign.more,
    badge: badge,
  );

  @override
  Widget run(List<Widget> buttons) => RawChipGroup(
    spacing: grid.art(4),
    runSpacing: grid.art(4),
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
        ? StintPair(first: no, second: yes, spacing: grid.art(5))
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: grid.art(5),
            runSpacing: grid.art(5),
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
    inside: false,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: grid.art(2)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelIcon(
            open ? PixelIcons.collapse : PixelIcons.expand,
            color: context.px.colors.textMuted,
          ),
          const PixelGapX(2),
          Flexible(child: KitText(label, style: text(context).quiet)),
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
  }) => _Press(onPressed: onPressed, label: label, inside: false, child: child);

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
        inside: false,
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
          // It ends where the row does.
          padding: EdgeInsets.symmetric(vertical: grid.art(3)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: _set(name, text(context).row, lines: 1)),
              const PixelGapX(2),
              const PixelIcon(PixelIcons.sortable),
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
  }) {
    final choices = [
      for (final (value, name) in options)
        PixelToggleOption(value: value, label: name),
    ];
    return clears
        ? PixelToggleGroup<T>(
            semanticLabel: label,
            multiSelectionEnabled: false,
            options: choices,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          )
        : PixelSegmentedButton<T>(
            semanticLabel: label,
            expanded: wide || context.isPhone,
            options: choices,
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
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: grid.art(3)),
    // The switch goes under the words where one would break beside it.
    child: RawBesideOrUnder(
      spacing: grid.art(6),
      underSpacing: grid.art(3),
      end: PixelSwitch(
        semanticLabel: [label, ?note].join(context.words.listSeparator),
        value: value,
        onChanged: onChanged,
      ),
      child: ExcludeSemantics(child: _TwoLines(label, note)),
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
  }) => PixelSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    label: say(value),
    semanticFormatterCallback: say,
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
      ? PixelChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: PixelChip(
            label: Text(label),
            icon: const PixelIcon(PixelIcons.close),
            onSelected: (_) => remove.$2(),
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
  }) => _Field(
    label: label,
    hint: hint,
    error: error,
    unit: unit,
    controller: controller,
    value: value,
    lines: lines,
    most: lines > 1 || (wraps && context.isPhone) ? lines + 4 : 1,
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
      ? PixelField(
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
      : PixelSelect<T>(
          labelText: label,
          hintText: hint,
          errorText: error,
          value: value,
          items: [
            for (final (value, name) in options)
              PixelSelectItem(value: value, label: name),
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
      return PixelCheckboxGroup(
        legendText: label,
        errorText: error,
        children: [
          for (final (value, name) in options)
            PixelCheckbox(
              label: Text(name),
              value: values.contains(value),
              onChanged: (_) => turn(value),
            ),
        ],
      );
    }
    // Everybody at once, each a key that stays in: quicker than a list to open.
    return PixelField(
      labelText: label,
      errorText: error,
      mergeSemantics: false,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: run([
          for (final (value, name) in options)
            chip(
              context,
              name,
              on: values.contains(value),
              onPressed: () => turn(value),
            ),
        ]),
      ),
    );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => PixelDatePicker(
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
  }) => PixelDateRangePicker(
    labelText: label,
    value: PixelDateRange(start: value.start, end: value.end ?? value.start),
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
  }) => PixelTimeField(
    labelText: label,
    value: PixelTime(hour: minute ~/ 60, minute: minute % 60),
    alwaysUse24HourFormat: true,
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) {
    // Two times, from and to, stand beside each other: each is short.
    if (fields case [final PixelTimeField from, final PixelTimeField to]) {
      return StintPair(first: from, second: to, spacing: grid.art(7));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: grid.art(7),
      children: fields,
    );
  }

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => PixelField(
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
  }) => PixelSearchField(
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
  }) => PixelPopover(
    semanticLabel: label,
    width: 220,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    builder: (context, anchor) =>
        // Beside an open task the list has little room: the search needs it more.
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? signButton(context, sign, button, anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, close) => _On.bare(child: Builder(builder: builder)),
  );

  @override
  double get talkWidth => grid.art(380);

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      _Sides.of(context).copyWith(top: grid.art(8), bottom: grid.art(10));

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: _Sides.of(context)
          .copyWith(top: grid.art(6), bottom: grid.art(8)),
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
  }) => PixelFollowEnd(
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
          icon: playing ? PixelIcons.pause : PixelIcons.play,
          label: playing ? w.pause : w.play,
          act: onPlay,
        ),
        const PixelGapX(5),
        SizedBox(
          width: grid.art(86),
          child: PixelSoundBars(
            levels: levels,
            position: position,
            duration: length,
            onSeek: onSeek,
            semanticLabel: w.voiceMessage,
          ),
        ),
        const PixelGapX(5),
        KitText(w.playLength(length), style: text(context).small),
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
  }) => PixelChatBubble(
    text: text,
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
    position: position,
    sender: sender,
    time: time,
    status: status,
    alwaysUse24HourFormat: true,
  );

  /// Letter by letter, as in a game's dialogue.
  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) =>
      PixelArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  /// An agent's words stand in a dialogue box of their own.
  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => agentOf(message.who) == null ? words : _Speech(child: words);

  @override
  Widget appear({required bool isNew, required Widget child}) => child;

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      PixelCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: PixelStyle(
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
    return PixelMeter.parts(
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
      semanticLabel: label,
      total: left == null ? null : (sum + left.$1).toDouble(),
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
    );
  }

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final t = context.px.textTheme, w = context.words;
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth / StintTextSize.of(context);
        double widest(TextStyle style) =>
            widestFigure(context, figures, style, around: grid.art(2 * 7 + 8));
        final wide = room >= math.max(200, widest(t.headline)) * figures.length;
        // The longest hours in Chinese are wider than the narrowest phone.
        final style = widest(t.headline) <= room ? t.headline : t.title;
        final plates = [
          for (final figure in figures)
            MergeSemantics(
              child: PixelCard(
                padding: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KitText(figure.label, style: text(context).quiet),
                    const PixelGapY(3),
                    _set(figure.value ?? w.duration(figure.minutes!), style),
                    const PixelGapY(3),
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
                spacing: grid.art(6),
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
    final people = [
      for (final (who, minutes) in rows) (c.personName(who), minutes),
      (
        w.everybody,
        [
          for (final (i, _) in projects.indexed)
            sum([for (final (_, minutes) in rows) minutes[i]]),
        ],
      ),
    ];
    // Each column gets the room its longest word or figure needs.
    int share(Iterable<String> words) =>
        12 +
        words.fold(
          0,
          (most, word) => math.max(
            most,
            grid.ceil(
              widthOfAll(context, [
                TextSpan(text: word),
              ], context.px.textTheme.body),
            ),
          ),
        );
    final shares = [
      share([for (final (name, _) in people) ...name.split(' ')]),
      for (final (i, project) in projects.indexed)
        share([
          ...c.projectName(project).split(' '),
          for (final (_, minutes) in people) say(minutes[i]),
        ]),
      share([w.total, for (final (_, minutes) in people) say(sum(minutes))]),
    ];
    return LayoutBuilder(
      builder: (context, box) =>
          shares.fold(0, (sum, share) => sum + share) <=
              grid.floor(box.maxWidth)
          ? PixelTable(
              semanticLabel: label,
              columns: [
                PixelTableColumn(w.name, flex: shares.first),
                for (final (i, project) in projects.indexed)
                  PixelTableColumn(
                    c.projectName(project),
                    flex: shares[i + 1],
                    numeric: true,
                  ),
                PixelTableColumn(w.total, flex: shares.last, numeric: true),
              ],
              rows: [
                for (final (name, minutes) in people)
                  [
                    Text(name),
                    for (final minutes in minutes) Text(say(minutes)),
                    Text(say(sum(minutes))),
                  ],
              ],
            )
          // Where they have none, each person's hours stand under their name.
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (name, minutes)) in people.indexed) ...[
                  if (i > 0) const PixelDivider(),
                  _Row(
                    onPressed: null,
                    trailing: _set(say(sum(minutes)), text(context).row),
                    child: _TwoLines(
                      name,
                      [
                        for (final (i, project) in projects.indexed)
                          if (minutes[i] > 0)
                            '${c.projectName(project)} ${say(minutes[i])}',
                      ].join('\n'),
                    ),
                  ),
                ],
              ],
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
  }) => _DayBars(label: label, names: names, minutes: minutes, lit: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => PixelStepProgress(steps: names, currentStep: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      PixelThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => PixelSlideToConfirm(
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
  }) => PixelFileUpload(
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

  @override
  Widget board(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required Widget Function(Task task) card,
  }) {
    // How wide a column is, and whether its cards keep a narrow margin.
    (int, bool) columnOf(double width) {
      final room = grid.floor(width), stages = columns.length;
      final scale = context.readersSize, least = (84 * scale).round();
      final all = (room - 5 * (stages - 1)) ~/ stages;
      if (all >= least) return (all, false);
      // Fewer, with the next one's heading in sight.
      for (var across = stages - 1; across > 0; across--) {
        final next = columns[across];
        final heading = grid.ceil(
          widthOfAll(context, [
            TextSpan(
              text: '${next.label} ${context.words.number(next.items.length)}',
            ),
          ], context.px.textTheme.label),
        );
        final wide = (room - 5 * across - heading - 14) ~/ across;
        if (wide >= least) return (wide, false);
        if (all >= 78 * scale) return (all, true);
      }
      return (room, false);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final (wide, narrow) = columnOf(box.maxWidth);
        return PixelBoard<Task>(
          semanticLabel: label,
          columns: columns,
          columnWidth: grid.art(wide),
          style: narrow
              ? PixelStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.all(grid.art(3))),
                )
              : null,
          keyOf: (task) => task.id,
          labelOf: (task) => context.words.text(task.title),
          canMove: canMove,
          onMove: onMove,
          onActivate: onOpen,
          itemBuilder: (_, task) => card(task),
        );
      },
    );
  }

  @override
  Widget lifted(BuildContext context, Widget child) =>
      PixelCard(padding: 5, child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.px, c = t.colors;
    return PixelPaint(
      painter: (canvas) => over
          ? canvas.key(c.fill, colors: c, effects: t.relief, front: 0)
          : canvas.well(colors: c, effects: t.relief, disabled: shut),
      child: Center(
        child: _set(
          label,
          t.textTheme.caption.copyWith(
            color: over
                ? c.fill.onFace
                : shut
                ? c.textFaint
                : c.text,
          ),
          lines: 1,
        ),
      ),
    );
  }

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => PixelSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => PixelAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showPixelToast(
    context,
    Text(text),
    actionLabel: act == null ? null : Text(act.$1),
    onAction: act?.$2,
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
      menu: (context, builder) => PixelMenu(
        semanticLabel: label,
        // What opens one stands at the end of its line.
        align: menuAlign(anchor),
        entries: [
          for (final choice in choices)
            RawMenuEntry(
              label: choice.label,
              // The words say it.
              leading: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        builder: builder,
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
      children: builder(context),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showPixelDialog<T>(
    context: context,
    builder: (dialog) => PixelDialog(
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
  ) => showPixelImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.host.c;
    showPixelDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}

/// Words over quieter ones.
class _TwoLines extends StatelessWidget {
  const _TwoLines(this.first, this.second);

  final String first;
  final String? second;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _set(first, text.row),
        if (second case final second?) ...[
          const PixelGapY(1),
          _set(second, text.quiet),
        ],
      ],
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
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines, most;
  final bool autofocus;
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
  Widget build(BuildContext context) => PixelTextField(
    labelText: widget.label,
    hintText: widget.hint,
    errorText: widget.error,
    suffixText: widget.unit,
    keyboardType: widget.unit == null ? null : TextInputType.number,
    controller: widget.controller ?? own,
    minLines: widget.lines,
    maxLines: widget.most,
    autofocus: widget.autofocus,
    onChanged: widget.onChanged,
  );
}

/// Terms and what they come to, one to a line.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), grid = context.grid;
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, value, onPressed) in terms)
            () {
              final line = Padding(
                padding: EdgeInsets.symmetric(vertical: grid.art(3)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: grid.art(grid.floor(box.maxWidth) * 2 ~/ 5),
                      child: KitText(name, style: text.quiet),
                    ),
                    const PixelGapX(5),
                    Expanded(
                      child: KitText(
                        value,
                        style: text.body.copyWith(
                          decoration: onPressed == null
                              ? null
                              : TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              return onPressed == null
                  ? MergeSemantics(child: line)
                  : _Press(
                      onPressed: onPressed,
                      label: '$name, $value',
                      inside: false,
                      child: line,
                    );
            }(),
        ],
      ),
    );
  }
}
