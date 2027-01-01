part of '../stint_studio.dart';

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
  StudioSign.sheet: LucideIcons.sheet,
  StudioSign.today: LucideIcons.audioLines,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messagesSquare,
  StudioSign.settings: LucideIcons.slidersHorizontal,
  StudioSign.open: LucideIcons.arrowUpRight,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Studio's parts: lists lie on glass, what one works on is a
/// panel on the desk's metal, and a lamp is lit where something waits for Maya.
class _DeskKit extends StudioKit {
  const _DeskKit();

  /// A key beside words: as high as every other, with less beside its own.
  static const small = StudioStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
  );

  /// The bezels of two keys stand outside their boxes, so they keep more
  /// between them.
  @override
  double along(double gap) => gap == 10 ? 12 : gap;

  @override
  double get columnGap => 12;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.studioTheme, c = t.colors, type = t.textTheme;
    final glass = StudioGroundScope.of(context) == StudioGround.glass;
    final ink = glass ? c.onDisplay : c.legend;
    final muted = glass ? c.onDisplayMuted : c.legendMuted;
    return StudioText(
      title: type.headline.copyWith(
        color: ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      name: type.title.copyWith(color: ink),
      row: type.label.copyWith(color: ink),
      body: type.body.copyWith(color: ink),
      reading: type.body.copyWith(color: ink),
      quiet: type.secondary.copyWith(color: muted),
      small: _small(t).copyWith(color: muted),
      heading: type.label.copyWith(color: ink, fontWeight: FontWeight.w600),
      faint: muted,
      good: c.litLegend,
      goodGround: c.indicator.withValues(alpha: .18),
      bad: c.dangerLegend,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) {
    final t = context.studioTheme;
    return SizedBox.square(
      // As wide as the face over it: the words after both begin on one line.
      dimension: 36,
      child: StudioSurface(
        decoration: who == null
            ? t.colors.displayDecoration.copyWith(radius: t.radiusKey)
            : t.colors.readoutDecoration.copyWith(radius: t.radiusKey),
        child: Icon(
          _signs[sign],
          size: 20,
          color: who == null ? t.colors.onDisplay : t.colors.readoutLit,
        ),
      ),
    );
  }

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  double get faceOverMarks => _markWidth;

  @override
  double get faceInset => 4;

  @override
  double get signInset => _SignAct.over;

  /// What stands on the metal itself begins with the heads there.
  @override
  double get bare => 0;

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, small: small);

  @override
  Color? nameColor(BuildContext context, String who) =>
      agentOf(who) == null ? null : context.studioTheme.colors.litLegend;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _lightOf(context, who),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: context.studioTheme.colors.readoutLit,
          width: .5,
        ),
      ),
    ),
  );

  /// Work that goes on has a level.
  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      state == RawWorkState.working
      ? _Bars(who: 'quill', size: size ?? 20, label: label)
      : StudioWorkMark(
          state: state,
          size: size ?? 20,
          semanticLabel: label ?? '',
        );

  @override
  Widget badge(int count, String label) => Builder(
    builder: (context) => Semantics(
      label: label,
      excludeSemantics: true,
      child: StudioTag(
        Text(context.words.number(count)),
        tone: StudioTagTone.lit,
      ),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => StudioCounter(
    value: value,
    format: (value) => context.words.number(value.toInt()),
    // The size of what else is said at the end of a head.
    textStyle: _small(context.studioTheme).copyWith(
      color: context.studioTheme.colors.litLegend,
      fontWeight: FontWeight.w600,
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
  }) => Builder(
    builder: (context) => _Page(
      title: title,
      facts: context.isPhone ? facts.lastOrNull : facts.join(context.words.dot),
      back: back,
      acts: [?act],
      views: views.names.length < 2 ? null : this.views(context, views),
      scroll: scroll,
      body: body,
    ),
  );

  /// Beside a talk, what it is about scrolls by itself.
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
              const SizedBox(width: 20),
              // Round what it holds is room for a shadow; it ends where the page
              // does.
              toEdge(
                context,
                4,
                SizedBox(
                  width: 376,
                  child: PagePart(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 32),
                      child: side,
                    ),
                  ),
                ),
              ),
            ],
          ),
  );

  @override
  bool get chatsHaveSide => true;

  @override
  Route<void> route(WidgetBuilder builder) =>
      StudioPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _ViewTabs(
        label: views.label,
        names: views.names,
        open: views.open,
        onChanged: views.onChanged,
        badges: views.badges,
        counts: views.counts,
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => StudioPanel(
    padding: EdgeInsets.zero,
    child: StintRoom(
      padding: EdgeInsets.symmetric(
        horizontal: _inset,
        vertical: kind == StudioCard.picked ? 8 : _inset,
      ),
      child: child,
    ),
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      StudioSectionHeader(
        Text(title),
        trailing: _aside(context.studioTheme, trailing),
      ),
      if (_OnMetal.of(context)) child else _Glass(vertical: 12, child: child),
    ],
  );

  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) => StudioSectionHeader(
    Text(title),
    trailing: act == null ? null : toEdge(context, signInset, act),
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (title != null)
        StudioSectionHeader(
          Text(title),
          trailing: _aside(
            context.studioTheme,
            aside == null ? null : Text(aside),
          ),
        ),
      _Glass(child: _Glass.rows(context, rows)),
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
    final text = this.text(context);
    return _Track(
      key: key,
      // Part of the row to a screen reader, as its words are.
      leading: onHold == null || leading == null
          ? leading
          : Semantics(onLongPress: onHold, child: leading),
      words: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 1,
        children: [
          Text(
            title,
            maxLines: titleLines,
            overflow: TextOverflow.ellipsis,
            style: text.row,
          ),
          if (facts != null)
            Text(
              facts,
              maxLines: factLines ?? 3,
              overflow: TextOverflow.ellipsis,
              style: text.quiet,
            ),
        ],
      ),
      trailing: trailing,
      act: act,
      selected: selected,
      opensHere: opensHere,
      onPressed: onPressed,
    );
  }

  @override
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget rowMenu(
    BuildContext context,
    String label, {
    required Future<void> Function(BuildContext anchor) open,
  }) => StintRowMenu(
    open: open,
    builder: (context, isOpen, open) => StintRowDots(
      open: isOpen,
      dots: sign(StudioSign.more, size: 18, color: text(context).row.color),
      child: signButton(context, StudioSign.more, label, open, small: true),
    ),
  );

  /// A question is a panel of its own; the lit edge says it waits for Maya.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 12),
    child: _Cue(child: child),
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => StudioDisplay(
    padding: padding,
    child: SizedBox(width: double.infinity, child: child),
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
  ) => StintRow(
    reach: _foldReach,
    row: StudioAccordion<int>(
      children: [
        for (final (i, fold) in folds.indexed)
          StudioDisclosure(
            value: i,
            title: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(fold.title, style: text(context).row),
                  Text(fold.facts, style: text(context).quiet),
                ],
              ),
            ),
            child: fold.child,
          ),
      ],
    ),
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
    child: StudioStatusView(
      title: Text(title),
      message: stintText(body),
      icon: sign == null ? null : this.sign(sign),
      actionLabel: stintText(act),
      onAction: onAct,
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    child: const _Glass(
      vertical: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          StudioSkeleton(),
          StudioSkeleton(),
          StudioSkeleton(),
          StudioSkeleton(),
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
  }) => StudioErrorState(
    title: Text(title),
    message: Text(help),
    retryLabel: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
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
  }) {
    final style = small ? _DeskKit.small : null;
    final words = Text(label);
    final key = switch (act) {
      StudioAct.main => StudioButton.lit(
        words,
        icon: sign,
        style: style,
        onPressed: onPressed,
      ),
      // Its words stand on the line of what is over them.
      StudioAct.quiet => StudioButton.text(
        words,
        icon: sign,
        style: StudioStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          // In a line of words it has their size.
          textStyle: small
              ? const WidgetStatePropertyAll(
                  TextStyle(fontSize: 14, height: 20 / 14),
                )
              : null,
        ),
        onPressed: onPressed,
      ),
      _ => StudioButton(
        words,
        icon: sign,
        style: style,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
      ),
    };
    return wide ? SizedBox(width: double.infinity, child: key) : key;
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
    final name = badge == null
        ? label
        : [label, badge.$2].join(context.words.listSeparator);
    if (small) {
      return _SignAct(icon: _signs[sign]!, label: name, act: onPressed);
    }
    final key = StudioIconButton(
      icon: Icon(_signs[sign]),
      tooltip: name,
      onPressed: onPressed,
    );
    return badge == null || badge.$1 == 0
        ? key
        : StudioBadge(count: badge.$1, semanticLabel: '', child: key);
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => Row(
    spacing: StudioSpacing.medium,
    children: [
      Expanded(child: StudioButton(Text(other.$1), onPressed: other.$2)),
      Expanded(child: StudioButton.lit(Text(main.$1), onPressed: main.$2)),
    ],
  );

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) {
    final t = context.studioTheme, text = this.text(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      expanded: open,
      builder: (context, states, _) => AnimatedStudioSurface(
        states: states,
        decoration: _slot(t, states, radius: t.radiusSmall),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Text(label, style: text.quiet),
              AnimatedRotation(
                turns: open
                    ? .25
                    : Directionality.of(context) == TextDirection.rtl
                    ? .5
                    : 0,
                duration: rawReduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                child: Icon(
                  LucideIcons.chevronRight,
                  size: 14,
                  color: text.quiet.color,
                ),
              ),
            ],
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
  }) {
    final t = context.studioTheme;
    return StudioTooltip(
      message: label,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => AnimatedStudioSurface(
          states: states,
          decoration: _slot(t, states, radius: 20),
          child: Padding(padding: const EdgeInsets.all(4), child: child),
        ),
      ),
    );
  }

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) => _Pick<T>(
    label: label,
    value: value,
    options: options,
    onChanged: onChanged,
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
    if (clears || value == null) {
      final names = {for (final (value, name) in options) value: name};
      return StudioToggleBank<T>(
        semanticLabel: label,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        selected: {?value},
        multiSelectionEnabled: false,
        emptySelectionAllowed: clears,
        onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
      );
    }
    return StudioSegmentedButton<T>(
      semanticLabel: label,
      expand: wide,
      segments: [
        for (final (value, name) in options)
          StudioSegment(value: value, label: Text(name)),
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
  }) => StintRow(
    reach: const EdgeInsets.symmetric(horizontal: _Track.reach),
    row: StudioListTile.toggle(
      style: const StudioStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: _Track.reach, vertical: 8),
        ),
      ),
      title: Text(label, style: text(context).row),
      subtitle: note == null ? null : Text(note, style: text(context).quiet),
      value: value,
      onChanged: onChanged,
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
  }) => StudioFader(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    divisions: (max - min).round(),
    semanticFormatter: say,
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
      ? StudioChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: StudioChip(label: Text(label), onDeleted: remove.$2),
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
      : StudioTextField(
          controller: controller,
          labelText: label,
          hintText: hint,
          errorText: error,
          suffix: unit == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Text(unit, style: text(context).quiet),
                ),
          keyboardType: unit == null ? null : TextInputType.number,
          minLines: lines > 1
              ? lines
              : wraps
              ? 1
              : null,
          maxLines: lines > 1
              ? most ?? math.max(lines, 8)
              : wraps
              ? 4
              : 1,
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
    final names = {for (final (value, name) in options) value: name};
    if (open) {
      return labelled(
        context,
        label,
        parts: true,
        StudioRadioGroup<T>(
          semanticLabel: label,
          options: [...names.keys],
          value: value,
          labelOf: (value) => names[value]!,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? StudioCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: value,
            onSelected: onChanged,
          )
        : StudioSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                StudioSelectItem(value: value, label: name),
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
        ? StudioCheckboxGroup<T>(
            labelText: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : StudioTagInput<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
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
  }) => StudioDatePicker(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    clearable: false,
    onChanged: (date) => onChanged(date ?? value),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => StudioDateRangePicker(
    labelText: label,
    value: StudioDateRange(start: value.start, end: value.end ?? value.start),
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    clearable: false,
    onChanged: (range) {
      if (range != null) onChanged(RawDateRange(range.start, range.end));
    },
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => _ClockLine(label: label, minute: minute, onChanged: onChanged);

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => Semantics(
    container: true,
    explicitChildNodes: parts,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: StudioSpacing.small,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: context.studioTheme.textTheme.secondary.copyWith(
              color: context.studioTheme.colors.legend,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        child,
      ],
    ),
  );

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => StudioSearchField(
    semanticLabel: label,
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
  }) => StudioPopover(
    semanticLabel: label,
    width: 460,
    // Its key stands at the end of the page.
    alignEnd: true,
    builder: (context, toggle, open) =>
        // Beside an open task the list has little room: the search needs it more.
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? signButton(context, sign, button, toggle)
        : this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context, close) => builder(context),
  );

  // A talk.

  /// The page sets its column itself: what runs over the whole of it stays so.
  @override
  bool get talkBarRunsOn => true;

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
      const EdgeInsets.fromLTRB(_TalkFrame.reach, 8, _TalkFrame.reach, 20);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        _TalkFrame.reach,
        8,
        _TalkFrame.reach,
        20,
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
  }) => StudioFollowEnd(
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
    final field = _Composer(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    return triggers.isEmpty
        ? field
        : StudioMentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => Row(
    spacing: StudioSpacing.small,
    children: [
      signButton(context, StudioSign.close, context.words.cancel, onCancel),
      Expanded(
        child: StudioDisplay(
          readout: true,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            spacing: StudioSpacing.medium,
            children: [
              StudioLamp(
                on: true,
                color: context.studioTheme.colors.danger,
                size: 9,
              ),
              Expanded(child: StudioSoundBars.recording(level)),
              StudioReadout(length),
            ],
          ),
        ),
      ),
      StudioIconButton(
        icon: const Icon(LucideIcons.arrowUp),
        tooltip: context.words.send,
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
      spacing: StudioSpacing.small,
      children: [
        StudioTransportKey(
          icon: Icon(playing ? LucideIcons.pause : LucideIcons.play),
          tooltip: playing ? w.pause : w.play,
          size: 44,
          lit: playing,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: StudioSoundBars(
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
  }) => StudioMessageBubble(
    text: text,
    outgoing: own,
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
  }) =>
      StudioArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      StudioCodeBlock.lines(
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
  }) => StudioMeter.parts(
    [
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: share.who == null
              ? _projectLight(context, share.project)
              : _lightOf(context, share.who!),
        ),
    ],
    label: const SizedBox.shrink(),
    semanticLabel: label,
    total: left == null
        ? null
        : shares.fold<double>(
            left.$1.toDouble(),
            (sum, share) => sum + share.minutes,
          ),
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
    thickness: 18,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) =>
      LayoutBuilder(
        builder: (context, box) {
          final w = context.words;
          final across =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
              150 * figures.length;
          Widget one(StudioFigure figure) => StudioStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            valueParts: figure.minutes == null
                ? null
                : w.durationParts(figure.minutes!),
            delta: figure.change == 0 ? null : w.duration(figure.change.abs()),
            deltaUp: figure.change > 0,
            detail: figure.change == 0 ? figure.note : figure.beside,
          );
          return across
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: StudioSpacing.medium,
                    children: [
                      for (final figure in figures)
                        Expanded(child: one(figure)),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: StudioSpacing.medium,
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
  }) => _HoursTable(label: label, projects: projects, rows: rows);

  @override
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  }) => _DayMeters(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => StudioStepProgress(
    steps: [for (final name in names) Text(name)],
    currentStep: now,
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      StudioThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => StudioSlideToConfirm(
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
  }) => StudioFileDrop(
    labelText: label,
    hintText: takesDrops ? context.words.dropFiles : hint,
    chooseLabel: context.words.addFiles,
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
  }) => _Folders(files, chosen: chosen, onChosen: onChosen);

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
    builder: (context, box) => StudioBoard<Task>(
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
  Widget lifted(BuildContext context, Widget child) {
    final t = context.studioTheme;
    return StudioSurface(
      decoration: t.colors.keyDecoration.copyWith(radius: t.radiusKey),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.studioTheme, c = t.colors;
    return AnimatedStudioSurface(
      decoration: shut
          ? c.recessDecoration.copyWith(radius: t.radiusKey)
          : _keyFace(t, const {}, lit: over),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              softWrap: false,
              style: t.textTheme.label.copyWith(
                color: over
                    ? c.litLegend
                    : shut
                    ? c.legendMuted
                    : c.onKey,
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
  }) => StintRow(
    key: key,
    reach: const EdgeInsets.symmetric(horizontal: _Track.reach),
    row: StudioSwipeRow(
      endActions: [
        StudioSwipeAction(
          label: Text(label),
          icon: sign(StudioSign.delete),
          isDestructiveAction: true,
          onPressed: onDelete,
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _Track.reach),
        child: child,
      ),
    ),
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => StudioSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => StudioAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showStudioToast(context, text, actionLabel: act?.$1, onAction: act?.$2);

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    T? chosen;
    final atEnd = standsAtEnd(anchor);
    final isChoice = choices.any((choice) => choice.chosen);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => StudioMenu(
        alignEnd: atEnd,
        semanticLabel: label,
        items: [
          for (final choice in choices)
            StudioMenuItem(
              label: Text(choice.label),
              // The words say it.
              icon: choice.leading == null
                  ? null
                  : ExcludeSemantics(child: choice.leading),
              checked: isChoice ? choice.chosen : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        builder: (context, toggle, open) => builder(
          context,
          RawOverlayAnchor(
            controller: MenuController(),
            isOpen: open,
            open: toggle,
            close: toggle,
            toggle: toggle,
          ),
        ),
      ),
    );
    return chosen;
  }

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) {
    Widget parts(BuildContext context) => SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: builder(context),
      ),
    );
    return context.isPhone
        ? showStudioBottomSheet<T>(
            context: context,
            title: title,
            builder: parts,
          )
        : showStudioDialog<T>(
            context: context,
            builder: (context) => StudioDialog(
              title: Text(title),
              // As far under the title as one field under another.
              content: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Builder(builder: parts),
              ),
            ),
          );
  }

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showStudioDialog<T>(
    context: context,
    isAlert: true,
    builder: (context) => StudioDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers)
          button(context, label, () => Navigator.pop(context, value), act: act),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showStudioImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showStudioDialog<void>(
    context: context,
    builder: (_) => _Viewer(
      c: context.crew.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  );
}

