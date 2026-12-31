part of '../stint_cyberdeck.dart';

const _icons = {
  StudioSign.add: LucideIcons.plus,
  StudioSign.back: LucideIcons.chevronLeft,
  StudioSign.close: LucideIcons.x,
  StudioSign.check: LucideIcons.check,
  StudioSign.again: LucideIcons.refreshCw,
  StudioSign.more: LucideIcons.ellipsisVertical,
  StudioSign.edit: LucideIcons.pencil,
  StudioSign.delete: LucideIcons.trash2,
  StudioSign.move: LucideIcons.folder,
  StudioSign.complete: LucideIcons.circleCheck,
  StudioSign.selectSeveral: LucideIcons.listChecks,
  StudioSign.picked: LucideIcons.circleCheck,
  StudioSign.notPicked: LucideIcons.circle,
  StudioSign.filters: LucideIcons.slidersHorizontal,
  StudioSign.play: LucideIcons.play,
  StudioSign.pause: LucideIcons.pause,
  StudioSign.printer: LucideIcons.printer,
  StudioSign.tour: LucideIcons.route,
  StudioSign.chat: LucideIcons.messageSquare,
  StudioSign.project: LucideIcons.folder,
  StudioSign.task: LucideIcons.listChecks,
  StudioSign.entry: LucideIcons.clock3,
  StudioSign.write: LucideIcons.pencil,
  StudioSign.talks: LucideIcons.messageSquare,
  StudioSign.folder: LucideIcons.folder,
  StudioSign.text: LucideIcons.fileText,
  StudioSign.map: LucideIcons.map,
  StudioSign.picture: LucideIcons.image,
  StudioSign.sheet: LucideIcons.table2,
  StudioSign.today: LucideIcons.sun,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folder,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messageSquare,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.circle,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// Stint's pages in Cyberpunk's parts: cut plates on the deck's grid, a frame
/// round rows with a rule between them, and capitals for what is pressed.
class _CyberKit extends StudioKit {
  const _CyberKit();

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
      title: t.headline,
      name: t.bodyStrong,
      row: t.body,
      body: t.body,
      reading: t.body,
      quiet: t.secondary,
      small: t.secondary.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.heading,
      faint: c.textFaint,
      good: c.success,
      goodGround: c.success.withValues(alpha: .14),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      Builder(
        builder: (context) => _Tile(
          _icons[sign]!,
          color: who == null
              ? context.colors.textMuted
              : _faceColor(context, who),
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
  }) => _ProjectTile(project, size: small ? 27 : 36);

  @override
  double get faceOverMarks => 27;

  /// The room beside a sign in its key: at a line's end the sign ends there.
  @override
  double get signInset => 13;

  /// The room beside a face in its slot.
  @override
  double get faceInset => 8;

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) =>
      _Diamond(8, color: _faceColor(context, who));

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      CyberdeckWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Builder(
      builder: (context) => CyberdeckBadge(
        label: Text(context.words.number(count)),
        tone: CyberdeckTagTone.danger,
      ),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => CyberdeckCounter(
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
      CyberdeckPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words;
    // How much is in each stands where all of them have room.
    final counted = [
      if (views.counts case final counts?)
        for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
    ];
    return LayoutBuilder(
      builder: (context, box) {
        // Only a phone's is as wide as its page.
        final whole = wide && box.maxWidth < 640;
        double each(List<String> names) =>
            _Segments.widthOf(context, names) + 0.0;
        final fits =
            counted.isNotEmpty &&
            each(counted) * counted.length + 8 <= box.maxWidth;
        final names = fits
            ? counted
            : [
                for (final (i, name) in views.names.indexed)
                  switch (views.badges[i]) {
                    (final count, _) => '$name (${w.number(count)})',
                    null => name,
                  },
              ];
        return _Segments<int>(
          label: views.label,
          whole: whole,
          value: views.open,
          onChanged: views.onChanged,
          options: [
            for (final (i, name) in names.indexed)
              (
                i,
                name,
                switch (views.badges[i]) {
                  (_, final said) => [
                    views.names[i],
                    said,
                  ].join(w.listSeparator),
                  null => null,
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

  @override
  bool get chatsHaveSide => false;

  /// The questions share the frame of one alert.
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
        CyberdeckDivider(),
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
      return _Alert(title: title, count: trailing, child: child);
    }
    // A talk and lines that unfold bring frames of their own.
    final bare =
        child is CyberdeckAccordion ||
        child is CyberdeckTable ||
        child is _Terms ||
        context.findAncestorWidgetOfExactType<TaskPage>() != null;
    // Under a teammate's name nothing says it again.
    if (child is _Terms && context.isPhone) return child;
    return _Section(
      title: title,
      end: trailing,
      child: switch (child) {
        Lines(:final lines) => _Group([
          for (final line in lines)
            switch (line) {
              Builder() || CyberdeckListTile() => line,
              SettingLine(:final name, :final control) => _SettingRow(
                CyberdeckListTile(
                  title: Text(name),
                  trailing: control,
                  showRule: false,
                ),
              ),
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
    Widget row(BuildContext context, {_Ground? ground, bool rule = false}) =>
        StintWholeRow(
          child: CyberdeckListTile(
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
            trailing: trailing,
            action: act == null ? null : StintRowKey(child: act),
            selected: selected || _IsOpen.of(context),
            onTap: onPressed,
            showRule: rule,
            // On a card it stands in line with what is there.
            style: ground == _Ground.card
                ? const CyberdeckStyle(
                    padding: WidgetStatePropertyAll(
                      EdgeInsets.symmetric(vertical: 8),
                    ),
                  )
                : null,
          ),
        );
    return Builder(
      key: key,
      builder: (context) => switch (_On.of(context)) {
        null => CyberdeckDataFrame(children: [row(context)]),
        final ground => row(context, ground: ground, rule: _Ruled.of(context)),
      },
    );
  }

  /// The words begin where those on the cards do.
  @override
  Widget over(Widget words, Widget act) => super.over(
    Padding(padding: const EdgeInsetsDirectional.only(start: 16), child: words),
    act,
  );

  @override
  Widget line(BuildContext context) => const CyberdeckDivider();

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: fields,
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Plate(
    color: context.colors.well,
    edge: context.colors.rule,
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
  ) => CyberdeckAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        CyberdeckDisclosure(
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
    child: CyberdeckStatusView(
      kind: sign == null && act == null
          ? CyberdeckStatusKind.success
          : CyberdeckStatusKind.empty,
      title: Text(title),
      message: stintText(body),
      action: act == null
          ? null
          : CyberdeckButton.primary(onPressed: onAct, child: Text(act)),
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
          CyberdeckSkeleton(height: 183),
          CyberdeckSkeleton(height: 96),
          CyberdeckSkeleton(height: 96),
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
    child: CyberdeckStatusView(
      kind: CyberdeckStatusKind.error,
      title: Text(title),
      message: Text(help),
      action: CyberdeckButton(
        onPressed: onRetry,
        child: Text(context.words.retry),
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
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    // What an agent is asked is a sentence: it stands as it is written.
    final words = sign is _Face
        ? Builder(builder: (_) => Text(label, style: _asWritten))
        : Text(label);
    // In a line of words it is one of them.
    if (small && act == StudioAct.quiet && icon == null) {
      return _Word(label, onPressed: onPressed);
    }
    // Only a phone's button is as wide as its page. All have one height.
    final whole = wide && context.isPhone;
    final style = small && context.isPhone ? _close : null;
    final button = switch (act) {
      StudioAct.main => CyberdeckButton.primary(
        icon: icon,
        style: style,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
      StudioAct.quiet => CyberdeckButton.text(
        icon: icon,
        style: style,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
      ),
      _ => CyberdeckButton(
        icon: icon,
        style: style,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        semanticLabel: label,
        child: words,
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
      label: switch (badge) {
        (final count, final said) when count > 0 => [
          label,
          said,
        ].join(context.words.listSeparator),
        _ => label,
      },
      hint: hint ?? label,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, _) when count > 0 => _Counted(
        context.words.number(count),
        child: button,
      ),
      _ => button,
    };
  }

  static const _asWritten = TextStyle(
    fontSize: 13.5,
    letterSpacing: 0,
    fontVariations: [FontVariation('wght', 600), FontVariation('wdth', 100)],
  );

  /// The room beside a button's words where two share a line.
  static const _close = CyberdeckStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  );

  /// On a chosen row its dots take the colour of the words there.
  @override
  Widget rowMenu(
    BuildContext context,
    String label, {
    required Future<void> Function(BuildContext anchor) open,
  }) => StintRowMenu(
    open: open,
    builder: (context, isOpen, open) => StintRowDots(
      open: isOpen,
      dots: Builder(
        builder: (context) => sign(
          StudioSign.more,
          size: 18,
          color: CyberdeckOnFill.of(context)
              ? context.colors.onFill
              : context.colors.text,
        ),
      ),
      // As narrow as its face: so the dots end on the row's edge.
      child: _Tool(
        LucideIcons.ellipsisVertical,
        label: label,
        hint: label,
        narrow: true,
        onPressed: open,
      ),
    ),
  );

  /// Two answers share the line of a phone, so that a thumb finds both.
  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) {
    // A single one is as wide as two under each other.
    if (context.isPhone && answers.length == 1) {
      final [(label, answer)] = answers;
      return button(context, label, answer, act: StudioAct.main, wide: true);
    }
    if (!context.isPhone || answers.length != 2) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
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
    }
    final [(yes, onYes), (no, onNo)] = answers;
    return StintPair(
      spacing: 8,
      runSpacing: 8,
      first: CyberdeckButton.primary(
        style: _close,
        onPressed: onYes,
        child: Text(yes),
      ),
      second: CyberdeckButton(style: _close, onPressed: onNo, child: Text(no)),
    );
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
      builder: (context, states, _) =>
          // One width on every device, so that a face ends where others do.
          RawTapTargetPadding(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: faceInset),
              child: _Lit(states, child: child),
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
    final names = {for (final (value, name) in options) value: name};
    return clears
        ? CyberdeckToggleGroup<T>(
            semanticLabel: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          )
        : _Segments<T>(
            label: label,
            whole: wide,
            options: [for (final (value, name) in options) (value, name, null)],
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
    builder: (context) {
      final ground = _On.of(context);
      final row = CyberdeckSwitchListTile(
        title: Text(label),
        subtitle: stintText(note),
        value: value,
        onChanged: onChanged,
        // On a card it stands in line with what is there.
        contentPadding: ground == _Ground.card
            ? const EdgeInsets.symmetric(vertical: 4)
            : null,
      );
      return switch (ground) {
        null => CyberdeckDataFrame(children: [row]),
        _Ground.group => _SettingRow(row),
        _ => row,
      };
    },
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
  }) => CyberdeckSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),

    label: Text(say(value)),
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
      ? CyberdeckChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
        )
      // A press takes it away: it says so to a screen reader.
      : Semantics(
          label: remove.$1,
          button: true,
          excludeSemantics: true,
          onTap: remove.$2,
          child: CyberdeckChip(
            selected: true,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(child: Text(label)),
                const Icon(LucideIcons.x, size: 14),
              ],
            ),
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
    return CyberdeckTextField(
      labelText: label,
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
      return CyberdeckFormField(
        labelText: label,
        child: CyberdeckRadioGroup<T>(
          semanticLabel: label,
          errorText: error,
          options: [...names.keys],
          labelOf: (value) => names[value]!,
          groupValue: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? CyberdeckCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            onSelected: onChanged,
          )
        : CyberdeckSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                CyberdeckSelectItem(value: value, label: Text(name)),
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
        ? CyberdeckCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : CyberdeckFormField(
            errorText: error,
            child: CyberdeckTagInput<T>(
              labelText: label,
              hintText: hint,
              options: [...names.keys],
              displayStringForOption: (value) => names[value]!,
              values: values,
              onChanged: onChanged,
            ),
          );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => CyberdeckDatePicker(
    labelText: label,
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
  }) => CyberdeckDateRangePicker(
    labelText: label,
    value: value,
    firstDate: first,
    lastDate: last,
    onChanged: (span) {
      if (span != null) onChanged(span);
    },
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => CyberdeckTimePicker(
    labelText: label,
    alwaysUse24HourFormat: true,
    value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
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
  }) {
    final field = CyberdeckFormField(labelText: label, child: child);
    return parts ? field : MergeSemantics(child: field);
  }

  // The narrower of Today's two columns doesn't hold them.
  @override
  bool namesInColumns(BuildContext context) =>
      super.namesInColumns(context) &&
      (MediaQuery.sizeOf(context).width < _WorkspaceState._twoColumns ||
          context.findAncestorWidgetOfExactType<NeedsYou>() == null);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => CyberdeckSearchField(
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
  }) => CyberdeckPopover(
    semanticLabel: label,
    // It ends with its button, on the edge of the page.
    placement: const RawPopoverPlacement(
      align: RawPopoverAlign.end,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    overlayBuilder: (context, _) =>
        SizedBox(width: 428, child: _On(_Ground.card, child: builder(context))),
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
  }) => CyberdeckFollowEnd(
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
  }) => _Plate(
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: Row(
        spacing: 12,
        children: [
          signButton(context, StudioSign.close, context.words.cancel, onCancel),
          Expanded(child: CyberdeckSoundBars.recording(level)),
          Text(
            length,
            style: context.look.textTheme.label.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          CyberdeckIconButton(
            icon: const Icon(LucideIcons.cornerDownLeft),
            semanticLabel: context.words.send,
            onPressed: onSend,
            style: CyberdeckStyle(
              backgroundColor: WidgetStatePropertyAll(context.colors.fill),
              iconColor: WidgetStatePropertyAll(context.colors.onFill),
            ),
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
    return CyberdeckCard(
      style: const CyberdeckStyle(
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
            child: CyberdeckSoundBars(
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
  }) => CyberdeckMessageBubble(
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
  );

  /// A talk runs along a wire: whoever speaks is a node on it.
  @override
  Widget message(BuildContext context, MessageLine line) => _OnWire(line);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => CyberdeckArrivingText.rich(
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
  Widget change(BuildContext context, List<RawCodeLine> lines) {
    final look = context.look;
    return CyberdeckTheme(
      // It stands on a card, which has the brackets.
      data: look.copyWith(effects: look.effects.copyWith(frameBrackets: false)),
      child: CyberdeckCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: CyberdeckStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
          backgroundColor: WidgetStatePropertyAll(context.colors.well),
        ),
      ),
    );
  }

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
    label: label,
    child: CyberdeckMeter.parts(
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
          : shares.fold<double>(0, (sum, share) => sum + share.minutes) +
                left.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
      // The page says it over the bar.
      label: const SizedBox.shrink(),
    ),
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: 150,
      spacing: 12,
      children: [
        for (final figure in figures)
          CyberdeckStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            change: figure.change == 0 ? null : w.duration(figure.change.abs()),
            trend: figure.change == 0
                ? null
                : figure.change > 0
                ? RawStatTrend.up
                : RawStatTrend.down,
            // One line under every figure.
            comparison: figure.change == 0 ? figure.note : figure.beside,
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
    final strong = text(context).row.copyWith(fontWeight: FontWeight.w600);
    Widget figure(int minutes, {bool isSum = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: isSum ? strong : null,
    );
    return CyberdeckTable(
      columns: [
        Text(w.name),
        for (final project in projects) Text(c.projectName(project)),
        Text(w.total),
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
  }) => CyberdeckStepProgress(
    steps: [for (final name in names) CyberdeckStep(label: Text(name))],
    currentStep: now,
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      CyberdeckThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => CyberdeckSlideToConfirm(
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
  }) => CyberdeckFileUpload(
    title: Text(takesDrops ? context.words.dropFiles : label),
    subtitle: takesDrops ? null : Text(hint),
    buttonLabel: Text(context.words.addFiles),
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
    builder: (context, box) => CyberdeckBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 48) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) => _Plate(
    color: context.colors.raised,
    edge: context.lit,
    weight: 2,
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.colors;
    return _Plate(
      color: over ? c.fill : c.surface.withValues(alpha: shut ? .4 : 1),
      edge: over
          ? c.fillEdge
          : shut
          ? c.rule
          : c.edge,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: StintTitle(
            label,
            alignment: Alignment.center,
            style: context.look.textTheme.label.copyWith(
              color: over
                  ? c.onFill
                  : shut
                  ? c.textFaint
                  : c.text,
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
    return CyberdeckSwipeActions(
      key: key,
      endActions: [
        RawSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => CyberdeckSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => CyberdeckAnimatedRows<T>(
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
  }) => showCyberdeckToast(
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
    final isChoice = choices.any((choice) => choice.chosen);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => CyberdeckMenu(
        // As what opens it does, at the end of a row or a page.
        placement: const RawPopoverPlacement(
          align: RawPopoverAlign.end,
          matchAnchorWidth: false,
        ),
        semanticLabel: label,
        items: [
          for (final choice in choices)
            CyberdeckMenuItem(
              label: Text(choice.label),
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
              checked: isChoice ? choice.chosen : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        anchorBuilder: builder,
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
  }) => showCyberdeckDialog<T>(
    context: context,
    builder: (dialog) => CyberdeckDialog(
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
  ) => showCyberdeckImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showCyberdeckDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
