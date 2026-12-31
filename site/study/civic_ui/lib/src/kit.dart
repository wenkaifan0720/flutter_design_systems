part of '../stint_civic.dart';

/// Stint's pages as a public service: what is asked, one question at a time
/// and in full words, what was answered and what happens next. White cards on
/// the page, links underlined, one filled button for the answer that finishes.
class _CivicKit extends StudioKit {
  const _CivicKit();

  // Room.

  // Civic's steps are fours.
  @override
  double along(double gap) => gap == 10 ? CivicSpacing.s12 : gap;
  @override
  double get gutter => CivicSpacing.s32;
  // Three choices have room beside each other in it.
  @override
  double get fieldsWidth => 400;
  @override
  double apart(double gap) => CivicSpacing.s24;
  @override
  double get bare => 0;
  @override
  double get columnGap => CivicSpacing.s12;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.civicTheme, c = context.civicText;
    final quiet = c.bodySmall;
    return StudioText(
      title: c.headingM,
      name: c.headingS,
      row: c.headingS,
      body: c.body,
      reading: quiet.copyWith(color: t.textPrimary),
      quiet: quiet,
      small: quiet.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      heading: quiet.copyWith(
        color: t.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      faint: t.textSecondary,
      good: t.success,
      goodGround: t.success.withValues(alpha: .14),
      bad: t.danger,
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
        border: Border.all(color: context.civicTheme.border),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      CivicWorkMark(state: state, size: size ?? 24, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => CivicCounter(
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
      title: title,
      back: back,
      acts: acts,
      scroll: scroll,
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
    mark: mark,
    title: title,
    facts: context.isPhone ? facts.lastOrNull : facts.join(context.words.dot),
    back: back,
    acts: [?act],
    under: views.names.length > 1 ? this.views(context, views) : null,
    scroll: scroll,
    bleeds: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      CivicPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => EdgeInsets.symmetric(
    horizontal: context.isPhone
        ? CivicSpacing.s16
        : MediaQuery.sizeOf(context).width < 1200
        ? CivicSpacing.s24
        : CivicSpacing.s32,
  );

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

  /// What a project is about scrolls by itself beside the talk, to the page's
  /// margin.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => side == null || body is! TalkView
      ? super.sided(
          context,
          page: page,
          together: together,
          body: body,
          side: side,
        )
      : page(
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: _widest + margins(context).horizontal,
              ),
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: PagePart(child: body)),
                    SizedBox(
                      // What a talk at its widest leaves, up to the margin.
                      width: math.max(
                        340 + margins(context).right,
                        box.maxWidth - talkWidth - margins(context).horizontal,
                      ),
                      child: PagePart(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.only(
                            top: CivicSpacing.s24,
                            end: margins(context).right,
                            bottom: CivicSpacing.s32,
                          ),
                          child: side,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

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
      StudioCard.message => _Card(waits: waits, child: child),
      StudioCard.picked => _Card(
        padding: const EdgeInsets.all(CivicSpacing.s12),
        child: child,
      ),
      StudioCard.agent => _Card(
        waits:
            child is Column && child.children.any((part) => part is NeedBody),
        child: child,
      ),
      _ => _Card(child: child),
    };
  }

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    // A task's comments and what folds stand on the page as they are.
    final loose = context.findAncestorWidgetOfExactType<TaskPage>() != null;
    return _Section(
      title,
      // The slider says its value itself.
      end: title == context.words.weekTarget ? null : trailing,
      child: child is CivicAnimatedRows
          ? _Card(rows: true, child: child)
          : loose || child is CivicAccordion || child is _HoursTable
          ? child
          : _Card(child: child),
    );
  }

  /// What a project is about lies beside its talk, clear of the window's edge.
  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final ruled = _Ruled(rows);
    return Builder(
      builder: (context) {
        final part = _InCard.of(context) == null
            ? _Card(rows: true, child: ruled)
            : ruled;
        return title == null
            ? part
            : _Section(title, end: stintText(aside), child: part);
      },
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
  }) => _Row(
    key: key,
    leading: leading,
    title: title,
    titleLines: titleLines,
    facts: facts,
    factLines: factLines ?? 3,
    trailing: trailing,
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  @override
  double get signInset => _AtEnd.inset;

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
            children: [const _Rule(), row],
          );
  }

