part of '../stint_fluent2_design.dart';

const _signs = {
  StudioSign.add: Fluent2Icons.add,
  StudioSign.back: Fluent2Icons.arrowLeft,
  StudioSign.close: Fluent2Icons.dismiss,
  StudioSign.check: Fluent2Icons.checkmark,
  StudioSign.again: Fluent2Icons.arrowClockwise,
  StudioSign.more: Fluent2Icons.moreHorizontal,
  StudioSign.edit: Fluent2Icons.edit,
  StudioSign.delete: Fluent2Icons.delete,
  StudioSign.move: Fluent2Icons.folder,
  StudioSign.complete: Fluent2Icons.checkmarkCircle,
  StudioSign.selectSeveral: Fluent2Icons.taskListLtr,
  StudioSign.picked: Fluent2Icons.checkmarkCircleFilled,
  StudioSign.notPicked: Fluent2Icons.circle,
  StudioSign.filters: Fluent2Icons.filter,
  StudioSign.play: Fluent2Icons.play,
  StudioSign.pause: Fluent2Icons.pause,
  StudioSign.printer: Fluent2Icons.print,
  StudioSign.tour: Fluent2Icons.lightbulb,
  StudioSign.chat: Fluent2Icons.chat,
  StudioSign.project: Fluent2Icons.folder,
  StudioSign.task: Fluent2Icons.checkmarkCircle,
  StudioSign.entry: Fluent2Icons.clock,
  StudioSign.write: Fluent2Icons.edit,
  StudioSign.talks: Fluent2Icons.chatMultiple,
  StudioSign.folder: Fluent2Icons.folder,
  StudioSign.text: Fluent2Icons.documentText,
  StudioSign.map: Fluent2Icons.map,
  StudioSign.picture: Fluent2Icons.image,
  StudioSign.sheet: Fluent2Icons.grid,
  StudioSign.today: Fluent2Icons.weatherSunny,
  StudioSign.tasks: Fluent2Icons.taskListLtr,
  StudioSign.projects: Fluent2Icons.folder,
  StudioSign.time: Fluent2Icons.clock,
  StudioSign.chats: Fluent2Icons.chat,
  StudioSign.settings: Fluent2Icons.settings,
  StudioSign.open: Fluent2Icons.circle,
  StudioSign.light: Fluent2Icons.weatherSunny,
  StudioSign.dark: Fluent2Icons.weatherMoon,
};

/// Stint's pages as a Windows app has them: rows and forms on plates with a hair
/// round them, what belongs to a page in a pane at its end, forms in a panel
/// that comes in there.
class _FluentKit extends StudioKit {
  const _FluentKit();

  // Room.

