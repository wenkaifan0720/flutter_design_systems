part of '../stint_nothing.dart';

const _icons = {
  StudioSign.add: NothingIcons.add,
  StudioSign.back: NothingIcons.back,
  StudioSign.close: NothingIcons.close,
  StudioSign.check: NothingIcons.check,
  StudioSign.again: NothingIcons.refresh,
  StudioSign.more: NothingIcons.more,
  StudioSign.edit: NothingIcons.edit,
  StudioSign.delete: NothingIcons.trash,
  StudioSign.move: NothingIcons.folder,
  StudioSign.complete: NothingIcons.success,
  StudioSign.selectSeveral: NothingIcons.checklist,
  StudioSign.picked: NothingIcons.success,
  // The circle of the one that is picked.
  StudioSign.notPicked: NothingIconData(
    'M3.25 12a8.75 8.75 0 1 0 17.5 0a8.75 8.75 0 1 0 -17.5 0',
  ),
  StudioSign.filters: NothingIcons.filter,
  StudioSign.play: NothingIcons.play,
  StudioSign.pause: NothingIcons.pause,
  StudioSign.printer: NothingIcons.send,
  StudioSign.tour: NothingIcons.info,
  StudioSign.chat: NothingIcons.chat,
  StudioSign.project: NothingIcons.folder,
  StudioSign.task: NothingIcons.checklist,
  StudioSign.entry: NothingIcons.clock,
  StudioSign.write: NothingIcons.edit,
  StudioSign.talks: NothingIcons.chat,
  StudioSign.folder: NothingIcons.folder,
  StudioSign.text: NothingIcons.document,
  StudioSign.map: NothingIcons.pin,
  StudioSign.picture: NothingIcons.picture,
  StudioSign.sheet: NothingIcons.grid,
  StudioSign.today: NothingIcons.home,
  StudioSign.tasks: NothingIcons.checklist,
  StudioSign.projects: NothingIcons.folder,
  StudioSign.time: NothingIcons.clock,
  StudioSign.chats: NothingIcons.chat,
  StudioSign.settings: NothingIcons.settings,
  StudioSign.open: NothingIcons.busy,
  StudioSign.light: NothingIcons.lightMode,
  StudioSign.dark: NothingIcons.darkMode,
};

/// Stint's pages in Nothing's parts: rows a hair apart on pieces of their own,
/// black for what decides, a red dot for what is new, and yellow for the hand of
/// the dial alone.
class _NothingKit extends StudioKit {
  const _NothingKit();

  // Room.

  @override
  double get gutter => 24;
  @override
  double get bare => 8;
  @override
  double get columnGap => 16;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.look.textTheme, c = context.colors;
    return StudioText(
      title: t.title.copyWith(fontWeight: FontWeight.w500),
      name: t.body.copyWith(
        fontWeight: FontWeight.w500,
        fontVariations: const [FontVariation.weight(500)],
      ),
      row: t.body,
      body: t.reading,
      reading: t.reading,
      quiet: t.secondary,
      small: t.secondary.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.heading,
      faint: c.inkMuted,
      good: c.success,
      goodGround: c.success.withValues(alpha: .14),
      bad: c.dangerText,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      NothingIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      // As wide as a face, so that what is asked begins where the question does.
      SizedBox(
        width: 36,
        child: Center(
          heightFactor: 1,
          child: NothingIcon(_icons[sign]!, size: 24),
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
  }) => small
      ? SizedBox(
          width: faceOverMarks,
          child: Center(
            heightFactor: 1,
            child: NothingIcon(_projectIcon(context, project), size: 22),
          ),
        )
      : _Disc(_projectIcon(context, project), size: 40);

  @override
  double get faceOverMarks => 28;

  /// The room beside a sign in its key: at a line's end the sign ends there.
  @override
  double get signInset => 10;

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _shadeOf(context, who, 0),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      NothingWorkMark(state: state, size: size ?? 22, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      Semantics(label: label, excludeSemantics: true, child: _New(count));

  @override
  Widget count(BuildContext context, int value) => NothingCounter(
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
    under: views.names.length > 1
        ? this.views(context, views, wide: context.isPhone)
        : null,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      NothingPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  /// The room beside a view's name where its count stands with it.
  static const _tight = 6.0;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words;
    return LayoutBuilder(
      builder: (context, box) {
        // How much is in each stands where all of them have room.
        final counted = [
          if (views.counts case final counts?)
            for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
        ];
        final style = context.look.textTheme.label;
        final fits =
            counted.isNotEmpty &&
            counted.every(
              (name) =>
                  textWidth(context, name, style) <=
                  (box.maxWidth - 4) / counted.length - 2 * _tight,
            );
        final segments = NothingSegmentedButton<int>(
          semanticLabel: views.label,
          expand: wide && box.maxWidth < 640,
          style: fits
              ? const NothingStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: _tight),
                  ),
                )
              : null,
          value: views.open,
          onChanged: views.onChanged,
          segments: [
            for (final (i, name) in views.names.indexed)
              NothingSegment(
                value: i,
                semanticLabel: switch (views.badges[i]) {
                  (_, final said) => [name, said].join(w.listSeparator),
                  null => null,
                },
                label: fits
                    ? counted[i]
                    : switch (views.badges[i]) {
                        (final count, _) => '$name (${w.number(count)})',
                        null => name,
                      },
              ),
          ],
        );
        return Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          // A name grows with the text as far as its line lets it.
          child: StintFit(
            names: views.names,
            letters: 32 ~/ views.names.length,
            child: segments,
          ),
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
    // Nothing's fields stand on the page itself.
    StudioCard.form => child,
    StudioCard.message => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SizedBox(
        width: double.infinity,
        child: _Card(child: child),
      ),
    ),
    _ => _Card(child: child),
  };

