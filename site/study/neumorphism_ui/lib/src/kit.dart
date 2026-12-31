part of '../stint_neumorphism.dart';

/// Stint's pages on one sheet that is never cut. Its relief says how the work
/// stands: what runs is out of it, what waits for Maya is a hollow to fill, and
/// all the rest is level, parted by engraved lines.
class _SheetKit extends StudioKit {
  const _SheetKit();

  // Room.

  @override
  double get gutter => 32;
  @override
  double get bare => 0;
  @override
  double get columnGap => 24;
  // A mark and the words after it stand as far apart in every list.
  @override
  double along(double gap) => gap == 10 ? 12 : gap;
  // In the report a teammate's face is as wide as a project's mark under it.
  @override
  double get faceOverMarks => 32;
  @override
  double get signInset => _Key.inset;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final theme = context.plaster, c = theme.colors, t = theme.textTheme;
    final quiet = t.caption.copyWith(color: c.textSecondary);
    return StudioText(
      title: t.title.copyWith(fontSize: 18, height: 24 / 18),
      name: t.title,
      row: t.body.copyWith(fontWeight: FontWeight.w600),
      body: t.body,
      reading: t.body.copyWith(fontSize: 15, height: 22 / 15),
      quiet: quiet,
      small: quiet.tabular.copyWith(fontSize: 13, height: 18 / 13),
      heading: t.caption.copyWith(color: c.text, fontWeight: FontWeight.w700),
      faint: c.textSecondary,
      good: c.accentText,
      goodGround: c.accent.withValues(alpha: .1),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      SizedBox.square(
        dimension: 36,
        child: Icon(
          _signs[sign],
          size: 22,
          color: context.plaster.colors.textSecondary,
        ),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => SizedBox.square(
    dimension: small ? 32 : 40,
    child: Icon(
      _signOf(context, project),
      size: small ? 20 : 26,
      color: context.plaster.colors.textSecondary,
    ),
  );

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _barColor(context, who),
      ),
    ),
  );

  /// One pigment, a tone of it for each.
  Color _barColor(BuildContext context, String? who, [int i = 0]) {
    final c = context.plaster.colors;
    final n = who == null ? i : everybody.indexOf(who);
    return Color.lerp(
      c.accent,
      c.background,
      const [0.0, .5, .25, .7, .38][n % 5],
    )!;
  }

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      NeumorphicWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label);

  @override
  Widget count(BuildContext context, int value) => NeumorphicCounter(
    value: value,
    format: (value) => context.words.number(value.round()),
    textStyle: text(context).quiet,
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
    bar: _Bar(title: title, back: back, acts: acts),
    scroll: scroll,
    bleeds: body is _TalkFrame,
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
    bar: _Bar(
      mark: mark,
      title: title,
      facts: context.isPhone ? facts.lastOrNull : facts.join(context.words.dot),
      back: back,
      acts: [?act],
      under: views.names.length > 1 ? this.views(context, views) : null,
    ),
    scroll: scroll,
    bleeds: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      NeumorphicPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  /// In its bar.
  @override
  bool get newBesideBar => true;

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
  }) {
    final crew = context.crew;
    switch (kind) {
      case StudioCard.message:
        // It is a hollow while it waits for an answer.
        final message = switch (context.widget) {
          MessageCard(:final message) => message,
          _ => null,
        };
        final waits = crew.needs.any(
          (need) => need is CardNeed && identical(need.message, message),
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SizedBox(
            width: double.infinity,
            child: _Shaped(
              waits ? _Relief.hollow : _Relief.out,
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        );
      case StudioCard.agent:
        final task = context.host.c.draft?.task;
        return _Shaped(
          task != null && crew.stageOf(task) == Stage.needsYou
              ? _Relief.hollow
              : _Relief.out,
          padding: const EdgeInsets.all(20),
          child: child,
        );
      case StudioCard.picked:
        return _Shaped(
          _Relief.out,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: child,
        );
      case _:
        return child;
    }
  }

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
      _Heading(title, end: trailing),
      // Who is at work stands out of the sheet.
      child is NeumorphicAnimatedRows<AtWork> ||
              title == context.words.atWorkNow
          ? _Runs(child: child)
          : child,
    ],
  );

  /// Each question is a hollow, to be filled with an answer.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 16),
    child: _Shaped(
      _Relief.hollow,
      padding: const EdgeInsets.all(20),
      child: child,
    ),
  );

  /// What a project is about lies beside its talk, clear of the window's edge.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => page(
    side == null
        ? body
        : body is! TalkView
        ? together(body, side)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: PagePart(child: body)),
              SizedBox(
                width: 320 + _Page.marginOf(context),
                child: PagePart(
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    child: StintRoom(
                      padding: EdgeInsetsDirectional.only(
                        top: 16,
                        end: _Page.marginOf(context),
                        bottom: 32,
                      ),
                      child: side,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
      if (title != null) ...[
        _Heading(title, end: stintText(aside)),
        const SizedBox(height: 4),
      ],
      for (final (i, row) in rows.indexed) ...[
        if (i > 0 || title != null) const _Rule(),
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
  }) => _Line(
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
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => NeumorphicWell(small: true, padding: padding, child: child);

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Terms(terms);

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => NeumorphicAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        NeumorphicDisclosure(
          value: i,
          isFirst: i == 0,
          title: Text(fold.title),
          subtitle: Text(fold.facts),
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
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      NeumorphicEmptyState(
        icon: Icon(sign == null ? LucideIcons.inbox : _signs[sign]),
        title: Text(title),
        body: stintText(body),
      ),
      if (act != null)
        NeumorphicButton.filled(onPressed: onAct, child: Text(act)),
    ],
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          NeumorphicSkeleton.row(),
          NeumorphicSkeleton.row(),
          NeumorphicSkeleton.row(),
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
  }) => NeumorphicErrorState(
    title: Text(title),
    message: Text(help),
    retryLabel: Text(context.words.retry),
    onRetry: onRetry,
  );

  // What a person presses.

  /// The style of a button or a choice in a line of words [like] these: it is
  /// as large as they are.
  static NeumorphicStyle _inLine(TextStyle like) => NeumorphicStyle(
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: like.fontSize, height: like.height),
    ),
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
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label);
    // A link among words is as large as they are.
    final style = small && act == StudioAct.quiet
        ? _inLine(text(context).quiet)
        : null;
    const middle = AlignmentDirectional.center;
    final button = switch (act) {
      StudioAct.main => NeumorphicButton.filled(
        style: style,
        icon: icon,
        wide: wide,
        alignment: middle,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => NeumorphicButton.text(
        style: style,
        icon: icon,
        wide: wide,
        alignment: middle,
        onPressed: onPressed,
        child: words,
      ),
      _ => NeumorphicButton(
        style: style,
        icon: icon,
        wide: wide,
        alignment: middle,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
    // In a row that scrolls its words keep to one line.
    return wide
        ? button
        : ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 40,
            ),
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
    final button = _Key(
      _signs[sign]!,
      label: label,
      hint: hint,
      onPressed: onPressed,
      plain: small,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => NeumorphicBadge(
        count,
        semanticLabel: label,
        style: _countStyle,
        child: button,
      ),
      _ => button,
    };
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    Widget no({bool wide = false}) =>
        button(context, other.$1, other.$2, wide: wide);
    Widget yes({bool wide = false}) =>
        button(context, main.$1, main.$2, act: StudioAct.main, wide: wide);
    return context.isPhone
        ? StintPair(
            first: no(wide: true),
            second: yes(wide: true),
            measureFirst: no(),
            measureSecond: yes(),
            spacing: 12,
          )
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [no(), yes()],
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
    container: true,
    // The picture itself ends the row, not room round it.
    child: RawTapTargetScope(
      targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
      child: NeumorphicTap(
        round: true,
        semanticLabel: label,
        onPressed: onPressed,
        surfaceOutset: const EdgeInsets.all(4),
        child: child,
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
  }) {
    final name = options.firstWhere((option) => option.$1 == value).$2;
    return Builder(
      builder: (anchor) {
        Future<void> open() async {
          final chosen = await menu<int>(
            anchor,
            label: label,
            choices: [
              for (final (i, (option, name)) in options.indexed)
                StudioChoice(i, name, chosen: option == value),
            ],
          );
          if (chosen != null) onChanged(options[chosen].$1);
        }

        return Semantics(
          container: true,
          button: true,
          label: '$label: $name',
          onTap: open,
          excludeSemantics: true,
          // At a row's end, with no limit to its width, the button sets one of its
          // own, too narrow for large words.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: NeumorphicButton(
              onPressed: open,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Flexible(child: PickName(name)),
                  const Icon(LucideIcons.chevronDown, size: 16),
                ],
              ),
            ),
          ),
        );
      },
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
    final segments = [
      for (final (value, name) in options)
        NeumorphicButtonSegment(value, label: Text(name)),
    ];
    return clears
        ? NeumorphicToggleGroup<T>(
            style: _inLine(text(context).reading),
            semanticLabel: label,
            multiple: false,
            selected: {?value},
            onChanged: (chosen) => onChanged(chosen.firstOrNull),
            items: segments,
          )
        : LayoutBuilder(
            builder: (context, box) => NeumorphicSegmentedButton<T>(
              // Among fields it ends where they do.
              style: wide && box.hasBoundedWidth
                  ? NeumorphicStyle(
                      fixedSize: WidgetStatePropertyAll(
                        Size.fromWidth(box.maxWidth / segments.length),
                      ),
                    )
                  : null,
              semanticLabel: label,
              segments: segments,
              value: value,
              onChanged: onChanged,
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
  }) => NeumorphicSwitchRow(
    label: Text(label),
    subtitle: stintText(note),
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
  }) => NeumorphicSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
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
      ? NeumorphicChip(
          label: Text(label),
          selected: on ?? false,
          onPressed: onPressed,
        )
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: NeumorphicChip(
            label: Text(label),
            selected: true,
            trailingIcon: const Icon(LucideIcons.x),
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
    if (unit != null) {
      return NeumorphicInputGroup(
        labelText: label,
        controller: controller,
        suffix: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return NeumorphicTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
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
      return NeumorphicFormField(
        labelText: label,
        errorText: error,
        group: true,
        child: NeumorphicRadioGroup<T>(
          semanticLabel: label,
          options: [
            for (final (value, name) in options)
              NeumorphicRadio(value, label: Text(name)),
          ],
          value: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? NeumorphicCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : NeumorphicSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [
              for (final (value, name) in options)
                NeumorphicMenuItem(value, label: Text(name)),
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
        ? NeumorphicCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : NeumorphicMultiSelect<T>(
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
  }) => NeumorphicDateField(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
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
  }) {
    final w = context.words;
    return _opens(
      label,
      switch (value.end) {
        final end? => w.dateRange(value.start, end),
        null => w.shortDate(value.start),
      },
      () async {
        final span = await showNeumorphicDateRangePicker(
          context,
          title: label,
          firstDate: first,
          lastDate: last,
          initialDateRange: value,
          doneLabel: w.apply,
          nightsLabel: (nights) => w.spanDays(nights + 1),
        );
        if (span?.end != null) onChanged(span!);
      },
    );
  }

  /// A field that opens a sheet to choose in.
  Widget _opens(String label, String value, VoidCallback onPressed) =>
      NeumorphicFormField(
        labelText: label,
        child: NeumorphicSelectField(value: Text(value), onPressed: onPressed),
      );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => _opens(label, context.words.clock(minute), () async {
    final w = context.words;
    final time = await showNeumorphicTimePicker(
      context,
      title: label,
      value: NeumorphicTime(minute ~/ 60, minute % 60),
      twentyFour: true,
      minuteStep: 1,
      confirmLabel: w.apply,
      cancelLabel: w.cancel,
    );
    if (time != null) onChanged(time.hour * 60 + time.minute);
  });

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => NeumorphicFormField(labelText: label, group: parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => NeumorphicSearchField(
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
  }) => NeumorphicPopover(
    semanticLabel: label,
    width: 460,
    align: RawPopoverAlign.end,
    // Beside an open task the list has little room: the search needs it more.
    trigger: (context, toggle) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Key(_signs[sign]!, label: button, onPressed: toggle)
        : this.button(context, button, toggle, sign: this.sign(sign)),
    content: Builder(builder: builder),
  );

  // A talk.

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context).copyWith(top: 20, bottom: 24);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 20, bottom: 24),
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
  }) => NeumorphicFollowEnd(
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
  }) => _WriteField(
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
  }) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: NeumorphicWell(
          small: true,
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
          child: Row(
            spacing: 8,
            children: [
              _Key(
                LucideIcons.x,
                label: context.words.cancel,
                onPressed: onCancel,
                plain: true,
              ),
              Expanded(child: NeumorphicSoundBars.recording(level)),
              Text(length, style: text(context).small),
            ],
          ),
        ),
      ),
      NeumorphicRoundButton.filled(
        const Icon(LucideIcons.arrowUp),
        semanticLabel: context.words.send,
        onPressed: onSend,
      ),
    ],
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
      spacing: 12,
      children: [
        _Key(
          playing ? LucideIcons.pause : LucideIcons.play,
          label: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: NeumorphicSoundBars(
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
  }) => NeumorphicMessageBubble(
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
  }) => NeumorphicArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      NeumorphicCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: NeumorphicStyle(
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
  }) => NeumorphicMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _barColor(context, share.who, i),
        ),
    ],
    // Over the bar the page says it in its own words.
    label: Semantics(label: label, child: const SizedBox.shrink()),
    total: left == null
        ? null
        : shares.fold<double>(0, (sum, share) => sum + share.minutes) + left.$1,
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    final pieces = [
      for (final figure in figures)
        NeumorphicStatTile(
          label: figure.label,
          value: (figure.value ?? w.duration(figure.minutes!)).onOneLine,
          delta: figure.change == 0 ? null : w.duration(figure.change.abs()),
          deltaUp: figure.change > 0,
          detail: figure.change == 0 ? figure.note : figure.beside,
        ),
    ];
    return StintColumns(minWidth: 190, spacing: 20, children: pieces);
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
    NeumorphicTableRow row(String name, Iterable<int> minutes) =>
        NeumorphicTableRow([
          name,
          for (final minutes in minutes) figure(minutes),
          figure(sum(minutes)),
        ]);
    return NeumorphicTable(
      semanticLabel: label,
      columns: [
        NeumorphicTableColumn(label: Text(w.name), flex: 2),
        for (final project in projects)
          NeumorphicTableColumn(
            label: Text(c.projectName(project)),
            numeric: true,
          ),
        NeumorphicTableColumn(label: Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows) row(c.personName(who), minutes),
        row(w.everybody, [
          for (final (i, _) in projects.indexed)
            sum([for (final (_, minutes) in rows) minutes[i]]),
        ]),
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
  }) => NeumorphicStepProgress(
    count: names.length,
    currentStep: now,
    name: Text(names[now]),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      NeumorphicThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => NeumorphicSlideToConfirm(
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
  }) => NeumorphicFileUpload(
    buttonLabel: Text(context.words.addFiles),
    hint: Text(hint),
    acceptsDrops: takesDrops,
    active: over,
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
  }) => _Board(
    label: label,
    columns: columns,
    canMove: canMove,
    onMove: onMove,
    onOpen: onOpen,
    card: card,
  );

  @override
  Widget lifted(BuildContext context, Widget child) => _Shaped(
    _Relief.out,
    high: true,
    radius: context.plaster.shapes.slab,
    padding: const EdgeInsets.all(16),
    child: DefaultTextStyle(style: text(context).body, child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.plaster.colors;
    return NeumorphicSurface(
      cast: NeumorphicSurfaceLevel.groove,
      states: {if (over) WidgetState.selected},
      live: over,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).heading.copyWith(
            color: over
                ? c.accentText
                : shut
                ? c.quiet
                : null,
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
  }) => StintRow(
    // It keeps room for a shade at both sides; its row begins where the page
    // does.
    reach: const EdgeInsets.symmetric(horizontal: 8),
    row: NeumorphicSwipeActions(
      key: key,
      endActions: [
        RawSwipeAction(
          label: label,
          leading: sign(StudioSign.delete),
          isDestructiveAction: true,
          onPressed: onDelete,
        ),
      ],
      child: child,
    ),
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => NeumorphicSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => NeumorphicAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    // Rows that stand out need room for their shade.
    spacing: items is List<AtWork> ? 14 : 0,
    itemBuilder: builder,
  );

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final shown = showNeumorphicSnackBar(
      context,
      message: text,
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
  }) async {
    final navigator = Navigator.of(anchor, rootNavigator: true);
    final box = anchor.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(
      Offset.zero,
      ancestor: navigator.context.findRenderObject(),
    );
    final chosen = await showNeumorphicMenu<int>(
      anchor,
      anchor: at & box.size,
      align: RawPopoverAlign.end,
      label: label,
      items: [
        for (final (i, choice) in choices.indexed)
          NeumorphicMenuItem(
            i,
            label: Text(choice.label),
            // The words say it.
            icon: switch (choice.leading) {
              final leading? => ExcludeSemantics(child: leading),
              null => null,
            },
            selected: choice.chosen,
            danger: choice.danger,
          ),
      ],
    );
    return chosen == null ? null : choices[chosen].value;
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
  }) => showNeumorphicDialog<T>(
    context,
    builder: (dialog) => NeumorphicDialog(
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
  ) =>
      showNeumorphicImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showNeumorphicDialog<void>(
      context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
