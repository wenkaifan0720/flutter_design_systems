part of '../stint_spectrum.dart';

const _icons = {
  StudioSign.add: SpectrumIcons.add,
  StudioSign.back: SpectrumIcons.chevronLeft,
  StudioSign.close: SpectrumIcons.close,
  StudioSign.check: SpectrumIcons.checkmark,
  StudioSign.again: SpectrumIcons.undo,
  StudioSign.more: SpectrumIcons.more,
  StudioSign.edit: SpectrumIcons.edit,
  StudioSign.delete: SpectrumIcons.delete,
  StudioSign.move: SpectrumIcons.folderMoveTo,
  StudioSign.complete: SpectrumIcons.checkmarkCircle,
  StudioSign.selectSeveral: SpectrumIcons.selectMulti,
  StudioSign.picked: SpectrumIcons.checkmarkCircle,
  StudioSign.notPicked: SpectrumIcons.circle,
  StudioSign.filters: SpectrumIcons.filter,
  StudioSign.play: SpectrumIcons.play,
  StudioSign.pause: SpectrumIcons.pause,
  StudioSign.printer: SpectrumIcons.print,
  StudioSign.tour: SpectrumIcons.discover,
  StudioSign.chat: SpectrumIcons.chat,
  StudioSign.project: SpectrumIcons.projectCreate,
  StudioSign.task: SpectrumIcons.listMultiSelect,
  StudioSign.entry: SpectrumIcons.clock,
  StudioSign.write: SpectrumIcons.edit,
  StudioSign.talks: SpectrumIcons.chat,
  StudioSign.folder: SpectrumIcons.folder,
  StudioSign.text: SpectrumIcons.fileText,
  StudioSign.map: SpectrumIcons.location,
  StudioSign.picture: SpectrumIcons.image,
  StudioSign.sheet: SpectrumIcons.table,
  StudioSign.today: SpectrumIcons.home,
  StudioSign.tasks: SpectrumIcons.listMultiSelect,
  StudioSign.projects: SpectrumIcons.project,
  StudioSign.time: SpectrumIcons.clock,
  StudioSign.chats: SpectrumIcons.chat,
  StudioSign.settings: SpectrumIcons.settings,
  StudioSign.open: SpectrumIcons.circle,
  StudioSign.light: SpectrumIcons.lighten,
  StudioSign.dark: SpectrumIcons.contrast,
};

/// Stint's pages in Spectrum's parts: a pill decides, a square box is a tool,
/// and what waits for an answer stands on a grey card. The coloured light is
/// kept for the field one writes to the others in.
class _SpectrumKit extends StudioKit {
  const _SpectrumKit();

  // Room.

  @override
  double get gutter => 24;
  @override
  double get bare => 0;