/// A question that waits for Maya: a panel with its edge lit.
class _Cue extends StatelessWidget {
  const _Cue({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return Stack(
      children: [
        StudioPanel(
          padding: EdgeInsets.zero,
          child: StintRoom(
            padding: const EdgeInsetsDirectional.fromSTEB(
              20,
              _inset,
              _inset,
              _inset,
            ),
            child: child,
          ),
        ),
        // On the metal, past the wooden cheeks of a style that has them.
        PositionedDirectional(
          start: 6 + (t.panel.cheeks == null ? 0 : t.panel.cheekWidth),
          top: 16,
          bottom: 16,
          width: 4,
          child: DecoratedBox(
            decoration: RawBoxDecoration(
              color: t.colors.indicator,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: t.colors.indicator.withValues(alpha: .55),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A time of day at the end of its line, on a key that opens Studio's clock.
class _ClockLine extends StatelessWidget {
  const _ClockLine({
    required this.label,
    required this.minute,
    required this.onChanged,
  });

  final String label;
  final int minute;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final time = context.words.clock(minute);
    return Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Text(label, style: context.kit.text(context).row),
          ),
        ),
        StudioPopover(
          semanticLabel: label,
          width: 280,
          alignEnd: true,
          // Two lines of a form touch: the bezels of their keys don't, and
          // all times are as wide.
          builder: (context, toggle, open) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: StudioButton(
              Text(
                time,
                semanticsLabel: '$label: $time',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              style: _DeskKit.small,
              onPressed: toggle,
            ),
          ),
          content: (context, close) => StudioTimePicker(
            semanticLabel: label,
            value: StudioTime(hour: minute ~/ 60, minute: minute % 60),
            onChanged: (time) => onChanged(time.hour * 60 + time.minute),
          ),
        ),
      ],
    );
  }
}

// What unfolds stands 8 in from its own sides; its words are to stand on the edges
// of what holds it.
const _foldReach = EdgeInsets.symmetric(horizontal: StudioSpacing.small);

/// What a line that unfolds says: its name, and its facts at the end.
class _FoldHead extends StatelessWidget {
  const _FoldHead(this.title, this.facts);

  final String title, facts;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(title, style: text.row),
          Text(facts, style: text.small),
        ],
      ),
    );
  }
}