  @override
  bool get chatsHaveSide => false;

  /// A question is a card of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: _Card(child: child),
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    // Questions, a talk and lines that unfold bring cards of their own.
    final bare =
        context.widget is NeedsYou ||
        child is NothingAccordion ||
        context.findAncestorWidgetOfExactType<TaskPage>() != null;
    return _Section(
      title: title,
      end: trailing,
      child: switch (child) {
        Lines(:final lines) => _Group([
          for (final line in lines)
            line is Builder || line is NothingListTile
                ? line
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: line,
                  ),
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
    final row = StintWholeRow(
      child: NothingListTile(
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
          _ => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: end),
        },
        selected: selected,
        onTap: onPressed,
      ),
    );
    return Builder(
      key: key,
      builder: (context) => _On.of(context) == _Ground.group
          ? row
          : NothingListGroup(children: [row]),
    );
  }

  @override
  Widget line(BuildContext context) => const NothingDivider();

  /// Lines of a form stand under each other without one.
  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      for (final field in fields)
        field is NothingListTile ? _Group([field]) : field,
    ],
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => NothingSurface(
    face: NothingFace(
      fill: context.colors.page,
      radius: context.look.corners.group,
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
  ) => NothingAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        NothingDisclosure(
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
    child: NothingStatusView(
      picture: switch (sign) {
        StudioSign.project ||
        StudioSign.projects ||
        StudioSign.folder => _Pictures.folder,
        StudioSign.chat ||
        StudioSign.chats ||
        StudioSign.talks ||
        StudioSign.write => _Pictures.chat,
        StudioSign.time || StudioSign.entry => _Pictures.clock,
        // With a way to reset it, a search found nothing.
        _ => act == null ? _Pictures.check : _Pictures.search,
      },
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          NothingButton.primary(onPressed: onAct, child: Text(act)),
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
          NothingSkeleton(height: 183),
          NothingSkeleton(height: 96),
          NothingSkeleton(height: 96),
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
    child: NothingStatusView(
      picture: _Pictures.warning,
      title: Text(title),
      message: Text(help),
      actions: [
        NothingButton(onPressed: onRetry, child: Text(context.words.retry)),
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
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    // In a line of words it is one of them.
    if (small && act == StudioAct.quiet && sign == null) {
      return _Word(label, onPressed: onPressed);
    }
    final style = small
        ? const NothingStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 14),
            ),
            iconSize: WidgetStatePropertyAll(18),
          )
        : null;
    // Only a phone's button is as wide as its page.
    final whole = wide && context.isPhone;
    final button = switch (act) {
      StudioAct.main => NothingButton.primary(
        icon: icon,
        expand: whole,
        style: style,
        onPressed: onPressed,
        child: Text(label),
      ),
      StudioAct.quiet => NothingButton.text(
        icon: icon,
        style: style,
        onPressed: onPressed,
        child: Text(label),
      ),
      _ => NothingButton(
        icon: icon,
        expand: whole,
        style: style,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: Text(label),
      ),
    };
    return wide && !whole
        ? Align(
            alignment: AlignmentDirectional.centerEnd,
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
  }) {
    final button = _Tool(
      _icons[sign]!,
      label: label,
      hint: hint,
      onPressed: onPressed,
      plain: small || sign == StudioSign.back,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => NothingBadge(
        label: context.words.number(count),
        semanticLabel: label,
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
      builder: (context, states, _) => RawTapTargetPadding(
        child: NothingSurface(
          face: NothingFace(
            fill: context.colors.ink.withValues(alpha: 0),
            radius: context.look.corners.control,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          child: child,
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
  }) => NothingSelect<int>.pill(
    semanticLabel: label,
    // A word of its row, as large as the name before it.
    style: NothingStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, _height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(start: 12),
      ),
      backgroundColor: WidgetStatePropertyAll(
        context.colors.ink.withValues(alpha: 0),
      ),
      foregroundColor: WidgetStatePropertyAll(context.colors.inkMuted),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: context.look.textTheme.body.fontSize),
      ),
    ),
    value: options.indexWhere((option) => option.$1 == value),
    items: [
      for (final (i, (_, name)) in options.indexed)
        NothingSelectItem(value: i, label: name),
    ],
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
    final segments = [
      for (final (value, name) in options)
        NothingSegment(value: value, label: name),
    ];
    return clears
        ? NothingToggleGroup<T>(
            semanticLabel: label,
            // As large as the words before it.
            style: NothingStyle(
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: context.look.textTheme.reading.fontSize),
              ),
            ),
            options: segments,
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          )
        : NothingSegmentedButton<T>(
            semanticLabel: label,
            expand: wide,
            segments: segments,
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
  }) => NothingListTile.toggle(
    title: Text(label),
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
  }) => NothingSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
    stepButtons: false,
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
  }) => NothingChip(
    label: Text(label),
    selected: on ?? false,
    onSelected: on == null ? null : (_) => onPressed?.call(),
    onPressed: on == null ? onPressed : null,
    onDeleted: remove?.$2,
    deleteLabel: remove?.$1,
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
    return NothingTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      suffixText: unit,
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
      return NothingRadioGroup<T>(
        labelText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? NothingCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : NothingSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                NothingSelectItem(value: value, label: name),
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
        ? NothingCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : NothingTagInput<T>(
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
  }) => NothingDatePicker(
    labelText: label,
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
  }) => NothingDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => NothingDateRange(start: value.start, end: end),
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
  }) => NothingTimeField(
    labelText: label,
    value: NothingTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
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
  }) => NothingField(labelText: label, mergeSemantics: !parts, child: child);

  // Half of Today doesn't hold them.
  @override
  bool namesInColumns(BuildContext context) =>
      super.namesInColumns(context) &&
      context.findAncestorWidgetOfExactType<NeedsYou>() == null;

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => NothingSearchField(
    hintText: hint,
    style: const NothingStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, _height)),
    ),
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
  }) => NothingPopover(
    semanticLabel: label,
    // Its button stands at the end of the page.
    align: RawPopoverAlign.end,
    width: 460,
    builder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => builder(context),
  );

  // A talk.

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field, beside: beside);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) {
    final side = _Page.sideOf(context);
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
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 12, bottom: 20),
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
  }) => NothingFollowEnd(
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
  }) => NothingSurface(
    face: NothingFace(
      fill: context.colors.card,
      line: context.colors.ink,
      radius: math.min(28, context.look.corners.control),
    ),
    child: Padding(
      padding: const EdgeInsets.all(7),
      child: Row(
        spacing: 12,
        children: [
          signButton(context, StudioSign.close, context.words.cancel, onCancel),
          Expanded(child: NothingSoundBars.recording(level)),
          Text(
            length,
            style: NothingTextTheme.sized(context.look.textTheme.clock, 15),
          ),
          NothingIconButton.primary(
            icon: const NothingIcon(NothingIcons.arrowUp),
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
    return NothingCard(
      style: const NothingStyle(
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
            child: NothingSoundBars(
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
  }) => NothingChatBubble(
    side: own ? NothingChatSide.outgoing : NothingChatSide.incoming,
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
  }) => NothingArrivingText.rich(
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
      NothingCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: NothingStyle.from(textStyle: text(context).reading),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => NothingMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _shadeOf(context, share.who, i),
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
          NothingCard(
            style: NothingStyle(
              borderRadius: WidgetStatePropertyAll(
                BorderRadius.circular(context.look.corners.dialog),
              ),
            ),
            child: NothingStat(
              label: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              change: figure.change == 0
                  ? null
                  : w.duration(figure.change.abs()),
              trend: figure.change == 0
                  ? null
                  : figure.change > 0
                  ? NothingStatTrend.up
                  : NothingStatTrend.down,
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
    return NothingTable(
      semanticLabel: label,
      columns: [
        NothingTableColumn(label: Text(w.name), flex: 2),
        for (final project in projects)
          NothingTableColumn(
            label: Text(c.projectName(project)),
            numeric: true,
          ),
        NothingTableColumn(label: Text(w.total), numeric: true),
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
  }) => _DayDots(
    label: label,
    names: names,
    said: names,
    minutes: minutes,
    today: today,
  );

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => _Steps(names: names, now: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      NothingThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => NothingSlideToConfirm(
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
  }) => NothingFileUpload(
    labelText: label,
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
    builder: (context, box) => NothingBoard<Task>(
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
  Widget lifted(BuildContext context, Widget child) => NothingSurface(
    face: NothingFace(
      fill: context.colors.card,
      radius: context.look.corners.group,
      lift: 10,
    ),
    child: Padding(padding: const EdgeInsets.all(14), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.colors;
    return NothingSurface(
      face: NothingFace(
        fill: over ? c.main : c.disc.withValues(alpha: shut ? .4 : 1),
        radius: context.look.corners.control,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: StintTitle(
            label,
            alignment: Alignment.center,
            style: context.look.textTheme.label.copyWith(
              color: over
                  ? c.onMain
                  : shut
                  ? c.inkOff
                  : c.ink,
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
  }) => NothingSwipeActions(
    key: key,
    endActions: [
      NothingSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => NothingSwap<T>(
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
      NothingAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showNothingToast(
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
      menu: (context, builder) => NothingMenu(
        // As what opens it does, at the end of a row or a page.
        align: menuAlign(anchor),
        semanticLabel: label,
        entries: [
          for (final choice in choices)
            NothingMenuEntry(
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
  }) => showNothingDialog<T>(
    context: context,
    builder: (dialog) => NothingDialog(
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
  ) => showNothingImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showNothingDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
