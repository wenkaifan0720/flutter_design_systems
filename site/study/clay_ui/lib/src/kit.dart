part of '../stint_clay.dart';

/// Stint's pages in clay: things on a table. What is still to do is a piece
/// that stands up, what is done is pressed flat, and what one writes in is a
/// hollow. The accent is kept for the one thing to press.
class _ClayKit extends StudioKit {
  const _ClayKit();

  // Room.

  @override
  double get gutter => ClaySpacing.large;
  @override
  double get bare => ClaySpacing.tight;
  @override
  double get columnGap => ClaySpacing.regular;
  // A mark and the words after it stand as far apart in every list.
  @override
  double along(double gap) => gap == 10 ? 12 : gap;
  // In the report a teammate's face is as wide as a project's mark under it.
  @override
  double get faceOverMarks => 32;
  @override
  double get signInset => _Key.inset;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final theme = context.clayTheme, c = theme.colors, t = theme.textTheme;
    final quiet = t.secondary.copyWith(color: c.textSecondary);
    return StudioText(
      title: t.title.copyWith(color: c.text),
      name: t.label.copyWith(
        color: c.text,
        fontWeight: FontWeight.w600,
        fontVariations: clayWeight(FontWeight.w600),
      ),
      row: t.label.copyWith(color: c.text),
      body: t.body.copyWith(color: c.text),
      reading: t.secondary.copyWith(color: c.text),
      quiet: quiet,
      small: quiet.copyWith(
        fontSize: 13,
        height: 18 / 13,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.label.copyWith(color: c.text, fontSize: 14, height: 20 / 14),
      faint: c.textSecondary,
      good: c.success,
      goodGround: c.tint(ClayTint.mint).withValues(alpha: .6),
      bad: c.dangerText,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      ClayIconTile(
        tint: who == null ? null : _clayOf[who],
        child: this.sign(sign),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) {
    final (icon, tint) = _markOf(context, project);
    return ClayIconTile(
      size: small ? 32 : 44,
      tint: tint,
      child: Icon(icon, size: small ? 17 : 22),
    );
  }

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 12,
    child: ClaySurface(
      decoration: ClaySurfaceDecoration.raised(
        context.clayTheme.colors,
        color: _barColor(context, who),
        radius: 6,
      ).copyWith(shadowOpacity: 0),
    ),
  );

  Color _barColor(BuildContext context, String? who, [int i = 0]) =>
      claySliceColor(
        context.clayTheme.colors,
        who == null ? i : everybody.indexOf(who),
      );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      ClayWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      ClayBadge(count: count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => ClayCounter(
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
      ClayPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final style = context.clayTheme.textTheme.label;
    final quiet = TextStyle(color: context.clayTheme.colors.textSecondary);
    final counted = [
      if (views.counts case final counts?)
        for (final (i, name) in views.names.indexed)
          TextSpan(
            text: '$name ',
            children: [TextSpan(text: counts[i], style: quiet)],
          ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: views.label,
      child: LayoutBuilder(
        builder: (context, box) {
          final fits =
              counted.isNotEmpty &&
              widthOfAll(context, counted, style) + 26 * counted.length <=
                  box.maxWidth;
          return _Switch(
            wide: wide || context.isPhone,
            open: views.open,
            onChanged: views.onChanged,
            tabs: [
              for (final (i, name) in views.names.indexed)
                fits
                    ? Text.rich(counted[i], maxLines: 1)
                    : switch (views.badges[i]) {
                        (final count, final said) => _saying(
                          name,
                          said,
                          shown: '$name ${context.words.number(count)}',
                        ),
                        null => Text(name, maxLines: 1),
                      },
            ],
          );
        },
      ),
    );
  }

  /// Beside the dock.
  @override
  bool get newBesideBar => true;

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) {
    final slab = _slab(
      child,
      padding: switch (kind) {
        StudioCard.picked => const EdgeInsets.symmetric(
          horizontal: ClaySpacing.regular,
          vertical: ClaySpacing.small,
        ),
        _ => const EdgeInsets.all(ClaySpacing.roomy),
      },
    );
    return kind == StudioCard.message
        ? ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SizedBox(width: double.infinity, child: slab),
          )
        : slab;
  }

  Widget _slab(
    Widget child, {
    EdgeInsets padding = const EdgeInsets.all(ClaySpacing.roomy),
  }) => _Piece(
    child: StintRoom(
      padding: padding,
      child: _On(_Ground.card, child: child),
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
    spacing: ClaySpacing.medium,
    children: [
      _Heading(title, end: trailing),
      // These bring clay of their own.
      if (_Loose.of(context) ||
          // A task's comments: each is a piece.
          context.findAncestorWidgetOfExactType<TaskPage>() != null ||
          child is ClayAccordion ||
          child is ClayTable)
        child
      else
        // Its lines keep room over and under them.
        _slab(
          child,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpacing.roomy,
            vertical: ClaySpacing.medium,
          ),
        ),
    ],
  );

  /// Each question is a piece of its own, to be taken up and answered.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : _apart),
    child: _slab(child),
  );