  @override
  double get columnGap => 16;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.type, c = context.colors;
    final small = t.ui.s.copyWith(color: c.subdued);
    return StudioText(
      title: t.title.l,
      name: t.title.m,
      row: t.ui.m.copyWith(color: c.body),
      body: t.body.m,
      reading: t.body.s,
      quiet: small,
      small: small.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      heading: t.title.s,
      faint: c.subdued,
      good: c.positive[1000],
      goodGround: c.subtle(c.positive),
      bad: c.negative[1000],
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      SpectrumIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      this.sign(sign, size: 24, color: context.colors.body);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => SpectrumIcon(
    _projectIcon(context, project),
    size: small ? 20 : 28,
    color: context.colors.body,
  );

  @override
  Color? nameColor(BuildContext context, String who) =>
      context.colors.accent[1000];

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.fillOf(_hues[who]!.$2),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      SpectrumWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      SpectrumNotificationBadge(count: count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => SpectrumCounter(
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
    whole: whole,
    bar: _barOf(context, title: title, back: back, acts: acts),
    head: context.isPhone ? null : _Head(title: title, back: back, acts: acts),
    narrow: body is _TalkFrame,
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
  }) {
    final tabs = views.names.length > 1 ? this.views(context, views) : null;
    // A low window has them on one line.
    final low = context.isLow && !largeText(context);
    return _Page(
      bar: _barOf(
        context,
        title: title,
        facts: facts.lastOrNull,
        back: back,
        acts: [?act],
      ),
      head: context.isPhone
          ? tabs
          : Flex(
              direction: low ? Axis.horizontal : Axis.vertical,
              mainAxisSize: low ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: low
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              spacing: low ? 24 : 12,
              children: [
                for (final part in [
                  _Head(
                    mark: mark,
                    title: title,
                    facts: facts.join(context.words.dot),
                    back: back,
                    acts: [?act],
                  ),
                  ?tabs,
                ])
                  low ? Expanded(child: part) : part,
              ],
            ),
      headStays: true,
      scroll: scroll,
      body: body,
    );
  }

  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => _Workbench(page: page(body), side: side);

  @override
  Route<void> route(WidgetBuilder builder) =>
      SpectrumPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final w = context.words;
    // How much is in each stands where all of them have room.
    return LayoutBuilder(
      builder: (context, box) {
        final style = context.type.ui.l;
        final counted = [
          if (views.counts case final counts?)
            for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
        ];
        final fits =
            counted.isNotEmpty &&
            widthOfAll(context, [
                      for (final name in counted) TextSpan(text: name),
                    ], style) +
                    32 * (counted.length - 1) <=
                box.maxWidth;
        return SpectrumTabs(
          semanticLabel: views.label,
          selectedIndex: views.open,
          onChanged: views.onChanged,
          tabs: [
            for (final (i, name) in views.names.indexed)
              SpectrumTab(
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
    StudioCard.facts || StudioCard.form || StudioCard.file => child,
    StudioCard.message => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SizedBox(
        width: double.infinity,
        child: SpectrumCard(
          variant: SpectrumCardVariant.secondary,
          child: child,
        ),
      ),
    ),
    _ => SpectrumCard(variant: SpectrumCardVariant.secondary, child: child),
  };

  @override
  bool get chatsHaveSide => true;

  /// A question is a card of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: SpectrumCard(
      variant: SpectrumCardVariant.secondary,
      size: SpectrumSize.l,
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
    spacing: 8,
    children: [
      _Heading(title, end: trailing),
      child,
    ],
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final list = _InList(
      child: SpectrumList(semanticLabel: title, children: rows),
    );
    return title == null
        ? list
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              _Heading(title, end: stintText(aside)),
              list,
            ],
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
    final end = [?trailing, if (act != null) StintRowKey(child: act)];
    final side = 12 * context.type.scale.factor;
    final row = StintWholeRow(
      child: SpectrumListTile(
        // The same room at both ends, whatever stands there.
        style: SpectrumStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: side, vertical: 8),
          ),
        ),
        // Part of the row to a screen reader, as its words are.
        leading: onHold == null
            ? leading
            : Semantics(onLongPress: onHold, child: leading),
        title: Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
        ),
        description: facts == null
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
        isSelected: selected,
        onPressed: onPressed,
      ),
    );
    return Builder(
      key: key,
      builder: (context) => _InList.of(context)
          ? row
          // On its own its words begin where the page's do, and its highlight
          // runs past them.
          : StintRow(
              reach: EdgeInsets.symmetric(horizontal: side),
              row: row,
            ),
    );
  }

  @override
  Widget line(BuildContext context) =>
      const SpectrumDivider(size: SpectrumDividerSize.s);

  /// Lines of a form and of a card stand under each other without one.
  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.layer1,
      borderRadius: BorderRadius.circular(context.look.corners.card),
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
  ) => SpectrumAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        SpectrumDisclosure(
          value: i,
          title: Text(fold.title),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(fold.facts, style: text(context).quiet),
              fold.child,
            ],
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
    child: SpectrumIllustratedMessage(
      illustration: SpectrumIllustration(switch (sign) {
        StudioSign.project ||
        StudioSign.projects ||
        StudioSign.folder => SpectrumIllustrations.folderOpen,
        StudioSign.chat ||
        StudioSign.chats ||
        StudioSign.talks ||
        StudioSign.write => SpectrumIllustrations.chatbubble,
        StudioSign.time || StudioSign.entry => SpectrumIllustrations.clock,
        _ => SpectrumIllustrations.document,
      }),
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
            onPressed: onAct,
            child: Text(act),
          ),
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
          SpectrumSkeleton(height: 96),
          SpectrumSkeleton(height: 96),
          SpectrumSkeleton(height: 96),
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
    child: SpectrumIllustratedMessage(
      illustration: const SpectrumIllustration(
        SpectrumIllustrations.cloudStateError,
      ),
      title: Text(title),
      message: Text(help),
      actions: [
        SpectrumButton(onPressed: onRetry, child: Text(context.words.retry)),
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
    // In a line of words it is as large as they are.
    if (small && act == StudioAct.quiet && !wide) {
      final line = text(context).quiet;
      return RawTapTargetPadding(
        child: SpectrumLink(
          onPressed: onPressed,
          style: SpectrumStyle(
            textStyle: WidgetStatePropertyAll(
              TextStyle(fontSize: line.fontSize, height: line.height),
            ),
          ),
          child: Text(label),
        ),
      );
    }
    final button = SpectrumButton(
      variant: switch (act) {
        StudioAct.main => SpectrumButtonVariant.accent,
        StudioAct.danger => SpectrumButtonVariant.negative,
        _ => SpectrumButtonVariant.secondary,
      },
      // The theme says how the others are drawn.
      fillStyle: act == StudioAct.quiet ? SpectrumFillStyle.outline : null,
      // One height for all of them on a page.
      size: SpectrumSize.m,
      // The words say it.
      icon: sign == null ? null : ExcludeSemantics(child: sign),
      onPressed: onPressed,
      child: Text(label),
    );
    if (!wide) return button;
    // Only a phone's button is as wide as its page.
    return context.isPhone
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
      label: label,
      hint: hint,
      onPressed: onPressed,
      small: small,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => SpectrumNotificationBadge(
        count: count,
        semanticLabel: label,
        child: button,
      ),
      _ => button,
    };
  }

  @override
  Widget rowMenu(
    BuildContext context,
    String label, {
    required Future<void> Function(BuildContext anchor) open,
  }) =>
      StintEdgeSign(sign: 4, child: super.rowMenu(context, label, open: open));

  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) => super.factsHead(
    context,
    title,
    act: act == null ? null : StintEdgeSign(sign: 17, child: act),
    next: next,
  );

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => super.asks(
    context,
    who: who,
    question: question,
    facts: facts,
    open: StintEdgeSign(sign: 17, child: open),
    body: body,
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
        // At a row's end it ends where the row does.
        alignment: AlignmentDirectional.centerEnd,
        child: SpectrumSurface(
          face: SpectrumFace(
            radius: double.infinity,
            focus: states.contains(WidgetState.focused),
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
  }) => IntrinsicWidth(
    child: SpectrumPicker<int>(
      semanticLabel: label,
      quiet: true,
      value: options.indexWhere((option) => option.$1 == value),
      items: [
        for (final (i, (_, name)) in options.indexed)
          SpectrumPickerItem(value: i, label: name),
      ],
      onChanged: (i) => onChanged(options[i].$1),
    ),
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
  }) => clears
      ? SpectrumToggleButtonGroup<T>(
          semanticLabel: label,
          density: SpectrumGroupDensity.compact,
          multiSelectionEnabled: false,
          selected: {?value},
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          options: [
            for (final (value, name) in options)
              SpectrumToggleOption(value: value, label: name),
          ],
        )
      : SpectrumSegmentedControl<T>(
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (value, name) in options)
              SpectrumSegment(value: value, label: name),
          ],
          // Only a choice that clears may have none.
          value: value ?? options.first.$1,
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          StintEdgeSign(
            sign: context.type.scale.fontSize * 26 / 14,
            child: SpectrumSwitch(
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
  }) => SpectrumSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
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
  }) => SpectrumTag(
    label: Text(label),
    selected: on ?? false,
    onSelected: on == null ? null : (_) => onPressed?.call(),
    onPressed: on == null ? onPressed : null,
    onRemoved: remove?.$2,
    removeLabel: remove?.$1,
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
    return SpectrumTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      suffix: stintText(unit),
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
      return SpectrumRadioGroup<T>(
        labelText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? SpectrumComboBox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : SpectrumPicker<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                SpectrumPickerItem(value: value, label: name),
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
        ? SpectrumCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : SpectrumTagInput<T>(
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
  }) => SpectrumDatePicker(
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
  }) => SpectrumDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => SpectrumDateRange(start: value.start, end: end),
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
  }) => Padding(
    // Two stand under each other without a line.
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: SpectrumTimeField(
      labelText: label,
      value: SpectrumTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      onChanged: (time) {
        if (time != null) onChanged(time.hour * 60 + time.minute);
      },
    ),
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => SpectrumField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => SpectrumSearchField(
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
  }) => SpectrumPopover(
    semanticLabel: label,
    width: 440,
    alignEnd: true,
    padding: const EdgeInsets.all(16),
    builder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => builder(context),
  );

  // A talk.

  /// The sheet runs over the whole page, its column stands in the middle.
  @override
  bool get talkBarRunsOn => true;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context).copyWith(top: 16, bottom: 24);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 20, bottom: 20),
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
  }) => SpectrumFollowEnd(
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  /// The field with Spectrum's light, which moves while an agent works. Between
  /// people, and under a task, it is the small one, without a ring of light.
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
    final w = context.words, crew = context.crew;
    final talk = context.findAncestorWidgetOfExactType<TalkView>()?.talk;
    final heard = talk == null
        ? context.findAncestorWidgetOfExactType<TaskPage>() == null
        : talk.members.any((who) => agentOf(who) != null);
    final works = heard && (talk?.working ?? false);
    final field = SpectrumPromptField(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      sendLabel: w.send,
      isCompact: !heard || context.isLow,
      leading: heard
          ? ExcludeSemantics(child: SpectrumPixelLoader(isPlaying: works))
          : null,
      isGenerating: works,
      stopLabel: w.stopTimer,
      onStop: !works
          ? null
          : () {
              for (final message in talk!.messages) {
                if (!message.arrived && !message.stopped) crew.stop(message);
              }
            },
      trailing: [
        if (onVoice != null)
          _Tool(SpectrumIcons.microphone, label: w.speak, onPressed: onVoice),
      ],
      onSubmitted: onSend,
    );
    final row = triggers.isEmpty
        ? field
        : SpectrumMentions(triggers: triggers, child: field);
    // The field ends where the talk does; the ring of light round it goes past.
    return heard
        ? StintRow(reach: const EdgeInsets.symmetric(horizontal: 6), row: row)
        : row;
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => SpectrumCard(
    variant: SpectrumCardVariant.secondary,
    child: Row(
      spacing: 8,
      children: [
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: SpectrumSoundBars.recording(level)),
        Text(length, style: text(context).small),
        SpectrumButton.icon(
          variant: SpectrumButtonVariant.accent,
          icon: const SpectrumIcon(SpectrumIcons.arrowUpSend),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        SpectrumActionButton.icon(
          icon: sign(playing ? StudioSign.pause : StudioSign.play),
          semanticLabel: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 176,
          child: SpectrumSoundBars(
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
  }) => SpectrumChatBubble(
    side: own ? SpectrumChatSide.outgoing : SpectrumChatSide.incoming,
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
  }) => SpectrumArrivingText.rich(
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
          : const Duration(milliseconds: 200),
      curve: Curves.ease,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      SpectrumCodeBlock.lines(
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
  }) => SpectrumMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: context.colors.fillOf(
            _hues[share.who]?.$2 ?? _inOrder[i % _inOrder.length],
          ),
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
    final cards = [
      for (final figure in figures)
        SpectrumCard(
          variant: SpectrumCardVariant.secondary,
          child: SpectrumStat(
            label: figure.label,
            value: figure.value ?? w.duration(figure.minutes!),
            change: figure.change == 0 ? null : w.duration(figure.change.abs()),
            trend: figure.change == 0
                ? null
                : figure.change > 0
                ? SpectrumStatTrend.up
                : SpectrumStatTrend.down,
            comparison: figure.change == 0 ? null : figure.beside,
            footnote: figure.change == 0 ? figure.note : null,
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 620
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: cards,
            ),
    );
  }

  @override
  HoursTableWords hoursTableWords(BuildContext context) {
    final body = context.type.ui.m.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return HoursTableWords(
      head: body.copyWith(
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation.weight(700)],
      ),
      body: body,
      strong: context.type.title.s,
      cell: 32,
      around: 2,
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
    Widget figure(int minutes, {bool strong = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: strong ? context.type.title.s : null,
    );
    return SpectrumTable(
      semanticLabel: label,
      columns: [
        SpectrumTableColumn(label: Text(w.name), flex: 2),
        for (final project in projects)
          SpectrumTableColumn(
            label: Text(c.projectName(project)),
            numeric: true,
          ),
        SpectrumTableColumn(label: Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Row(
              spacing: 8,
              children: [
                ExcludeSemantics(child: _Face(who, size: 24)),
                Expanded(child: Text(c.personName(who))),
              ],
            ),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes), strong: true),
          ],
        [
          Text(w.everybody, style: context.type.title.s),
          for (final i in projects.indexed)
            figure(
              sum([for (final (_, minutes) in rows) minutes[i.$1]]),
              strong: true,
            ),
          figure(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            strong: true,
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
  }) => _DayBars(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => SpectrumMeter(
    size: SpectrumSize.s,
    labelText: names[now],
    valueText: RawWidgetsLocalizations.of(context)
        .tourStepLabel(now + 1, names.length),
    value: (now + 1) / names.length,
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      SpectrumThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => SpectrumSlideToConfirm(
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
  }) => SpectrumDropZone(
    isDropTarget: over,
    semanticLabel: label,
    child: SpectrumIllustratedMessage(
      size: SpectrumSize.s,
      illustration: const SpectrumIllustration(
        SpectrumIllustrations.cloudUpload,
      ),
      title: Text(label),
      message: Text(takesDrops ? context.words.dropFiles : hint),
      actions: [
        SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          onPressed: onPressed,
          child: Text(context.words.addFiles),
        ),
      ],
    ),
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
    builder: (context, box) => SpectrumBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        MediaQuery.textScalerOf(context).scale(160),
        ((box.maxWidth - 3 * 12) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) => SpectrumSurface(
    face: SpectrumFace(
      fill: context.colors.layer2,
      radius: context.look.corners.card,
      elevation: SpectrumElevation.elevated,
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: DefaultTextStyle(style: context.type.ui.m, child: child),
    ),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.look.corners.control),
        color: over ? c.neutral : c.gray[100],
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.type.ui.s.copyWith(
            color: over
                ? c.base
                : shut
                ? c.disabled
                : c.body,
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
  }) => SpectrumSwipeActions(
    key: key,
    endActions: [
      SpectrumSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => SpectrumSwap<T>(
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
      SpectrumAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showSpectrumToast(
    context,
    Text(text),
    variant: SpectrumToastVariant.positive,
    duration: Duration(seconds: act == null ? 5 : 6),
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
    final atEnd = standsAtEnd(anchor);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => SpectrumMenu(
        semanticLabel: label,
        alignEnd: atEnd,
        entries: [
          for (final choice in choices)
            SpectrumMenuEntry(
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
  }) => showSpectrumDialog<T>(
    context: context,
    builder: (dialog) => SpectrumDialog(
      size: SpectrumDialogSize.s,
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
  ) => showSpectrumImageViewer(context, images: pictures, initialIndex: first);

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
    final pager = SpectrumCarouselController(initialPage: first);
    _raise<void>(
      context,
      size: SpectrumDialogSize.l,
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
