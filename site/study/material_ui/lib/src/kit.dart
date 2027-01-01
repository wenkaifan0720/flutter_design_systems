part of '../stint_material.dart';

const _signs = {
  StudioSign.add: Icons.add,
  StudioSign.back: Icons.arrow_back,
  StudioSign.close: Icons.close,
  StudioSign.check: Icons.check,
  StudioSign.again: Icons.replay,
  StudioSign.more: Icons.more_vert,
  StudioSign.edit: Icons.edit_outlined,
  StudioSign.delete: Icons.delete_outline,
  StudioSign.move: Icons.drive_file_move_outlined,
  StudioSign.complete: Icons.check_circle_outline,
  StudioSign.selectSeveral: Icons.checklist,
  StudioSign.picked: Icons.check_box,
  StudioSign.notPicked: Icons.check_box_outline_blank,
  StudioSign.filters: Icons.tune,
  StudioSign.play: Icons.play_arrow,
  StudioSign.pause: Icons.pause,
  StudioSign.printer: Icons.print_outlined,
  StudioSign.tour: Icons.explore_outlined,
  StudioSign.chat: Icons.chat_bubble_outline,
  StudioSign.project: Icons.create_new_folder_outlined,
  StudioSign.task: Icons.add_task,
  StudioSign.entry: Icons.more_time,
  StudioSign.write: Icons.edit_outlined,
  StudioSign.talks: Icons.forum_outlined,
  StudioSign.folder: Icons.folder_outlined,
  StudioSign.text: Icons.description_outlined,
  StudioSign.map: Icons.map_outlined,
  StudioSign.picture: Icons.image_outlined,
  StudioSign.sheet: Icons.table_chart_outlined,
  StudioSign.today: Icons.today_outlined,
  StudioSign.tasks: Icons.check_circle_outline,
  StudioSign.projects: Icons.folder_outlined,
  StudioSign.time: Icons.schedule,
  StudioSign.chats: Icons.chat_bubble_outline,
  StudioSign.settings: Icons.settings_outlined,
  StudioSign.open: Icons.radio_button_unchecked,
  StudioSign.light: Icons.light_mode_outlined,
  StudioSign.dark: Icons.dark_mode_outlined,
};

/// The three tones a face or a mark can have, all from the one seed.
(Color, Color) _toneOf(BuildContext context, int i) {
  final colors = context.colors;
  return switch (i % 3) {
    0 => (colors.primaryContainer, colors.onPrimaryContainer),
    1 => (colors.tertiaryContainer, colors.onTertiaryContainer),
    _ => (colors.secondaryContainer, colors.onSecondaryContainer),
  };
}

/// The [i]th colour of a bar with parts, all from the one seed.
Color _shadeOf(BuildContext context, int i) {
  final colors = context.colors;
  final all = [
    colors.primary,
    colors.tertiary,
    colors.secondary,
    colors.primaryFixedDim,
    colors.tertiaryFixedDim,
    colors.outline,
    colors.secondaryFixedDim,
    colors.onSurfaceVariant,
  ];
  return all[math.max(0, i) % all.length];
}

/// Stint's pages in Material's parts.
class _MaterialKit extends StudioKit {
  const _MaterialKit();