  @override
  Widget settled(Widget list) => _Done(child: list);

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
                    child: StintRoom(
                      padding: EdgeInsetsDirectional.only(
                        top: ClaySpacing.small,
                        end: _Page.marginOf(context),
                        bottom: ClaySpacing.extraLarge,
                      ),
                      child: side,
                    ),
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
    final c = context.clayTheme.colors,
        onCard = _On.of(context) == _Ground.card;
    final list = _On(
      _Ground.list,
      child: Builder(
        builder: (context) => onCard
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in rows.indexed) ...[
                    if (i > 0) const ClayGroove(),
                    row,
                  ],
                ],
              )
            : ClayGroup(
                dividerIndent: ClayListTile.leadingExtent,
                style: _Done.of(context)
                    ? ClayStyle.from(
                        backgroundColor: Color.lerp(c.background, c.well, .55),
                        depth: 0,
                      )
                    : null,
                children: rows,
              ),
      ),
    );
    return title == null
        ? list
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ClaySpacing.small,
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
      child: ClayListTile(
        // A row's dots end where the words over the list do.
        style: act is! Row
            ? null
            : const ClayStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.only(
                    start: ClayListTile.inset,
                    end: ClayListTile.inset - _Key.inset,
                  ),
                ),
              ),
        leading: leading,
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
            spacing: ClaySpacing.small,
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
          reach: const EdgeInsets.symmetric(horizontal: ClayListTile.inset),
          row: row,
        ),
        _Ground.table => _Piece(done: _Done.of(context), child: row),
      },
    );
  }

  @override
  Widget line(BuildContext context) => const ClayGroove();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => ClayWell(
    radius: context.clayTheme.shapeScheme.corners.medium,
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
  ) => ClayAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        ClayDisclosure(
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
  }) => ClayStateView(
    state: ClayState.empty,
    icon: Icon(sign == null ? LucideIcons.inbox : _signs[sign]),
    title: Text(title),
    message: stintText(body),
    actions: [
      if (act != null) ClayButton.filled(onPressed: onAct, child: Text(act)),
    ],
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _apart,
        children: [
          ClaySkeleton(height: 96, radius: context.corners.large),
          ClaySkeleton(height: 96, radius: context.corners.large),
          ClaySkeleton(height: 96, radius: context.corners.large),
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
  }) => ClayStateView(
    state: ClayState.error,
    icon: const Icon(LucideIcons.cloudOff),
    title: Text(title),
    message: Text(help),
    actions: [ClayButton(onPressed: onRetry, child: Text(context.words.retry))],
  );

  // What a person presses.

  /// The style of a button or a choice in a line of words [like] these: it is
  /// as large as they are.
  static ClayStyle _inLine(TextStyle like) => ClayStyle(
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
    final style = small
        ? ClayStyle.from(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.regular,
              vertical: ClaySpacing.small,
            ),
          )
        : null;
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label);
    final button = switch (act) {
      StudioAct.main => ClayButton.filled(
        style: style,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => ClayButton.text(
        style: small ? _inLine(text(context).quiet).merge(style) : null,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      _ => ClayButton(
        style: style,
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
    return wide ? SizedBox(width: double.infinity, child: button) : button;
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
    // On a piece of clay a second ball would stand on the first.
    final button = _Key(
      _signs[sign]!,
      label: label,
      hint: hint,
      onPressed: onPressed,
      plain: small || _On.of(context) != _Ground.table,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => ClayBadge(
        count: count,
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
    return phone
        ? StintPair(first: no, second: yes, spacing: ClaySpacing.medium)
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: ClaySpacing.medium,
            runSpacing: ClaySpacing.medium,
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
    return ClayMenu(
      semanticLabel: label,
      alignEnd: true,
      items: [
        for (final (option, name) in options)
          ClayMenuItem(
            label: Text(name),
            icon: option == value
                ? const Icon(LucideIcons.check)
                : const SizedBox.square(dimension: 20),
            onPressed: () => onChanged(option),
          ),
      ],
      builder: (context, toggle, open) => Semantics(
        container: true,
        button: true,
        expanded: open,
        label: '$label: $name',
        onTap: toggle,
        excludeSemantics: true,
        child: ClayButton(
          style: ClayStyle.from(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
          ),
          onPressed: toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ClaySpacing.small,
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
  }) => clears
      ? ClayToggleGroup<T>(
          style: _inLine(text(context).reading),
          semanticLabel: label,
          multiSelectionEnabled: false,
          selected: {?value},
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
          toggles: [
            for (final (value, name) in options)
              ClayToggle(value: value, label: Text(name)),
          ],
        )
      : ClaySegmentedButton<T>(
          semanticLabel: label,
          expanded: wide,
          segments: [
            for (final (value, name) in options)
              ClaySegment(value: value, label: Text(name)),
          ],
          // Only a choice that clears may have none.
          selected: value ?? options.first.$1,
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
      padding: const EdgeInsets.symmetric(vertical: ClaySpacing.small),
      child: Row(
        spacing: ClaySpacing.regular,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ClaySpacing.hairline,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          ClaySwitch(semanticLabel: label, value: value, onChanged: onChanged),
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
  }) => ClaySlider(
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
  }) => remove == null
      ? ClayChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: on == null ? null : (_) => onPressed?.call(),
          onPressed: on == null ? onPressed : null,
        )
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: ClayChip(
            label: Text(label),
            selected: true,
            icon: const Icon(LucideIcons.x),
            onPressed: remove.$2,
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
    if (unit != null) {
      return ClayInputGroup(
        labelText: label,
        controller: controller,
        suffixText: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    if (lines > 1) {
      return ClayTextArea(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        minLines: lines,
        maxLines: most ?? 8,
        onChanged: onChanged,
      );
    }
    return ClayTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
      minLines: wraps ? 1 : null,
      maxLines: wraps ? 3 : 1,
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
      return ClayFormField(
        labelText: label,
        errorText: error,
        inset: false,
        mergeSemantics: false,
        child: ClayRadioGroup<T>(
          semanticLabel: label,
          options: [...names.keys],
          labelOf: (value) => names[value]!,
          groupValue: value,
          onChanged: onChanged,
        ),
      );
    }
    return type
        ? ClayCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : ClaySelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                ClaySelectItem(value: value, label: Text(name)),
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
        ? ClayCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            inset: false,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : ClayTagInput<T>(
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
  }) => ClayDatePicker(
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
  }) => ClayDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => ClayDateRange(start: value.start, end: end),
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
  }) => ClayTimeField(
    labelText: label,
    value: ClayTime(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ClaySpacing.medium,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => ClayFormField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => ClaySearchField(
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
  }) => ClayPopover(
    semanticLabel: label,
    width: 440,
    alignEnd: true,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, toggle, _) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Key(_signs[sign]!, label: button, onPressed: toggle)
        : this.button(context, button, toggle, sign: this.sign(sign)),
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
          .copyWith(top: ClaySpacing.regular, bottom: ClaySpacing.large);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context)
          .copyWith(top: ClaySpacing.regular, bottom: ClaySpacing.large),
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
  }) => ClayFollowEnd(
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
    spacing: ClaySpacing.small,
    children: [
      Expanded(
        child: ClayWell(
          radius: context.cornerOf(ClayMetrics.controlHeight / 2),
          child: Row(
            spacing: ClaySpacing.small,
            children: [
              _Key(
                LucideIcons.x,
                label: context.words.cancel,
                onPressed: onCancel,
                plain: true,
              ),
              Expanded(child: ClaySoundBars.recording(level)),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: ClayMetrics.fieldInset,
                ),
                child: Text(length, style: text(context).small),
              ),
            ],
          ),
        ),
      ),
      ClayIconButton.filled(
        tooltip: context.words.send,
        icon: const Icon(LucideIcons.arrowUp),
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
    return _Piece(
      radius: context.corners.large,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ClaySpacing.small,
          children: [
            _Key(
              playing ? LucideIcons.pause : LucideIcons.play,
              label: playing ? w.pause : w.play,
              onPressed: onPlay,
              plain: true,
            ),
            SizedBox(
              width: 160,
              child: ClaySoundBars(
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
  }) => ClayMessageBubble(
    // Maya speaks in her own clay.
    style: own
        ? ClayStyle.from(
            backgroundColor: context.clayTheme.colors.tint(_clayOf['maya']!),
          )
        : null,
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
  }) => ClayArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      ClayCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: ClayStyle.from(textStyle: text(context).reading),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => ClayMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _barColor(context, share.who, i),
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
    final pieces = [
      for (final figure in figures)
        ClayStat(
          label: figure.label,
          value: figure.value ?? w.duration(figure.minutes!),
          change: figure.change == 0 ? null : w.duration(figure.change.abs()),
          trend: figure.change == 0
              ? null
              : figure.change > 0
              ? RawStatTrend.up
              : RawStatTrend.down,
          comparison: figure.change == 0 ? null : figure.beside,
          footnote: figure.change == 0 ? figure.note : null,
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
              170 * pieces.length
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _apart,
                children: [for (final piece in pieces) Expanded(child: piece)],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _apart,
              children: pieces,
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
    return ClayTable(
      columns: [
        ClayTableColumn(w.name, flex: 2),
        for (final project in projects)
          ClayTableColumn(c.projectName(project), numeric: true),
        ClayTableColumn(w.total, numeric: true),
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
  }) => ClayMeter(
    label: Text(names[now]),
    value: (now + 1) / names.length,
    valueText: RawWidgetsLocalizations.of(context)
        .tourStepLabel(now + 1, names.length),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      ClayThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => ClaySlideToConfirm(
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
  }) => ClayFileDrop(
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
    final theme = context.clayTheme;
    return ClaySurface(
      decoration: ClaySurfaceDecoration.floating(
        theme.colors,
        radius: theme.shapeScheme.corners.large,
      ),
      child: Padding(
        padding: const EdgeInsets.all(ClaySpacing.regular),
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
    final c = context.clayTheme.colors;
    return AnimatedClaySurface(
      decoration: ClaySurfaceDecoration.well(
        c,
        color: over ? c.accent : null,
        radius: context.corners.large - 2,
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).heading.copyWith(
            color: over
                ? c.onAccent
                : shut
                ? c.textDisabled
                : c.text,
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
  }) => ClaySwipeRow(
    key: key,
    endActions: [
      ClaySwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => ClaySwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => Builder(
    builder: (context) => ClayAnimatedRows<T>(
      items: items,
      keyOf: keyOf,
      // Questions keep their room themselves.
      spacing: _Loose.of(context) && items is! List<Need> ? _apart : 0,
      itemBuilder: builder,
    ),
  );

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showClayToast(context, text, actionLabel: act?.$1, onAction: act?.$2);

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
      menu: (context, builder) => ClayMenu(
        semanticLabel: label,
        alignEnd: menuAlign(anchor) == RawPopoverAlign.end,
        items: [
          for (final choice in choices)
            ClayMenuItem(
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

  // Clay's menu keeps its own.
  static final _unused = MenuController();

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
  }) => showClayDialog<T>(
    context: context,
    builder: (dialog) => ClayDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          ClayDialogAction(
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
  ) => showClayImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showClayDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, first: first, onRemove: onRemove),
    );
  }
}
