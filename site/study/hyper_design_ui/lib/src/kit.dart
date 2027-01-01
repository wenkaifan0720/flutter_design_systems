part of '../stint_hyper_design.dart';

const _icons = {
  StudioSign.add: HyperIcons.add,
  StudioSign.back: HyperIcons.back,
  StudioSign.close: HyperIcons.close,
  StudioSign.check: HyperIcons.check,
  StudioSign.again: HyperIcons.repeat,
  StudioSign.more: HyperIcons.more,
  StudioSign.edit: HyperIcons.edit,
  StudioSign.delete: HyperIcons.trash,
  StudioSign.move: HyperIcons.folderOutline,
  StudioSign.complete: HyperIcons.success,
  StudioSign.selectSeveral: HyperIcons.checklistOutline,
  StudioSign.picked: HyperIcons.success,
  // The circle of the one that is picked.
  StudioSign.notPicked: HyperIconData(
    'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0',
  ),
  StudioSign.filters: HyperIcons.filter,
  StudioSign.play: HyperIcons.play,
  StudioSign.pause: HyperIcons.pause,
  StudioSign.printer: HyperIcons.arrowForward,
  StudioSign.tour: HyperIcons.info,
  StudioSign.chat: HyperIcons.chatOutline,
  StudioSign.project: HyperIcons.folderOutline,
  StudioSign.task: HyperIcons.checklistOutline,
  StudioSign.entry: HyperIcons.clock,
  StudioSign.write: HyperIcons.edit,
  StudioSign.talks: HyperIcons.chatOutline,
  StudioSign.folder: HyperIcons.folderOutline,
  StudioSign.text: HyperIcons.document,
  StudioSign.map: HyperIcons.compass,
  StudioSign.picture: HyperIcons.picture,
  StudioSign.sheet: HyperIcons.sheet,
  StudioSign.today: HyperIcons.homeOutline,
  StudioSign.tasks: HyperIcons.checklistOutline,
  StudioSign.projects: HyperIcons.folderOutline,
  StudioSign.time: HyperIcons.clock,
  StudioSign.chats: HyperIcons.chatOutline,
  StudioSign.settings: HyperIcons.settingsOutline,
  StudioSign.open: HyperIcons.busy,
  StudioSign.light: HyperIcons.sun,
  StudioSign.dark: HyperIcons.moon,
};

/// Stint's pages in HyperOS's parts: white groups on grey with
/// no line between their rows, a value and a double arrow at a row's end, and
/// two answers of one size.
class _HyperKit extends StudioKit {
  const _HyperKit();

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
      title: t.title,
      name: t.bodyStrong,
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
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      HyperIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      HyperTile(
        icon: HyperIcon(_icons[sign]!),
        color: who == null ? const Color(0xFF7D7D82) : _faceColors[who],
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

  /// The room between a mark and its words, as in the look's own rows.
  @override
  double get markGap => 16;

  /// The room beside a sign in its key: at a line's end the sign ends there.
  @override
  double get signInset => 11;

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _faceColors[who],
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      HyperWorkMark(state: state, size: size ?? 22, semanticLabel: label);

  @override
  Widget badge(int count, String label) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Builder(
      builder: (context) => HyperBadge(
        label: context.words.number(count),
        tone: HyperTone.danger,
      ),
    ),
  );