  @override
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.background,
        shape: t.shapeScheme.corners
            .border(RawCorner.small)
            .copyWith(side: BorderSide(color: t.border, width: 2)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => Builder(
    builder: (context) => _InCard.of(context) == null
        ? _Card(child: _Terms(terms))
        : _Terms(terms),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => CivicAccordion(
    sections: [
      for (final fold in folds)
        CivicAccordionSection(
          title: fold.title,
          summary: fold.facts,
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
  }) => CivicEmptyState(
    title: Text(title),
    actions: [
      if (act != null)
        CivicButton(expand: false, onPressed: onAct, child: Text(act)),
    ],
    children: [if (body != null) Text(body)],
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CivicSpacing.s16,
        children: [
          CivicSkeletonBlock(height: 96),
          CivicSkeletonBlock(height: 96),
          CivicSkeletonBlock(height: 96),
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
  }) => CivicErrorState(
    title: Text(title),
    message: Text(help),
    onRetry: onRetry,
    retryLabel: context.words.retry,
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
  }) => _Act(
    label,
    onPressed: onPressed,
    act: act,
    sign: sign,
    small: small,
    wide: wide,
  );

  @override
  Widget run(List<Widget> buttons) => Wrap(
    spacing: CivicSpacing.s12,
    runSpacing: CivicSpacing.s12,
    children: buttons,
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
      onPressed: onPressed,
    );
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

  // What finishes comes first, where one reads from.
  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.isPhone;
    final yes = button(
      context,
      main.$1,
      main.$2,
      act: StudioAct.main,
      wide: phone,
    );
    final no = button(context, other.$1, other.$2, wide: phone);
    return phone
        ? StintPair(first: yes, second: no, spacing: CivicSpacing.s12)
        : run([yes, no]);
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
    return CivicMenu<int>(
      semanticLabel: label,
      align: RawPopoverAlign.end,
      onSelected: (i) => onChanged(options[i].$1),
      items: [
        for (final (i, (option, name)) in options.indexed)
          CivicMenuItem(
            value: i,
            label: name,
            icon: option == value
                ? const Icon(LucideIcons.check)
                : const SizedBox.square(dimension: 20),
          ),
      ],
      // Its edge keeps off the rules over and under it.
      builder: (context, anchor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
        child: Semantics(
          container: true,
          button: true,
          expanded: anchor.isOpen,
          label: '$label: $name',
          onTap: anchor.toggle,
          excludeSemantics: true,
          child: CivicButton.secondary(
            expand: false,
            onPressed: anchor.toggle,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                Flexible(child: PickName(name)),
                const Icon(LucideIcons.chevronDown, size: 20),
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
  }) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: clears
        ? Wrap(
            spacing: CivicSpacing.s8,
            runSpacing: CivicSpacing.s8,
            children: [
              for (final (option, name) in options)
                CivicChip(
                  label: Text(name),
                  selected: option == value,
                  onSelected: (on) => onChanged(on ? option : null),
                ),
            ],
          )
        : CivicSegmentedControl<T>(
            segments: [
              for (final (value, name) in options)
                CivicSegment(value: value, label: name),
            ],
            value: value,
            onChanged: onChanged,
          ),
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
      padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
      child: Row(
        spacing: CivicSpacing.s16,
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
          MergeSemantics(
            child: Semantics(
              label: label,
              child: CivicSwitch(value: value, onChanged: onChanged),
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
  }) => MergeSemantics(
    child: Semantics(
      label: label,
      child: CivicSlider(
        value: value,
        min: min,
        max: max,
        // A step is a whole one.
        divisions: (max - min).round(),
        valueLabel: say,
        showLimits: false,
        onChanged: onChanged,
      ),
    ),
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => switch (remove) {
    (final said, final act) => CivicChip.removable(
      label: Text(label),
      deleteLabel: said,
      onDeleted: act,
    ),
    null when on == null => _Act(label, onPressed: onPressed, small: true),
    null => CivicChip(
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
      return CivicTextField(
        labelText: label,
        controller: controller,
        suffix: Text(unit),
        widthInCharacters: 6,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return CivicTextField(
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
      return CivicRadioGroup<T>(
        labelText: label,
        errorText: error,
        groupValue: value,
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: [
          for (final (value, name) in options)
            CivicRadio<T>(value: value, labelText: name),
        ],
      );
    }
    return type
        ? CivicCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            onSelected: onChanged,
          )
        : CivicSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                CivicSelectItem(value: value, label: name),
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
        ? CivicCheckboxGroup<T>(
            labelText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : CivicMultiSelect<T>(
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
  }) => CivicDatePicker(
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
  }) => CivicDateRangePicker(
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
  }) => CivicTimeInput(
    labelText: label,
    value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CivicSpacing.s24,
    children: fields,
  );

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
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CivicSpacing.s8,
      children: [
        ExcludeSemantics(child: Text(label, style: context.civicText.label)),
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
  }) => Semantics(
    label: label,
    child: CivicTextField(
      controller: controller,
      hintText: hint,
      suffixIcon: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.text.isEmpty
            ? const SizedBox.square(
                dimension: 40,
                child: Icon(LucideIcons.search, size: 20),
              )
            : _Sign(
                LucideIcons.x,
                label: clear,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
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
  }) => CivicPopover(
    semanticLabel: label,
    width: 440,
    align: RawPopoverAlign.end,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, anchor) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Sign(_signs[sign]!, label: button, onPressed: anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: _InCard(true, child: Builder(builder: builder)),
  );

  // A talk.

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field, margin: margins(context).left);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context)
          .copyWith(top: CivicSpacing.s24, bottom: CivicSpacing.s16);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    // The page has kept its margin.
    margin: 0,
    talk: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: CivicSpacing.s16),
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
  }) => CivicFollowEnd(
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
        height: CivicMetrics.controlHeight - 4,
        child: Row(
          spacing: CivicSpacing.s8,
          children: [
            _Sign(
              LucideIcons.x,
              label: context.words.cancel,
              onPressed: onCancel,
            ),
            Expanded(child: CivicSoundBars.recording(level)),
            Text(length, style: text(context).small),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s4),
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
    return CivicCard(
      style: const CivicStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          _Sign(
            playing ? LucideIcons.pause : LucideIcons.play,
            label: playing ? w.pause : w.play,
            onPressed: onPlay,
          ),
          SizedBox(
            width: 160,
            child: CivicSoundBars(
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
  }) => CivicMessageBubble(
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
  }) =>
      CivicArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      CivicCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: CivicStyle(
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
  }) => CivicMeter.parts(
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
    // Beside each other where the longest has room at its full size: they are
    // all of one size.
    final gap = context.isPhone ? CivicSpacing.s16 : gutter;
    final least = widestOf(
      context,
      [
        for (final figure in figures)
          figure.value ?? w.duration(figure.minutes!),
      ],
      context.civicText.headingXL,
      least: 160 - 2 * _inset(context),
    );
    return LayoutBuilder(
      builder: (context, box) => _Grid(
        across:
            box.maxWidth >=
                (least + 2 * _inset(context)) * figures.length +
                    gap * (figures.length - 1)
            ? figures.length
            : 1,
        [
          for (final figure in figures)
            _Card(
              child: Builder(
                builder: (context) {
                  final text = this.text(context);
                  final note = figure.change == 0
                      ? figure.note
                      : [
                          '${figure.change > 0 ? '+' : '−'}'
                              '${w.duration(figure.change.abs())}',
                          ?figure.beside,
                        ].join(' ');
                  return MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(figure.label, style: text.heading),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            figure.value ?? w.duration(figure.minutes!),
                            maxLines: 1,
                            softWrap: false,
                            style: context.civicText.headingXL,
                          ),
                        ),
                        if (note != null) Text(note, style: text.quiet),
                      ],
                    ),
                  );
                },
              ),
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
  }) => _HoursTable(projects: projects, rows: rows);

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
  }) => CivicProgressBar(
    label: Text(names[now]),
    value: (now + 1) / names.length,
    valueLabel: RawWidgetsLocalizations.of(context)
        .tourStepLabel(now + 1, names.length),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      CivicThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => CivicSlideToConfirm(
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
  }) => CivicFileUpload(
    labelText: label,
    helperText: hint,
    chooseLabel: context.words.addFiles,
    emptyLabel: takesDrops ? context.words.dropFiles : '',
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
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.background,
        shape: t.shapeScheme.corners
            .border(RawCorner.small)
            .copyWith(side: BorderSide(color: t.action, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CivicSpacing.s16),
        child: DefaultTextStyle(style: context.civicText.body, child: child),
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
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: over ? t.action : t.background,
        shape: t.shapeScheme.corners
            .border(RawCorner.small)
            .copyWith(
              side: BorderSide(color: shut ? t.rule : t.border, width: 2),
            ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: text(context).heading.copyWith(
              color: over
                  ? t.onAction
                  : shut
                  ? t.textDisabled
                  : null,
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
  }) => CivicSwipeActions(
    key: key,
    menuLabel: context.words.actions,
    // The row's own menu has it, too.
    inSight: false,
    endActions: [
      CivicSwipeAction(
        label: label,
        icon: sign(StudioSign.delete),
        isDestructiveAction: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => CivicSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => CivicAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => CivicToast.show(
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
    T? chosen;
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => CivicMenu<int>(
        semanticLabel: label,
        align: RawPopoverAlign.end,
        onSelected: (i) => chosen = choices[i].value,
        items: [
          for (final (i, choice) in choices.indexed)
            CivicMenuItem(
              value: i,
              label: choice.label,
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              isDestructiveAction: choice.danger,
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
  }) => showCivicDialog<T>(
    context: context,
    builder: (dialog) => CivicDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers)
          if (act == StudioAct.main)
            CivicButton(
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            )
          else
            CivicButton.secondary(
              isDestructiveAction: act == StudioAct.danger,
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            ),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showCivicImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showCivicDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, first: first, onRemove: onRemove),
    );
  }
}
