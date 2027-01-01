part of '../stint_polariscope.dart';

/// Stint's pages as a clear model under load: the nearer a task is due and the
/// fuller a week is, the more bands run through its piece. What bears nothing is
/// clear.
class _ModelKit extends StudioKit {
  const _ModelKit();

  // Room.

  @override
  double get gutter => 40;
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
    final theme = context.polar, c = theme.colors, t = theme.textTheme;
    final quiet = t.small.copyWith(color: c.inkSoft);
    final strong = t.body.copyWith(
      color: c.ink,
      fontVariations: const [FontVariation.weight(600)],
    );
    return StudioText(
      title: t.heading.copyWith(color: c.ink),
      name: strong,
      row: strong,
      body: t.body.copyWith(color: c.ink, height: 1.5),
      reading: t.body.copyWith(color: c.ink),
      quiet: quiet,
      small: quiet.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      heading: t.label.copyWith(color: c.ink),
      faint: c.inkSoft,
      good: c.success,
      goodGround: c.success.withValues(alpha: .12),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      PolariscopeIcon(_signs[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      SizedBox.square(
        dimension: 36,
        child: Center(
          child: PolariscopeIcon(
            _signs[sign]!,
            size: 24,
            color: context.polar.colors.inkSoft,
          ),
        ),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size * faceGrowth(context));

  @override
  double faceGrowth(BuildContext context) =>
      math.min(MediaQuery.textScalerOf(context).scale(36) / 36, 1.5);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => SizedBox.square(
    dimension: small ? 32 : 40,
    child: Center(
      child: PolariscopeIcon(
        _signOf(context, project),
        size: small ? 22 : 28,
        color: context.polar.colors.inkSoft,
      ),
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

  /// The colours of the bands, far from one another, each a patch of its own.
  Color _barColor(BuildContext context, String? who, [int i = 0]) {
    const hues = [212.0, 330.0, 158.0, 34.0, 268.0];
    final n = who == null ? i : everybody.indexOf(who);
    final light = context.polar.colors.isLight;
    return HSLColor.fromAHSL(
      1,
      hues[n % hues.length],
      light ? .62 : .72,
      light ? .5 : .68,
    ).toColor();
  }

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      PolariscopeWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => PolariscopeCounter(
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
      PolariscopePageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  /// Beside its bar.
  @override
  bool get newBesideBar => true;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      LayoutBuilder(
        builder: (context, box) {
          final counts = views.counts;
          final counted = [
            if (counts != null)
              for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
          ];
          final fits =
              counted.isNotEmpty &&
              widthOfAll(context, [
                        for (final name in counted) TextSpan(text: name),
                      ], context.polar.textTheme.label) +
                      32 * counted.length +
                      8 <=
                  box.maxWidth;
          final all = wide || context.isPhone;
          final names = fits ? counted : views.names;
          final label = context.polar.textTheme.label.copyWith(
            fontVariations: const [FontVariation.weight(600)],
          );
          final widest = [
            for (final (i, name) in names.indexed)
              widthOfAll(context, [TextSpan(text: name)], label) +
                  ((views.badges[i]?.$1 ?? 0) > 0 ? 28 : 0),
          ].reduce(math.max);
          final width = all
              ? box.maxWidth
              : math.min(box.maxWidth, names.length * (widest + 38));
          final share = (width - 6) / names.length;
          final tabs = SizedBox(
            width: width,
            child: StintEvenly(
              names: names,
              style: label,
              room: share - 12,
              beside: {
                for (final MapEntry(:key, :value) in views.badges.entries)
                  if (value.$1 > 0) key: 28,
              },
              child: PolariscopeTabBar(
                style: widest > share - 32
                    ? const PolariscopeStyle(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 5),
                        ),
                      )
                    : null,
                semanticLabel: views.label,
                selectedIndex: views.open,
                onChanged: views.onChanged,
                tabs: [
                  for (final (i, name) in names.indexed)
                    PolariscopeTab(
                      label: name,
                      badge: switch (views.badges[i]) {
                        (final count, final said) when count > 0 =>
                          PolariscopeBadge(
                            label: context.words.number(count),
                            tone: PolariscopeTone.neutral,
                            semanticLabel: said,
                          ),
                        _ => null,
                      },
                    ),
                ],
              ),
            ),
          );
          return all
              ? tabs
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: tabs,
                );
        },
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) {
    switch (kind) {
      case StudioCard.message:
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SizedBox(
            width: double.infinity,
            child: _Piece(load: .8, child: child),
          ),
        );
      case StudioCard.agent:
        final task = context.host.c.draft?.task;
        return _Piece(
          load: task == null ? 0 : _loadOf(context, task),
          child: child,
        );
      case StudioCard.picked:
        return _Piece(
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
      child,
    ],
  );

  /// Each question bears on Maya until she answers it.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: _Piece(load: .8, child: _Quiet(child: child)),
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
        const SizedBox(height: 8),
      ],
      ...rows,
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
  Widget line(BuildContext context) => const PolariscopeDivider();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Piece(
    load: null,
    padding: padding,
    radius: context.polar.shapes.control,
    child: child,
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
  ) => PolariscopeAccordion<int>(
    multiple: true,
    children: [
      for (final (i, fold) in folds.indexed)
        PolariscopeDisclosure(
          value: i,
          title: Text(fold.title),
          trailing: Text(fold.facts, style: text(context).quiet),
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
  }) => PolariscopeStatusView(
    icon: PolariscopeIcon(_signs[sign ?? StudioSign.open]!),
    title: Text(title),
    message: stintText(body),
    actions: [
      if (act != null) button(context, act, onAct, act: StudioAct.main),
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
          PolariscopeSkeleton(),
          PolariscopeSkeleton(),
          PolariscopeSkeleton(),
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
  }) => PolariscopeStatusView(
    icon: const PolariscopeIcon(PolariscopeIcons.warning),
    title: Text(title),
    message: Text(help),
    actions: [button(context, context.words.retry, onRetry)],
  );

  // What a person presses.

  /// The style of a button or a choice in a line of words [like] these: it is
  /// as large as they are.
  static PolariscopeStyle _inLine(TextStyle like) => PolariscopeStyle(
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
    // Large text takes a second line rather than lose its end.
    final words = Text(
      label,
      maxLines: 2,
      softWrap: true,
      textAlign: TextAlign.center,
    );
    final button = switch (act) {
      StudioAct.main => PolariscopeButton.primary(
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => PolariscopeButton.text(
        style: small ? _inLine(text(context).quiet) : null,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      _ => PolariscopeButton(
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
    return wide ? SizedBox(width: double.infinity, child: button) : button;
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
    );
    return switch (badge) {
      (final count, final label) when count > 0 => PolariscopeBadge(
        label: context.words.number(count),
        tone: PolariscopeTone.neutral,
        semanticLabel: label,
        child: button,
      ),
      // It ends the line of the search.
      _ when sign == StudioSign.filters => _AtEnd(child: button),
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
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => AnimatedScale(
        scale: states.contains(WidgetState.pressed) ? .94 : 1,
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 90),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // For the keyboard it lies on a plate that is lit round it.
            if (states.contains(WidgetState.focused))
              const Positioned(
                key: ValueKey('focus'),
                left: -5,
                top: -5,
                right: -5,
                bottom: -5,
                child: PolariscopeCard(
                  focused: true,
                  padding: EdgeInsets.zero,
                  style: PolariscopeStyle(
                    shape: WidgetStatePropertyAll(StadiumBorder()),
                  ),
                  child: SizedBox.expand(),
                ),
              ),
            KeyedSubtree(key: const ValueKey('face'), child: child),
          ],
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
  }) {
    final name = options.firstWhere((option) => option.$1 == value).$2;
    return PolariscopeMenu(
      semanticLabel: label,
      entries: [
        for (final (option, name) in options)
          PolariscopeMenuEntry(
            label: name,
            icon: option == value
                ? const PolariscopeIcon(PolariscopeIcons.check)
                : const SizedBox.square(dimension: 20),
            onPressed: () => onChanged(option),
          ),
      ],
      builder: (context, anchor) => StintRowSemantics(
        expanded: anchor.isOpen,
        label: '$label: $name',
        onTap: anchor.toggle,
        child: PolariscopeButton(
          onPressed: anchor.toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(child: PickName(name)),
              const PolariscopeIcon(PolariscopeIcons.chevronDown, size: 16),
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
    final segments = [
      for (final (value, name) in options)
        PolariscopeToggleOption(value: value, label: name),
    ];
    return clears
        ? PolariscopeToggleGroup<T>(
            style: _inLine(text(context).reading),
            semanticLabel: label,
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
            options: segments,
          )
        : PolariscopeSegmentedButton<T>(
            semanticLabel: label,
            expanded: wide,
            options: segments,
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
  }) {
    final text = this.text(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          _AtEnd(
            past: 5,
            child: PolariscopeSwitch(
              semanticLabel: label,
              value: value,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required String Function(double value) say,
    required ValueChanged<double> onChanged,
  }) => PolariscopeSlider(
    semanticLabel: label,
    semanticFormatterCallback: say,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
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
      ? PolariscopeChip(
          label: label,
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
        )
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: PolariscopeChip(
            label: label,
            selected: true,
            icon: const PolariscopeIcon(PolariscopeIcons.close),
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
    if (unit != null) {
      return PolariscopeTextField(
        label: label,
        controller: controller,
        trailing: Text(unit, style: text(context).quiet),
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return PolariscopeTextField(
      label: label,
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
      return PolariscopeRadioGroup<T>(
        legendText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? PolariscopeCombobox<T>(
            label: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : PolariscopeSelect<T>(
            label: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                PolariscopeSelectItem(value: value, label: name),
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
        ? PolariscopeCheckboxGroup<T>(
            legendText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : PolariscopeTagInput<T>(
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
  }) => PolariscopeDateField(
    label: label,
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
  }) => PolariscopeDateRangePicker(
    label: label,
    value: switch (value.end) {
      final end? => PolariscopeDateRange(start: value.start, end: end),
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
  }) => PolariscopeTimeField(
    label: label,
    value: PolariscopeTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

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
  }) =>
      PolariscopeField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => _Beside(
    child: PolariscopeSearchField(
      hintText: hint,
      controller: controller,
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
  }) => PolariscopePopover(
    semanticLabel: label,
    width: 460,
    align: RawPopoverAlign.end,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, anchor) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Key(_signs[sign]!, label: button, onPressed: anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => Builder(builder: builder),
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
  }) => PolariscopeFollowEnd(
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
        child: well(
          context,
          Row(
            spacing: 8,
            children: [
              _Key(
                PolariscopeIcons.close,
                label: context.words.cancel,
                onPressed: onCancel,
              ),
              Expanded(child: PolariscopeSoundBars.recording(level)),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 14),
                child: Text(length, style: text(context).small),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
        ),
      ),
      PolariscopeIconButton(
        icon: const PolariscopeIcon(PolariscopeIcons.arrowUp),
        semanticLabel: context.words.send,
        selected: true,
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
          playing ? PolariscopeIcons.pause : PolariscopeIcons.play,
          label: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: PolariscopeSoundBars(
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
  }) => PolariscopeChatBubble(
    text: text,
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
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
  }) => PolariscopeArrivingText.rich(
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
      PolariscopeCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        // A clear pane: the load is the question's round it.
        style: PolariscopeStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
        ).merge(_bandsOf(context, 0).asStyle()),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => PolariscopeMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _barColor(context, share.who, i),
        ),
    ],
    semanticLabel: label,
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
        PolariscopeStat(
          label: figure.label,
          value: figure.value ?? w.duration(figure.minutes!),
          change: figure.change == 0 ? null : w.duration(figure.change.abs()),
          trend: figure.change == 0
              ? null
              : figure.change > 0
              ? PolariscopeStatTrend.up
              : PolariscopeStatTrend.down,
          comparison: figure.change == 0 ? null : figure.beside,
          footnote: figure.change == 0 ? figure.note : null,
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
    List<Widget> row(String name, Iterable<int> minutes) => [
      Text(name),
      for (final minutes in minutes) Text(figure(minutes)),
      Text(figure(sum(minutes))),
    ];
    return PolariscopeTable(
      semanticLabel: label,
      columns: [
        PolariscopeTableColumn(w.name, flex: 2),
        for (final project in projects)
          PolariscopeTableColumn(c.projectName(project), numeric: true),
        PolariscopeTableColumn(w.total, numeric: true),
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
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Row(
        children: [
          Expanded(child: Text(names[now], style: text(context).name)),
          Text(
            RawWidgetsLocalizations.of(context)
                .tourStepLabel(now + 1, names.length),
            style: text(context).quiet,
          ),
        ],
      ),
      ExcludeSemantics(
        child: PolariscopeProgressBar(value: (now + 1) / names.length),
      ),
    ],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      PolariscopeThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => PolariscopeSlideToConfirm(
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
  }) => PolariscopeFileUpload(
    label: label,
    buttonLabel: context.words.addFiles,
    message: takesDrops ? context.words.dropFiles : hint,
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
  }) => _Board(
    label: label,
    columns: columns,
    canMove: canMove,
    onMove: onMove,
    onOpen: onOpen,
    card: card,
  );

  @override
  Widget lifted(BuildContext context, Widget child) => _Piece(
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
    final c = context.polar.colors;
    return _Piece(
      load: over ? 1 : 0,
      radius: context.polar.shapes.control,
      padding: EdgeInsets.zero,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).heading
              .copyWith(color: shut ? c.inkFaint : c.ink),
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
  }) => PolariscopeSwipeActions(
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
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => PolariscopeSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => PolariscopeAnimatedRows<T>(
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
  }) => showPolariscopeToast(
    context,
    Text(text),
    semanticLabel: text,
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
      menu: (context, builder) => PolariscopeMenu(
        semanticLabel: label,
        align: menuAlign(anchor),
        builder: builder,
        entries: [
          for (final choice in choices)
            PolariscopeMenuEntry(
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
  }) => showPolariscopeDialog<T>(
    context: context,
    builder: (dialog) => PolariscopeDialog(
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
  ) => showPolariscopeImageViewer(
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
    final c = context.crew.c;
    showPolariscopeDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
