part of '../stint_cupertino.dart';

const _signs = {
  StudioSign.add: CupertinoIcons.add,
  StudioSign.back: CupertinoIcons.back,
  StudioSign.close: CupertinoIcons.xmark,
  StudioSign.check: CupertinoIcons.check_mark,
  StudioSign.again: CupertinoIcons.arrow_counterclockwise,
  StudioSign.more: CupertinoIcons.ellipsis,
  StudioSign.edit: CupertinoIcons.pencil,
  StudioSign.delete: CupertinoIcons.delete,
  StudioSign.move: CupertinoIcons.folder,
  StudioSign.complete: CupertinoIcons.check_mark_circled,
  StudioSign.selectSeveral: CupertinoIcons.checkmark_circle,
  StudioSign.picked: CupertinoIcons.check_mark_circled_solid,
  StudioSign.notPicked: CupertinoIcons.circle,
  StudioSign.filters: CupertinoIcons.line_horizontal_3_decrease_circle,
  StudioSign.play: CupertinoIcons.play_fill,
  StudioSign.pause: CupertinoIcons.pause_fill,
  StudioSign.printer: CupertinoIcons.printer_fill,
  StudioSign.tour: CupertinoIcons.compass,
  StudioSign.chat: CupertinoIcons.chat_bubble,
  StudioSign.project: CupertinoIcons.folder_badge_plus,
  StudioSign.task: CupertinoIcons.check_mark_circled,
  StudioSign.entry: CupertinoIcons.clock,
  StudioSign.write: CupertinoIcons.square_pencil,
  StudioSign.talks: CupertinoIcons.chat_bubble_2,
  StudioSign.folder: CupertinoIcons.folder_fill,
  StudioSign.text: CupertinoIcons.doc_text_fill,
  StudioSign.map: CupertinoIcons.map_fill,
  StudioSign.picture: CupertinoIcons.photo_fill,
  StudioSign.sheet: CupertinoIcons.table_fill,
  StudioSign.today: CupertinoIcons.sun_max,
  StudioSign.tasks: CupertinoIcons.check_mark_circled,
  StudioSign.projects: CupertinoIcons.folder,
  StudioSign.time: CupertinoIcons.clock,
  StudioSign.chats: CupertinoIcons.chat_bubble,
  StudioSign.settings: CupertinoIcons.gear,
  StudioSign.open: CupertinoIcons.circle,
  StudioSign.light: CupertinoIcons.sun_max,
  StudioSign.dark: CupertinoIcons.moon,
};

/// Stint's pages in Cupertino's parts.
class _CupertinoKit extends StudioKit {
  const _CupertinoKit();

