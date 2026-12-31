part of '../stint_lacquer.dart';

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
  StudioSign.today: LucideIcons.sun,
  StudioSign.tasks: LucideIcons.clipboardList,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.timer,
  StudioSign.chats: LucideIcons.messagesSquare,
  StudioSign.settings: LucideIcons.slidersHorizontal,
  StudioSign.open: LucideIcons.arrowUpRight,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Art Deco's parts. What is a thing of the house has a frame, the
/// clock, a letter, the programme, a door; lists stand on the page itself between
/// hairlines.
class _DeskKit extends StudioKit {
  const _DeskKit();

  /// A key beside words: as high as every other, with less beside its own.
  static const small = LacquerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
  );

  @override
  double get columnGap => 12;

  @override
  double get bare => 0;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.lacquerTheme, c = t.colors, type = t.textTheme;
    return StudioText(
      title: type.title.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      name: type.heading,
      row: _name(t),
      body: type.body,
      reading: type.body,
      quiet: type.secondary,
      small: _small(t),
      heading: type.heading,
      faint: c.textMuted,
      good: c.success,
      goodGround: c.success.withValues(alpha: .18),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) {
    final t = context.lacquerTheme;
    return SizedBox.square(
      dimension: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.colors.sunk,
          border: Border.all(color: t.colors.metal),
        ),
        child: Icon(_signs[sign], size: 20, color: t.colors.accent),
      ),
    );
  }

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  double underMark(BuildContext context) => _mark + _gap;

  @override
  double get faceOverMarks => _markWidth;

  @override
  double get faceInset => 4;

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, small: small);

  @override
  Color? nameColor(BuildContext context, String who) =>
      agentOf(who) == null ? null : context.lacquerTheme.colors.accent;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: LacquerLozenge(size: 10, color: _inkOf(context, who)),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      LacquerWorkMark(
        state: state,
        size: size ?? 20,
        semanticLabel: label ?? '',
      );

  @override
  Widget badge(int count, String label) => Builder(
    builder: (context) =>
        Semantics(label: label, excludeSemantics: true, child: _Letter(count)),
  );

  @override
  Widget count(BuildContext context, int value) => LacquerCounter(
    value: value,
    format: (value) => context.words.number(value.toInt()),
    // The size of what else is said at the end of a head.
    textStyle: _small(context.lacquerTheme),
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
      LacquerPageRoute<void>(builder: builder);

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
  }) => LacquerCard(
    ornament: LacquerCardOrnament.single,
    padding: EdgeInsets.zero,
    child: StintRoom(
      padding: EdgeInsets.symmetric(
        horizontal: _inset,
        vertical: kind == StudioCard.picked ? 8 : 20,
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
      LacquerSectionHeader(
        Text(title),
        trailing: _aside(context.lacquerTheme, trailing),
      ),
      child,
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
    mainAxisSize: MainAxisSize.min,
    children: [
      if (title != null)
        LacquerSectionHeader(
          Text(title),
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
  }) {
    final text = this.text(context);
    return _Line(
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
  Widget line(BuildContext context) => const _Seam();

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

  /// The sign after it ends on the card's edge.
  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) {
    final head = super.factsHead(context, title, act: act, next: next);
    return act == null
        ? head
        : StintRow(
            reach: const EdgeInsetsDirectional.only(end: _SignAct.over),
            row: head,
          );
  }

  /// A question is a letter on the counter.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 14),
    child: LacquerCard(
      ornament: LacquerCardOrnament.single,
      // The sign at the end of the question ends on the edge.
      padding: const EdgeInsetsDirectional.fromSTEB(
        _inset,
        20,
        _inset - _SignAct.over,
        20,
      ),
      child: child,
    ),
  );

  /// It is sealed by who wrote it; what one can answer stands under it.
  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) {
    final t = context.lacquerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            _Face(who, size: _mark),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(question, style: t.textTheme.heading),
                  Text(
                    facts.join(context.words.dot),
                    style: t.textTheme.secondary,
                  ),
                ],
              ),
            ),
            open,
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: _SignAct.over),
          child: body,
        ),
      ],
    );
  }

  // As the signs in what it asks about: the words of both begin on one line.
  static const _mark = 40.0, _gap = 10.0;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final c = context.lacquerTheme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.sunk,
        border: Border.all(color: c.lineStrong),
      ),
      child: Padding(
        padding: padding,
        child: SizedBox(width: double.infinity, child: child),
      ),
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
  ) => LacquerAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        LacquerDisclosure(
          value: i,
          // Its words stand on the line of what is over it.
          style: const LacquerStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: LacquerSpacing.small),
            ),
          ),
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
  }) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: LacquerStatusView(
        status: LacquerStatus.empty,
        title: Text(title),
        message: stintText(body),
        actions: [
          if (act != null)
            button(
              context,
              act,
              onAct,
              act: StudioAct.main,
              sign: sign == null ? null : this.sign(sign),
            ),
        ],
      ),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LacquerSkeleton(height: 20),
        LacquerSkeleton(height: 20),
        LacquerSkeleton(height: 20),
        LacquerSkeleton(height: 20),
      ],
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => Center(
    child: LacquerStatusView(
      status: LacquerStatus.error,
      title: Text(title),
      message: Text(help),
      actions: [
        LacquerButton.primary(
          onPressed: onRetry,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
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
    final style = small ? _DeskKit.small : null;
    final words = Text(label);
    final key = switch (act) {
      StudioAct.main => LacquerButton.primary(
        icon: sign,
        style: style,
        onPressed: onPressed,
        child: words,
      ),
      // Its words stand on the line of what is over them.
      StudioAct.quiet => LacquerButton.text(
        icon: sign,
        style: const LacquerStyle(
          minimumSize: WidgetStatePropertyAll(Size.zero),
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        onPressed: onPressed,
        child: words,
      ),
      _ => LacquerButton(
        icon: sign,
        style: style,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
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
    final name = badge == null || badge.$1 == 0
        ? label
        : [label, badge.$2].join(context.words.listSeparator);
    if (small) {
      return _SignAct(icon: _signs[sign]!, label: name, act: onPressed);
    }
    final key = LacquerTooltip(
      message: label,
      child: switch (sign) {
        // Beside a field: with a face, which ends on the page's edge.
        StudioSign.filters => LacquerButton(
          style: _SendKey.square(context),
          onPressed: onPressed,
          semanticLabel: name,
          child: Icon(_signs[sign], size: 20),
        ),
        _ => LacquerIconButton(
          icon: Icon(_signs[sign]),
          semanticLabel: name,
          onPressed: onPressed,
        ),
      },
    );
    return badge == null || badge.$1 == 0
        ? key
        : Stack(
            clipBehavior: Clip.none,
            children: [
              key,
              PositionedDirectional(
                top: -5,
                end: -5,
                child: ExcludeSemantics(child: _Letter(badge.$1)),
              ),
            ],
          );
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => Row(
    spacing: LacquerSpacing.medium,
    children: [
      Expanded(
        child: LacquerButton(onPressed: other.$2, child: Text(other.$1)),
      ),
      Expanded(
        child: LacquerButton.primary(onPressed: main.$2, child: Text(main.$1)),
      ),
    ],
  );

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) {
    final text = this.text(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      expanded: open,
      builder: (context, states, _) => _RowFace(
        states,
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
    return LacquerTooltip(
      message: label,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => _RowFace(
          states,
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
  }) => clears || value == null
      ? LacquerToggleGroup<T>(
          // As large as the name before it.
          style: LacquerStyle(
            textStyle: WidgetStatePropertyAll(
              TextStyle(fontSize: context.lacquerTheme.textTheme.body.fontSize),
            ),
          ),
          semanticLabel: label,
          multiSelectionEnabled: false,
          toggles: [
            for (final (value, name) in options)
              LacquerToggle(value: value, label: Text(name)),
          ],
          selected: {?value},
          emptySelectionAllowed: clears,
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
        )
      : LacquerSegmentedButton<T>(
          style: _segments(context),
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (value, name) in options)
              LacquerSegment(value: value, label: Text(name)),
          ],
          value: value,
          onChanged: onChanged,
        );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => StintRow(
    reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
    row: RawButton(
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: [label, ?note].join(context.words.listSeparator),
      excludeSemantics: true,
      onPressed: () => onChanged(!value),
      builder: (context, states, _) => _RowFace(
        states,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _Line.reach,
            vertical: 8,
          ),
          child: Row(
            spacing: LacquerSpacing.medium,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text(context).row),
                    if (note != null) Text(note, style: text(context).quiet),
                  ],
                ),
              ),
              ExcludeFocus(
                child: IgnorePointer(
                  child: LacquerSwitch(value: value, onChanged: onChanged),
                ),
              ),
            ],
          ),
        ),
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
  }) => LacquerSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    divisions: (max - min).round(),
    valueText: say,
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
      ? LacquerChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : _Filter(label, remove: remove.$1, onRemove: remove.$2);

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
      : LacquerTextField(
          controller: controller,
          labelText: label,
          hintText: hint,
          errorText: error,
          trailing: unit == null
              ? null
              : Text(unit, style: text(context).quiet),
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
        LacquerRadioGroup<T>(
          semanticLabel: label,
          options: [...names.keys],
          groupValue: value,
          labelOf: (value) => names[value]!,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? LacquerCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : LacquerSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                LacquerSelectItem(value: value, label: Text(name)),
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
        ? labelled(
            context,
            label,
            parts: true,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry(key: option, value: name) in names.entries)
                  _Tick(
                    name,
                    on: values.contains(option),
                    onChanged: (on) => onChanged([
                      for (final other in names.keys)
                        if (other == option ? on : values.contains(other))
                          other,
                    ]),
                  ),
              ],
            ),
          )
        : LacquerTagInput<T>(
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
  }) => LacquerDatePicker(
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
  }) => LacquerDateRangePicker(
    labelText: label,
    value: LacquerDateRange(start: value.start, end: value.end ?? value.start),
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    onChanged: (range) => onChanged(RawDateRange(range.start, range.end)),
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
      children: [
        ExcludeSemantics(child: LacquerFieldLabel(Text(label))),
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
  }) => LayoutBuilder(
    builder: (context, box) => LacquerSearchField(
      semanticLabel: label,
      // Beside an open task there is no room for it.
      hintText: box.maxWidth < 140 ? '' : hint,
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
  }) => LacquerPopover(
    semanticLabel: label,
    width: 460,
    // Its key stands at the end of the page.
    alignEnd: true,
    builder: (context, toggle, open) =>
        this.button(context, button, toggle, sign: this.sign(sign)),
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
  }) => LacquerFollowEnd(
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
        : LacquerMentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) {
    final t = context.lacquerTheme;
    return Row(
      spacing: LacquerSpacing.small,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.colors.sunk,
              border: Border.all(color: t.colors.metal),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                spacing: LacquerSpacing.medium,
                children: [
                  LacquerLozenge(color: t.colors.seal),
                  Expanded(child: LacquerSoundBars.recording(level)),
                  Text(length, style: _figure(t)),
                ],
              ),
            ),
          ),
        ),
        _SendKey(onPressed: onSend),
      ],
    );
  }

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
      spacing: LacquerSpacing.small,
      children: [
        LacquerIconButton(
          icon: Icon(playing ? LucideIcons.pause : LucideIcons.play),
          semanticLabel: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: LacquerSoundBars(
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
  }) => LacquerMessageBubble(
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
  }) => LacquerArrivingText.rich(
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
          : const Duration(milliseconds: 220),
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      LacquerCodeBlock.lines(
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
  }) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: LacquerMeter.parts(
      [
        for (final share in shares)
          RawMeterPart(
            share.name,
            share.minutes.toDouble(),
            color: share.who == null
                ? _projectInk(context, share.project)
                : _inkOf(context, share.who!),
          ),
      ],
      // The page says over the bar what it is of.
      label: const SizedBox.shrink(),
      total: left == null
          ? null
          : shares.fold<double>(
              left.$1.toDouble(),
              (sum, share) => sum + share.minutes,
            ),
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
    ),
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) =>
      LayoutBuilder(
        builder: (context, box) {
          final w = context.words;
          final across =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
              150 * figures.length;
          Widget one(StudioFigure figure) => LacquerStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            valueParts: figure.minutes == null
                ? null
                : w.durationParts(figure.minutes!),
            delta: figure.change == 0 ? null : w.duration(figure.change.abs()),
            deltaUp: figure.change > 0,
            detail: figure.change == 0 ? null : figure.beside,
            footnote: figure.change == 0 ? figure.note : null,
          );
          return across
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: LacquerSpacing.medium,
                    children: [
                      for (final figure in figures)
                        Expanded(child: one(figure)),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: LacquerSpacing.medium,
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
  }) => _Skyline(
    label: label,
    names: names,
    minutes: minutes,
    today: today,
    height: 84,
  );

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => LacquerStepProgress(
    steps: [for (final name in names) Text(name)],
    currentStep: now,
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      LacquerThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => LacquerSlideToConfirm(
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
  }) => LacquerFileDrop(
    labelText: label,
    hintText: takesDrops ? context.words.dropFiles : hint,
    chooseLabel: Text(context.words.addFiles),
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
    builder: (context, box) {
      const gap = 12.0;
      // As many whole bays as have the room, and the edge of the next one.
      final across = (box.maxWidth / (214 + gap)).floor().clamp(1, 4);
      final room = box.maxWidth - gap * (across < 4 ? across + 1 : 3);
      return LacquerBoard<Task>(
        semanticLabel: label,
        columns: columns,
        columnWidth: (room / across).floorToDouble(),
        keyOf: (task) => task.id,
        labelOf: (task) => context.words.text(task.title),
        canMove: canMove,
        onMove: onMove,
        onActivate: onOpen,
        itemBuilder: (_, task) => card(task),
      );
    },
  );

  @override
  Widget lifted(BuildContext context, Widget child) {
    final t = context.lacquerTheme;
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: t.colors.raised,
        border: Border.all(color: t.colors.metal),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: .32),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final t = context.lacquerTheme, c = t.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: shut ? c.line : c.metal),
      ),
      child: _Plaque(
        const {},
        on: over,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                softWrap: false,
                style: _name(t).copyWith(
                  color: shut
                      ? c.textDisabled
                      : over
                      ? c.onLacquer
                      : null,
                ),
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
    reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
    row: LacquerSwipeRow(
      endActions: [
        LacquerSwipeAction(
          label: Text(label),
          isDestructiveAction: true,
          onPressed: onDelete,
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _Line.reach),
        child: child,
      ),
    ),
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => LacquerSwap<T>(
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
      LacquerAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) =>
      showLacquerToast(context, text, actionLabel: act?.$1, onAction: act?.$2);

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
      menu: (context, builder) => LacquerMenu(
        alignEnd: atEnd,
        semanticLabel: label,
        items: [
          for (final choice in choices)
            LacquerMenuItem(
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
        ? showLacquerBottomSheet<T>(
            context: context,
            title: Text(title),
            builder: parts,
          )
        : showLacquerDialog<T>(
            context: context,
            builder: (context) => LacquerDialog(
              title: Text(title),
              // As far under the title as one field under another.
              // The title stands in the middle, a form's words don't.
              content: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.start,
                  child: Builder(builder: parts),
                ),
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
  }) => showLacquerDialog<T>(
    context: context,
    builder: (context) => LacquerDialog(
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
  ) => showLacquerImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showLacquerDialog<void>(
    context: context,
    builder: (_) => _Viewer(
      c: context.crew.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  );
}

/// A time of day at the end of its line, on a key that opens Art Deco's clock.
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
        LacquerPopover(
          semanticLabel: label,
          width: 280,
          alignEnd: true,
          // Two lines of a form touch: their keys don't, and all times are as
          // wide.
          builder: (context, toggle, open) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: LacquerButton(
              style: _DeskKit.small,
              onPressed: toggle,
              child: Text(
                time,
                semanticsLabel: '$label: $time',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          content: (context, close) => LacquerTimePicker(
            semanticLabel: label,
            value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
            onChanged: (time) => onChanged(time.hour * 60 + time.minute),
          ),
        ),
      ],
    );
  }
}

/// Segments as high as the keys and the fields beside them.
LacquerStyle _segments(BuildContext context) =>
    LacquerStyle(minimumSize: WidgetStatePropertyAll(Size(48, _high(context))));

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
    final segments = [
      for (final (i, name) in names.indexed)
        LacquerSegment(
          value: i,
          label: Text([name, ?beside(i)].join(' ')),
          semanticLabel: heard(i),
        ),
    ];
    return phone
        ? LacquerSegmentedButton<int>(
            style: _segments(context),
            semanticLabel: label,
            expand: true,
            segments: segments,
            value: open,
            onChanged: onChanged,
          )
        : LacquerTabBar<int>(
            style: LacquerStyle(
              textStyle: WidgetStatePropertyAll(
                TextStyle(
                  fontSize: context.lacquerTheme.textTheme.body.fontSize,
                ),
              ),
            ),
            semanticLabel: label,
            tabs: segments,
            value: open,
            onChanged: onChanged,
          );
  }
}