  @override
  double get gutter => 24;
  @override
  double get bare => 0;
  @override
  double get fieldsWidth => _Workbench.width;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.t, colors = context.colors;
    TextStyle on(TextStyle style, [Color? color]) =>
        style.c(color ?? colors.neutralForeground1);
    return StudioText(
      title: on(t.subtitle2),
      name: on(t.body1Strong),
      row: on(t.body1),
      body: on(t.body1),
      reading: on(t.body1),
      quiet: on(t.caption1, colors.neutralForeground3),
      small: on(
        context.isPhone ? t.caption2 : t.caption1,
        colors.neutralForeground3,
      ),
      heading: on(t.body1Strong),
      faint: colors.neutralForeground3,
      good: colors.statusSuccessForeground1,
      goodGround: colors.statusSuccessBackground1,
      bad: colors.statusDangerForeground1,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Fluent2Icon(_signs[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      Fluent2IconTile(
        Fluent2Icon(_signs[sign]!),
        size: 32,
        hue: who == null || agentOf(who) != null
            ? Fluent2Hue.brand
            : _hues[math.max(0, everybody.indexOf(who)) % _hues.length],
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size == 36 ? 32 : size);

  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => super.faces(context, members, size: size == 36 ? 32 : size);

  @override
  double get faceOverMarks => 24;

  @override
  double get signInset => 10.5;

  // Where a quiet key has an outline, that ends the line and not the sign.
  @override
  Widget toEdge(BuildContext context, double by, Widget child) =>
      super.toEdge(context, context.boxed ? 0 : by, child);

  @override
  double underMark(BuildContext context) => 44;

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, small: small);

  @override
  Color? nameColor(BuildContext context, String who) =>
      context.colors.neutralForeground1;

  @override
  Widget dot(BuildContext context, String who) =>
      _Dot(_shadeOf(context, everybody.indexOf(who)));

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      Fluent2StatusGlyph.work(
        state,
        size: (size ?? 20) < 20
            ? Fluent2StatusGlyphSize.small
            : Fluent2StatusGlyphSize.medium,
        semanticLabel: label,
      );

  @override
  Widget badge(int count, String label) =>
      Fluent2Badge(count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => Fluent2Counter(
    value: value.toDouble(),
    format: (value) => context.words.number(value.round()),
    style: Fluent2CounterStyle.body1Strong,
    color: context.colors.neutralForeground3,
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
    views: views,
    scroll: scroll,
    body: body,
  );

  /// What belongs to a page stands in a pane of its own at the window's end.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Workbench(page: page(body), side: side);

  @override
  Route<void> route(WidgetBuilder builder) =>
      Fluent2PageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Views(views);

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    // A form's fields are as wide as its column; its files stand on a plate.
    StudioCard.form => switch (child) {
      Column(children: [FileDropTarget(), ...]) => _Rows(child.children),
      _ => Fluent2Form(child: child),
    },
    // A pane is the ground of what it holds.
    _ when StintPane.of(context) == StintPaneKind.side => child,
    StudioCard.picked => _Plate(
      color: context.colors.brandBackground2,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
      child: child,
    ),
    _ => _Plate(padding: const EdgeInsets.all(16), child: child),
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      _Heading(title, trailing: trailing),
      switch (child) {
        Lines(:final lines) => _Rows(lines, inset: true),
        // What Settings and a teammate's page say stands on a plate too.
        _ when const {Place.settings, Place.chats}.contains(context.place) =>
          _Plate(padding: const EdgeInsets.all(16), child: child),
        _ => child,
      },
    ],
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      if (title != null)
        _Heading(
          title,
          small: true,
          trailing: aside == null
              ? null
              : Text(aside, style: text(context).small),
        ),
      _Rows(rows),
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
    leading: leading,
    title: title,
    titleLines: titleLines,
    facts: facts,
    factLines: factLines,
    trailing: trailing,
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  @override
  Widget line(BuildContext context) => const Fluent2Divider();

  /// A plate draws the hair between its rows itself.
  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: fields,
  );

  /// Each question stands on a plate of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: _Plate(padding: const EdgeInsets.all(16), child: child),
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.neutralBackground3,
      borderRadius: BorderRadius.circular(context.t.radiusMedium),
    ),
    child: Padding(padding: padding, child: child),
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Terms(terms);

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => Fluent2Accordion(
    multiple: true,
    items: [
      for (final (i, fold) in folds.indexed)
        Fluent2AccordionItem(
          value: i,
          title: fold.title,
          titleWidget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fold.title),
              Text(fold.facts, style: text(context).small),
            ],
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: fold.child,
          ),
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
  }) => Fluent2EmptyState(
    icon: this.sign(sign ?? StudioSign.folder),
    title: Text(title),
    body: stintText(body),
    actionLabel: stintText(act),
    onAction: onAct,
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const Fluent2Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Fluent2SkeletonItem(size: 48),
          Fluent2SkeletonItem(size: 48),
          Fluent2SkeletonItem(size: 48),
          Fluent2SkeletonItem(size: 48),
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
  }) => Fluent2ErrorState(
    title: Text(title),
    message: Text(help),
    onRetry: onRetry,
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
  }) => act == StudioAct.quiet
      ? _WordKey(label, onPressed)
      : _Act(label, onPressed, act: act, sign: sign, wide: wide);

  @override
  Widget signButton(
    BuildContext context,
    StudioSign sign,
    String label,
    VoidCallback? onPressed, {
    String? hint,
    bool small = false,
    (int, String)? badge,
  }) => _SignAct(sign, label, onPressed, hint: hint, badge: badge);

  @override
  Widget run(List<Widget> buttons) =>
      RawChipGroup(spacing: 8, runSpacing: 8, children: buttons);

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
            spacing: 8,
            runSpacing: 8,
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
    final quiet = text(context).quiet;
    return _Told(
      label: label,
      expanded: open,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Flexible(child: Text(label, style: quiet)),
            Icon(
              open ? Fluent2Icons.chevronUp16 : Fluent2Icons.chevronDown16,
              size: 16,
              color: quiet.color,
            ),
          ],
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
  }) => _Told(
    label: label,
    onTap: onPressed,
    // The focus's ring goes round a round picture, as Fluent's own round
    // button beside its avatars has it.
    radius: switch (child) {
      _Face(:final who, :final size) when !_agentSigns.containsKey(who) =>
        size / 2,
      _ => 4,
    },
    child: child,
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final style = context.t.body1, w = context.words;
    // As wide as the longest of them, and no narrower than the longest of the
    // settings, which stand under each other.
    final width = [
      for (final name in [
        for (final (_, name) in options) name,
        for (final appearance in Appearance.values)
          w.appearanceName(appearance),
        for (final language in StintLanguage.values) language.nativeName,
        w.standard,
        w.compact,
      ])
        widthOfAll(context, [TextSpan(text: name)], style),
    ].fold(0.0, math.max);
    return SizedBox(
      width: width + (context.isPhone || context.onMobile ? 76 : 52),
      child: Fluent2Select<T>(
        semanticLabel: label,
        size: _fieldOf(context),
        // It stands in a row, which has a line under it already.
        appearance: context.onMobile
            ? Fluent2InputAppearance.filledDarker
            : Fluent2InputAppearance.outline,
        value: value,
        options: [
          for (final (option, name) in options) Fluent2Option(option, name),
        ],
        onChanged: onChanged,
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
  }) => clears
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: run([
            for (final (option, name) in options)
              _tag(
                context,
                name,
                on: option == value,
                onPressed: () => onChanged(option == value ? null : option),
              ),
          ]),
        )
      : Fluent2SegmentedButton<T>(
          semanticLabel: label,
          size: context.isPhone
              ? Fluent2SegmentedButtonSize.large
              : Fluent2SegmentedButtonSize.medium,
          expand: wide,
          value: value!,
          onChanged: onChanged,
          segments: [
            for (final (option, name) in options)
              Fluent2ButtonSegment(option, name),
          ],
        );

  Widget _tag(
    BuildContext context,
    String label, {
    required bool? on,
    FocusNode? focusNode,
    required VoidCallback? onPressed,
  }) => Fluent2InteractionTag(
    Text(label),
    appearance: Fluent2TagAppearance.outline,
    selected: on,
    focusNode: focusNode,
    onPressed: onPressed,
  );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Text(label, style: text(context).row)),
              if (note != null) Text(note, style: text(context).quiet),
            ],
          ),
        ),
        Fluent2Switch(
          // Alone it keeps room at its sides, too; here the line has its own.
          style: const Fluent2Style(
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
          ),
          semanticLabel: label,
          value: value,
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
  }) => _Slides(
    label: label,
    value: value,
    min: min,
    max: max,
    say: say,
    onChanged: onChanged,
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => remove != null
      ? Fluent2Tag(
          Text(label),
          appearance: Fluent2TagAppearance.brand,
          deleteLabel: remove.$1,
          onDeleted: remove.$2,
        )
      : _tag(context, label, on: on, onPressed: onPressed);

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
  }) => _Write(
    label: label,
    hint: hint,
    error: error,
    unit: unit,
    controller: controller,
    value: value,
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
  }) => open
      ? _Labelled(
          label,
          StintOneChoice<T>(
            value: value,
            options: options,
            onChanged: onChanged,
            button: (option, name, focusNode) => _tag(
              context,
              name,
              on: option == value,
              focusNode: focusNode,
              onPressed: () => onChanged(option),
            ),
            layout: run,
          ),
          role: SemanticsRole.radioGroup,
        )
      : Fluent2FormField(
          labelText: label,
          validationMessage: error,
          child: type
              ? Fluent2Combobox<T>(
                  hintText: hint,
                  size: _fieldOf(context),
                  empty: context.words.noMatches,
                  value: value,
                  options: [
                    for (final (option, name) in options)
                      Fluent2Option(option, name),
                  ],
                  onChanged: onChanged,
                )
              : Fluent2Select<T>(
                  prompt: hint,
                  size: _fieldOf(context),
                  value: value,
                  options: [
                    for (final (option, name) in options)
                      Fluent2Option(option, name),
                  ],
                  onChanged: onChanged,
                ),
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
  }) => _Labelled(
    label,
    aside: values.isEmpty ? hint : null,
    error: error,
    run([
      for (final (value, name) in options)
        _tag(
          context,
          name,
          on: values.contains(value),
          onPressed: () => onChanged([
            for (final (other, _) in options)
              if (values.contains(other) != (other == value)) other,
          ]),
        ),
    ]),
  );

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => _day(context, label: label, value: value, onChanged: onChanged);

  Widget _day(
    BuildContext context, {
    required String label,
    required DateTime value,
    DateTime? first,
    DateTime? last,
    required ValueChanged<DateTime> onChanged,
  }) => Fluent2FormField(
    labelText: label,
    child: Fluent2DatePicker(
      value: value,
      size: _fieldOf(context),
      firstDate: first ?? DateTime(2020),
      lastDate: last ?? DateTime(2040, 12, 31),
      today: studyToday,
      format: context.words.shortDate,
      onChanged: (day) => onChanged(DateTime(day.year, day.month, day.day)),
    ),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) {
    final w = context.words, end = value.end ?? value.start;
    return _Labelled(
      label,
      StintPair(
        first: _day(
          context,
          label: w.starts,
          value: value.start,
          first: first,
          last: last,
          onChanged: (day) =>
              onChanged(RawDateRange(day, end.isBefore(day) ? day : end)),
        ),
        second: _day(
          context,
          label: w.ends,
          value: end,
          first: value.start,
          last: last,
          onChanged: (day) => onChanged(RawDateRange(value.start, day)),
        ),
      ),
    );
  }

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => Fluent2FormField(
    labelText: label,
    child: Fluent2TimePicker(
      value: Fluent2Time(minute ~/ 60, minute % 60),
      minuteStep: 15,
      use24Hour: true,
      size: _fieldOf(context),
      onChanged: (time) => onChanged(time.hour * 60 + time.minute),
    ),
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => _Labelled(label, child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => Fluent2SearchBox(
    semanticLabel: label,
    hintText: hint,
    size: _fieldOf(context),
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
  }) => Fluent2Popover(
    semanticLabel: label,
    align: RawPopoverAlign.end,
    width: 400,
    trigger: (context, toggle) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
    // The panel takes the focus: a choice in it would look chosen.
    content: Focus(autofocus: true, child: Builder(builder: builder)),
  );

  // A talk.

  @override
  double get talkWidth => 760;

  @override
  bool get talkBarRunsOn => true;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(beside: beside, talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context).copyWith(top: 12, bottom: 16);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 16, bottom: 16),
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
  }) => Fluent2FollowEnd(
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
    final composer = Fluent2Composer(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      onSend: onSend,
      actions: [
        if (onVoice != null)
          Padding(
            padding: EdgeInsetsDirectional.only(end: context.boxed ? 4 : 0),
            child: Fluent2IconButton(
              const Fluent2Icon(Fluent2Icons.mic),
              semanticLabel: context.words.speak,
              onPressed: onVoice,
            ),
          ),
      ],
    );
    return triggers.isEmpty
        ? composer
        : Fluent2Mentions(triggers: triggers, child: composer);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => _Plate(
    // As high as the field it stands for.
    padding: const EdgeInsets.all(1),
    child: Row(
      spacing: 8,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: Fluent2SoundBars.recording(level)),
        Text(length, style: context.t.body1Strong.tabular),
        Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.send),
          semanticLabel: context.words.send,
          appearance: Fluent2ButtonAppearance.primary,
          size: _sizeOf(context),
          onPressed: onSend,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Fluent2IconButton(
          Fluent2Icon(playing ? Fluent2Icons.pause : Fluent2Icons.play),
          semanticLabel: playing ? w.pause : w.play,
          appearance: Fluent2ButtonAppearance.primary,
          shape: Fluent2ButtonShape.circular,
          size: _sizeOf(context),
          onPressed: onPlay,
        ),
        SizedBox(
          width: 170,
          child: Fluent2SoundBars(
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
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  }) {
    final starts =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.first;
    final ends =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.last;
    return Fluent2MessageBubble(
      text: text,
      side: own ? RawChatSide.outgoing : RawChatSide.incoming,
      position: position,
      sender: own || !starts ? null : sender,
      time: ends ? time : null,
      status: own && ends ? status : null,
    );
  }

  /// What a teammate says stands on a plate, as in Teams.
  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => DecoratedBox(
    decoration: RawBoxDecoration(
      color: context.colors.neutralBackground1,
      borderRadius: BorderRadius.circular(context.t.radiusLarge),
      border: Border.all(color: context.colors.transparentStroke),
      boxShadow: context.t.shadows.shadow2,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: words,
    ),
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => Fluent2ArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: context.still
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      _Change(lines);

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
          // A project's part has the colour of its mark.
          color: share.project == null
              ? _shadeOf(
                  context,
                  share.who == null ? i : everybody.indexOf(share.who!),
                )
              : _strong(context, _tileOf(context, share.project!).$2),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: 148,
      spacing: 12,
      children: [
        for (final figure in figures)
          _Plate(
            padding: const EdgeInsets.all(16),
            child: MergeSemantics(
              child: Fluent2Stat(
                framed: false,
                label: Text(figure.label),
                value: Text(figure.value ?? w.duration(figure.minutes!)),
                delta: figure.change == 0
                    ? null
                    : Fluent2StatDelta(
                        '${figure.change > 0 ? '+' : '−'}${w.duration(figure.change.abs())}',
                        up: figure.change > 0,
                        good: true,
                      ),
                caption: stintText(figure.note ?? figure.beside),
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
    final c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    // A line is heard whole, each figure after its project.
    String say(String name, List<int> minutes) => [
      name,
      for (final (i, project) in projects.indexed)
        '${c.projectName(project)}: ${w.duration(minutes[i])}',
      '${w.total}: ${w.duration(sum(minutes))}',
    ].join(w.listSeparator);

    Fluent2TableCell figure(int minutes, {bool total = false}) {
      final words = minutes == 0 ? '–' : w.duration(minutes);
      return Fluent2TableCell(
        words,
        child: total ? Text(words, style: context.t.body1Strong) : null,
      );
    }

    return _Plate(
      child: Fluent2Table(
        semanticLabel: label,
        columns: [
          Fluent2TableColumn(w.name, flex: 2, minWidth: 160),
          for (final project in projects)
            Fluent2TableColumn(c.projectName(project), numeric: true),
          Fluent2TableColumn(w.total, numeric: true),
        ],
        rows: [
          for (final (who, minutes) in rows)
            Fluent2TableRow(
              semanticLabel: say(c.personName(who), minutes),
              cells: [
                Fluent2TableCell(
                  c.personName(who),
                  media: ExcludeSemantics(child: _Face(who, size: 24)),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), total: true),
              ],
            ),
          Fluent2TableRow(
            semanticLabel: say(w.everybody, [
              for (final i in projects.indexed)
                sum([for (final (_, minutes) in rows) minutes[i.$1]]),
            ]),
            cells: [
              Fluent2TableCell(
                w.everybody,
                child: Text(w.everybody, style: context.t.body1Strong),
              ),
              for (final i in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i.$1]]),
                  total: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                total: true,
              ),
            ],
          ),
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
  }) => _Days(label: label, names: names, minutes: minutes, lit: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => Fluent2StepProgress(
    count: names.length,
    currentStep: math.min(now, names.length - 1),
    name: names[math.min(now, names.length - 1)],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      Fluent2Thumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => Fluent2SlideToConfirm(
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
  }) => _Row(
    leading: SizedBox(
      width: 48,
      child: Center(
        child: Fluent2IconTile(
          Fluent2Icon(over ? Fluent2Icons.arrowDownload : Fluent2Icons.attach),
          size: 32,
        ),
      ),
    ),
    title: label,
    facts: takesDrops ? context.words.dropFiles : hint,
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
  }) => _Files(files, chosen: chosen, onChosen: onChosen);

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
    builder: (context, box) {
      const least = 240.0;
      final gaps = 3 * context.t.spacing.m;
      // Where the stages don't all fit, they go on to the page's edges.
      final over = box.maxWidth >= 4 * least + gaps
          ? 0.0
          : _Page.marginOf(context);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: Fluent2Board<Task>(
              padding: EdgeInsets.symmetric(horizontal: over),
              semanticLabel: label,
              columns: columns,
              columnWidth: math.max(
                least,
                ((box.maxWidth - gaps) / 4).floorToDouble(),
              ),
              keyOf: (task) => task.id,
              labelOf: (task) => context.words.text(task.title),
              canMove: canMove,
              onMove: onMove,
              onActivate: onOpen,
              itemBuilder: (_, task) => card(task),
            ),
          ),
        ],
      );
    },
  );

  @override
  Widget lifted(BuildContext context, Widget child) =>
      _Plate(raised: true, padding: const EdgeInsets.all(12), child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: context.still
          ? Duration.zero
          : const Duration(milliseconds: 100),
      decoration: BoxDecoration(
        color: over ? colors.brandBackground : colors.neutralBackground1,
        border: Border.all(
          color: over ? colors.brandBackground : colors.neutralStroke1,
        ),
        borderRadius: BorderRadius.circular(context.t.radiusMedium),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.t.caption1Strong.c(
            over
                ? colors.neutralForegroundOnBrand
                : shut
                ? colors.neutralForegroundDisabled
                : colors.neutralForeground1,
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
  }) => Fluent2SwipeActions(
    key: key,
    trailing: [
      Fluent2SwipeAction(
        label: label,
        icon: sign(StudioSign.delete),
        tone: Fluent2Tone.danger,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => Fluent2Swap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) {
    // Who is at work stands on one plate; each question has one of its own.
    final listed = items is List<AtWork>;
    final all = Fluent2AnimatedRows<T>(
      items: items,
      keyOf: keyOf,
      itemBuilder: listed
          ? (context, item) => _Ruled(
              first: items.isEmpty || keyOf(items.first) == keyOf(item),
              child: builder(context, item),
            )
          : builder,
    );
    return listed ? _Plate(child: all) : all;
  }

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final shown = showFluent2Toast(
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
  }) => showFluent2Menu<T>(
    anchor,
    // A sign stands at the end of its line, and its menu ends there, too.
    align: standsAtEnd(anchor) ? RawPopoverAlign.end : RawPopoverAlign.start,
    semanticLabel: label,
    items: [
      for (final choice in choices)
        Fluent2MenuItem(
          choice.value,
          choice.label,
          // The words say it.
          icon: switch (choice.leading) {
            final leading? => ExcludeSemantics(child: leading),
            null => null,
          },
          checked: choices.any((choice) => choice.chosen)
              ? choice.chosen
              : null,
          danger: choice.danger,
        ),
    ],
  );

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
  }) => showFluent2Dialog<T>(
    context,
    builder: (dialog) => Fluent2Dialog(
      title: Text(title),
      message: stintText(message),
      actions: [
        for (final (value, label, act) in answers)
          _Act(label, () => Navigator.pop(dialog, value), act: act),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showFluent2ImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    // The sheet's title names the file in view and changes as the files turn.
    // The viewer lets the pager go with the sheet.
    final pager = RawCarouselController(initialPage: first);
    _raise<void>(
      context,
      width: 960,
      title: ListenableBuilder(
        listenable: pager,
        builder: (_, _) => Text(
          c.words.text(files[pager.page.clamp(0, files.length - 1)].name),
        ),
      ),
      builder: (_) =>
          _Viewer(c: c, files: files, pager: pager, onRemove: onRemove),
    );
  }
}
