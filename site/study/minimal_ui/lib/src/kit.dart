part of '../stint_minimal.dart';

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

/// Stint's pages in Minimal's parts: one sheet of paper, its rows on hairlines.
/// A box is drawn only round what waits for an answer, and the accent is kept
/// for the answer itself.
class _MinimalKit extends StudioKit {
  const _MinimalKit();

  // Room.

  @override
  double get gutter => 48;
  @override
  double get fieldsWidth => MinimalLayout.controlMax;
  @override
  double get bare => 0;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.minimalTheme;
    return StudioText(
      title: t.h2,
      name: t.h3,
      row: t.body.medium.c(t.foreground),
      body: t.bodyLarge,
      reading: t.body,
      quiet: t.caption.c(t.mutedForeground),
      small: t.mono.c(t.mutedForeground),
      heading: t.body.medium.c(t.foreground),
      faint: t.mutedForeground,
      good: t.successText,
      goodGround: t.successSubtle,
      bad: t.destructiveText,
      lateForm: t.hasRed
          ? null
          : const TextStyle(
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationThickness: 2,
            ),
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      MinimalIconTile(this.sign(sign));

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
  Color? nameColor(BuildContext context, String who) =>
      context.minimalTheme.foreground;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: ColoredBox(color: _shadeOf(context, everybody.indexOf(who))),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      MinimalStatusIcon.work(state, size: size, semanticLabel: label);

  @override
  Widget badge(int count, String label) => MinimalBadge(
    count: count,
    tone: MinimalTone.primary,
    semanticLabel: label,
  );

  @override
  Widget count(BuildContext context, int value) => _boxed(context)
      ? _Pill(context.words.number(value))
      : MinimalCounter(
          value,
          format: context.words.number,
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
  }) => RawRoutePresentationScope(
    presentation: back == null
        ? RawRoutePresentation.root
        : RawRoutePresentation.pushed,
    child: _Page(
      topBar: _Head(
        title: title,
        back: back == null ? null : _backTo(context, back),
        acts: acts,
      ),
      whole: whole,
      scroll: scroll,
      footer: footer,
      body: body,
    ),
  );