/// One of several that can be chosen, its box before its name.
class _Tick extends StatelessWidget {
  const _Tick(this.name, {required this.on, required this.onChanged});

  final String name;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => StintRow(
    reach: const EdgeInsets.symmetric(horizontal: 6),
    row: RawButton(
      role: RawButtonRole.checkbox,
      checked: on,
      semanticLabel: name,
      excludeSemantics: true,
      onPressed: () => onChanged(!on),
      builder: (context, states, _) => _RowFace(
        states,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          child: Row(
            spacing: LacquerSpacing.medium,
            children: [
              LacquerCheckIndicator(
                states: {...states, if (on) WidgetState.selected},
                value: on,
              ),
              Expanded(child: Text(name, style: context.kit.text(context).row)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A filter that is on: a press takes it off.
class _Filter extends StatelessWidget {
  const _Filter(this.label, {required this.remove, required this.onRemove});

  final String label, remove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    return RawButton(
      onPressed: onRemove,
      semanticLabel: remove,
      excludeSemantics: true,
      builder: (context, states, _) => DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: t.colors.metal)),
        child: _RowFace(
          states,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 9, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text(label, style: t.textTheme.secondary),
                Icon(LucideIcons.x, size: 15, color: t.colors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The key that sends.
class _SendKey extends StatelessWidget {
  const _SendKey({required this.onPressed});

  final VoidCallback? onPressed;

  /// A sign on a key as wide as it is high, and as high as the field beside it.
  static LacquerStyle square(BuildContext context) => LacquerStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(_high(context))),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
  );

  @override
  Widget build(BuildContext context) => LacquerTooltip(
    message: context.words.send,
    child: LacquerButton.primary(
      style: square(context),
      onPressed: onPressed,
      semanticLabel: context.words.send,
      child: const Icon(LucideIcons.arrowUp, size: 20),
    ),
  );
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
      spacing: LacquerSpacing.small,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: LacquerTextField(
          controller: controller,
          focusNode: focusNode,
          hint: Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis),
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
              ? LacquerTooltip(
                  message: w.speak,
                  child: LacquerButton(
                    style: _SendKey.square(context),
                    onPressed: onVoice,
                    semanticLabel: w.speak,
                    child: const Icon(LucideIcons.mic, size: 20),
                  ),
                )
              : _SendKey(onPressed: empty ? null : _send);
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