/// The views of a page or a place, over the whole width of a phone.
class _ViewTabs extends StatelessWidget {
  const _ViewTabs({
    super.key,
    required this.label,
    required this.names,
    required this.open,
    required this.onChanged,
    this.counts,
    this.badges = const {},
  });

  final String label;
  final List<String> names;
  final int open;
  final ValueChanged<int> onChanged;
  final List<String>? counts;
  final Map<int, (int, String)> badges;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final phone = context.isPhone;
    String heard(int i) =>
        [names[i], ?counts?[i], ?badges[i]?.$2].join(w.listSeparator);
    String? beside(int i) => switch (badges[i]) {
      (final count, _) => w.number(count),
      null => phone && names.length > 3 ? null : counts?[i],
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: StudioSegmentedButton<int>(
        semanticLabel: label,
        expand: phone,
        segments: [
          for (final (i, name) in names.indexed)
            StudioSegment(
              value: i,
              label: Text(
                [name, ?beside(i)].join(' '),
                semanticsLabel: heard(i),
              ),
              semanticLabel: heard(i),
            ),
        ],
        value: open,
        onChanged: onChanged,
      ),
    );
  }
}

/// The field of a talk, and beside it the key that sends what it holds, or
/// records what one says instead.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final words = controller.text.trim();
    if (words.isEmpty) return;
    controller.clear();
    onSend(words);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return FieldAndButton(
      spacing: StudioSpacing.small,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: StudioTextField(
          controller: controller,
          focusNode: focusNode,
          hintText: hint,
          semanticLabel: hint,
          minLines: 1,
          maxLines: 6,
        ),
      ),
      button: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? StudioIconButton(
                  icon: const Icon(LucideIcons.mic),
                  tooltip: w.speak,
                  onPressed: onVoice,
                )
              : StudioIconButton(
                  icon: const Icon(LucideIcons.arrowUp),
                  tooltip: w.send,
                  onPressed: empty ? null : _send,
                );
        },
      ),
    );
  }
}

/// A talk over its field. What runs to the talk's sides reaches a little past
/// the page's lines, so that nothing at its edges is cut.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  static const reach = 12.0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -reach,
              right: -reach,
              top: 0,
              bottom: 0,
              child: talk,
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.only(
          top: 8,
          bottom: 16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: field,
      ),
    ],
  );
}
