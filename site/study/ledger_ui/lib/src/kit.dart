part of '../stint_ledger.dart';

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
  StudioSign.today: LucideIcons.bookOpen,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messagesSquare,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.arrowUpRight,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Ledger's parts: lists stand on the lines of the paper, hours
/// in columns that add up, and what an agent wrote is in its own ink until Maya
/// has signed it.
class _LedgerKit extends StudioKit {
  const _LedgerKit();

  /// More air before the rule a part of a page begins with.
  @override
  double between(double gap) => gap < 14 ? gap : gap + 14;

  /// On a sheet the fields stand closer: a phone's keyboard leaves it half of the
  /// screen.
  @override
  Widget form(BuildContext context, List<Widget> parts, {double gap = 14}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _OnSheet.of(context) ? gap : between(gap),
        children: parts,
      );
  @override
  double get gutter => 2 * _Facing.fold;
  @override
  double get bare => 0;
  @override
  double get columnGap => LedgerSpacing.s12;

  @override
  double get faceOverMarks => _markWidth;

  @override
  double get faceInset => 4;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.ledgerTheme, hand = _Hand.of(context);
    final ink = hand?.ink ?? t.textPrimary;
    final second = hand?.ink == null
        ? t.textSecondary
        : Color.lerp(ink, t.background, .16)!;
    return StudioText(
      title: t.barTitle.copyWith(color: ink, height: 28 / 24),
      name: hand?.asks ?? false
          ? t.barTitle.copyWith(color: ink, height: 28 / 24)
          : t.rowTitle.copyWith(color: ink, fontWeight: FontWeight.w600),
      row: t.rowTitle.copyWith(color: ink),
      body: t.body.copyWith(color: ink),
      reading: t.body.copyWith(color: ink),
      quiet: t.bodySmall.copyWith(color: second),
      small: t.meta.copyWith(color: second),
      heading: t.rowTitle.copyWith(color: ink),
      faint: t.textTertiary,
      good: t.success,
      goodGround: t.successSubtle,
      bad: t.over,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      LedgerGlyph(
        Icon(
          _signs[sign],
          color: who == null ? null : _agentInk(context.ledgerTheme),
        ),
        // As wide as the face over it.
        style: const LedgerStyle(
          fixedSize: WidgetStatePropertyAll(Size.square(_faceWidth)),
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
  }) => _ProjectMark(project, small: small);

  @override
  Color? nameColor(BuildContext context, String who) =>
      agentOf(who) == null ? null : _agentInk(context.ledgerTheme);

  @override
  Widget dot(BuildContext context, String who) =>
      _Swatch(_shadeOf(context, who));

  /// What Maya signed has her initials for a mark.
  @override
  Widget state(RawWorkState state, {double? size, String? label}) => Builder(
    builder: (context) =>
        state == RawWorkState.done && (_Hand.of(context)?.signed ?? false)
        ? const _Initials()
        : LedgerWorkMark(state: state, size: size ?? 20, semanticLabel: label),
  );

  @override
  Widget badge(int count, String label) => Builder(
    builder: (context) => Semantics(
      label: label,
      excludeSemantics: true,
      child: LedgerTag(
        Text(context.words.number(count)),
        tone: LedgerTagTone.unread,
      ),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => LedgerCounter(
    value,
    format: context.words.number,
    // The size of what else is said at the end of a head.
    style: context.ledgerTheme.meta.copyWith(
      color: context.ledgerTheme.textPrimary,
      fontWeight: FontWeight.w500,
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
      talk: true,
      views: views.names.length < 2 ? null : this.views(context, views),
      scroll: scroll,
      body: body,
    ),
  );

  /// What belongs to a page stands on the page that faces it.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Folds(side: side, child: page(body));

  @override
  bool get chatsHaveSide => true;

  @override
  Widget beside(Widget first, Widget second, {(int, int) shares = (1, 1)}) =>
      _Facing(first, second);

  @override
  Route<void> route(WidgetBuilder builder) =>
      LedgerPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: views.label,
        child: _Tabs(
          names: views.names,
          open: views.open,
          onChanged: views.onChanged,
          badges: views.badges,
          counts: switch (views.counts) {
            final counts? => [for (final count in counts) int.tryParse(count)],
            null => null,
          },
        ),
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    StudioCard.message => _Slip(child: child),
    StudioCard.agent => _Slip(
      child: _Hand(ink: _agentInk(context.ledgerTheme), child: child),
    ),
    StudioCard.picked => _Slip(tight: true, child: child),
    _ => child,
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => LedgerSection(
    head: LedgerHead(
      Text(title),
      // A word at its end is a note, as every other.
      trailing: switch (trailing) {
        KitText(:final data?) => _note(context, data),
        _ => trailing,
      },
    ),
    child: child,
  );

  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) {
    if (act == null) return LedgerHead(Text(title));
    final t = context.ledgerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.headRule)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  _capitals(context, title),
                  semanticsLabel: title,
                  style: t.label,
                ),
              ),
            ),
            act,
          ],
        ),
      ),
    );
  }

  /// What is said at the end of a head, in small letters.
  Widget _note(BuildContext context, String words) =>
      Text(words, style: text(context).small);

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final list = _Ruled(rows);
    return title == null
        ? list
        : LedgerSection(
            head: LedgerHead(
              Text(title),
              trailing: aside == null ? null : _note(context, aside),
            ),
            child: list,
          );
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
        spacing: LedgerSpacing.s2,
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

  /// An agent's entry, in its ink.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const _Rule(),
      Padding(
        padding: EdgeInsets.only(top: first ? 14 : 20, bottom: 20),
        child: _Hand(ink: _agentInk(context.ledgerTheme), child: child),
      ),
    ],
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final t = context.ledgerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(
          t.shapeScheme.corners.radius(RawCorner.small),
        ),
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
  ) => LedgerAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        LedgerDisclosure(
          value: i,
          title: Text(fold.title, style: text(context).row),
          note: Text(fold.facts, style: text(context).quiet),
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
  }) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerSpacing.s16,
      children: [
        LedgerEmptyState(title: Text(title), body: stintText(body)),
        if (act != null) button(context, act, onAct, act: StudioAct.main),
      ],
    ),
  );

  @override
  Widget loading(BuildContext context, String label) =>
      Semantics(label: label, child: const LedgerSkeleton(lines: 6));

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => LedgerErrorState(
    title: Text(title),
    message: Text(help),
    onRetryPressed: onRetry,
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
    return switch (act) {
      StudioAct.main => LedgerButton.filled(
        Text(label),
        icon: sign,
        size: LedgerButtonSize.medium,
        expand: wide,
        onPressed: onPressed,
      ),
      StudioAct.quiet => LedgerButton.text(
        Text(label),
        icon: sign,
        size: small ? LedgerButtonSize.small : LedgerButtonSize.medium,
        // In a line of words it has their size.
        style: small
            ? LedgerStyle(
                textStyle: WidgetStatePropertyAll(
                  TextStyle(fontSize: text(context).quiet.fontSize),
                ),
              )
            : null,
        expand: wide,
        onPressed: onPressed,
      ),
      // Every key is one height with one ring. What one may say to an agent is no
      // key but an offer: its edge is the light one of the field it goes into.
      _ => Builder(
        builder: (context) => LedgerButton(
          Text(label),
          icon: sign,
          size: small && (sign is _Face || _Offers.around(context))
              ? LedgerButtonSize.small
              : LedgerButtonSize.medium,
          style: _asHighAsAKey(context.ledgerTheme),
          expand: wide,
          isDestructiveAction: act == StudioAct.danger,
          onPressed: onPressed,
        ),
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
  }) {
    final key = _IconAct(
      icon: _signs[sign]!,
      label: badge == null
          ? label
          : [label, badge.$2].join(context.words.listSeparator),
      hint: hint ?? label,
      act: onPressed,
      small: small,
    );
    return badge == null
        ? key
        : LedgerBadge(count: badge.$1, semanticLabel: '', child: key);
  }

  /// What an agent is good at, to begin a talk with.
  @override
  Widget run(List<Widget> buttons) => _Offers(child: super.run(buttons));

  /// Maya signs the entry, or says what else is to be done.
  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) =>
      Wrap(
        spacing: LedgerSpacing.s8,
        runSpacing: LedgerSpacing.s8,
        children: [
          for (final (i, (label, answer)) in answers.indexed)
            i == 0
                ? LedgerButton.filled(
                    Text(label),
                    icon: const Icon(LucideIcons.signature),
                    size: LedgerButtonSize.medium,
                    onPressed: answer,
                  )
                : LedgerButton(
                    Text(label),
                    size: LedgerButtonSize.medium,
                    onPressed: answer,
                  ),
        ],
      );

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => LedgerButtonRow(
    children: [
      LedgerButton(
        Text(other.$1),
        size: LedgerButtonSize.medium,
        onPressed: other.$2,
      ),
      LedgerButton.filled(
        Text(main.$1),
        size: LedgerButtonSize.medium,
        onPressed: main.$2,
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
    return LedgerPressable(
      onTap: onPressed,
      semanticLabel: label,
      expanded: open,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: LedgerSpacing.s4,
          children: [
            Text(label, style: text.quiet),
            AnimatedRotation(
              turns: open
                  ? .25
                  : Directionality.of(context) == TextDirection.rtl
                  ? .5
                  : 0,
              duration: LedgerMotion.of(context).fastDuration,
              child: Icon(
                LucideIcons.chevronRight,
                size: LedgerIconSize.i14,
                color: text.quiet.color,
              ),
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
  }) => LedgerTooltip(
    message: label,
    child: LedgerPressable(
      onTap: onPressed,
      semanticLabel: label,
      borderRadius: BorderRadius.circular(18),
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    ),
  );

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
    final names = {for (final (value, name) in options) value: name};
    if (clears || value == null) {
      return LedgerToggleGroup<T>(
        semanticLabel: label,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        selected: {?value},
        emptySelectionAllowed: clears,
        onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
      );
    }
    final control = Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: LedgerSegmentedControl<T>(
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        value: value,
        onChanged: onChanged,
      ),
    );
    return wide ? SizedBox(width: double.infinity, child: control) : control;
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => LedgerToggleRow(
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
  }) => LedgerSlider(
    label: Text(label),
    showLabel: false,
    value: value,
    min: min,
    max: max,
    divisions: (max - min).round(),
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
  }) {
    // As large and as high as the other choices.
    final t = context.ledgerTheme;
    final style = _rowWords(t, 16).merge(_asHighAsAKey(t));
    if (remove == null) {
      return LedgerChip(
        Text(label),
        selected: on ?? false,
        style: style,
        onTap: onPressed,
      );
    }
    return StintRowSemantics(
      label: remove.$1,
      onTap: remove.$2,
      child: LedgerChip(
        Text(label),
        selected: true,
        icon: const Icon(LucideIcons.x),
        style: style,
        onTap: remove.$2,
      ),
    );
  }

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
      : lines > 1
      ? LedgerTextArea(
          controller: controller,
          labelText: label,
          hintText: hint,
          errorText: error,
          // Its lines stand on the paper's, 32 apart.
          style: LedgerStyle(
            textStyle: WidgetStatePropertyAll(
              TextStyle(
                fontSize: context.ledgerTheme.rowTitle.fontSize,
                height: 32 / context.ledgerTheme.rowTitle.fontSize!,
              ),
            ),
          ),
          minLines: lines,
          maxLines: most ?? math.max(lines, 8),
          autofocus: autofocus,
          onChanged: onChanged,
        )
      : LedgerTextField(
          controller: controller,
          labelText: label,
          hintText: hint,
          errorText: error,
          trailing: stintText(unit),
          keyboardType: unit == null ? null : TextInputType.number,
          minLines: wraps ? 1 : null,
          maxLines: wraps ? 4 : 1,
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
      return RadioGroup<T>(
        groupValue: value,
        onChanged: (v) => onChanged(v!),
        child: LedgerFieldset(
          labelText: label,
          children: [
            for (final (option, name) in options)
              LedgerRadio<T>(value: option, label: Text(name)),
          ],
        ),
      );
    }
    final names = {for (final (value, name) in options) value: name};
    return type
        ? LedgerCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : LedgerSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                LedgerSelectItem(value: value, label: name),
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
        ? LedgerCheckboxGroup<T>(
            labelText: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : LedgerMultiSelect<T>(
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
  }) => LedgerDateField(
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
  }) => LedgerDateRangeField(
    labelText: label,
    value: value,
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    spanLabel: (nights) => context.words.spanDays(nights + 1),
    onChanged: onChanged,
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => LedgerDatePicker(
    labelText: label,
    value: atMinute(studyToday, minute),
    mode: LedgerDatePickerMode.time,
    use24hFormat: true,
    style: LedgerStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(0, _keyHeight(context.ledgerTheme)),
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: context.ledgerTheme.rowTitle.fontSize),
      ),
    ),
    onChanged: (time) => onChanged(minuteOfDay(time)),
  );

  /// Under small capitals, as every field stands.
  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) {
    final t = context.ledgerTheme;
    return Semantics(
      container: true,
      explicitChildNodes: parts,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LedgerSpacing.s10,
        children: [
          ExcludeSemantics(
            child: Text(
              _capitals(context, label),
              style: t.label.copyWith(color: t.textSecondary),
            ),
          ),
          child,
        ],
      ),
    );
  }

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => LedgerSearchField(
    semanticLabel: label,
    hintText: hint,
    clearLabel: clear,
    controller: controller,
    // As high as the key beside it.
    style: LedgerStyle(
      fixedSize: WidgetStatePropertyAll(
        Size.fromHeight(
          math.max(
            _keyHeight(context.ledgerTheme),
            MediaQuery.textScalerOf(context).scale(26),
          ),
        ),
      ),
    ),
    onChanged: onChanged,
    onCleared: () => onChanged(''),
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => LedgerPopover(
    semanticLabel: label,
    width: 460,
    // Its key stands at the end of the page.
    alignEnd: true,
    anchor: (context, anchor) =>
        // Beside an open task the list has little room: the search needs it more.
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? signButton(context, sign, button, anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    child: Builder(builder: builder),
  );

  // A talk.

  /// The page sets its column itself: what runs over the whole of it stays so.
  @override
  bool get talkBarRunsOn => true;

  @override
  double get talkWidth => 720;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      const EdgeInsets.fromLTRB(
        _TalkFrame.reach,
        LedgerSpacing.s8,
        _TalkFrame.reach,
        LedgerSpacing.s24,
      );

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        _TalkFrame.reach,
        LedgerSpacing.s8,
        _TalkFrame.reach,
        LedgerSpacing.s24,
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
  }) => LedgerFollowEnd(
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
    final composer = LedgerComposer(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      sendLabel: context.words.send,
      onVoicePressed: onVoice,
      onSubmitted: () {
        final words = controller.text.trim();
        if (words.isEmpty) return;
        controller.clear();
        onSend(words);
      },
    );
    return triggers.isEmpty
        ? composer
        : LedgerMentions(
            triggers: triggers,
            colorOf: (mention) => switch (mention.value) {
              final String who when agentOf(who) != null => _agentInk(
                context.ledgerTheme,
              ),
              _ => context.ledgerTheme.accentText,
            },
            child: composer,
          );
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) {
    final t = context.ledgerTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.borderStrong),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        spacing: LedgerSpacing.s8,
        children: [
          signButton(context, StudioSign.close, context.words.cancel, onCancel),
          Expanded(child: LedgerSoundBars.recording(level)),
          Text(length, style: t.amount),
          LedgerTooltip(
            message: context.words.send,
            child: LedgerIconButton(
              const Icon(LucideIcons.arrowUp),
              semanticLabel: context.words.send,
              style: LedgerStyle(
                backgroundColor: WidgetStatePropertyAll(t.accent),
                foregroundColor: WidgetStatePropertyAll(t.onAccent),
              ),
              onPressed: onSend,
            ),
          ),
        ],
      ),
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
      spacing: LedgerSpacing.s8,
      children: [
        LedgerIconButton.outlined(
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
          semanticLabel: playing ? w.pause : w.play,
          size: LedgerIconButtonSize.small,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: LedgerSoundBars(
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
  }) => own && time == null
      // In a talk Maya writes in the book's ink, on a slip of its paper.
      ? LayoutBuilder(
          builder: (context, box) => Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .84),
              child: _Slip(
                wide: false,
                child: Text(text, style: this.text(context).body),
              ),
            ),
          ),
        )
      : LedgerMessageBubble(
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
      LedgerArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: LedgerMotion.of(context).slowDuration,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  /// What an agent says is in its ink. Once Maya has answered its question, it
  /// is in the book's.
  @override
  Widget message(BuildContext context, MessageLine line) {
    final m = line.message;
    if (agentOf(m.who) == null) return line;
    final t = context.ledgerTheme;
    final signed =
        (m.card?.asks ?? false) &&
        switch (m.answer) {
          Answer.kept || Answer.undone || Answer.sent => true,
          _ => false,
        };
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: signed ? t.textPrimary : _agentInk(t)),
      duration: LedgerMotion.of(context).slowDuration,
      builder: (context, ink, child) =>
          _Hand(ink: ink, signed: signed, child: child!),
      child: line,
    );
  }

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      LedgerCodeBlock.lines(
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
  }) => _HoursBar(
    label: label,
    say: say,
    left: left,
    legend: legend,
    parts: [
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: share.who == null
              ? _projectShade(context, share.project)
              : _shadeOf(context, share.who!),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) =>
      LayoutBuilder(
        builder: (context, box) {
          final w = context.words;
          final across =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
              150 * figures.length;
          Widget one(StudioFigure figure) => LedgerStat(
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
                    spacing: LedgerSpacing.s24,
                    children: [
                      for (final figure in figures)
                        Expanded(child: one(figure)),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: LedgerSpacing.s16,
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
  }) => _DayBars(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => LedgerStepProgress(
    steps: [for (final name in names) Text(name)],
    currentStep: now,
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      LedgerThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => LedgerSlideToConfirm(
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
  }) => LedgerFileUpload(
    labelText: label,
    hintText: takesDrops ? context.words.dropFiles : hint,
    dragging: over,
    onPick: onPressed,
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
    builder: (context, box) => LedgerBoard<Task>(
      semanticLabel: label,
      columns: [
        for (final column in columns)
          RawBoardColumn(
            id: column.id,
            label: column.label,
            items: column.items,
            labelWidget: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: LedgerSpacing.s8,
              children: [
                Flexible(
                  child: Text(
                    column.label,
                    style: context.ledgerTheme.barTitle,
                  ),
                ),
                count(context, column.items.length),
              ],
            ),
          ),
      ],
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 60) / 4).floorToDouble(),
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
    final t = context.ledgerTheme;
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: t.surface,
        borderRadius: _Line.cornersOf(t),
        border: Border.all(color: t.borderStrong),
        boxShadow: t.dialogShadow,
      ),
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
    final t = context.ledgerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: over ? t.accent : t.surface,
        borderRadius: _Line.cornersOf(t),
        border: Border.all(color: over ? t.accent : t.borderStrong),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              softWrap: false,
              style: t.rowTitle.copyWith(
                color: over
                    ? t.onAccent
                    : shut
                    ? t.textTertiary
                    : t.textPrimary,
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
  }) => LedgerSwipeActions(
    key: key,
    trailing: [
      LedgerSwipeAction(
        label,
        icon: sign(StudioSign.delete),
        tone: LedgerSwipeTone.destructive,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => LedgerSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => LedgerAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => LedgerToast.show(
    context,
    text,
    actionLabel: act?.$1,
    onActionPressed: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    final danger = anchor.ledgerTheme.danger;
    T? chosen;
    final atEnd = standsAtEnd(anchor);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => LedgerMenuAnchor<int>(
        semanticLabel: label,
        alignEnd: atEnd,
        value: switch (choices.indexWhere((choice) => choice.chosen)) {
          -1 => null,
          final i => i,
        },
        items: [
          for (final (i, choice) in choices.indexed)
            LedgerMenuItem(
              value: i,
              label: choice.label,
              leading: choice.danger && choice.leading != null
                  ? IconTheme.merge(
                      data: IconThemeData(color: danger),
                      child: choice.leading!,
                    )
                  : choice.leading,
            ),
        ],
        onChanged: (i) => chosen = choices[i].value,
        anchor: builder,
      ),
    );
    return chosen;
  }

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => LedgerSheet.show<T>(
    context,
    title: title,
    // Its first field stands as far under the title's line as the others under
    // each other's.
    builder: (context) => [
      // Less on a phone, for its keyboard's sake.
      SizedBox(height: context.isPhone ? LedgerSpacing.s2 : LedgerSpacing.s6),
      for (final part in builder(context)) _OnSheet(child: part),
    ],
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => LedgerDialog.showActions<T>(
    context,
    title: title,
    body: message,
    actions: [
      for (final (value, label, act) in answers.reversed)
        LedgerDialogAction(
          label,
          value: value,
          isDefaultAction: act == StudioAct.main,
          isDestructiveAction: act == StudioAct.danger,
        ),
    ],
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showLedgerImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showFilesIn(context, files, first, onRemove: onRemove);
}

/// Says that the buttons in [child] are things to say to an agent, as those with
/// an agent's face over the field of a talk are.
class _Offers extends InheritedWidget {
  const _Offers({required super.child});

  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Offers>() != null;

  @override
  bool updateShouldNotify(_Offers old) => false;
}

/// Says that [child] stands on a sheet, not on the page.
class _OnSheet extends InheritedWidget {
  const _OnSheet({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnSheet>() != null;

  @override
  bool updateShouldNotify(_OnSheet old) => false;
}

/// A slip of paper laid on the page.
class _Slip extends StatelessWidget {
  const _Slip({required this.child, this.tight = false, this.wide = true});

  final Widget child;
  final bool tight;

  /// Whether it takes the whole line rather than as much as its words do.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Container(
      width: wide ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        horizontal: LedgerSpacing.s16,
        vertical: tight
            ? LedgerSpacing.s6
            : wide
            ? LedgerSpacing.s16
            : LedgerSpacing.s10,
      ),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: _Line.cornersOf(t),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }
}

/// A talk over its field. What runs to the talk's sides reaches a little past
/// the page's lines, so that nothing at its edges is cut.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  static const reach = 20.0;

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
          top: LedgerSpacing.s8,
          bottom: LedgerSpacing.s16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: field,
      ),
    ],
  );
}