  @override
  double get gutter => 24;
  @override
  double get bare => 0;
  @override
  double between(double gap) => gap;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final quiet = context.quiet;
    return StudioText(
      title: context.type(22, FontWeight.w700),
      name: context.type(17, FontWeight.w600),
      row: context.type(17),
      body: context.type(17),
      reading: context.type(15),
      quiet: context.type(15).copyWith(color: quiet),
      small: context.type(13).copyWith(color: quiet),
      heading: context.type(15, FontWeight.w600),
      faint: quiet,
      good: context.inkOf(CupertinoColors.systemGreen),
      goodGround: context
          .ios(CupertinoColors.systemGreen)
          .withValues(alpha: .14),
      bad: context.inkOf(CupertinoColors.systemRed),
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tinted(
        _signs[sign]!,
        switch (_agentSigns[who]) {
          (_, final hue) => hue,
          null => CupertinoColors.systemGrey,
        },
        size: 34,
        round: false,
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: _markOf(size));

  /// Faces and projects lead a row in one size, so that all words begin on one
  /// line.
  static double _markOf(double size) => size == 36 ? _Row.lead : size;

  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => super.faces(context, members, size: _markOf(size));

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _ProjectMark(project, size: small ? 28 : 34);

  @override
  Color? nameColor(BuildContext context, String who) => context.accentInk;

  @override
  Widget dot(BuildContext context, String who) => Icon(
    CupertinoIcons.circle_fill,
    size: 10,
    color: _shadeOf(context, everybody.indexOf(who)),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      _State(state, size: size ?? 22, label: label);

  @override
  Widget badge(int count, String label) => Semantics(
    label: label,
    excludeSemantics: true,
    child: _Count(count, waits: true),
  );

  @override
  Widget count(BuildContext context, int value) => Text(
    context.words.number(value),
    style: context.type(17).copyWith(color: context.quiet),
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
    under: views.names.length > 1 ? this.views(context, views) : null,
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      CupertinoPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final full = wide || context.isPhone;
    final segments = _Segments<int>(
      label: views.label,
      value: views.open,
      wide: full,
      badges: views.badges,
      options: [for (final (i, name) in views.names.indexed) (i, name)],
      onChanged: (i) => i == null ? null : views.onChanged(i),
    );
    return full
        ? segments
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 280),
              child: segments,
            ),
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
    StudioCard.form => child is Column ? _Form(child.children) : child,
    StudioCard.picked => _Group(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: child,
    ),
    _ => _Group(padding: const EdgeInsets.all(16), child: child),
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      _Heading(title, trailing: trailing),
      switch (child) {
        Lines(:final lines) => _Rows(lines, inset: true),
        // What Settings and a teammate's page say stands in groups too.
        _ when const {Place.settings, Place.chats}.contains(context.place) =>
          _Group(padding: const EdgeInsets.all(16), child: child),
        _ => child,
      },
    ],
  );

  /// Each question is a group of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: _Group(padding: const EdgeInsets.all(16), child: child),
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: _Heading(
            title,
            small: true,
            trailing: aside == null
                ? null
                : Text(
                    aside,
                    style: context.type(15).copyWith(color: context.quiet),
                  ),
          ),
        ),
      if (rows.isNotEmpty) _Rows(rows),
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
  }) => _Row(
    key: key,
    leading: leading,
    title: title,
    titleLines: titleLines,
    facts: facts,
    factLines: factLines,
    trailing: trailing ?? (opensHere ? const SizedBox.shrink() : null),
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  @override
  Widget line(BuildContext context) => SizedBox(
    height: 1 / MediaQuery.devicePixelRatioOf(context),
    child: ColoredBox(color: context.ios(CupertinoColors.separator)),
  );

  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => _Group(
    color: context.ios(CupertinoColors.quaternarySystemFill),
    padding: padding,
    child: child,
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
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final fold in folds)
        _Fold(title: fold.title, facts: fold.facts, child: fold.child),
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
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(
            sign == null ? CupertinoIcons.tray : _signs[sign],
            size: 48,
            color: context.quiet,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.type(20, FontWeight.w700),
          ),
          if (body != null)
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.type(15).copyWith(color: context.quiet),
            ),
          if (act != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: button(context, act, onAct),
            ),
        ],
      ),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Center(
    child: Padding(
      padding: const EdgeInsets.all(48),
      child: Semantics(
        label: label,
        child: CupertinoActivityIndicator(
          radius: 14,
          animating: !context.still,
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
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(
            CupertinoIcons.wifi_exclamationmark,
            size: 48,
            color: context.quiet,
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.type(20, FontWeight.w700),
          ),
          Text(
            help,
            textAlign: TextAlign.center,
            style: context.type(15).copyWith(color: context.quiet),
          ),
          const SizedBox(height: 10),
          button(context, context.words.retry, onRetry),
        ],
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
    // In a line of words it has their size, and begins where the line does.
    if (small && act == StudioAct.quiet) {
      return _Plain(
        least: const Size(0, 34),
        onPressed: onPressed,
        child: Text(
          label,
          style: text(context).quiet.copyWith(
            fontWeight: FontWeight.w600,
            color: onPressed == null
                ? context.ios(CupertinoColors.tertiaryLabel)
                : context.accentInk,
          ),
        ),
      );
    }
    final red = context.ios(CupertinoColors.systemRed);
    // All buttons of a page have one height: a finger's, or a pointer's.
    final phone = context.isPhone, height = phone ? 44.0 : 36.0;
    final padding = EdgeInsets.symmetric(
      horizontal: phone && !small ? 18 : 16,
      vertical: 6,
    );
    final least = Size.square(height);
    final style = context.type(phone ? 17 : 15, FontWeight.w600);
    Widget face(Color ink) => Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        // The words say it.
        if (sign != null)
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(size: phone ? 20 : 16, color: ink),
              child: sign,
            ),
          ),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: style.copyWith(color: ink),
          ),
        ),
      ],
    );
    final off = context.ios(CupertinoColors.tertiaryLabel);
    final radius = BorderRadius.circular(height / 2);
    final button = switch (act) {
      StudioAct.main => CupertinoButton(
        padding: padding,
        minimumSize: least,
        borderRadius: radius,
        color: context.accent,
        onPressed: onPressed,
        child: face(onPressed == null ? off : context.onAccent),
      ),
      StudioAct.plain => CupertinoButton(
        padding: padding,
        minimumSize: least,
        borderRadius: radius,
        color: context.ios(CupertinoColors.tertiarySystemFill),
        onPressed: onPressed,
        child: face(onPressed == null ? off : context.accentInk),
      ),
      StudioAct.danger => CupertinoButton(
        padding: padding,
        minimumSize: least,
        borderRadius: radius,
        color: red.withValues(alpha: .14),
        onPressed: onPressed,
        child: face(
          onPressed == null ? off : context.inkOf(CupertinoColors.systemRed),
        ),
      ),
      StudioAct.quiet => CupertinoButton(
        padding: padding,
        minimumSize: least,
        onPressed: onPressed,
        child: face(onPressed == null ? off : context.accentInk),
      ),
    };
    // A CupertinoButton does not tell a screen reader it is disabled.
    final told = MergeSemantics(
      child: Semantics(enabled: onPressed != null, child: button),
    );
    return wide ? SizedBox(width: double.infinity, child: told) : told;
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
  }) => _SignAct(sign, label, onPressed, small: small, badge: badge);

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) => StintPair(
    spacing: 12,
    first: button(context, other.$1, other.$2, wide: true),
    second: button(context, main.$1, main.$2, act: StudioAct.main, wide: true),
  );

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: _Press(
        radius: 6,
        onPressed: onPressed,
        builder: (context, pressed) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(child: Text(label, style: text(context).quiet)),
              AnimatedRotation(
                turns: open ? context.down : 0,
                duration: context.still
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                child: Icon(
                  CupertinoIcons.forward,
                  size: 13,
                  color: context.quiet,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => _Press(
    label: label,
    onPressed: onPressed,
    builder: (context, pressed) =>
        Opacity(opacity: pressed ? .4 : 1, child: child),
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return Builder(
      builder: (anchor) => _Press(
        label: '$label: $name',
        radius: 8,
        onPressed: () async {
          final chosen = await menu<(T,)>(
            anchor,
            label: label,
            choices: [
              for (final (option, name) in options)
                StudioChoice((option,), name, chosen: option == value),
            ],
          );
          if (chosen != null) onChanged(chosen.$1);
        },
        builder: (context, pressed) => Opacity(
          opacity: pressed ? .4 : 1,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 0, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type(17).copyWith(color: context.quiet),
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_up_chevron_down,
                  size: 14,
                  color: context.quiet,
                ),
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
      // iOS's segments can't be let go of.
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (option, name) in options)
                _Capsule(
                  name,
                  on: option == value,
                  onPressed: () => onChanged(option == value ? null : option),
                ),
            ],
          ),
        )
      : _Segments<T>(
          label: label,
          value: value,
          wide: wide,
          options: options,
          onChanged: onChanged,
        );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: Row(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.type(17)),
              if (note != null) Text(note, style: text(context).quiet),
            ],
          ),
        ),
        // It has 4 round its track, and ends where the line does.
        Transform.translate(
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? -4 : 4,
            0,
          ),
          child: CupertinoSwitch(value: value, onChanged: onChanged),
        ),
      ],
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
  }) => Semantics(
    container: true,
    slider: true,
    label: label,
    value: say(value),
    increasedValue: say(math.min(max, value + 1)),
    decreasedValue: say(math.max(min, value - 1)),
    onIncrease: value < max ? () => onChanged(value + 1) : null,
    onDecrease: value > min ? () => onChanged(value - 1) : null,
    child: ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        child: CupertinoSlider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: onChanged,
        ),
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
  }) => _Capsule(label, on: on ?? false, onPressed: onPressed, remove: remove);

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
  }) => _Write(
    label: label,
    hint: hint,
    error: error,
    unit: unit,
    controller: controller,
    value: value,
    lines: lines,
    most: most,
    wraps: wraps,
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
  }) => open
      ? _Labelled(
          label,
          StintOneChoice<T>(
            value: value,
            options: options,
            onChanged: onChanged,
            button: (option, name, focusNode) => _Capsule(
              name,
              on: option == value,
              focusNode: focusNode,
              onPressed: () => onChanged(option),
            ),
            layout: (buttons) =>
                Wrap(spacing: 8, runSpacing: 8, children: buttons),
          ),
          role: SemanticsRole.radioGroup,
        )
      : Builder(
          builder: (anchor) => _Opens(
            label: label,
            value: options.where((o) => o.$1 == value).firstOrNull?.$2,
            hint: hint,
            error: error,
            onPressed: () async {
              final chosen = await menu<T>(
                anchor,
                label: label,
                choices: [
                  for (final (option, name) in options)
                    StudioChoice(option, name, chosen: option == value),
                ],
              );
              if (chosen != null) onChanged(chosen);
            },
          ),
        );

  @override
  StudioSeveral get several => StudioSeveral.chips;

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
  }) => _Labelled(
    label,
    aside: values.isEmpty ? hint : null,
    error: error,
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, name) in options)
          _Capsule(
            name,
            on: values.contains(value),
            onPressed: () => onChanged([
              for (final (other, _) in options)
                if (values.contains(other) != (other == value)) other,
            ]),
          ),
      ],
    ),
  );

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => _Opens(
    label: label,
    value: context.words.shortDate(value),
    icon: CupertinoIcons.calendar,
    onPressed: () async {
      final day = await _wheel(
        context,
        title: label,
        value: value,
        mode: CupertinoDatePickerMode.date,
      );
      if (day != null) onChanged(DateTime(day.year, day.month, day.day));
    },
  );

  /// iOS has no picker for two days at once: each has a cell.
  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) {
    final w = context.words, end = value.end ?? value.start;
    Future<void> pick(
      String title,
      DateTime day,
      void Function(DateTime day) take, {
      DateTime? from,
    }) async {
      final chosen = await _wheel(
        context,
        title: title,
        value: day,
        mode: CupertinoDatePickerMode.date,
        first: from,
        last: last,
      );
      if (chosen != null) {
        take(DateTime(chosen.year, chosen.month, chosen.day));
      }
    }

    return _Labelled(
      label,
      fields(context, [
        _Opens(
          label: w.starts,
          value: w.shortDate(value.start),
          icon: CupertinoIcons.calendar,
          onPressed: () => pick(
            w.starts,
            value.start,
            from: first,
            (day) =>
                onChanged(RawDateRange(day, end.isBefore(day) ? day : end)),
          ),
        ),
        _Opens(
          label: w.ends,
          value: w.shortDate(end),
          icon: CupertinoIcons.calendar,
          onPressed: () => pick(
            w.ends,
            end,
            from: value.start,
            (day) => onChanged(RawDateRange(value.start, day)),
          ),
        ),
      ]),
    );
  }

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => _Opens(
    label: label,
    value: context.words.clock(minute),
    icon: CupertinoIcons.clock,
    onPressed: () async {
      final time = await _wheel(
        context,
        title: label,
        value: atMinute(studyToday, minute),
        mode: CupertinoDatePickerMode.time,
      );
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) =>
      _Rows(fields, inset: true);

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => _Labelled(label, child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => _Clearable(
    controller,
    onChanged,
    (padding) => CupertinoSearchTextField(
      controller: controller,
      placeholder: hint,
      // In a window it is as high as the buttons beside it.
      style: context.type(context.isPhone ? 17 : 15),
      suffixMode: OverlayVisibilityMode.never,
      padding: padding,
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
  }) => RawPopover(
    semanticLabel: label,
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeOut,
    ),
    // Its button stands at the end of the page.
    placement: const RawPopoverPlacement(
      align: RawPopoverAlign.end,
      matchAnchorWidth: false,
      gap: 8,
      margin: 16,
      maxWidth: double.infinity,
    ),
    anchorBuilder: (context, popover) =>
        this.button(context, button, popover.toggle, sign: this.sign(sign)),
    overlayBuilder: (context, popover) => FadeTransition(
      opacity: popover.animation,
      child: _Raised(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: math.min(
              480 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
              MediaQuery.sizeOf(context).width - 72,
            ),
            // The panel takes the focus: a choice in it would look chosen.
            child: Focus(autofocus: true, child: Builder(builder: builder)),
          ),
        ),
      ),
    ),
  );

  // A talk.

  @override
  double get signInset => 11.5;

  @override
  double underMark(BuildContext context) => _Row.lead + 12;

  @override
  double get talkWidth => 720;

  @override
  bool get talkBarRunsOn => true;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(beside: beside, talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context).copyWith(top: 8, bottom: 24);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 8, bottom: 20),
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
  }) => _FollowEnd(
    controller: controller,
    newCount: newCount,
    onFollowing: onFollowing,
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
        : _Mentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => _ComposerBox(
    child: Row(
      spacing: 8,
      children: [
        _Plain(
          least: const Size(44, 38),
          onPressed: onCancel,
          child: Icon(
            CupertinoIcons.xmark_circle_fill,
            size: 28,
            color: context.quiet,
            semanticLabel: context.words.cancel,
          ),
        ),
        Expanded(child: _Sound.recording(level)),
        Text(
          length,
          style: context
              .type(15)
              .copyWith(color: context.inkOf(CupertinoColors.systemRed)),
        ),
        _SendKey(onPressed: onSend),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: context.ios(CupertinoColors.systemGrey5),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 2, 14, 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            _Plain(
              least: const Size.square(44),
              onPressed: onPlay,
              child: Icon(
                playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                size: 22,
                semanticLabel: playing ? w.pause : w.play,
              ),
            ),
            SizedBox(
              width: 160,
              child: _Sound(
                levels: levels,
                position: position,
                length: length,
                onSeek: onSeek,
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
  }) => _Bubble(
    text,
    own: own,
    position: position,
    sender: sender,
    time: time,
    status: status,
  );

  /// Everybody speaks in balloons, as in Messages.
  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.ios(CupertinoColors.secondarySystemGroupedBackground),
      borderRadius: BorderRadiusDirectional.only(
        topStart: Radius.circular(follows ? 18 : 5),
        topEnd: const Radius.circular(18),
        bottomStart: const Radius.circular(18),
        bottomEnd: const Radius.circular(18),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: words,
    ),
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => RawArrivingText(
    span,
    done: true,
    isNew: isNew,
    style: style,
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOut,
    ),
    painter: const _FadesIn(),
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: context.still
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    ),
  );

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      _Change(lines);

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
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _shadeOf(
            context,
            share.who == null ? i : everybody.indexOf(share.who!),
          ),
        ),
    ],
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return StintColumns(
      minWidth: widestFigure(
        context,
        figures,
        context.type(22, FontWeight.w600),
        around: 32,
      ),
      spacing: 12,
      children: [
        for (final figure in figures)
          _Group(
            padding: const EdgeInsets.all(16),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(figure.label, style: text(context).quiet),
                  Text(
                    figure.value ?? w.duration(figure.minutes!),
                    style: context.type(22, FontWeight.w600),
                  ),
                  if (figure.change != 0)
                    Facts([
                      [
                        figure.change > 0 ? '+' : '−',
                        w.duration(figure.change.abs()),
                        if (figure.beside case final beside?) ' $beside',
                      ].join(),
                    ])
                  else if (figure.note case final note?)
                    Facts([note]),
                ],
              ),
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
  }) => _HoursTable(label: label, projects: projects, rows: rows);

  @override
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  }) => _Days(label: label, names: names, minutes: minutes, lit: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => _Steps(names, now: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      RawThumbnail(
        images: pictures,
        index: i,
        borderRadius: BorderRadius.circular(12),
        onPressed: () => showPictures(context, pictures, i),
        builder: (context, states, picture) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: states.contains(WidgetState.pressed)
                ? const Color(0x33000000)
                : null,
            border: states.contains(WidgetState.focused)
                ? Border.all(color: context.accent, width: 2.5)
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.expand(child: picture),
          ),
        ),
      );

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => _Slide(
    label: label,
    working: working,
    done: done,
    icon: _signs[sign]!,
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
  }) => _Upload(
    label: label,
    hint: takesDrops ? context.words.dropFiles : hint,
    over: over,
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
  }) => _Files(files, chosen: chosen, onChosen: onChosen);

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
  Widget lifted(BuildContext context, Widget child) => _Raised(
    radius: 12,
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(9),
      color: over
          ? context.accent
          : context.ios(CupertinoColors.tertiarySystemFill),
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: context
                .type(15, FontWeight.w600)
                .copyWith(
                  color: over
                      ? context.onAccent
                      : shut
                      ? context.ios(CupertinoColors.tertiaryLabel)
                      : null,
                ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget swipe(
    BuildContext context, {
    Key? key,
    required String label,
    required VoidCallback onDelete,
    required Widget child,
  }) => Dismissible(
    key: key!,
    direction: DismissDirection.endToStart,
    background: ColoredBox(
      color: context.ios(CupertinoColors.systemRed),
      child: const Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Icon(
            CupertinoIcons.delete_solid,
            color: CupertinoColors.white,
          ),
        ),
      ),
    ),
    onDismissed: (_) => onDelete(),
    child: Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onDelete},
      // The row covers the red until it is pulled.
      child: ColoredBox(
        color: context.ios(CupertinoColors.secondarySystemGroupedBackground),
        child: child,
      ),
    ),
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => RawSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeInOut,
    ),
    transitionBuilder: (context, details, child) =>
        FadeTransition(opacity: details.presence, child: child),
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) {
    // Who is at work stands in one group; each question is one of its own.
    final grouped = items is List<AtWork>;
    final list = RawAnimatedRows<T>(
      items: items,
      keyOf: keyOf,
      itemBuilder: grouped
          ? (context, item) => _InRows(
              first: items.isEmpty || keyOf(items.first) == keyOf(item),
              child: builder(context, item),
            )
          : builder,
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      ),
      extentCurve: const Interval(0, .7),
      transitionBuilder: (context, details, child) =>
          FadeTransition(opacity: details.presence, child: child),
    );
    return grouped ? _Group(child: list) : list;
  }

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => RawToaster.of(context)
      .show(RawToast(message: text, actionLabel: act?.$1, onAction: act?.$2));

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) => _openMenu<T>(anchor, label: label, choices: choices);

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => _present<T>(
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
  }) => showCupertinoDialog<T>(
    context: context,
    builder: (dialog) => CupertinoAlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        for (final (value, label, act) in answers)
          CupertinoDialogAction(
            isDefaultAction: act == StudioAct.main,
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
  ) => _showPictures(context, pictures, first);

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
    final pager = RawCarouselController(initialPage: first);
    _present<void>(
      context,
      width: 720,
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