  Widget _backTo(BuildContext context, VoidCallback back) =>
      signButton(context, StudioSign.back, context.words.back, back);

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
    topBar: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          title: title,
          facts: context.isPhone
              ? facts.lastOrNull
              : facts.join(context.words.dot),
          back: back == null ? null : _backTo(context, back),
          acts: [?act],
        ),
        _OnMeasure(
          builder: (padding) => _tabs(context, views, padding: padding),
        ),
      ],
    ),
    whole: !scroll,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      MinimalPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => MinimalInsets.gutter;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _tabs(context, views);

  Widget _tabs(
    BuildContext context,
    StudioViews views, {
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    final t = context.minimalTheme;
    final small = t.mono.copyWith(fontSize: 11, color: t.mutedForeground);
    final pills = _boxed(context);
    final counted = [
      if (views.counts case final counts?)
        for (final (i, name) in views.names.indexed)
          TextSpan(
            text: name,
            children: [
              // As far from the name in every style, whatever its space.
              TextSpan(text: '\u00a0', style: t.typeface.mono.apply(small)),
              TextSpan(text: counts[i], style: small),
            ],
          ),
    ];
    Widget bar({required bool counts}) => MinimalTabBar(
      selectedIndex: views.open,
      onChanged: views.onChanged,
      padding: padding,
      tabs: [
        for (final (i, name) in views.names.indexed)
          Text.rich(
            counts && pills
                ? TextSpan(
                    text: name,
                    children: [
                      BadgeSpan(
                        semanticsLabel: ' ${views.counts![i]}',
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: _Pill(views.counts![i]),
                        ),
                      ),
                    ],
                  )
                : counts
                ? counted[i]
                : TextSpan(
                    text: name,
                    children: [
                      if (views.badges[i] case (final count, final label))
                        BadgeSpan(
                          semanticsLabel: label,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 6),
                            child: Text(
                              context.words.number(count),
                              style: small.copyWith(color: t.primaryText),
                            ),
                          ),
                        ),
                    ],
                  ),
            maxLines: 1,
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: views.label,
      child: counted.isEmpty
          ? bar(counts: false)
          : LayoutBuilder(
              builder: (context, box) => bar(
                counts:
                    padding.horizontal +
                        MinimalChromeMetrics.gutter * (counted.length - 1) +
                        (pills ? 2 * _Pill.inset * counted.length : 0) +
                        widthOfAll(context, counted, t.bodySmall.medium) <=
                    box.maxWidth,
              ),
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
  }) => switch (kind) {
    StudioCard.message || StudioCard.agent || StudioCard.picked => MinimalCard(
      padding: EdgeInsets.symmetric(
        horizontal: MinimalSpacing.s16,
        vertical: kind == StudioCard.picked
            ? MinimalSpacing.s8
            : MinimalSpacing.s16,
      ),
      child: child,
    ),
    _ => _Group(space: MinimalSpacing.s16, child: child),
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _Titled(
    title: title,
    // In the page's face, not in the mono one of a heading's count.
    end: trailing == null
        ? null
        : Builder(
            builder: (_) => DefaultTextStyle(
              style: context.minimalTheme.body,
              child: trailing,
            ),
          ),
    space: MinimalSpacing.s12,
    child: child,
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => title == null
      ? _Group(child: _Ruled(rows))
      : _Titled(title: title, count: aside, child: _Ruled(rows));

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
    return StintRow(
      key: key,
      reach: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
      row: StintWholeRow(
        child: MinimalListTile(
          // Part of the row to a screen reader, as its words are.
          leading: onHold == null
              ? leading
              : Semantics(onLongPress: onHold, child: leading),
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
            _ => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: MinimalSpacing.s8,
              children: end,
            ),
          },
          selected: selected ? true : null,
          padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
          onTap: onPressed,
        ),
      ),
    );
  }

  @override
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final t = context.minimalTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sunken,
        borderRadius: BorderRadius.circular(t.shapeScheme.corners.small),
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Terms(terms);

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => MinimalAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        MinimalDisclosure(
          value: i,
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
  }) {
    final gutter = MinimalInsets.gutter.left;
    final state = MinimalEmptyState(
      icon: sign == null ? const Icon(LucideIcons.inbox) : this.sign(sign),
      title: Text(title),
      body: stintText(body),
      style: act == null
          ? null
          : MinimalStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(gutter, gutter, gutter, 12),
              ),
            ),
    );
    if (act == null) return state;
    // As high as the page's other buttons; its own would be lower.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        state,
        button(context, act, onAct),
        SizedBox(height: gutter),
      ],
    );
  }

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const MinimalSkeleton.text(lines: 6),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => MinimalErrorState(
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
  }) => MinimalButton(
    // A key in a line of words has their size; every other one has one height.
    style: small && act == StudioAct.quiet
        ? MinimalStyle(
            textStyle: WidgetStatePropertyAll(
              context.minimalTheme.caption.medium,
            ),
          )
        : null,
    variant: switch (act) {
      StudioAct.main => MinimalButtonVariant.primary,
      StudioAct.plain when sign is Icon && sign.icon == LucideIcons.plus =>
        _newAct(context),
      StudioAct.plain => MinimalButtonVariant.secondary,
      StudioAct.quiet => MinimalButtonVariant.ghost,
      StudioAct.danger => MinimalButtonVariant.destructive,
    },
    size: small && act == StudioAct.quiet
        ? MinimalButtonSize.small
        : MinimalButtonSize.medium,
    icon: switch (sign) {
      null || Icon() => sign,
      // The words say it.
      _ => ExcludeSemantics(child: sign),
    },
    expand: wide,
    onPressed: onPressed,
    child: Text(label),
  );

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
    final button = _IconAct(
      icon: _signs[sign]!,
      label: label,
      hint: hint,
      act: onPressed,
      small: small,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => MinimalBadge(
        count: count,
        tone: MinimalTone.primary,
        semanticLabel: label,
        child: button,
      ),
      _ => button,
    };
  }

  @override
  Widget run(List<Widget> buttons) => RawChipGroup(
    spacing: MinimalSpacing.s8,
    runSpacing: MinimalSpacing.s8,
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
            spacing: MinimalSpacing.s8,
            runSpacing: MinimalSpacing.s8,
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
    final t = context.minimalTheme, quiet = text(context).quiet;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: MinimalPressable(
          onPressed: onPressed,
          semanticLabel: label,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: MinimalSpacing.s4,
                children: [
                  Text(label, style: quiet),
                  AnimatedRotation(
                    turns: !open
                        ? 0
                        : Directionality.of(context) == TextDirection.ltr
                        ? .25
                        : -.25,
                    duration: context.minimalStill
                        ? Duration.zero
                        : t.motion.fast,
                    child: Icon(
                      LucideIcons.chevronRightDir,
                      size: 14,
                      color: t.mutedForeground,
                    ),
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
  }) => MinimalPressable(
    onPressed: onPressed,
    semanticLabel: label,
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
    final t = context.minimalTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return MinimalMenu(
      semanticLabel: '$label: $name',
      items: [
        for (final (option, name) in options)
          MinimalMenuItem(
            name,
            selected: option == value,
            onPressed: () => onChanged(option),
          ),
      ],
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: MinimalSpacing.s4,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body,
                ),
              ),
              Icon(LucideIcons.chevronDown, size: 14, color: t.mutedForeground),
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
  }) => clears
      ? MinimalToggleGroup<T>(
          semanticLabel: label,
          // It stands after a word of the text's size.
          style: MinimalStyle(
            textStyle: WidgetStatePropertyAll(context.minimalTheme.body),
          ),
          emptySelectionAllowed: true,
          selected: {?value},
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          items: [
            for (final (value, name) in options)
              MinimalToggleItem(value, label: Text(name)),
          ],
        )
      : MinimalSegmentedButton<T>(
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (value, name) in options)
              MinimalButtonSegment(value, Text(name)),
          ],
          value: value!,
          onChanged: onChanged,
        );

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
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      child: Row(
        spacing: MinimalSpacing.s16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MinimalSpacing.s2,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          MinimalSwitch(label: Text(label), value: value, onChanged: onChanged),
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
  }) => MinimalSlider(
    label: Text(label),
    showLabel: false,
    value: value,
    min: min,
    max: max,
    format: say,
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
      ? MinimalChip(Text(label), selected: on ?? false, onPressed: onPressed)
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: MinimalChip(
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
  }) {
    if (value != null) {
      return _StartsWith(
        value,
        builder: (context, controller) => write(
          context,
          label: label,
          hint: hint,
          error: error,
          controller: controller,
          lines: lines,
          most: most,
          onChanged: onChanged,
        ),
      );
    }
    if (unit != null) {
      return MinimalInputGroup(
        labelText: label,
        controller: controller,
        suffixText: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    if (lines > 1) {
      return MinimalTextArea(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        minLines: lines,
        maxLines: most ?? 8,
        onChanged: onChanged,
      );
    }
    return MinimalTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
      minLines: wraps ? 1 : null,
      maxLines: wraps ? 3 : 1,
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
    if (open) {
      return MinimalFieldset(
        labelText: label,
        children: [
          MinimalRadioGroup<T>(
            semanticLabel: label,
            value: value,
            options: [
              for (final (value, name) in options)
                MinimalRadioOption(value: value, label: Text(name)),
            ],
            onChanged: onChanged,
          ),
        ],
      );
    }
    // Its select is a short row of a list; in a form every field is as wide as
    // the one over it.
    final names = {for (final (value, name) in options) value: name};
    return MinimalCombobox<T>(
      labelText: label,
      hintText: hint,
      errorText: error,
      options: [...names.keys],
      displayStringForOption: (value) => names[value]!,
      value: value,
      requireSelection: true,
      onSelected: onChanged,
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
        ? MinimalCheckboxGroup<T>(
            labelText: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : MinimalMultiSelect<T>(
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
  }) => MinimalDatePicker(
    labelText: label,
    value: value,
    mode: MinimalDatePickerMode.date,
    presentation: MinimalDatePickerPresentation.field,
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
  }) => MinimalDateRangePicker(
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
  }) => MinimalTimePicker(
    labelText: label,
    value: atMinute(studyToday, minute),
    onChanged: (time) => onChanged(minuteOfDay(time)),
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => MinimalFormField(labelText: label, group: parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => MinimalSearchField(
    hintText: hint,
    controller: controller,
    clearable: true,
    onChanged: onChanged,
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => MinimalPopover(
    semanticLabel: label,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    width: 440,
    anchor: (context, toggle, _) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context, _) => builder(context),
  );

  // A talk.

  /// A line of a message is as long as a line of a book.
  @override
  double get talkWidth => 720;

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
      MinimalInsets.gutter.copyWith(
        top: MinimalSpacing.s16,
        bottom: MinimalSpacing.s24,
      );

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: MinimalInsets.gutter.copyWith(
        top: MinimalSpacing.s20,
        bottom: MinimalSpacing.s20,
      ),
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
  }) => MinimalFollowEnd(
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
    final composer = MinimalComposer(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    return triggers.isEmpty
        ? composer
        : MinimalMentions(triggers: triggers, child: composer);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => MinimalCard(
    padding: const EdgeInsets.all(MinimalSpacing.s4),
    child: Row(
      spacing: MinimalSpacing.s8,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: MinimalSoundBars.recording(level)),
        Text(length, style: context.minimalTheme.mono),
        MinimalComposerAction(
          semanticLabel: context.words.send,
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
    return MinimalCard(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: MinimalSpacing.s8,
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
            child: MinimalSoundBars(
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
  }) {
    // Its side says whose it is: the accent is for what waits for an answer.
    final t = context.minimalTheme;
    return MinimalTheme(
      data: t.copyWith(
        colors: t.colors.copyWith(
          primary: t.muted,
          primaryForeground: t.foreground,
        ),
      ),
      child: MinimalMessageBubble(
        text: text,
        outgoing: own,
        position: position,
        sender: sender,
        time: time,
        status: status,
        alwaysUse24HourFormat: true,
      ),
    );
  }

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => MinimalArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: context.minimalStill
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
      MinimalCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: MinimalStyle(
          textStyle: WidgetStatePropertyAll(
            context.minimalTheme.body.copyWith(height: 1.5),
          ),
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
          color: _shadeOf(
            context,
            share.who == null ? i : everybody.indexOf(share.who!),
          ),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final t = context.minimalTheme, w = context.words;
    String value(StudioFigure figure) =>
        (figure.value ?? w.duration(figure.minutes!)).onOneLine;
    // Each on a line of its own: where one is wider than its share, all of them
    // are set smaller, so that their notes stand on one line too.
    double size(double width) {
      final share =
          (width - MinimalSpacing.s16 * (figures.length - 1)) / figures.length;
      return [
        for (final figure in figures)
          (share - 1) /
              widthOfAll(context, [TextSpan(text: value(figure))], t.display),
      ].fold(1.0, math.min).clamp(.5, 1.0);
    }

    Widget row(double size) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MinimalSpacing.s16,
      children: [
        for (final figure in figures)
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MinimalSpacing.s4,
                children: [
                  Text(figure.label, style: text(context).quiet),
                  Text(
                    value(figure),
                    style: t.display.apply(
                      fontSizeFactor: size,
                      letterSpacingFactor: size,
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
    return _Group(
      space: MinimalSpacing.s16,
      child: LayoutBuilder(builder: (context, box) => row(size(box.maxWidth))),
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
    MinimalCell figure(int minutes, {bool strong = false}) => MinimalCell(
      minutes == 0 ? '–' : w.monoDuration(minutes),
      strong: strong,
    );
    return MinimalTable(
      columns: [
        MinimalColumn(w.name, flex: 2),
        for (final project in projects)
          MinimalColumn(c.projectName(project), numeric: true),
        MinimalColumn(w.total, numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          MinimalTableRow([
            MinimalCell(c.personName(who), strong: true),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), strong: true),
          ]),
        MinimalTableRow([
          MinimalCell(w.everybody, strong: true),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              strong: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            strong: true,
          ),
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
  }) => MinimalBarChart(
    [for (final minutes in minutes) minutes / 60],
    height: 120,
    labels: names,
    highlight: today,
    semanticLabel: label,
    format: (hours) => context.words.duration((hours * 60).round()),
  );

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => MinimalStepProgress(steps: names, current: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      MinimalThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => MinimalSlideToConfirm(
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
  }) => MinimalFileUpload(
    title: label,
    hint: takesDrops ? context.words.dropFiles : hint,
    dragOver: over,
    onBrowse: onPressed,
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
    builder: (context, box) => MinimalBoard<Task>(
      semanticLabel: label,
      columns: [
        for (final column in columns)
          _boxed(context) && column.labelWidget == null
              ? RawBoardColumn(
                  id: column.id,
                  label: column.label,
                  items: column.items,
                  trailing: column.trailing,
                  top: column.top,
                  labelWidget: Row(
                    spacing: MinimalSpacing.s8,
                    children: [
                      Flexible(child: Text(column.label)),
                      _Pill(context.words.number(column.items.length)),
                    ],
                  ),
                )
              : column,
      ],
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
  Widget lifted(BuildContext context, Widget child) {
    final t = context.minimalTheme;
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(t.shapeScheme.corners.medium),
        border: Border.all(color: t.borderStrong),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(MinimalSpacing.s12),
        child: DefaultTextStyle(style: t.body, child: child),
      ),
    );
  }

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.minimalTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.shapeScheme.corners.small),
        color: over ? t.foreground : t.card,
        border: Border.all(color: over ? t.foreground : t.border),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: t.caption.medium.c(
            over
                ? t.background
                : shut
                ? t.textTertiary
                : t.foreground,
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
  }) => MinimalSwipeActions(
    key: key,
    trailing: [
      MinimalSwipeAction(
        label,
        icon: sign(StudioSign.delete),
        destructive: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => MinimalSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) =>
      MinimalAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showMinimalSnackBar(
    context,
    text,
    actionLabel: act?.$1,
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    final box = anchor.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero) & box.size;
    // A sign stands at the end of its line, and its menu ends there, too.
    const width = 232.0;
    final under = !standsAtEnd(anchor) || at.width >= width
        ? at
        : Directionality.of(anchor) == TextDirection.rtl
        ? Rect.fromLTWH(at.left, at.top, width, at.height)
        : Rect.fromLTWH(at.right - width, at.top, width, at.height);
    T? chosen;
    await showMinimalMenu(
      anchor,
      anchor: under,
      width: width,
      semanticLabel: label,
      items: [
        for (final choice in choices)
          MinimalMenuItem(
            choice.label,
            // The words say it.
            icon: switch (choice.leading) {
              final leading? => ExcludeSemantics(child: leading),
              null => null,
            },
            selected: choice.chosen,
            isDestructiveAction: choice.danger,
            onPressed: () => chosen = choice.value,
          ),
      ],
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
    builder: (context) => SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: builder(context),
      ),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showMinimalDialog<T>(
    context,
    builder: (dialog) => MinimalDialog(
      title: Text(title),
      message: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          RawDialogAction(
            label: label,
            isDefaultAction: act == StudioAct.main,
            isDestructiveAction: act == StudioAct.danger,
            onPressed: () => Navigator.pop(dialog, value),
          ),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showMinimalImageViewer(context, images: pictures, initialIndex: first);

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
      width: MinimalBottomSheet.centredWidth,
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