  @override
  double get gutter => 24;
  @override
  double get bare => 0;
  @override
  double between(double gap) => gap;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final colors = context.colors, type = context.type;
    final quiet = colors.onSurfaceVariant;
    return StudioText(
      title: type.titleLarge!,
      name: type.titleMedium!,
      row: type.bodyLarge!,
      body: type.bodyLarge!,
      reading: type.bodyMedium!,
      quiet: type.bodyMedium!.copyWith(color: quiet),
      small: type.labelMedium!.copyWith(color: quiet),
      heading: type.titleSmall!,
      faint: quiet,
      good: colors.primary,
      goodGround: colors.primaryContainer.withValues(alpha: .5),
      bad: colors.error,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(
        _signs[sign]!,
        tone: who == null ? null : _toneOf(context, everybody.indexOf(who)),
      );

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
  double get faceOverMarks => 24;

  @override
  double get signInset => 10;

  @override
  Color? nameColor(BuildContext context, String who) => context.colors.primary;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _shadeOf(context, everybody.indexOf(who)),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      _State(state, size: size ?? 20, label: label);

  @override
  Widget badge(int count, String label) => Builder(
    builder: (context) => Semantics(
      label: label,
      excludeSemantics: true,
      child: Badge(label: Text(context.words.number(count))),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => AnimatedSwitcher(
    duration: context.still ? Duration.zero : Durations.short4,
    child: Text(
      context.words.number(value),
      key: ValueKey(value),
      style: text(context).quiet,
    ),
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
    mark: context.isPhone ? null : mark,
    back: back,
    acts: [?act],
    under: views.names.length > 1 ? this.views(context, views) : null,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      MaterialPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Tabs(views, wide: wide || context.isPhone);

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    // A form stands on the page itself: its fields have their own outline.
    StudioCard.form || StudioCard.facts => child,
    _ => Card(
      color: kind == StudioCard.picked
          ? context.colors.secondaryContainer
          : kind == StudioCard.agent
          ? context.colors.tertiaryContainer.withValues(alpha: .5)
          : null,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: kind == StudioCard.picked ? 8 : 16,
        ),
        child: child,
      ),
    ),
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
      child,
    ],
  );

