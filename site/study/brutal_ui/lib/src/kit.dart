part of '../stint_brutal.dart';

/// Stint's pages printed on one ruled sheet: every page is cells that share
/// their rules, to the window's edges, and its words are its ornament. The
/// colour is kept for what waits for Maya; once she has answered, the page is
/// ink on paper. A style with corners of its own cuts the sheet up into pieces.
class _BrutalKit extends StudioKit {
  const _BrutalKit({
    required this.cut,
    required this.margin,
    required this.shadow,
  });

  /// Whether the sheet is cut up: its cells are pieces with room between them.
  final bool cut;

  /// How far a page's words stand in from its edge.
  final double margin;

  /// How far a piece's shadow reaches past it.
  final double shadow;

  /// The room a cell keeps round its words.
  EdgeInsets room(BuildContext context) => EdgeInsets.symmetric(
    horizontal: cut ? BrutalSpacing.regular : margin,
    vertical: context.isPhone || cut
        ? BrutalSpacing.regular
        : BrutalSpacing.large,
  );

  // Room.

  @override
  double get gutter =>
      cut ? math.max(BrutalSpacing.regular, shadow + BrutalSpacing.medium) : 0;
  @override
  double apart(double gap) => cut ? super.apart(gap) : 0;
  @override
  double get bare => cut ? BrutalSpacing.tight : margin;
  @override
  double get columnGap => BrutalSpacing.regular;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final theme = context.brutalTheme, c = theme.colors, t = theme.textTheme;
    final quiet = t.secondary.copyWith(color: c.textMuted);
    return StudioText(
      title: t.title.copyWith(color: c.foreground),
      name: t.label.copyWith(color: c.foreground, fontWeight: FontWeight.w700),
      row: t.label.copyWith(color: c.foreground, fontWeight: FontWeight.w500),
      body: t.body.copyWith(color: c.foreground),
      reading: t.secondary.copyWith(color: c.foreground),
      quiet: quiet,
      small: quiet.copyWith(
        fontSize: 13,
        height: 18 / 13,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.label.copyWith(
        color: c.foreground,
        fontSize: 14,
        height: 20 / 14,
      ),
      faint: c.textMuted,
      // In ink, as everything: the colour is for what waits.
      good: c.foreground,
      goodGround: c.foreground.withValues(alpha: .12),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(size: 36, child: this.sign(sign, size: 20));

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _Tile(
    size: small ? 28 : 40,
    child: Icon(_signOf(context, project), size: small ? 16 : 22),
  );

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 14,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _shadeOf(context, who),
        border: Border.all(
          color: context.brutalTheme.colors.foreground,
          width: 1.5,
        ),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      _Mark(state, size: size ?? 20, label: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => Builder(
    // In the ink of the ground it stands on.
    builder: (context) => BrutalCounter(
      value: value,
      format: (value) => context.words.number(value.round()),
      textStyle: _Heading.styleOf(context),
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
      BrutalPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      cut ? EdgeInsets.symmetric(horizontal: margin) : EdgeInsets.zero;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Tabs(
        label: views.label,
        open: views.open,
        onChanged: views.onChanged,
        tabs: [
          for (final (i, name) in views.names.indexed)
            (name, views.counts?[i], views.badges[i]),
        ],
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) {
    final waits = switch (context.widget) {
      MessageCard(:final message) => context.crew.needs.any(
        (need) => need is CardNeed && need.message == message,
      ),
      _ => false,
    };
    return switch (kind) {
      // In a talk it is pasted among the words.
      StudioCard.message => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: SizedBox(
          width: double.infinity,
          child: _Pasted(waits: waits, child: child),
        ),
      ),
      StudioCard.offer => _Pasted(child: child),
      StudioCard.picked => _Cell(
        padding: EdgeInsets.symmetric(
          horizontal: room(context).left,
          vertical: BrutalSpacing.small,
        ),
        child: child,
      ),
      // What the agent asks is on the colour, under who asks it.
      StudioCard.agent => switch (child) {
        Column(children: [final who, final NeedBody asked]) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gutter,
          children: [
            _Cell(child: who),
            _Cell(ground: _Ground.waits, child: asked),
          ],
        ),
        _ => _Cell(child: child),
      },
      _ => _Cell(child: child),
    };
  }

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    // The questions bring their ground themselves.
    if (context.widget is NeedsYou) {
      return _Needs(title: title, count: trailing, child: child);
    }
    // A task's comments stand on the page, each by itself.
    final loose = context.findAncestorWidgetOfExactType<TaskPage>() != null;
    final heading = _Heading(title, end: trailing);
    if (child is BrutalAnimatedRows) return _titled(context, heading, child);
    return cut
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: BrutalSpacing.medium,
            children: [
              heading,
              if (loose || child is BrutalAccordion || child is BrutalTable)
                child
              else
                _Cell(child: child),
            ],
          )
        : _Cell(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BrutalSpacing.regular,
              children: [heading, child],
            ),
          );
  }