  @override
  Widget count(BuildContext context, int value) => HyperCounter(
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
        ? this.views(context, views, wide: context.isPhone)
        : null,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      HyperPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  /// The room beside a view's name where its count stands with it.
  static const _tight = 4.0;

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
        final style = context.look.textTheme.label.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation.weight(700)],
        );
        final fits =
            counted.isNotEmpty &&
            counted.every(
              (name) =>
                  textWidth(context, name, style) <=
                  (box.maxWidth - 4) / counted.length - 2 * _tight,
            );
        // A wider page has them as wide as their names.
        final whole = wide && box.maxWidth < 640;
        final segments = HyperSegmentedButton<int>(
          semanticLabel: views.label,
          expand: whole,
          style: HyperStyle(
            textStyle: fits
                ? const WidgetStatePropertyAll(TextStyle(fontSize: 14))
                : null,
            padding: whole
                ? const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: _tight),
                  )
                : null,
          ),
          value: views.open,
          onChanged: views.onChanged,
          segments: [
            for (final (i, name) in views.names.indexed)
              HyperSegment(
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
        final line = Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: segments,
        );
        if (!whole || fits) return line;
        // Over a whole line a name grows with the text as far as its part of the
        // line lets it.
        final widest = [
          for (final name in views.names)
            textWidth(context, name, style.copyWith(fontSize: 15.3)),
        ].reduce(math.max);
        final scale = MediaQuery.textScalerOf(context).scale(1);
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: math.max(
            1,
            scale *
                (box.maxWidth / views.names.length - 2 * _tight - 2) /
                widest,
          ),
          child: line,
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
        child is HyperAccordion ||
        context.findAncestorWidgetOfExactType<TaskPage>() != null;
    return _Section(
      title: title,
      end: trailing,
      child: switch (child) {
        Lines(:final lines) => _Group([
          for (final line in lines)
            switch (line) {
              Builder() || HyperListTile() => line,
              // The control says the name.
              SettingLine(:final name, :final control) => HyperListTile(
                title: ExcludeSemantics(child: Text(name)),
                trailing: control,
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
    final end = [?trailing, if (act != null) StintRowKey(child: act)];
    Widget row(BuildContext context, _Ground? ground) => StintWholeRow(
      child: HyperListTile(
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
        selected: selected || _IsOpen.of(context),
        onTap: onPressed,
        // On a card it stands in line with what is there.
        style: ground == _Ground.card
            ? const HyperStyle(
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
        null => HyperListGroup(children: [row(context, null)]),
        final ground => row(context, ground),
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
  Widget line(BuildContext context) => const HyperDivider();

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      for (final field in fields)
        field is HyperListTile ? _Group([field]) : field,
    ],
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => HyperSurface(
    face: HyperFace(fill: context.colors.page, radius: 18 * context.corners),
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
  ) => HyperAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        HyperDisclosure(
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
    child: HyperStatusView(
      // With a way to reset it, a search found nothing.
      icon: HyperIcon(
        sign == null
            ? (act == null ? HyperIcons.success : HyperIcons.search)
            : _icons[sign]!,
      ),
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          HyperButton.primary(onPressed: onAct, child: Text(act)),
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
          HyperSkeleton(height: 183),
          HyperSkeleton(height: 96),
          HyperSkeleton(height: 96),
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
    child: HyperStatusView(
      icon: const HyperIcon(HyperIcons.warning),
      title: Text(title),
      message: Text(help),
      actions: [
        HyperButton(onPressed: onRetry, child: Text(context.words.retry)),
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
    // What one may ask an agent is a suggestion, not a button beside others.
    if (sign is _Face) return _suggestion(label, icon, onPressed);
    // In a line of words it is one of them.
    if (small && act == StudioAct.quiet && icon == null) {
      return _Word(label, onPressed: onPressed);
    }
    // Only a phone's button is as wide as its page, and as high as those at the
    // foot of one. All others have one height.
    final whole = wide && context.isPhone;
    final size = whole ? HyperButtonSize.large : HyperButtonSize.medium;
    final style = whole
        ? null
        : small && context.isPhone
        ? _close(context)
        : _high(context);
    final button = switch (act) {
      StudioAct.main => HyperButton.primary(
        icon: icon,
        size: size,
        style: style,
        onPressed: onPressed,
        child: Text(label),
      ),
      StudioAct.quiet => HyperButton.text(
        icon: icon,
        size: size,
        style: style,
        onPressed: onPressed,
        child: Text(label),
      ),
      _ => HyperButton(
        icon: icon,
        size: size,
        style: style,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: Text(label),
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

  static Widget _suggestion(
    String words,
    Widget? icon,
    VoidCallback? onPressed,
  ) => HyperChip(
    label: Text(words),
    icon: icon,
    onSelected: onPressed == null ? null : (_) => onPressed(),
  );

  /// What an agent is good for: suggestions, as those over a talk's field.
  @override
  Widget run(List<Widget> buttons) => super.run([
    for (final button in buttons)
      switch (button) {
        HyperButton(child: Text(:final data?), :final onPressed) => _suggestion(
          data,
          null,
          onPressed,
        ),
        _ => button,
      },
  ]);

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
      begins: !small && (sign == StudioSign.add || sign == StudioSign.write),
    );
    return switch (badge) {
      (final count, final label) when count > 0 => HyperBadge(
        label: context.words.number(count),
        semanticLabel: label,
        child: button,
      ),
      _ => button,
    };
  }

  /// How high a button, a choice and the search are.
  static HyperStyle _high(BuildContext context) => HyperStyle(
    minimumSize: WidgetStatePropertyAll(
      Size(0, HyperTheme.of(context).density.height(40)),
    ),
  );

  /// The room beside a button's words where two share a line.
  static HyperStyle _close(BuildContext context) => _high(context).copyWith(
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  );

  /// Two answers share the line of a phone, so that a thumb finds both.
  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) {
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
      first: HyperButton.primary(
        size: HyperButtonSize.medium,
        style: _close(context),
        onPressed: onYes,
        child: Text(yes),
      ),
      second: HyperButton(
        size: HyperButtonSize.medium,
        style: _close(context),
        onPressed: onNo,
        child: Text(no),
      ),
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
      builder: (context, states, _) => RawTapTargetPadding(
        child: HyperSurface(
          states: states,
          face: HyperFace(
            fill: context.colors.ink.withValues(alpha: 0),
            radius: 100,
            line: states.contains(WidgetState.focused) ? 1 : 0,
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
    final segments = [
      for (final (value, name) in options)
        HyperSegment(value: value, label: name),
    ];
    return clears
        ? HyperToggleGroup<T>(
            semanticLabel: label,
            // As large as the words before it.
            style: HyperStyle(
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: context.look.textTheme.reading.fontSize),
              ),
            ),
            options: segments,
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          )
        : HyperSegmentedButton<T>(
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
  }) => Builder(
    builder: (context) => HyperListTile(
      title: Text(label),
      subtitle: stintText(note),
      trailing: HyperSwitch(value: value, onChanged: onChanged),
      // On a card it stands in line with what is there.
      style: _On.of(context) == _Ground.card
          ? const HyperStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero))
          : null,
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
  }) => HyperSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),

    label: say(value),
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
  }) => remove == null
      ? HyperChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
        )
      // A press takes it away: it says so to a screen reader.
      : StintRowSemantics(
          label: remove.$1,
          onTap: remove.$2,
          child: HyperChip(
            selected: true,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(child: Text(label)),
                const HyperIcon(HyperIcons.close, size: 14),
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
    return HyperTextField(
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
      return HyperRadioGroup<T>(
        labelText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? HyperCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : HyperSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                HyperSelectItem(value: value, label: name),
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
        ? HyperCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : Builder(
            builder: (context) => HyperTagInput<T>(
              labelText: label,
              hintText: hint,
              errorText: error,
              options: [...names.keys],
              displayStringForOption: (value) => names[value]!,
              values: values,
              onChanged: onChanged,
              // On the page itself it is as light as the field one writes in.
              style: _On.of(context) == null
                  ? HyperStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        context.colors.card,
                      ),
                    )
                  : null,
            ),
          );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => HyperDatePicker(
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
  }) => HyperDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => HyperDateRange(start: value.start, end: end),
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
  }) => HyperTimeField(
    labelText: label,
    value: HyperTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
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
  }) => HyperField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => HyperSearchField(
    hintText: hint,
    style: _high(context),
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
  }) => HyperPopover(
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
  }) => HyperFollowEnd(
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
  }) => HyperSurface(
    face: HyperFace(fill: context.colors.card, radius: 20 * context.corners),
    child: Padding(
      padding: const EdgeInsets.all(7),
      child: Row(
        spacing: 12,
        children: [
          signButton(context, StudioSign.close, context.words.cancel, onCancel),
          Expanded(child: HyperSoundBars.recording(level)),
          Text(
            length,
            style: context.look.textTheme.label.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          HyperIconButton.primary(
            icon: const HyperIcon(HyperIcons.arrowUp),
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
    return HyperCard(
      style: const HyperStyle(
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
            child: HyperSoundBars(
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
  }) => HyperChatBubble(
    side: own ? HyperChatSide.outgoing : HyperChatSide.incoming,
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
  }) =>
      HyperArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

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
      HyperCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: HyperStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
          backgroundColor: WidgetStatePropertyAll(context.colors.page),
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
  }) => HyperMeter.parts(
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
          HyperCard(
            child: HyperStat(
              label: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              change: figure.change == 0
                  ? null
                  : w.duration(figure.change.abs()),
              trend: figure.change == 0
                  ? null
                  : figure.change > 0
                  ? HyperStatTrend.up
                  : HyperStatTrend.down,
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
    return HyperTable(
      semanticLabel: label,
      columns: [
        HyperTableColumn(label: Text(w.name), flex: 2),
        for (final project in projects)
          HyperTableColumn(label: Text(c.projectName(project)), numeric: true),
        HyperTableColumn(label: Text(w.total), numeric: true),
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
  }) => HyperStepProgress(steps: names, currentStep: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      HyperThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => HyperSlideToConfirm(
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
  }) => HyperFileUpload(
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
    builder: (context, box) => HyperBoard<Task>(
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
  Widget lifted(BuildContext context, Widget child) => HyperSurface(
    face: HyperFace(
      fill: context.colors.card,
      radius: 22 * context.corners,
      lift: HyperLift.high,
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
    return HyperSurface(
      face: HyperFace(
        fill: over ? context.accent : c.fill.withValues(alpha: shut ? .4 : 1),
        radius: 100,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: StintTitle(
            label,
            alignment: Alignment.center,
            style: context.look.textTheme.label.copyWith(
              color: over
                  ? c.onAccent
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
  }) {
    final open = _OpenRow.of(context);
    return HyperSwipeActions(
      key: key,
      endActions: [
        HyperSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => HyperSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => HyperAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showHyperToast(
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
      menu: (context, builder) => HyperMenu(
        semanticLabel: label,
        align: menuAlign(anchor),
        entries: [
          for (final choice in choices)
            HyperMenuEntry(
              label: choice.label,
              // The words say it.
              leading: switch (choice.leading) {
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
  }) => showHyperDialog<T>(
    context: context,
    builder: (dialog) => HyperDialog(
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
  ) => showHyperImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showHyperDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
