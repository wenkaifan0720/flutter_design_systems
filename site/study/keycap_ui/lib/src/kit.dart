part of '../stint_keycap.dart';

/// Stint's pages on a keyboard. What can be pressed is a key, what is chosen is
/// held down, and what one reads or writes lies in a well between the keys. One key of a page is in the colour: the one that does what the page is
/// for.
class _KeycapKit extends StudioKit {
  const _KeycapKit();

  // Room.

  @override
  double get gutter => KeycapSpacing.large;
  @override
  double get bare => KeycapSpacing.tight;
  @override
  double get columnGap => KeycapSpacing.regular;
  // A mark and the words after it stand as far apart in every list.
  @override
  double along(double gap) => gap == 10 ? KeycapSpacing.medium : gap;
  // In the report a teammate's face is as wide as a project's mark under it.
  @override
  double get faceOverMarks => 28;
  @override
  double get signInset => _PrintedKey.inset;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final theme = context.keycapTheme, c = theme.colors, t = theme.textTheme;
    final quiet = t.secondary.copyWith(color: c.textMuted);
    return StudioText(
      title: t.heading.copyWith(color: c.text, fontWeight: FontWeight.w600),
      name: t.label.copyWith(color: c.text, fontWeight: FontWeight.w600),
      row: t.label.copyWith(color: c.text, fontWeight: FontWeight.w400),
      body: t.body.copyWith(color: c.text),
      reading: t.secondary.copyWith(color: c.text),
      quiet: quiet,
      small: quiet.copyWith(
        fontSize: 13,
        height: 18 / 13,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.label.copyWith(color: c.text, fontSize: 14, height: 20 / 14),
      faint: c.textMuted,
      good: c.success,
      goodGround: c.success.withValues(alpha: .14),
      bad: c.dangerText,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(
        size: 36,
        color: context.keycapTheme.colors.modifier.top,
        child: this.sign(
          sign,
          size: 18,
          color: context.keycapTheme.colors.modifier.legend,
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
  }) => _ProjectMark(project, size: small ? 28 : 40);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 12,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _capOf(context, who),
        borderRadius: BorderRadius.circular(
          keycapSmallCorner(context.keycapTheme, 12),
        ),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      KeycapWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      KeycapBadge(count: count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => KeycapCounter(
    value: value,
    format: (value) => context.words.number(value.round()),
    textStyle: text(context).quiet,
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
      topBar: Builder(
        builder: (context) =>
            _barOf(context, title: title, back: back, acts: acts),
      ),
      scroll: scroll,
      bleeds: body is _TalkFrame,
      footer: footer,
      body: body,
    ),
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
    topBar: Builder(
      builder: (context) => _barOf(
        context,
        mark: mark,
        title: title,
        facts: context.isPhone
            ? facts.lastOrNull
            : facts.join(context.words.dot),
        back: back,
        acts: [?act],
        under: views.names.length > 1 ? this.views(context, views) : null,
      ),
    ),
    scroll: scroll,
    bleeds: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      KeycapPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final style = context.keycapTheme.textTheme.label;
    final quiet = TextStyle(color: context.keycapTheme.colors.textMuted);
    final counted = [
      if (views.counts case final counts?)
        for (final (i, name) in views.names.indexed)
          TextSpan(
            text: '$name ',
            children: [TextSpan(text: counts[i], style: quiet)],
          ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final fits =
            counted.isNotEmpty &&
            widthOfAll(context, counted, style) + 36 * counted.length <=
                box.maxWidth;
        return _Switch(
          label: views.label,
          open: views.open,
          onChanged: views.onChanged,
          tabs: [
            for (final (i, name) in views.names.indexed)
              if (fits)
                (Text.rich(counted[i], maxLines: 1), null)
              else if (views.badges[i] case (final count, final said))
                (
                  Text('$name ${context.words.number(count)}', maxLines: 1),
                  '$name, $said',
                )
              else
                (Text(name, maxLines: 1), null),
          ],
        );
      },
    );
  }

  // What a page is made of.

  /// A page of paper in the case, between the keys: a well with [child] in it.
  Widget _page(
    Widget child, {
    EdgeInsets padding = const EdgeInsets.all(KeycapSpacing.regular),
  }) => KeycapWell(
    page: true,
    child: StintRoom(
      padding: padding,
      child: _On(_Ground.card, child: child),
    ),
  );

  /// Rows alone in a well, to its edges.
  Widget _rows(Widget rows) =>
      KeycapWell(page: true, child: _On(_Ground.list, child: rows));

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) {
    final well = _page(
      child,
      padding: switch (kind) {
        StudioCard.picked => const EdgeInsets.symmetric(
          horizontal: KeycapSpacing.regular,
          vertical: KeycapSpacing.small,
        ),
        _ => const EdgeInsets.all(KeycapSpacing.regular),
      },
    );
    return kind == StudioCard.message
        ? ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SizedBox(width: double.infinity, child: well),
          )
        : well;
  }

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KeycapSpacing.medium,
    children: [
      _Heading(title, end: trailing),
      switch (child) {
        // These bring wells of their own.
        KeycapAccordion() || KeycapTable() => child,
        _ when context.widget is NeedsYou => child,
        // A task's comments stand on the page, each by itself.
        _ when context.findAncestorWidgetOfExactType<TaskPage>() != null =>
          child,
        // Rows, which keep room themselves.
        KeycapAnimatedRows() => _rows(child),
        _ => _page(
          child,
          padding: const EdgeInsets.symmetric(
            horizontal: KeycapSpacing.regular,
            vertical: KeycapSpacing.medium,
          ),
        ),
      },
    ],
  );

  /// Each question in a well of its own, with its answers' keys. The first is
  /// up: its keys are the lit ones.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : KeycapSpacing.medium),
    child: _Turn(up: first, child: _page(child)),
  );

  /// What a project is about lies beside its talk, clear of the window's edge.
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
              SizedBox(
                width: 320 + _Page.marginOf(context),
                child: PagePart(
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    padding: EdgeInsetsDirectional.only(
                      top: KeycapSpacing.small,
                      end: _Page.marginOf(context),
                      bottom: KeycapSpacing.extraLarge,
                    ),
                    child: side,
                  ),
                ),
              ),
            ],
          ),
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final list = _On.of(context) == _Ground.card
        ? _On(
            _Ground.list,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0) const KeycapDivider(),
                  row,
                ],
              ],
            ),
          )
        : KeycapListGroup(
            children: [for (final row in rows) _On(_Ground.list, child: row)],
          );
    return title == null
        ? list
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KeycapSpacing.small,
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
    final row = StintWholeRow(
      child: KeycapListTile(
        // A row's dots end where the words over the list do.
        style: act is! Row
            ? null
            : const KeycapStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.only(
                    start: KeycapSpacing.regular,
                    top: KeycapSpacing.small,
                    end: KeycapSpacing.regular - _PrintedKey.inset,
                    bottom: KeycapSpacing.small,
                  ),
                ),
              ),
        leading: leading,
        // What a long press does is part of the row, as its words are.
        title: switch (Text(title)) {
          final words when onHold == null => words,
          final words => Semantics(onLongPress: onHold, child: words),
        },
        maxTitleLines: titleLines,
        subtitle: facts == null ? null : Text(facts),
        maxSubtitleLines: factLines ?? 3,
        trailing: switch (end) {
          [] => null,
          [final one] => one,
          _ => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: KeycapSpacing.small,
            children: end,
          ),
        },
        showChevron: false,
        selected: selected,
        onTap: onPressed,
      ),
    );
    return Builder(
      key: key,
      builder: (context) => switch (_On.of(context)) {
        _Ground.list => row,
        // Its words begin where the card's do.
        _Ground.card => StintRow(
          reach: const EdgeInsets.symmetric(horizontal: KeycapSpacing.regular),
          row: row,
        ),
        _Ground.desk => _rows(row),
      },
    );
  }

  @override
  Widget line(BuildContext context) => const KeycapDivider();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => KeycapWell(
    radius: BorderRadius.circular(context.keycapTheme.radius(RawCorner.small)),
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
  ) => KeycapAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        KeycapDisclosure(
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
  }) => KeycapEmptyState(
    icon: Icon(sign == null ? LucideIcons.inbox : _signs[sign]),
    title: Text(title),
    message: stintText(body),
    action: act == null
        ? null
        : KeycapButton.accent(onPressed: onAct, child: Text(act)),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.medium,
        children: [
          KeycapSkeleton(height: 96),
          KeycapSkeleton(height: 96),
          KeycapSkeleton(height: 96),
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
  }) => KeycapStatusView(
    status: KeycapStatus.error,
    icon: const Icon(LucideIcons.cloudOff),
    title: Text(title),
    message: Text(help),
    action: KeycapButton(onPressed: onRetry, child: Text(context.words.retry)),
  );

  // What a person presses.

  /// The style of a button or a choice in a line of words [like] these: it is
  /// as large as they are.
  static KeycapStyle _inLine(TextStyle like) => KeycapStyle(
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: like.fontSize, height: like.height),
    ),
  );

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
    final key = _keyFor(
      context,
      label,
      onPressed,
      act: act,
      sign: sign,
      small: small,
    );
    return wide ? SizedBox(width: double.infinity, child: key) : key;
  }

  KeycapButton _keyFor(
    BuildContext context,
    String label,
    VoidCallback? onPressed, {
    StudioAct act = StudioAct.plain,
    Widget? sign,
    bool small = false,
  }) {
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label);
    return switch (act) {
      StudioAct.main => KeycapButton.accent(
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      // Its words begin and end where those over and under them do.
      StudioAct.quiet => KeycapButton.text(
        style: small
            ? _inLine(text(context).quiet)
                  .merge(KeycapButton.styleFrom(padding: EdgeInsets.zero))
            : null,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.plain when small => KeycapButton(
        style: _small(context),
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      _ => KeycapButton(
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
  }

  /// A smaller key with normal letters, 12 from its edges: what an agent offers
  /// to do.
  static KeycapStyle _small(BuildContext context) {
    final theme = context.keycapTheme;
    final walls = keycapWalls(theme, theme.controlHeight, KeycapStrength.half);
    return KeycapButton.styleFrom(
      padding: keycapLegendPadding(theme, math.max(4, 12 - walls.side)),
      minimumSize: const Size(0, 36),
      textStyle: const TextStyle(fontWeight: FontWeight.w400),
    );
  }

  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) =>
      _Answers(answers);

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
    final button = small || _On.of(context) != _Ground.desk
        ? _PrintedKey(
            _signs[sign]!,
            label: label,
            hint: hint,
            onPressed: onPressed,
          )
        : _Key(_signs[sign]!, label: label, hint: hint, onPressed: onPressed);
    return switch (badge) {
      (final count, final label) when count > 0 => Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          PositionedDirectional(
            top: -4,
            end: -4,
            child: Semantics(
              container: true,
              label: label,
              // The key under it takes the press.
              child: IgnorePointer(child: KeycapBadge(count: count)),
            ),
          ),
        ],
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
    final no = _keyFor(context, other.$1, other.$2);
    final yes = _keyFor(context, main.$1, main.$2, act: StudioAct.main);
    Widget whole(Widget key) => SizedBox(width: double.infinity, child: key);
    return KeycapKeyLine(
      keys: [no, yes],
      child: phone
          ? StintPair(
              first: whole(no),
              second: whole(yes),
              spacing: KeycapSpacing.medium,
            )
          : Wrap(
              alignment: WrapAlignment.end,
              spacing: KeycapSpacing.medium,
              runSpacing: KeycapSpacing.medium,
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
  }) => _Pressed(label, onPressed: onPressed, child: child);

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((option) => option.$1 == value).$2;
    return KeycapMenu(
      semanticLabel: label,
      entries: [
        for (final (option, name) in options)
          RawMenuEntry(
            label: name,
            checked: option == value,
            onPressed: () => onChanged(option),
          ),
      ],
      builder: (context, anchor) => Semantics(
        container: true,
        button: true,
        expanded: anchor.isOpen,
        label: '$label: $name',
        onTap: anchor.toggle,
        excludeSemantics: true,
        child: KeycapButton(
          style: KeycapButton.styleFrom(
            strength: KeycapStrength.low,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
            minimumSize: const Size(0, 36),
            textStyle: const TextStyle(fontWeight: FontWeight.w400),
          ),
          onPressed: anchor.toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Flexible(child: PickName(name)),
              const Icon(LucideIcons.chevronDown, size: 16),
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
  }) => KeycapSegmentedButton<T>(
    style: clears ? _inLine(text(context).reading) : null,
    semanticLabel: label,
    expand: wide ? true : null,
    emptySelectionAllowed: clears,
    segments: [
      for (final (value, name) in options)
        KeycapSegment(value: value, label: Text(name)),
    ],
    selected: {?value},
    onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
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
      padding: const EdgeInsets.symmetric(vertical: KeycapSpacing.small),
      child: Row(
        spacing: KeycapSpacing.regular,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KeycapSpacing.hairline,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          KeycapSwitch(
            semanticLabel: label,
            value: value,
            onChanged: onChanged,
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
  }) => KeycapSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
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
  }) => switch (remove) {
    (final said, final act) => KeycapChip(
      Text(label),
      selected: true,
      deleteLabel: said,
      onDeleted: act,
    ),
    null when on == null => KeycapButton(
      style: _small(context),
      onPressed: onPressed,
      child: Text(label),
    ),
    null => KeycapChip(
      Text(label),
      selected: on,
      onSelected: (_) => onPressed?.call(),
    ),
  };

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
    if (unit != null) {
      return KeycapInputGroup(
        labelText: label,
        controller: controller,
        suffixText: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return KeycapTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
      minLines: lines > 1
          ? lines
          : wraps
          ? 1
          : null,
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
      return KeycapField(
        labelText: label,
        errorText: error,
        mergeSemantics: false,
        child: KeycapRadioGroup<T>(
          semanticLabel: label,
          options: [...names.keys],
          labelOf: (value) => names[value]!,
          groupValue: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? KeycapCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : KeycapSelect<T>(
            well: true,
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                KeycapSelectItem(value: value, label: Text(name)),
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
        ? KeycapCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : KeycapTagInput<T>(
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
  }) => KeycapDatePicker(
    well: true,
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
  }) => KeycapDateRangePicker(
    well: true,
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
  }) => KeycapTimePicker(
    well: true,
    labelText: label,
    value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) => onChanged(time.hour * 60 + time.minute),
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KeycapSpacing.medium,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => KeycapField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => _BesideKeys(
    field: KeycapSearchField(
      hintText: hint,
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
  }) => KeycapPopover(
    semanticLabel: label,
    width: 440,
    align: RawPopoverAlign.end,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, anchor) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Key(_signs[sign]!, label: button, onPressed: anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) =>
        _On(_Ground.card, child: Builder(builder: builder)),
  );

  // A talk.

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context)
          .copyWith(top: KeycapSpacing.regular, bottom: KeycapSpacing.large);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context)
          .copyWith(top: KeycapSpacing.regular, bottom: KeycapSpacing.large),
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
  }) => KeycapFollowEnd(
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
  }) => _WriteField(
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
  }) => Row(
    spacing: KeycapSpacing.small,
    children: [
      Expanded(
        child: KeycapWell(
          radius: BorderRadius.circular(
            context.keycapTheme.radius(RawCorner.small),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              spacing: KeycapSpacing.small,
              children: [
                _PrintedKey(
                  LucideIcons.x,
                  label: context.words.cancel,
                  onPressed: onCancel,
                ),
                Expanded(child: KeycapSoundBars.recording(level)),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: KeycapSpacing.medium,
                  ),
                  child: Text(length, style: text(context).small),
                ),
              ],
            ),
          ),
        ),
      ),
      _SendKey(onPressed: onSend),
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
    return KeycapWell(
      page: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 16, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: KeycapSpacing.medium,
          children: [
            _Key(
              playing ? LucideIcons.pause : LucideIcons.play,
              label: playing ? w.pause : w.play,
              onPressed: onPlay,
            ),
            SizedBox(
              width: 160,
              child: KeycapSoundBars(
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
  }) => KeycapMessageBubble(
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
  }) =>
      KeycapArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      KeycapCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: KeycapButton.styleFrom(textStyle: text(context).reading),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => KeycapMeter.parts(
    [
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: switch (share.who) {
            final who? => _capOf(context, who),
            null => null,
          },
        ),
    ],
    // Over the bar the page says it in its own words.
    label: Semantics(label: label, child: const SizedBox.shrink()),
    total: left == null
        ? null
        : shares.fold<double>(0, (sum, share) => sum + share.minutes) + left.$1,
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    final wells = [
      for (final figure in figures)
        KeycapStat(
          label: figure.label,
          value: figure.value ?? w.duration(figure.minutes!),
          delta: figure.change == 0 ? null : w.duration(figure.change.abs()),
          deltaUp: figure.change > 0,
          detail: figure.change == 0 ? null : figure.beside,
          footnote: figure.change == 0 ? figure.note : null,
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
              170 * wells.length
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KeycapSpacing.medium,
                children: [for (final well in wells) Expanded(child: well)],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KeycapSpacing.medium,
              children: wells,
            ),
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
    Widget figure(int minutes) =>
        Text(minutes == 0 ? '–' : w.duration(minutes));
    return KeycapTable(
      columns: [
        KeycapTableColumn(Text(w.name), flex: 2),
        for (final project in projects)
          // A name of two words may stand on two lines.
          KeycapTableColumn(
            Text(c.projectName(project), maxLines: 2, textAlign: TextAlign.end),
            numeric: true,
          ),
        KeycapTableColumn(Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Text(c.personName(who)),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes)),
          ],
        [
          Text(w.everybody),
          for (final i in projects.indexed)
            figure(sum([for (final (_, minutes) in rows) minutes[i.$1]])),
          figure(sum([for (final (_, minutes) in rows) sum(minutes)])),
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
  }) => KeycapMeter(
    label: Text(names[now]),
    value: (now + 1) / names.length,
    valueLabel: Text(
      RawWidgetsLocalizations.of(context).tourStepLabel(now + 1, names.length),
    ),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      KeycapThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => KeycapSlideToConfirm(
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
  }) => KeycapDropZone(
    label: Text(label),
    hint: Text(takesDrops ? context.words.dropFiles : hint),
    buttonLabel: Text(context.words.addFiles),
    active: over,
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
  }) => _Board(
    label: label,
    columns: columns,
    canMove: canMove,
    onMove: onMove,
    onOpen: onOpen,
    card: card,
  );

  @override
  Widget lifted(BuildContext context, Widget child) => KeycapPanel(
    child: Padding(
      padding: const EdgeInsets.all(KeycapSpacing.regular),
      child: DefaultTextStyle(
        style: context.keycapTheme.textTheme.body,
        child: child,
      ),
    ),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final theme = context.keycapTheme, c = theme.colors;
    // The switch a card would be set on: the light comes up from under it.
    return KeycapWell(
      child: KeycapLit(
        lit: over,
        light: KeycapLight.floor,
        color: c.accent.top,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: text(context).heading
                .copyWith(color: shut ? c.textDisabled : c.text),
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
  }) => KeycapSwipeActions(
    key: key,
    endActions: [
      RawSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => KeycapSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => KeycapAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showKeycapToast(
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
  }) async {
    T? chosen;
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => KeycapMenu(
        semanticLabel: label,
        align: RawPopoverAlign.end,
        entries: [
          for (final choice in choices)
            RawMenuEntry(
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
      children: builder(context),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showKeycapDialog<T>(
    context: context,
    builder: (dialog) => KeycapDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          switch (act) {
            StudioAct.main => KeycapButton.accent(
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            ),
            StudioAct.danger => KeycapButton.accent(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            ),
            _ => KeycapButton(
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            ),
          },
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showKeycapImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showKeycapDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, first: first, onRemove: onRemove),
    );
  }
}