  /// Each question is a card of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: Card(
      child: StintRoom(padding: const EdgeInsets.all(16), child: child),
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
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _Heading(
            title,
            small: true,
            trailing: aside == null
                ? null
                : Text(aside, style: text(context).small),
          ),
        ),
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
  }) {
    final colors = context.colors;
    // How far its ground stands out round its words.
    final out = context.isPhone ? 12.0 : 16.0;
    // In a window its dots end where the words do, their button past them; a face
    // and a button with words are all there is of them.
    final past = context.isPhone || act is GiveTo || act is FilledButton
        ? 0.0
        : out;
    final end = [
      ?trailing,
      if (act != null)
        Transform.translate(
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? -past : past,
            0,
          ),
          child: StintRowKey(child: act),
        ),
    ];
    final round = BorderRadius.circular(16);
    return StintRow(
      key: key,
      reach: EdgeInsets.symmetric(horizontal: out),
      row: StintWholeRow(
        child: Material(
          type: MaterialType.transparency,
          // ListTile holds what stands at its end to 56 high, which large text
          // is not.
          child: InkWell(
            borderRadius: round,
            onTap: onPressed,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: round,
                color: selected ? colors.secondaryContainer : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: out, vertical: 10),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (leading != null)
                        onHold == null
                            ? leading
                            : Semantics(onLongPress: onHold, child: leading),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: titleLines,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.bodyLarge?.copyWith(
                                color: selected
                                    ? colors.onSecondaryContainer
                                    : null,
                              ),
                            ),
                            if (facts != null)
                              Text(
                                facts,
                                maxLines: factLines ?? 3,
                                overflow: TextOverflow.ellipsis,
                                style: text(context).quiet,
                              ),
                          ],
                        ),
                      ),
                      ...end,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget line(BuildContext context) => const Divider(height: 1);

  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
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
  ) => Column(
    children: [
      for (final fold in folds)
        Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            shape: const Border(),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text(fold.title),
            subtitle: Text(fold.facts),
            children: [fold.child],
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
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: context.colors.secondaryContainer,
            foregroundColor: context.colors.onSecondaryContainer,
            child: Icon(
              sign == null ? Icons.inbox_outlined : _signs[sign],
              size: 28,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.type.titleMedium,
          ),
          if (body != null)
            Text(body, textAlign: TextAlign.center, style: text(context).quiet),
          if (act != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FilledButton.tonal(onPressed: onAct, child: Text(act)),
            ),
        ],
      ),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Center(
    child: Padding(
      padding: const EdgeInsets.all(48),
      child: CircularProgressIndicator(semanticsLabel: label),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(Icons.cloud_off, size: 40, color: context.colors.error),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.type.titleMedium,
          ),
          Text(help, textAlign: TextAlign.center, style: text(context).quiet),
          const SizedBox(height: 8),
          FilledButton(onPressed: onRetry, child: Text(context.words.retry)),
        ],
      ),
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
    final colors = context.colors;
    // In a line of words its own words begin where the line does.
    final inWords = small && act == StudioAct.quiet;
    final style = ButtonStyle(
      padding: small
          ? WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: inWords ? 8 : 16),
            )
          : null,
      backgroundColor: act == StudioAct.danger
          ? WidgetStatePropertyAll(colors.error)
          : null,
      foregroundColor: act == StudioAct.danger
          ? WidgetStatePropertyAll(colors.onError)
          : null,
    );
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label, textAlign: TextAlign.center);
    final button = switch (act) {
      StudioAct.main || StudioAct.danger => FilledButton.icon(
        style: style,
        onPressed: onPressed,
        icon: icon,
        label: words,
      ),
      StudioAct.plain => FilledButton.tonalIcon(
        style: style,
        onPressed: onPressed,
        icon: icon,
        label: words,
      ),
      StudioAct.quiet => TextButton.icon(
        style: style,
        onPressed: onPressed,
        icon: icon,
        label: words,
      ),
    };
    if (inWords) {
      final back = Directionality.of(context) == TextDirection.rtl ? 8.0 : -8.0;
      return Transform.translate(offset: Offset(back, 0), child: button);
    }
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
  }) =>
      _SignAct(sign, label, onPressed, hint: hint, small: small, badge: badge);

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.isPhone;
    final no = button(
      context,
      other.$1,
      other.$2,
      act: phone ? StudioAct.plain : StudioAct.quiet,
      wide: phone,
    );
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
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Flexible(child: Text(label, style: quiet)),
                AnimatedRotation(
                  turns: open ? .5 : 0,
                  duration: context.still ? Duration.zero : Durations.short4,
                  child: Icon(Icons.expand_more, size: 18, color: quiet.color),
                ),
              ],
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
  }) => MergeSemantics(
    child: Semantics(
      button: true,
      label: label,
      child: InkResponse(
        radius: 24,
        onTap: onPressed,
        child: ExcludeSemantics(child: child),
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
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return PopupMenuButton<T>(
      tooltip: '$label: $name',
      initialValue: value,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      borderRadius: BorderRadius.circular(8),
      itemBuilder: (_) => [
        for (final (option, name) in options)
          CheckedPopupMenuItem(
            value: option,
            checked: option == value,
            child: Text(name),
          ),
      ],
      child: ExcludeSemantics(
        // The arrow is narrower than its sign, and ends where the line does.
        child: Transform.translate(
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? -7 : 7,
            0,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 0, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyLarge,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: context.colors.onSurfaceVariant,
                ),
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
    Widget segments({required bool wide}) => SegmentedButton<T>(
      expandedInsets: wide ? EdgeInsets.zero : null,
      showSelectedIcon: false,
      emptySelectionAllowed: clears,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
      ),
      segments: [
        for (final (value, name) in options)
          ButtonSegment(
            value: value,
            label: Text(name, maxLines: 1, softWrap: false),
          ),
      ],
      selected: {?value},
      onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: wide
          // Over the whole line, where there is a line.
          ? LayoutBuilder(
              builder: (context, box) => segments(wide: box.hasBoundedWidth),
            )
          : segments(wide: false),
    );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Material(
    type: MaterialType.transparency,
    // It ends where the line does, without room of its own.
    child: SwitchTheme(
      data: const SwitchThemeData(padding: EdgeInsets.zero),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: note == null ? null : Text(note),
        value: value,
        onChanged: onChanged,
      ),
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
  }) => Semantics(
    label: label,
    child: Slider(
      padding: const EdgeInsets.symmetric(vertical: 12),
      value: value,
      min: min,
      max: max,
      divisions: (max - min).round(),
      label: say(value),
      semanticFormatterCallback: say,
      onChanged: onChanged,
    ),
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => remove == null
      ? FilterChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : InputChip(
          label: Text(label),
          deleteButtonTooltipMessage: remove.$1,
          onDeleted: remove.$2,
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
  }) => _Write(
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
  }) {
    if (open) {
      return _Labelled(
        label,
        RadioGroup<T>(
          groupValue: value,
          onChanged: (chosen) => chosen == null ? null : onChanged(chosen),
          child: Column(
            children: [
              for (final (value, name) in options)
                RadioListTile<T>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: Text(name, style: context.type.bodyMedium),
                  value: value,
                ),
            ],
          ),
        ),
      );
    }
    return _Choice<T>(
      label: label,
      hint: hint,
      error: error,
      value: value,
      options: options,
      onChanged: onChanged,
    );
  }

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
    Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (value, name) in options)
          FilterChip(
            label: Text(name),
            selected: values.contains(value),
            onSelected: (on) => onChanged([
              for (final (other, _) in options)
                if (other == value ? on : values.contains(other)) other,
            ]),
          ),
      ],
    ),
  );

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => _Opens(
    label: label,
    value: context.words.shortDate(value),
    icon: Icons.calendar_today_outlined,
    onPressed: () async {
      final day = await showDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime(2020),
        lastDate: DateTime(2040, 12, 31),
        currentDate: studyToday,
      );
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
  }) {
    final w = context.words;
    return _Opens(
      label: label,
      value: switch (value.end) {
        final end? => '${w.shortDate(value.start)} – ${w.shortDate(end)}',
        null => w.shortDate(value.start),
      },
      icon: Icons.date_range_outlined,
      onPressed: () async {
        final range = await showDateRangePicker(
          context: context,
          initialDateRange: DateTimeRange(
            start: value.start,
            end: value.end ?? value.start,
          ),
          firstDate: first,
          lastDate: last,
          currentDate: studyToday,
        );
        if (range != null) onChanged(RawDateRange(range.start, range.end));
      },
    );
  }

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => _Opens(
    label: label,
    value: context.words.clock(minute),
    icon: Icons.schedule,
    onPressed: () async {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      );
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  /// Two times of one entry stand beside each other.
  @override
  Widget fields(BuildContext context, List<Widget> fields) =>
      fields.every((field) => field is _Opens)
      ? Row(
          spacing: 12,
          children: [for (final field in fields) Expanded(child: field)],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: fields,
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
  }) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      // A pane has little room for its hint.
      style: context.isPhone ? null : context.type.bodyMedium,
      decoration: InputDecoration(
        filled: true,
        fillColor: context.colors.surfaceContainerHigh,
        hintText: hint,
        isDense: true,
        // As high as the buttons beside it.
        contentPadding: EdgeInsets.symmetric(
          vertical: context.isPhone ? 12 : 8,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 40,
        ),
        suffixIconConstraints: const BoxConstraints(maxHeight: 40),
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: clear,
                iconSize: 18,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(Icons.close),
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => RawPopover(
    semanticLabel: label,
    motion: const RawMotion.timed(
      duration: Durations.short4,
      curve: Easing.standardDecelerate,
    ),
    // Its button stands at the end of the page.
    placement: RawPopoverPlacement(
      align: RawPopoverAlign.end,
      matchAnchorWidth: false,
      gap: 8,
      margin: 16,
      maxWidth: double.infinity,
    ),
    anchorBuilder: (context, popover) =>
        this.button(context, button, popover.toggle, sign: this.sign(sign)),
    overlayBuilder: (context, popover) => FadeTransition(
      opacity: popover.animation,
      child: Material(
        elevation: 3,
        color: context.colors.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: math.min(
              480 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
              MediaQuery.sizeOf(context).width - 72,
            ),
            // The panel takes the focus: a choice in it would look chosen.
            child: Focus(autofocus: true, child: Builder(builder: builder)),
          ),
        ),
      ),
    ),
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
      margins(context).copyWith(top: 8, bottom: 24);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 8, bottom: 20),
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
  }) => _FollowEnd(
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
  }) {
    final field = _Composer(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    return triggers.isEmpty
        ? field
        : _Mentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => _ComposerBox(
    child: Row(
      spacing: 8,
      children: [
        SizedBox.square(
          dimension: 48,
          child: Center(
            child: IconButton(
              tooltip: context.words.cancel,
              onPressed: onCancel,
              icon: const Icon(Icons.close),
            ),
          ),
        ),
        Expanded(child: _Sound.recording(level)),
        Text(length, style: context.type.labelLarge),
        SizedBox.square(
          dimension: 48,
          child: Center(
            child: IconButton.filled(
              tooltip: context.words.send,
              onPressed: onSend,
              icon: const Icon(Icons.arrow_upward),
            ),
          ),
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
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: context.colors.surfaceContainerHigh,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            IconButton(
              tooltip: playing ? w.pause : w.play,
              onPressed: onPlay,
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            ),
            SizedBox(
              width: 170,
              child: _Sound(
                levels: levels,
                position: position,
                length: length,
                onSeek: onSeek,
              ),
            ),
            Text(w.playLength(length), style: text(context).small),
          ],
        ),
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
  }) => _Bubble(
    text,
    own: own,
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
  }) => RawArrivingText(
    span,
    done: true,
    isNew: isNew,
    style: style,
    motion: const RawMotion.timed(
      duration: Durations.medium2,
      curve: Easing.standardDecelerate,
    ),
    painter: const _FadesIn(),
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: context.still ? Duration.zero : Durations.medium2,
      curve: Easing.standardDecelerate,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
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
          color: _shadeOf(
            context,
            share.who == null ? i : everybody.indexOf(share.who!),
          ),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: widestFigure(
        context,
        figures,
        context.type.headlineSmall!,
        around: 32,
      ),
      spacing: 12,
      children: [
        for (final figure in figures)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(figure.label, style: text(context).quiet),
                    Text(
                      figure.value ?? w.duration(figure.minutes!),
                      style: context.type.headlineSmall,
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
  }) => _HoursTable(label: label, projects: projects, rows: rows);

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
  }) => _Steps(names, now: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      RawThumbnail(
        images: pictures,
        index: i,
        borderRadius: BorderRadius.circular(12),
        onPressed: () => showPictures(context, pictures, i),
        builder: (context, states, picture) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: context.colors.onSurface.withValues(
              alpha: states.contains(WidgetState.pressed)
                  ? .12
                  : states.contains(WidgetState.hovered)
                  ? .08
                  : 0,
            ),
            border: states.contains(WidgetState.focused)
                ? Border.all(color: context.colors.primary, width: 3)
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.expand(child: picture),
          ),
        ),
      );

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => _Slide(
    label: label,
    working: working,
    done: done,
    icon: _signs[sign]!,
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
    hint: takesDrops ? context.words.dropFiles : hint,
    over: over,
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
  }) => _Board(
    label: label,
    columns: columns,
    canMove: canMove,
    onMove: onMove,
    onOpen: onOpen,
    card: card,
  );

  @override
  Widget lifted(BuildContext context, Widget child) => Material(
    elevation: 6,
    borderRadius: BorderRadius.circular(12),
    color: context.colors.surfaceContainerHigh,
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: over ? colors.primary : colors.surfaceContainerHigh,
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.type.labelLarge?.copyWith(
            color: over
                ? colors.onPrimary
                : shut
                ? colors.onSurface.withValues(alpha: .38)
                : colors.onSurface,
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
  }) => Dismissible(
    key: key!,
    direction: DismissDirection.endToStart,
    background: ColoredBox(
      color: context.colors.errorContainer,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Icon(
            Icons.delete_outline,
            color: context.colors.onErrorContainer,
          ),
        ),
      ),
    ),
    onDismissed: (_) => onDelete(),
    child: Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onDelete},
      child: child,
    ),
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => RawSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    motion: const RawMotion.timed(
      duration: Durations.short4,
      curve: Easing.standard,
    ),
    transitionBuilder: (context, details, child) =>
        _fadesThrough(details.presence, child),
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => RawAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    motion: const RawMotion.timed(
      duration: Durations.medium2,
      curve: Easing.standard,
    ),
    extentCurve: const Interval(0, .6),
    transitionBuilder: (context, details, child) =>
        _fadesThrough(details.presence, child),
  );

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    double wide(String words, TextStyle? style) =>
        widthOfAll(context, [TextSpan(text: words)], style!).ceilToDouble();
    // Its words and its act, and what a snack bar leaves round them.
    final need = math.min(
      wide(text, context.type.bodyMedium) +
          (act == null ? 32 : wide(act.$1, context.type.labelLarge) + 64),
      560.0,
    );
    // It stands in the middle of the page, which begins after the rail.
    final rail = context.isPhone ? 0.0 : _WorkspaceState.railWidth;
    final room = MediaQuery.sizeOf(context).width - rail;
    final side = math.max(16.0, (room - need) / 2);
    final shown = (ScaffoldMessenger.of(context)..hideCurrentSnackBar())
        .showSnackBar(
          SnackBar(
            margin: EdgeInsetsDirectional.fromSTEB(
              rail + side,
              5,
              side,
              _Foot.reachOf(context) + (context.isPhone ? 10 : 16),
            ).resolve(Directionality.of(context)),
            // The act goes under the words only where there is no room beside.
            actionOverflowThreshold: need + 32 <= room ? 1 : null,
            persist: false,
            content: Text(text),
            action: act == null
                ? null
                : SnackBarAction(label: act.$1, onPressed: act.$2),
          ),
        );
    return StudioNotice(shown.closed, shown.close);
  }

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) {
    final box = anchor.findRenderObject()! as RenderBox;
    final over =
        Navigator.of(
              anchor,
              rootNavigator: true,
            ).overlay!.context.findRenderObject()!
            as RenderBox;
    final at = box.localToGlobal(Offset.zero, ancestor: over) & box.size;
    final high =
        16 +
        choices.length *
            math.max(48, MediaQuery.textScalerOf(anchor).scale(24) + 16);
    // Under what opened it, or over it at the foot of the window.
    final top =
        at.top +
        (at.bottom + high > over.size.height ? -high - 4 : at.height + 4);
    // It grows to the side that is farther off.
    final left = at.left, right = over.size.width - at.right;
    final begins = menuAlign(anchor) == RawPopoverAlign.start;
    final rtl = Directionality.of(anchor) == TextDirection.rtl;
    return showMenu<T>(
      context: anchor,
      useRootNavigator: true,
      semanticLabel: label,
      position: RelativeRect.fromLTRB(
        begins && rtl ? right + 1 : left,
        top,
        begins && !rtl ? left + 1 : right,
        over.size.height - top - at.height,
      ),
      items: [
        for (final choice in choices)
          PopupMenuItem(value: choice.value, child: _MenuLine(choice)),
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
  }) => showDialog<T>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          TextButton(
            style: act == StudioAct.danger
                ? TextButton.styleFrom(foregroundColor: context.colors.error)
                : null,
            onPressed: () => Navigator.pop(dialog, value),
            child: Text(label),
          ),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => _showPictures(context, pictures, first);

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
      width: 720,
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
