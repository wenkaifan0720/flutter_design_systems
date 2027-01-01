part of '../stint_streamline.dart';

const _icons = {
  StudioSign.add: StreamlineIcons.plus,
  StudioSign.back: StreamlineIcons.back,
  StudioSign.close: StreamlineIcons.close,
  StudioSign.check: StreamlineIcons.check,
  StudioSign.again: StreamlineIcons.refresh,
  StudioSign.more: StreamlineIcons.more,
  StudioSign.edit: StreamlineIcons.edit,
  StudioSign.delete: StreamlineIcons.trash,
  StudioSign.move: StreamlineIcons.folder,
  StudioSign.complete: StreamlineIcons.success,
  StudioSign.selectSeveral: StreamlineIcons.list,
  StudioSign.picked: StreamlineIcons.success,
  // The circle of the one that is picked.
  StudioSign.notPicked: StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0',
  ),
  StudioSign.filters: StreamlineIcons.filter,
  StudioSign.play: StreamlineIcons.play,
  StudioSign.pause: StreamlineIcons.pause,
  StudioSign.printer: StreamlineIcons.forward,
  StudioSign.tour: StreamlineIcons.info,
  StudioSign.chat: StreamlineIcons.comment,
  StudioSign.project: StreamlineIcons.folder,
  StudioSign.task: StreamlineIcons.list,
  StudioSign.entry: StreamlineIcons.clock,
  StudioSign.write: StreamlineIcons.edit,
  StudioSign.talks: StreamlineIcons.comment,
  StudioSign.folder: StreamlineIcons.folder,
  StudioSign.text: StreamlineIcons.document,
  StudioSign.map: _Glyphs.map,
  StudioSign.picture: StreamlineIcons.image,
  StudioSign.sheet: StreamlineIcons.grid,
  StudioSign.today: StreamlineIcons.home,
  StudioSign.tasks: StreamlineIcons.list,
  StudioSign.projects: StreamlineIcons.folder,
  StudioSign.time: StreamlineIcons.clock,
  StudioSign.chats: StreamlineIcons.comment,
  StudioSign.settings: StreamlineIcons.settings,
  StudioSign.open: StreamlineIcons.busy,
  StudioSign.light: StreamlineIcons.sun,
  StudioSign.dark: StreamlineIcons.moon,
};

/// Stint's pages in Streamline's parts: enamel plates in chrome trim, an engraved
/// line between their rows, and cast keys for what is pressed.
class _StreamlineKit extends StudioKit {
  const _StreamlineKit();

  // Room.

