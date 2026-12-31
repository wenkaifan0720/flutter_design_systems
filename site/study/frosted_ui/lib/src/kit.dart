part of '../stint_frosted.dart';

const _signs = {
  StudioSign.add: LucideIcons.plus,
  StudioSign.back: LucideIcons.chevronLeftDir,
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
  StudioSign.filters: LucideIcons.slidersHorizontal,
  StudioSign.play: LucideIcons.play,
  StudioSign.pause: LucideIcons.pause,
  StudioSign.printer: LucideIcons.printer,
  StudioSign.tour: LucideIcons.signpost,
  StudioSign.chat: LucideIcons.messageSquare,
  StudioSign.project: LucideIcons.folderPlus,
  StudioSign.task: LucideIcons.listChecks,
  StudioSign.entry: LucideIcons.clock3,
  StudioSign.write: LucideIcons.squarePen,
  StudioSign.talks: LucideIcons.messagesSquare,
  StudioSign.folder: LucideIcons.folder,
  StudioSign.text: LucideIcons.fileText,
  StudioSign.map: LucideIcons.map,
  StudioSign.picture: LucideIcons.image,
  StudioSign.sheet: LucideIcons.fileSpreadsheet,
  StudioSign.today: LucideIcons.sunMedium,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messagesSquare,
  StudioSign.settings: LucideIcons.settings,
  StudioSign.open: LucideIcons.circleDashed,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Frosted's parts.
class _FrostedKit extends StudioKit {
  const _FrostedKit();

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final type = context.type, ink = context.ink;
    return StudioText(
      title: type.titleLarge,
      name: type.titleMedium,
      row: context.rowStyle,
      body: type.bodyLarge,
      reading: type.bodyMedium,
      quiet: context.quietStyle,
      small: type.labelSmall,
      heading: type.titleSmall,
      faint: ink.textTertiary,
      good: ink.success,
      goodGround: ink.successSubtle,
      bad: ink.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      FrostedIconMark(
        this.sign(sign),
        hue: who == null ? null : _hueOf(context, who),
        quiet: who == null,
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project);

  @override
  Color? nameColor(BuildContext context, String who) => agentOf(who) == null
      ? context.ink.textPrimary
      : _hueOf(context, who).foreground;

  @override
  Widget dot(BuildContext context, String who) {
    final hue = _hueOf(context, who);
    return SizedBox.square(
      dimension: 9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RawLinearGradient(colors: [hue.a, hue.b]),
        ),
      ),
    );
  }

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      size == null
      ? FrostedWorkMark(state: state, semanticLabel: label)
      : FrostedWorkMark(state: state, size: size, semanticLabel: label);

  @override
  Widget badge(int count, String label) => FrostedBadge(count, label: label);

  @override
  Widget count(BuildContext context, int value) => FrostedCounter.number(
    value,
    format: context.words.number,
    textStyle: _countOf(context),
  );

  // What stands at a list's end is as large on every page.
  static TextStyle _countOf(BuildContext context) =>
      context.type.bodyMedium.copyWith(color: context.ink.textSecondary);

  // A page.

  /// The page runs on under the field at its foot, and tells how high that is.
  @override
  double atFoot(BuildContext context, {required bool footer}) =>
      MediaQuery.paddingOf(context).bottom;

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
      topBar: FrostedAppBar(
        title: Text(title),
        leading: back == null ? null : _backTo(context, back),
        actions: acts,
      ),
      scroll: scroll,
      footer: footer,
      body: whole ? body : _InTheMiddle(body),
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
    topBar: _TalkHead(
      mark: mark,
      title: title,
      facts: facts,
      tabs: this.views(context, views, wide: context.isPhone),
      act: act,
      back: back == null ? null : _backTo(context, back),
    ),
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      FrostedPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => FrostedInsets.screen;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    Widget bar(List<Widget> tabs) => FrostedTabBar(
      semanticLabel: views.label,
      selectedIndex: views.open,
      expand: wide,
      onChanged: views.onChanged,
      tabs: tabs,
      badges: {
        for (final MapEntry(key: i, value: (count, label))
            in views.badges.entries)
          i: FrostedBadge(count, label: label),
      },
    );
    final names = [for (final name in views.names) Text(name, maxLines: 1)];
    if (views.counts case final counts?) {
      return LayoutBuilder(
        builder: (context, box) =>
            bar(_counted(context, views.names, counts, box.maxWidth) ?? names),
      );
    }
    return bar(names);
  }

  // The views with how much is in each, or null where all of them would not
  // stand in [width].
  List<Widget>? _counted(
    BuildContext context,
    List<String> names,
    List<String> counts,
    double width,
  ) {
    final small = context.type.labelSmall.copyWith(
      color: context.ink.textTertiary,
    );
    final tabs = [
      for (final (i, name) in names.indexed)
        TextSpan(
          text: name,
          children: [TextSpan(text: '\u2009${counts[i]}', style: small)],
        ),
    ];
    final needed =
        2 * FrostedChromeMetrics.tabInset * tabs.length +
        widthOfAll(context, tabs, context.type.labelLarge);
    return needed > width
        ? null
        : [for (final tab in tabs) Text.rich(tab, maxLines: 1)];
  }

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => project == null
      ? FrostedCard(
          padding: switch (kind) {
            StudioCard.facts => _inset(context),
            StudioCard.picked => const EdgeInsets.fromLTRB(16, 8, 8, 8),
            StudioCard.form || StudioCard.file => null,
            _ => _inset(context),
          },
          child: child,
        )
      : FrostedCard.record(hue: _signOf(context, project).$2, child: child);

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _Section(title: title, trailing: trailing, child: child);

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => FrostedListSection(
    title: stintText(title),
    aside: aside == null ? null : Text(aside, style: _countOf(context)),
    hairlines: true,
    rows: rows,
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
  }) => FrostedListTile(
    key: key,
    // Part of the row to a screen reader, as its words are.
    leading: onHold == null
        ? leading
        : Semantics(onLongPress: onHold, child: leading),
    title: Text(title),
    titleLines: titleLines,
    meta: facts == null
        ? null
        : Text(
            facts,
            maxLines: factLines,
            overflow: factLines == 1 ? TextOverflow.ellipsis : null,
          ),
    trailing: trailing,
    action: act,
    selected: selected,
    opensInPlace: opensHere,
    onPressed: onPressed,
  );

  @override
  Widget line(BuildContext context) => const _Hairline();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Well(padding: padding, child: child);

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => LayoutBuilder(
    builder: (_, box) => FrostedDescriptionList(
      children: [
        for (final (name, value, onPressed) in terms)
          FrostedKeyValue(
            // A term keeps to under half the line, so a long one in large text
            // wraps rather than pushing its fact off the end.
            label: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .45),
              child: Text(name),
            ),
            value: Text(value),
            onPressed: onPressed,
          ),
      ],
    ),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => FrostedAccordion<int>(
    multiple: true,
    collapsible: true,
    children: [
      for (final (i, fold) in folds.indexed)
        FrostedDisclosure(
          value: i,
          title: Text(fold.title),
          meta: Text(fold.facts),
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
  }) => FrostedEmptyState(
    title: Text(title),
    body: stintText(body),
    actionLabel: stintText(act),
    actionIcon: sign == null ? null : this.sign(sign),
    onAction: onAct,
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const FrostedCard(child: FrostedSkeleton.text(lines: 4)),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => FrostedErrorState(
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
  }) {
    // What one may ask an agent is a suggestion, not a button beside others.
    if (sign is _Face) {
      return FrostedChip(
        Text(label),
        icon: ExcludeSemantics(child: sign),
        onPressed: onPressed,
      );
    }
    // In a line of words it is one of them.
    if (small && act == StudioAct.quiet && sign == null) {
      return _Word(label, onPressed: onPressed);
    }
    // All other buttons of a page have one height.
    final words = Text(label);
    return switch (act) {
      StudioAct.main => FrostedButton(
        icon: sign,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.plain => FrostedButton.glass(
        icon: sign,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => FrostedButton.quiet(
        icon: sign,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.danger => FrostedButton.destructive(
        icon: sign,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
    };
  }

  /// What an agent is good for: suggestions, as those over a talk's field.
  @override
  Widget run(List<Widget> buttons) => super.run([
    for (final button in buttons)
      switch (button) {
        FrostedButton(:final child, :final onPressed) => FrostedChip(
          child,
          onPressed: onPressed,
        ),
        _ => button,
      },
  ]);

  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) =>
      Wrap(
        spacing: along(8),
        runSpacing: down(8),
        children: [
          for (final (i, (label, answer)) in answers.indexed)
            button(
              context,
              label,
              answer,
              act: i == 0 ? StudioAct.main : StudioAct.plain,
            ),
        ],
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
    );
    return switch (badge) {
      null => button,
      (final count, final label) => FrostedBadge(
        count,
        isLabelVisible: count > 0,
        label: label,
        child: button,
      ),
    };
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => _Ways(other: other, main: main);

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => FrostedPressable(
    onPressed: onPressed,
    expanded: open,
    radius: 8,
    semanticLabel: label,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(label, style: context.quietStyle),
          AnimatedRotation(
            turns: !open
                ? 0
                : Directionality.of(context) == TextDirection.ltr
                ? .25
                : -.25,
            duration: FrostedMotion.of(context).fast,
            child: Icon(
              LucideIcons.chevronRightDir,
              size: 16,
              color: context.ink.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => FrostedPressable(
    onPressed: onPressed,
    radius: context.cornerOf(14),
    semanticLabel: label,
    excludeChild: true,
    child: child,
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) => _PickOne<T>(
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
    final segments = [
      for (final (value, name) in options)
        FrostedButtonSegment(value, Text(name)),
    ];
    return clears
        ? FrostedToggleGroup<T>(
            semanticLabel: label,
            // The size of the words before it.
            style: const FrostedStyle(
              textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
            ),
            emptySelectionAllowed: true,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
            segments: segments,
          )
        : FrostedSegmentedButton<T>(
            label: label,
            fill: wide,
            segments: segments,
            value: value!,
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
  }) => FrostedSwitchRow(
    label: Text(label),
    note: stintText(note),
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
  }) => FrostedSlider(
    semanticLabel: label,
    semanticFormatterCallback: say,
    value: value,
    min: min,
    max: max,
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
      ? FrostedChip(Text(label), selected: on ?? false, onPressed: onPressed)
      : FrostedChip(Text(label), onDeleted: remove.$2, deleteLabel: remove.$1);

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
    if (unit != null) {
      return FrostedInputGroup(
        controller: controller,
        labelText: label,
        suffix: Text(unit),
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    if (lines > 1) {
      return Semantics(
        container: true,
        child: FrostedTextArea(
          labelText: label,
          hintText: hint,
          errorText: error,
          controller: controller,
          value: value,
          minLines: lines,
          maxLines: most ?? 8,
          onChanged: onChanged,
        ),
      );
    }
    if (wraps) {
      return FrostedTextField(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
        autofocus: autofocus,
        onChanged: onChanged,
      );
    }
    return FrostedTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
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
      return FrostedRadioGroup<T>(
        labelText: label,
        value: value,
        options: [
          for (final (value, name) in options) FrostedRadio(value, Text(name)),
        ],
        onChanged: onChanged,
      );
    }
    if (type) {
      final names = {for (final (value, name) in options) value: name};
      return FrostedCombobox<T>(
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
    return FrostedSelect<T>(
      labelText: label,
      hintText: hint,
      errorText: error,
      value: value,
      options: [
        for (final (value, name) in options)
          FrostedSelectOption(value, Text(name)),
      ],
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
        ? FrostedCheckboxGroup<T>(
            labelText: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : FrostedMultiSelect<T>(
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
  }) => FrostedDateField(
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
  }) => FrostedDateRangeField(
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
  }) => _TimeRow(
    label: label,
    minute: minute,
    words: context.words,
    changed: onChanged,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) =>
      FrostedFormField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => FrostedSearchField(
    hintText: hint,
    labelText: label,
    clearLabel: clear,
    controller: controller,
    // The field's own clear empties it (and says so through onChanged): a
    // button, where an onClear made it a link.
    onChanged: onChanged,
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => FrostedPopover(
    semanticLabel: label,
    // Its button stands at the end of the page.
    placement: const RawPopoverPlacement(
      align: RawPopoverAlign.end,
      gap: 8,
      matchAnchorWidth: false,
    ),
    width: 520,
    builder: (_, controller, _) => FrostedButton.glass(
      icon: this.sign(sign),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
      child: Text(button),
    ),
    content: Builder(builder: builder),
  );

  // A talk.

  // The page's margins, which the talk runs over.
  static EdgeInsets _bleed(BuildContext context, {required bool beside}) {
    final wide = FrostedBreakpoints.isWide(context);
    final room = wide ? FrostedInsets.screenWide : FrostedInsets.screen;
    final sides = WideWindow.beside(context);
    final end = beside ? 12.0 : room.right + sides;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return EdgeInsets.only(
      left: ltr ? room.left + sides : end,
      right: ltr ? end : room.right + sides,
      top: wide ? 0 : FrostedBreakpoints.gap(context),
    );
  }

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) {
    final bleed = _bleed(context, beside: beside);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // Painted apart: a key in the field lays the page out again, and what
          // the field's glass shows stays as it is.
          child: RepaintBoundary(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -bleed.left,
                  right: -bleed.right,
                  top: -bleed.top,
                  bottom: 0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [talk, const _GoesOut()],
                  ),
                ),
              ],
            ),
          ),
        ),
        field,
        _underField(context),
      ],
    );
  }

  // Over a phone's home bar.
  static Widget _underField(BuildContext context) => SizedBox(
    height: math.max(
      FrostedBreakpoints.isWide(context) ? 20 : 8,
      MediaQuery.paddingOf(context).bottom,
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      _bleed(
        context,
        beside: beside,
      ).copyWith(top: _GoesOut.reach + 4, bottom: _GoesOut.reach);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ClipRect(
          clipper: const _OverField(),
          child: SingleChildScrollView(clipBehavior: Clip.none, child: form),
        ),
      ),
      const SizedBox(height: 12),
      field,
      _underField(context),
    ],
  );

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => FrostedFollowEnd(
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
    final field = FrostedComposer(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    if (triggers.isEmpty) return field;
    return FrostedMentions(
      triggers: triggers,
      hueOf: (m) => switch (m.value) {
        final String who when agentOf(who) != null => _hueOf(context, who),
        _ => context.frostedTheme.hue(0),
      },
      child: field,
    );
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => FrostedSurface(
    material: FrostedMaterial.well,
    borderRadius: BorderRadius.circular(context.cornerOf(24)),
    padding: const EdgeInsets.all(4),
    child: Row(
      spacing: 10,
      children: [
        FrostedIconButton(
          const Icon(LucideIcons.x),
          semanticLabel: context.words.cancel,
          onPressed: onCancel,
        ),
        Expanded(child: FrostedSoundBars.recording(level)),
        Text(
          length,
          style: context.quietStyle.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        FrostedIconButton(
          const Icon(LucideIcons.arrowUp),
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
    return FrostedCard(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          FrostedIconButton(
            Icon(playing ? LucideIcons.pause : LucideIcons.play),
            semanticLabel: playing ? w.pause : w.play,
            onPressed: onPlay,
          ),
          SizedBox(
            width: 170,
            child: FrostedSoundBars(
              levels: levels,
              position: position,
              duration: length,
              onSeek: onSeek,
              semanticLabel: w.voiceMessage,
            ),
          ),
          Text(w.playLength(length), style: context.quietStyle),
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
  }) => FrostedMessageBubble(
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
  }) => FrostedArrivingText.rich(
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
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      // The glass forms with its own words; a blur under an Opacity turns
      // grey.
      builder: (context, v, child) => FrostedPresence(
        value: v,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      FrostedCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: RawStyle.from(
          textStyle: context.type.bodyMedium.copyWith(height: 1.5),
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
  }) => FrostedTrack(
    size: FrostedTrackSize.small,
    label: label,
    legend: legend,
    formatValue: (minutes) => say(minutes.round()),
    bands: [
      for (final share in shares)
        FrostedBand(
          share.minutes,
          hue: share.who != null
              ? _hueOf(context, share.who!)
              : _signOf(context, share.project!).$2,
          name: share.name,
        ),
      if (left case (final minutes, final name))
        FrostedBand(minutes, variant: FrostedBandVariant.left, name: name),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: 150,
      spacing: context.isPhone ? 12 : 16,
      children: [
        for (final figure in figures)
          FrostedStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            valueParts: switch (figure.minutes) {
              final minutes? => w.durationParts(minutes),
              null => null,
            },
            change: figure.change == 0 ? null : w.duration(figure.change.abs()),
            trend: figure.change == 0
                ? null
                : figure.change > 0
                ? RawStatTrend.up
                : RawStatTrend.down,
            comparison: figure.change == 0 ? null : figure.beside,
            footnote: figure.note,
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
    final c = context.crew.c, w = c.words, type = context.type.bodyMedium;
    final strong = type.tabular.copyWith(
      fontWeight: FontWeight.w600,
      color: context.ink.textPrimary,
    );
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Text figure(int minutes, {bool bold = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: bold
          ? strong
          : type.tabular.copyWith(
              color: minutes == 0 ? context.ink.textTertiary : null,
            ),
    );
    return FrostedTable(
      semanticsLabel: label,
      minColumnWidth: 110,
      // The section's card is its ground.
      style: const FrostedStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
        side: WidgetStatePropertyAll(BorderSide.none),
        shadows: WidgetStatePropertyAll([]),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      columns: [
        FrostedTableColumn(Text(w.name), flex: 2),
        for (final project in projects)
          FrostedTableColumn(Text(c.projectName(project)), numeric: true),
        FrostedTableColumn(Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Row(
              spacing: _slotGap,
              children: [
                ExcludeSemantics(child: _Face(who)),
                Expanded(
                  child: Text(c.personName(who), style: context.rowStyle),
                ),
              ],
            ),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), bold: true),
          ],
        [
          Text(w.everybody, style: strong),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              bold: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            bold: true,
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
  }) => FrostedBarChart(
    height: 150,
    label: label,
    current: today,
    labels: names,
    series: [
      FrostedChartSeries(context.words.hoursSeries, [
        for (final minutes in minutes) minutes / 60,
      ]),
    ],
    format: (hours) => context.words.chartHours(hours.toDouble()),
  );

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => FrostedStepProgress(
    count: names.length,
    currentStep: now,
    name: Text(names[now]),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      FrostedThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => FrostedSlideToConfirm(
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
  }) => FrostedFileUpload(
    labelText: label,
    // The well invites a drop itself where one is taken; under it, what the
    // files are for.
    hintText: hint,
    acceptsDrops: takesDrops,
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
  }) => _FileTree(files, onChosen: onChosen);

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
    builder: (context, box) => FrostedBoard<Task>(
      semanticLabel: label,
      onActivate: onOpen,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 36) / 4).floorToDouble(),
      ),
      columns: columns,
      keyOf: (task) => task.id,
      labelOf: (task) => context.words.text(task.title),
      canMove: canMove,
      onMove: onMove,
      itemBuilder: (_, task) => card(task),
    ),
  );

  @override
  Widget lifted(BuildContext context, Widget child) {
    final t = context.frostedTheme;
    return Transform.rotate(
      angle: -.02,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          color: t.colorScheme.surface,
          borderRadius: BorderRadius.circular(context.corners.large),
          border: Border.all(color: t.glass.rim),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: DefaultTextStyle(style: context.type.bodyMedium, child: child),
        ),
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
    final t = context.frostedTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.corners.large - 2),
        color: over
            ? t.colorScheme.textPrimary
            : shut
            ? null
            : t.glass.fillHigh,
        border: Border.all(
          color: over ? t.colorScheme.textPrimary : t.colorScheme.border,
        ),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.type.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: over
                ? t.colorScheme.background
                : shut
                ? t.colorScheme.textTertiary
                : t.colorScheme.textPrimary,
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
  }) => FrostedSwipeActions(
    key: key,
    trailing: [
      FrostedSwipeAction(
        label: Text(label),
        icon: sign(StudioSign.delete),
        tone: FrostedSwipeTone.destructive,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) =>
      FrostedSwap<T>(value: value, builder: builder);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) =>
      FrostedAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => FrostedToast.show(
    context,
    Text(text),
    actionLabel: stintText(act?.$1),
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) => FrostedMenu.show<T>(
    anchor,
    semanticLabel: label,
    fitAnchor: menuAlign(anchor) == RawPopoverAlign.start,
    items: [
      for (final choice in choices)
        FrostedMenuItem(
          choice.value,
          Text(choice.label),
          leading: choice.leading,
          checked: choice.chosen,
          isDestructiveAction: choice.danger,
        ),
    ],
  );

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => FrostedSheet.show<T>(context, title: title, builder: builder);

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) async {
    if (answers case [
      (final sure, final yes, final act),
      (null, final no, _),
    ]) {
      final confirmed = await FrostedDialog.show(
        context,
        title: title,
        message: message,
        confirmLabel: yes,
        cancelLabel: no,
        isDestructiveAction: act == StudioAct.danger,
      );
      return confirmed == true ? sure : null;
    }
    return showFrostedDialog<T>(
      context,
      builder: (dialog) => FrostedDialog(
        title: Text(title),
        message: stintText(message),
        actions: [
          for (final (value, label, act) in answers)
            button(
              dialog,
              label,
              () => Navigator.pop(dialog, value),
              act: act,
              wide: true,
            ),
        ],
      ),
    );
  }

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showFrostedImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showFrostedDialog<void>(
    context,
    builder: (_) => _Viewer(
      c: context.host.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  );
}