  /// Rows under their title, to the sides of a cell.
  Widget _titled(BuildContext context, Widget? title, Widget rows) => cut
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.medium,
          children: [
            ?title,
            _Cell(rows: true, child: rows),
          ],
        )
      : _Cell(
          rows: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: margin,
                    vertical: BrutalSpacing.medium,
                  ),
                  child: title,
                ),
                const BrutalRule(),
              ],
              rows,
            ],
          ),
        );

  /// Each question on the colour, a rule over it.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => cut
      ? Padding(
          padding: EdgeInsets.only(bottom: last ? 0 : gutter),
          child: _Cell(ground: _Ground.waits, child: child),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrutalRule(),
            _InCell(
              true,
              child: StintRoom(padding: room(context), child: child),
            ),
          ],
        );

  /// The question in the largest words of the page.
  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: BrutalSpacing.medium,
          children: [
            Expanded(
              // In the ink of the ground it stands on.
              child: Builder(
                builder: (context) =>
                    Text(question, style: _Heading.styleOf(context)),
              ),
            ),
            _AtEnd(child: open),
          ],
        ),
        const SizedBox(height: BrutalSpacing.small),
        Row(
          spacing: BrutalSpacing.small,
          children: [
            _Face(who, size: 24),
            Expanded(child: Facts(facts)),
          ],
        ),
        const SizedBox(height: BrutalSpacing.regular),
        body,
      ],
    );
  }

  /// What a project is about lies beside its talk, clear of the window's edge.
  @override
  Widget beside(Widget first, Widget second, {(int, int) shares = (1, 1)}) =>
      _Beside(first, second, shares: shares);

  @override
  Widget over(Widget words, Widget act) => Builder(
    builder: (context) => _Cell(
      padding: EdgeInsets.symmetric(
        horizontal: room(context).left,
        vertical: BrutalSpacing.medium,
      ),
      // Enlarged, the button stands under the words.
      child: RawBesideOrUnder(
        spacing: BrutalSpacing.medium,
        underSpacing: BrutalSpacing.medium,
        end: act,
        child: words,
      ),
    ),
  );

  @override
  Widget controls(BuildContext context, Widget child) => cut
      ? child
      : _Cell(
          padding: EdgeInsets.symmetric(
            horizontal: margin,
            vertical: BrutalSpacing.medium,
          ),
          child: child,
        );

  /// What a project is about, or a task's fields, on a part of the sheet of its
  /// own, down to the foot of the window.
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
        ? _Beside(body, side, width: 360)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: PagePart(child: body)),
              if (!cut) const BrutalRule(vertical: true),
              SizedBox(
                width: 340 + (cut ? margin : 0),
                child: PagePart(
                  child: SingleChildScrollView(
                    padding: cut
                        ? EdgeInsetsDirectional.only(
                            top: BrutalSpacing.regular,
                            end: margin,
                            bottom: BrutalSpacing.extraLarge,
                          )
                        : EdgeInsets.zero,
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
    final ruled = _Ruled(rows);
    final heading = title == null
        ? null
        : _Heading(title, end: stintText(aside), small: true);
    return Builder(
      builder: (context) => _InCell.of(context) == null
          ? _titled(context, heading, ruled)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BrutalSpacing.small,
              children: [?heading, ruled],
            ),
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
    return Builder(
      key: key,
      builder: (context) {
        final padded = _InCell.of(context) ?? false;
        final side = cut ? BrutalSpacing.regular : margin;
        final row = StintWholeRow(
          child: BrutalListTile(
            style: BrutalStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  side,
                  BrutalSpacing.medium,
                  // A row's dots end where its words over the list do.
                  side - (act is Row ? _AtEnd.inset : 0),
                  BrutalSpacing.medium,
                ),
              ),
              minimumSize: const WidgetStatePropertyAll(Size(0, 64)),
            ),
            // It begins where the words over it do.
            leading: leading == null
                ? null
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: leading,
                  ),
            leadingSize: 36,
            // What a long press does is part of the row, as its words are.
            title: switch (Text(
              title,
              maxLines: titleLines,
              overflow: TextOverflow.ellipsis,
            )) {
              final words when onHold == null => words,
              final words => Semantics(onLongPress: onHold, child: words),
            },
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
              _ => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: BrutalSpacing.small,
                children: end,
              ),
            },
            showChevron: false,
            selected: selected,
            onTap: onPressed,
          ),
        );
        // Its words begin where the cell's do.
        return padded
            ? StintRow(
                reach: EdgeInsets.symmetric(horizontal: side),
                row: row,
              )
            : row;
      },
    );
  }

  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) {
    final row = super.atWork(
      context,
      who: who,
      title: title,
      facts: facts,
      time: time,
      onPressed: onPressed,
    );
    return context.crew.atWork.firstOrNull?.who == who
        ? row
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const BrutalRule(), row],
          );
  }

  @override
  double get signInset => _AtEnd.inset;

  @override
  Widget line(BuildContext context) => const BrutalRule();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final theme = context.brutalTheme;
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: theme.colors.surface,
        border: theme.ruleColor,
        foreground: theme.colors.foreground,
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => Builder(
    builder: (context) => cut || _InCell.of(context) != null
        ? _Terms(terms)
        : _Cell(child: _Terms(terms)),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => BrutalAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        BrutalDisclosure(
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
  }) => _bareCell(
    BrutalStateView(
      state: BrutalState.empty,
      icon: Icon(sign == null ? LucideIcons.inbox : _signs[sign]),
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          BrutalButton.filled(onPressed: onAct, child: Text(act)),
      ],
    ),
  );

  /// A part that stands on the sheet with nothing round it.
  Widget _bareCell(Widget child) => Builder(
    builder: (context) => _InCell.of(context) == null && !cut
        ? Padding(padding: room(context), child: child)
        : child,
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: _bareCell(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.regular,
          children: [
            BrutalSkeleton(height: 96),
            BrutalSkeleton(height: 96),
            BrutalSkeleton(height: 96),
          ],
        ),
      ),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => _bareCell(
    BrutalStateView(
      state: BrutalState.error,
      icon: const Icon(LucideIcons.cloudOff),
      title: Text(title),
      message: Text(help),
      actions: [
        BrutalButton(onPressed: onRetry, child: Text(context.words.retry)),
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
    final button = _Act(
      label,
      onPressed: onPressed,
      act: act,
      sign: sign,
      small: small,
    );
    return wide ? SizedBox(width: double.infinity, child: button) : button;
  }

  @override
  Widget run(List<Widget> buttons) => Builder(
    builder: (context) {
      final apart = _apart(context);
      return Wrap(spacing: apart, runSpacing: apart, children: buttons);
    },
  );

  /// A button among a cell's words, whose fellow has room beside it.
  static const _small = BrutalStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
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
    final button = _Sign(
      _signs[sign]!,
      label: label,
      hint: hint,
      plain: small,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          PositionedDirectional(
            top: -6,
            end: -6,
            child: Semantics(
              container: true,
              label: label,
              // The button under it takes the press.
              child: IgnorePointer(child: _Count(count, label: '')),
            ),
          ),
        ],
      ),
      // It ends the line of the search.
      _ when sign == StudioSign.filters => _AtEnd(child: button),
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
    return phone
        ? StintPair(first: no, second: yes, spacing: _apart(context))
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: _apart(context),
            runSpacing: _apart(context),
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
    return BrutalMenu(
      semanticLabel: label,
      alignEnd: true,
      items: [
        for (final (option, name) in options)
          BrutalMenuItem(
            label: Text(name),
            icon: option == value
                ? const Icon(LucideIcons.check)
                : const SizedBox.square(dimension: 20),
            onPressed: () => onChanged(option),
          ),
      ],
      // Its shadow keeps off the rules over and under it.
      builder: (context, toggle, open) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Semantics(
          container: true,
          button: true,
          expanded: open,
          label: '$label: $name',
          onTap: toggle,
          excludeSemantics: true,
          child: BrutalButton(
            style: _small,
            onPressed: toggle,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: BrutalSpacing.small,
              children: [
                Flexible(child: PickName(name)),
                const Icon(LucideIcons.chevronDown, size: 18),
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
  }) => clears
      ? BrutalToggleGroup<T>(
          // It stands in a line of small words.
          style: BrutalStyle(
            textStyle: WidgetStatePropertyAll(
              context.brutalTheme.textTheme.secondary.copyWith(
                color: null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          semanticLabel: label,
          multiSelectionEnabled: false,
          options: [for (final (value, _) in options) value],
          labelOf: (value) => options.firstWhere((o) => o.$1 == value).$2,
          selected: {?value},
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
        )
      : BrutalSegmentedButton<T>(
          semanticLabel: label,
          expand: wide ? true : null,
          segments: [
            for (final (value, name) in options)
              BrutalSegment(value: value, label: Text(name)),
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
      padding: const EdgeInsets.symmetric(vertical: BrutalSpacing.small),
      child: Row(
        spacing: BrutalSpacing.regular,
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
          BrutalSwitch(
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
  }) => BrutalSlider(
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
  }) => switch (remove) {
    (final said, final act) => Semantics(
      container: true,
      button: true,
      label: said,
      onTap: act,
      excludeSemantics: true,
      child: BrutalChip(
        label: Text(label),
        selected: true,
        icon: const Icon(LucideIcons.x),
        onSelected: (_) => act(),
      ),
    ),
    null when on == null => _Act(label, onPressed: onPressed, small: true),
    null => BrutalChip(
      label: Text(label),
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
      return BrutalInputGroup(
        labelText: label,
        controller: controller,
        after: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return BrutalTextField(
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
      return BrutalFormField(
        labelText: label,
        errorText: error,
        mergeSemantics: false,
        child: _Radios<T>(
          semanticLabel: label,
          options: [...names.keys],
          labelOf: (value) => names[value]!,
          groupValue: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? BrutalCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : BrutalSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                BrutalSelectItem(value: value, label: Text(name)),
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
        ? BrutalCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : BrutalTagInput<T>(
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
  }) => BrutalDatePicker(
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
  }) => BrutalDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => BrutalDateRange(start: value.start, end: end),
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
  }) => BrutalFormField(
    labelText: label,
    mergeSemantics: false,
    child: BrutalTimePicker(
      semanticLabel: label,
      value: BrutalTime(hour: minute ~/ 60, minute: minute % 60),
      onChanged: (time) => onChanged(time.hour * 60 + time.minute),
    ),
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => LayoutBuilder(
    // Its times are wheels: two stand beside each other where there is room.
    builder: (context, box) =>
        box.maxWidth < 440 || fields.any((field) => field is! BrutalFormField)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: BrutalSpacing.regular,
            children: fields,
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: BrutalSpacing.regular,
            children: [for (final field in fields) Expanded(child: field)],
          ),
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => BrutalFormField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => BrutalSearchField(
    hintText: hint,
    semanticLabel: label,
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
  }) => BrutalPopover(
    semanticLabel: label,
    width: 440,
    alignEnd: true,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, toggle, _) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Sign(_signs[sign]!, label: button, onPressed: toggle)
        : this.button(context, button, toggle, sign: this.sign(sign)),
    content: (context, _) => _InCell(true, child: Builder(builder: builder)),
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
      EdgeInsets.symmetric(horizontal: margin, vertical: BrutalSpacing.large);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: talkPadding(context, beside: false),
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
  }) => BrutalFollowEnd(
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
  }) => _WriteLine(
    field: well(
      context,
      SizedBox(
        height: context.brutalTheme.controlHeight - 4,
        child: Row(
          spacing: BrutalSpacing.small,
          children: [
            _Sign(
              LucideIcons.x,
              label: context.words.cancel,
              onPressed: onCancel,
              plain: true,
            ),
            Expanded(child: BrutalSoundBars.recording(level)),
            Text(length, style: text(context).small),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: BrutalSpacing.tight),
    ),
    act: _SendButton(onPressed: onSend),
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
    return _Pasted(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: BrutalSpacing.small,
        children: [
          _Sign(
            playing ? LucideIcons.pause : LucideIcons.play,
            label: playing ? w.pause : w.play,
            onPressed: onPlay,
            plain: true,
          ),
          SizedBox(
            width: 160,
            child: BrutalSoundBars(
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

  // On the whole sheet a page has no margin of its own.
  @override
  Widget threadAlone(BuildContext context, Widget thread) =>
      cut ? thread : Padding(padding: room(context), child: thread);

  @override
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  }) {
    final c = context.brutalTheme.colors;
    return BrutalMessageBubble(
      // Maya's own words are in ink.
      style: own
          ? BrutalStyle(
              backgroundColor: WidgetStatePropertyAll(c.foreground),
              foregroundColor: WidgetStatePropertyAll(c.paper),
            )
          : null,
      text: text,
      side: own ? RawChatSide.outgoing : RawChatSide.incoming,
      position: position,
      sender: sender,
      time: time,
      status: status,
    );
  }

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) =>
      BrutalArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      BrutalCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: BrutalStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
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
  }) => BrutalMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _shadeOf(context, share.who, i),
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
    return LayoutBuilder(
      builder: (context, box) => _Grid(
        across:
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                180 * figures.length
            ? figures.length
            : 1,
        [
          for (final figure in figures)
            _Figure(
              label: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              note: figure.change == 0
                  ? figure.note
                  : [
                      '${figure.change > 0 ? '+' : '−'}'
                          '${w.duration(figure.change.abs())}',
                      ?figure.beside,
                    ].join(' '),
            ),
        ],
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
    String figure(int minutes) => minutes == 0 ? '–' : w.duration(minutes);
    return BrutalTable(
      columns: [
        BrutalTableColumn(w.name, flex: 2),
        for (final project in projects)
          BrutalTableColumn(c.projectName(project), numeric: true),
        BrutalTableColumn(w.total, numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            c.personName(who),
            for (final minutes in minutes) figure(minutes),
            figure(sum(minutes)),
          ],
        [
          w.everybody,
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
  }) => BrutalMeter(
    label: Text(names[now]),
    value: (now + 1) / names.length,
    cells: names.length,
    valueText: RawWidgetsLocalizations.of(context)
        .tourStepLabel(now + 1, names.length),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      BrutalThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => BrutalSlideToConfirm(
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
  }) => BrutalFileDrop(
    labelText: label,
    hintText: takesDrops ? context.words.dropFiles : hint,
    buttonLabel: context.words.addFiles,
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
  Widget lifted(BuildContext context, Widget child) {
    final theme = context.brutalTheme;
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: theme.colors.surface,
        border: theme.ruleColor,
        foreground: theme.colors.foreground,
        shadow: theme.shadowColor,
        depth: 2,
      ),
      child: Padding(
        padding: const EdgeInsets.all(BrutalSpacing.regular),
        child: DefaultTextStyle(style: theme.textTheme.body, child: child),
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
    final theme = context.brutalTheme, c = theme.colors;
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: over ? c.foreground : c.surface,
        border: shut ? c.disabled : theme.ruleColor,
        foreground: c.foreground,
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).heading.copyWith(
            color: over
                ? c.paper
                : shut
                ? c.disabled
                : null,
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
  }) => BrutalSwipeRow(
    key: key,
    endActions: [
      BrutalSwipeAction(
        label: Text(label),
        icon: sign(StudioSign.delete),
        isDestructiveAction: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => BrutalSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => BrutalAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  // Brutalism's menu keeps its own.
  static final _unused = MenuController();

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showBrutalToast(context, text, actionLabel: act?.$1, onAction: act?.$2);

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
      menu: (context, builder) => BrutalMenu(
        semanticLabel: label,
        alignEnd: menuAlign(anchor) == RawPopoverAlign.end,
        items: [
          for (final choice in choices)
            BrutalMenuItem(
              label: Text(choice.label),
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
        builder: (context, toggle, open) => builder(
          context,
          RawOverlayAnchor(
            controller: _unused,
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
  }) => showBrutalDialog<T>(
    context: context,
    builder: (dialog) => BrutalDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          BrutalDialogAction(
            label: Text(label),
            isDefaultAction: act == StudioAct.main,
            isDestructiveAction: act == StudioAct.danger,
            onPressed: () => Navigator.pop(dialog, value),
          ),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showBrutalImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showBrutalDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, first: first, onRemove: onRemove),
    );
  }
}