  @override
  double get gutter => 16;
  @override
  double get bare => 16;
  @override
  double get columnGap => 12;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.look.textTheme, c = context.colors;
    return StudioText(
      title: t.title,
      name: t.body.copyWith(fontWeight: FontWeight.w600),
      row: t.body.copyWith(fontWeight: FontWeight.w500),
      body: t.body,
      reading: t.body,
      quiet: t.small,
      small: t.small.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.heading,
      faint: c.inkSoft,
      good: context.good,
      goodGround: context.good.withValues(alpha: .16),
      bad: c.error,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      StreamlineIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      who == null
      ? StreamlineSocket(StreamlineIcon(_icons[sign]!))
      : _Inlay(_icons[sign]!, color: _faceColor(context, who), size: 36);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectTile(project, size: small ? 27 : 36);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) =>
      _Lamp(size: 10, color: _faceColor(context, who), lit: true, glows: false);

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      StreamlineWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Builder(
      builder: (context) => StreamlineBadge(
        label: context.words.number(count),
        tone: StreamlineTone.danger,
      ),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => StreamlineCounter(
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
      StreamlinePageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words, type = context.look.textTheme;
    // How much is in each stands where all of them have room.
    final counted = [
      if (views.counts case final counts?)
        for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final fits =
            counted.isNotEmpty &&
            [
                          for (final name in counted)
                            textWidth(
                              context,
                              context.capitals(name),
                              type.label,
                            ),
                        ].reduce(math.max) *
                        counted.length +
                    40 * counted.length <=
                box.maxWidth;
        return _Segments<int>(
          // The bank has one name: it says what is new in its views too.
          label: [
            views.label,
            for (final (i, name) in views.names.indexed)
              if (views.badges[i] case (_, final said)) ...[name, said],
          ].join(w.listSeparator),
          whole: wide,
          value: views.open,
          onChanged: views.onChanged,
          options: [
            for (final (i, name) in (fits ? counted : views.names).indexed)
              (
                i,
                switch (views.badges[i]) {
                  (final count, _) when !fits => '$name (${w.number(count)})',
                  _ => name,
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
        child: _Card(child: child),
      ),
    ),
    _ => _Card(child: child),
  };

  /// The questions share the plate of one signal.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) ...const [
        SizedBox(height: 14),
        StreamlineDivider(),
        SizedBox(height: 14),
      ],
      child,
    ],
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    if (context.widget is NeedsYou) {
      return _Signal(title: title, count: trailing, child: child);
    }
    // Under a teammate's name nothing says it again.
    if (child is _Terms && context.isPhone) return child;
    // A talk and lines that unfold bring plates of their own.
    final bare =
        child is StreamlineAccordion ||
        child is StreamlineTable ||
        child is _Terms ||
        context.findAncestorWidgetOfExactType<TaskPage>() != null;
    return _Section(
      title: title,
      end: trailing,
      child: switch (child) {
        Lines(:final lines) => _Group([
          for (final line in lines)
            switch (line) {
              Builder() || StreamlineListTile() => line,
              _ => _Line(child: line),
            },
        ]),
        _ when bare => child,
        _ => _Card(child: child),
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
    return title == null
        ? group
        : _Section(title: title, end: stintText(aside), child: group);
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
    final end = [?trailing, if (act != null) StintRowKey(child: act)];
    Widget row(BuildContext context, _Ground? ground) => StintWholeRow(
      child: StreamlineListTile(
        // Part of the row to a screen reader, as its words are.
        leading: onHold == null
            ? _slot(leading)
            : Semantics(onLongPress: onHold, child: _slot(leading)),
        title: Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: facts == null
            ? null
            : Text(
                facts,
                maxLines: factLines ?? 3,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: switch (end) {
          [] => null,
          [final one] => one,
          _ => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: end),
        },
        selected: selected || _IsOpen.of(context),
        onTap: onPressed,
        // On a card it stands in line with what is there.
        style: ground == _Ground.card
            ? const StreamlineStyle(
                minimumSize: _rowSize,
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 8),
                ),
              )
            : const StreamlineStyle(minimumSize: _rowSize),
      ),
    );
    return Builder(
      key: key,
      builder: (context) => switch (_On.of(context)) {
        null => StreamlineListGroup(children: [row(context, null)]),
        final ground => row(context, ground),
      },
    );
  }

  /// Marks of every size stand on one line, and the words after them on another.
  static Widget? _slot(Widget? mark) => mark == null
      ? null
      : ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 36),
          child: Center(widthFactor: 1, heightFactor: 1, child: mark),
        );

  /// A row is as high whatever stands at its end.
  static const _rowSize = WidgetStatePropertyAll(Size(0, 60));

  @override
  Widget line(BuildContext context) => const StreamlineDivider();

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      for (final field in fields)
        field is StreamlineListTile ? _Group([field]) : field,
    ],
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Well(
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
  ) => StreamlineAccordion<int>(
    multiple: true,
    children: [
      for (final (i, fold) in folds.indexed)
        StreamlineDisclosure(
          value: i,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(fold.title),
              Text(fold.facts, style: text(context).quiet),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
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
  }) => Center(
    child: StreamlineStatusView(
      // With a way to reset it, a search found nothing.
      icon: StreamlineIcon(
        sign == null
            ? (act == null ? StreamlineIcons.success : StreamlineIcons.search)
            : _icons[sign]!,
      ),
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          StreamlineButton.primary(onPressed: onAct, child: Text(act)),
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
          StreamlineSkeleton(height: 183),
          StreamlineSkeleton(height: 96),
          StreamlineSkeleton(height: 96),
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
    child: StreamlineStatusView(
      icon: const StreamlineIcon(StreamlineIcons.warning),
      tone: StreamlineTone.danger,
      title: Text(title),
      message: Text(help),
      actions: [
        StreamlineButton(onPressed: onRetry, child: Text(context.words.retry)),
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
    // In a line of words it is a word among them.
    if (act == StudioAct.quiet && small) return _Word(label, onPressed);
    if (sign is _Face) {
      return _Suggestion(label, icon: sign, onPressed: onPressed);
    }
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    // Only a phone's button is as wide as its page.
    final whole = wide && context.isPhone;
    final button = switch (act) {
      StudioAct.main => StreamlineButton.primary(
        icon: icon,
        onPressed: onPressed,
        semanticLabel: label,
        child: Text(label),
      ),
      StudioAct.quiet => StreamlineButton.text(
        icon: icon,
        onPressed: onPressed,
        semanticLabel: label,
        child: Text(label),
      ),
      _ => StreamlineButton(
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        semanticLabel: label,
        child: Text(label),
      ),
    };
    return !wide
        ? button
        : whole
        ? SizedBox(width: double.infinity, child: button)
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
      label: label,
      hint: hint ?? label,
      small: small,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, final said) when count > 0 => StreamlineBadge(
        label: context.words.number(count),
        semanticLabel: said,
        child: button,
      ),
      _ => button,
    };
  }

  /// The room beside a button's words where two share a line.
  static const _close = StreamlineStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
  );

  /// A sign has no face: at a line's end it ends there itself.
  @override
  double get signInset => 14;

  /// The sign that opens the talk stands on the middle of the question's two
  /// lines, and what is asked begins where the question does.
  /// Its faces are 36 wide, and 10 from the words.
  @override
  double underMark(BuildContext context) => 46;

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: face(context, who),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(question, style: text(context).name),
                    Facts(facts),
                  ],
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.rtl
                  ? -signInset
                  : signInset,
              0,
            ),
            child: open,
          ),
        ],
      ),
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: context.isPhone ? 0 : underMark(context),
          top: 11,
        ),
        child: body,
      ),
    ],
  );

  /// Two answers share the line of a phone, so that a thumb finds both.
  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) {
    if (!context.isPhone || answers.length != 2) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, (label, answer)) in answers.indexed)
            i == 0
                ? StreamlineButton.primary(
                    style: _close,
                    onPressed: answer,
                    child: Text(label),
                  )
                : StreamlineButton(
                    style: _close,
                    onPressed: answer,
                    child: Text(label),
                  ),
        ],
      );
    }
    final [(yes, onYes), (no, onNo)] = answers;
    return StintPair(
      spacing: 8,
      runSpacing: 8,
      first: StreamlineButton.primary(
        style: _close,
        onPressed: onYes,
        child: Text(yes),
      ),
      second: StreamlineButton(style: _close, onPressed: onNo, child: Text(no)),
    );
  }

  /// What an agent is good for: suggestions, as those over a talk's field.
  @override
  Widget run(List<Widget> buttons) => super.run([
    for (final button in buttons)
      button is StreamlineButton
          ? _Suggestion(button.semanticLabel!, onPressed: button.onPressed)
          : button,
  ]);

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
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: phone
          ? StintPair(spacing: 12, first: no, second: yes)
          : Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [no, yes],
            ),
    );
  }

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
          RawTapTargetPadding(child: _Lit(states, radius: 99, child: child)),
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
  }) {
    return clears
        ? StreamlineToggleGroup<T>(
            semanticLabel: label,
            options: [
              for (final (value, name) in options)
                StreamlineToggleOption(value: value, label: name),
            ],
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          )
        : _Segments<T>(
            label: label,
            whole: wide,
            options: options,
            // Only a choice that clears may have none.
            value: value ?? options.first.$1,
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
  }) => Builder(
    builder: (context) => StreamlineListTile(
      title: Text(label),
      subtitle: stintText(note),
      trailing: StreamlineSwitch(value: value, onChanged: onChanged),
      // On a card it stands in line with what is there.
      style: _On.of(context) == _Ground.card
          ? const StreamlineStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(vertical: 6),
              ),
            )
          : null,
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
  }) => StreamlineSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),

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
      ? StreamlineChip(
          label: label,
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
        )
      // A press takes it away: it says so to a screen reader.
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: StreamlineChip(
            selected: true,
            label: label,
            icon: const StreamlineIcon(StreamlineIcons.close),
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
    return StreamlineTextField(
      label: label,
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
      return StreamlineRadioGroup<T>(
        legendText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? StreamlineCombobox<T>(
            label: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : StreamlineSelect<T>(
            label: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                StreamlineSelectItem(value: value, label: name),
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
        ? StreamlineCheckboxGroup<T>(
            legendText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : StreamlineTagInput<T>(
            label: label,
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
  }) => StreamlineDatePicker(
    label: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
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
  }) => StreamlineDateRangePicker(
    label: label,
    value: switch (value.end) {
      final end? => StreamlineDateRange(start: value.start, end: end),
      null => null,
    },
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    onChanged: (span) => onChanged(RawDateRange(span.start, span.end)),
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => StreamlineTimeField(
    label: label,
    value: StreamlineTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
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
  }) => StreamlineField(label: label, group: parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => StreamlineSearchField(
    // As high as the keys it stands beside.
    style: StreamlineStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(0, context.look.density.height(46)),
      ),
    ),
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
  }) => StreamlinePopover(
    semanticLabel: label,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    width: 460,
    // Beside an open task the line has no room for its word.
    builder: (context, anchor) =>
        context.host.beside && context.host.c.draft != null
        ? SizedBox(
            // As high as the button it stands for: nothing under it moves.
            height: context.look.density.height(46),
            child: _Tool(
              _icons[sign]!,
              label: button,
              onPressed: anchor.toggle,
            ),
          )
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => builder(context),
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
        ).copyWith(top: 12, bottom: 20),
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
  }) => StreamlineFollowEnd(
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
  }) => _Well(
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: Row(
        spacing: 12,
        children: [
          signButton(context, StudioSign.close, context.words.cancel, onCancel),
          Expanded(child: StreamlineSoundBars.recording(level)),
          Text(
            length,
            style: context.look.textTheme.label.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          StreamlineIconButton(
            primary: true,
            small: true,
            icon: const StreamlineIcon(StreamlineIcons.send),
            semanticLabel: context.words.send,
            onPressed: onSend,
          ),
        ],
      ),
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
    return StreamlineCard(
      style: const StreamlineStyle(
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
            child: StreamlineSoundBars(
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
  }) => StreamlineChatBubble(
    side: own ? StreamlineChatSide.outgoing : StreamlineChatSide.incoming,
    text: text,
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
  }) => StreamlineArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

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
      StreamlineCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: StreamlineStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
          backgroundColor: WidgetStatePropertyAll(context.colors.dial),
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
  }) => StreamlineMeter.parts(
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
        : shares.fold<double>(0, (sum, share) => sum + share.minutes) + left.$1,
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
    semanticLabel: label,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: 150,
      spacing: 12,
      children: [
        for (final figure in figures)
          StreamlineCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
            child: StreamlineStat(
              label: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              change: figure.change == 0
                  ? null
                  : w.duration(figure.change.abs()),
              trend: figure.change == 0
                  ? null
                  : figure.change > 0
                  ? StreamlineStatTrend.up
                  : StreamlineStatTrend.down,
              comparison: figure.change == 0 ? null : figure.beside,
              footnote: figure.change == 0 ? figure.note : null,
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
    final strong = text(context).row.copyWith(fontWeight: FontWeight.w500);
    Widget figure(int minutes, {bool isSum = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: isSum ? strong : null,
    );
    return StreamlineTable(
      semanticLabel: label,
      columns: [
        StreamlineTableColumn(w.name, flex: 2),
        for (final project in projects)
          StreamlineTableColumn(c.projectName(project), numeric: true),
        StreamlineTableColumn(w.total, numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Row(
              spacing: 10,
              children: [
                ExcludeSemantics(child: _Face(who, size: 24)),
                Expanded(child: Text(c.personName(who))),
              ],
            ),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), isSum: true),
          ],
        [
          Text(w.everybody, style: strong),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              isSum: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            isSum: true,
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
  }) => _Days(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) {
    final longest = [
      for (final name in names)
        for (final word in name.split(' '))
          textWidth(
            context,
            word,
            context.look.textTheme.small.copyWith(fontWeight: FontWeight.w600),
          ),
    ].reduce(math.max);
    return LayoutBuilder(
      builder: (context, box) => longest <= box.maxWidth / names.length - 8
          ? StreamlineStepProgress(steps: names, current: now)
          // Names too long for a narrow column stand beside their stops.
          : StreamlineTimeline(
              entries: [
                for (final (i, name) in names.indexed)
                  StreamlineTimelineEntry(
                    title: name,
                    status: i < now
                        ? StreamlineTimelineStatus.done
                        : i == now
                        ? StreamlineTimelineStatus.current
                        : StreamlineTimelineStatus.upcoming,
                  ),
              ],
            ),
    );
  }

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      StreamlineThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => StreamlineSlideToConfirm(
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
  }) => StreamlineFileUpload(
    label: label,
    message: takesDrops ? context.words.dropFiles : hint,
    buttonLabel: context.words.addFiles,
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
    builder: (context, box) => StreamlineBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 36) / 4).floorToDouble(),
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
      StreamlineCard(padding: const EdgeInsets.all(14), child: child);

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.colors;
    return _Well(
      color: over ? c.accent : null,
      child: Opacity(
        opacity: shut ? .5 : 1,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: StintTitle(
              label,
              alignment: Alignment.center,
              style: context.look.textTheme.label.copyWith(
                color: over ? c.onAccent : c.ink,
              ),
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
    return StreamlineSwipeActions(
      key: key,
      endActions: [
        StreamlineSwipeAction(
          label: label,
          leading: sign(StudioSign.delete),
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => StreamlineSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => StreamlineAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
  );

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showStreamlineToast(
    context,
    Text(text),
    duration: Duration(seconds: act == null ? 4 : 6),
    actionLabel: stintText(act?.$1),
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
      menu: (context, builder) => StreamlineMenu(
        // As what opens it does, at the end of a row or a page.
        align: menuAlign(anchor),
        semanticLabel: label,
        entries: [
          for (final choice in choices)
            StreamlineMenuEntry(
              label: choice.label,
              // The words say it.
              icon: switch (choice.leading) {
                // One width, so that the words share an edge.
                final leading? => ExcludeSemantics(
                  child: SizedBox(
                    width: math.max(
                      24,
                      MediaQuery.textScalerOf(context).scale(21),
                    ),
                    child: Center(widthFactor: 1, child: leading),
                  ),
                ),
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
  }) => showStreamlineDialog<T>(
    context: context,
    builder: (dialog) => StreamlineDialog(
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
  ) =>
      showStreamlineImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showStreamlineDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
