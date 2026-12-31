part of '../stint_material_expressive.dart';

const _signs = {
  StudioSign.add: ExpressiveSymbols.add,
  StudioSign.back: ExpressiveSymbols.arrowBack,
  StudioSign.close: ExpressiveSymbols.close,
  StudioSign.check: ExpressiveSymbols.check,
  StudioSign.again: ExpressiveSymbols.undo,
  StudioSign.more: ExpressiveSymbols.moreVert,
  StudioSign.edit: ExpressiveSymbols.edit,
  StudioSign.delete: ExpressiveSymbols.delete,
  StudioSign.move: ExpressiveSymbols.folderOpen,
  StudioSign.complete: ExpressiveSymbols.checkCircle,
  StudioSign.selectSeveral: ExpressiveSymbols.checklist,
  StudioSign.picked: ExpressiveSymbols.checkBox,
  StudioSign.notPicked: ExpressiveSymbols.checkBoxOutlineBlank,
  StudioSign.filters: ExpressiveSymbols.filterList,
  StudioSign.play: ExpressiveSymbols.playArrow,
  StudioSign.pause: ExpressiveSymbols.pause,
  StudioSign.printer: ExpressiveSymbols.print,
  StudioSign.tour: ExpressiveSymbols.explore,
  StudioSign.chat: ExpressiveSymbols.chat,
  StudioSign.project: ExpressiveSymbols.folder,
  StudioSign.task: ExpressiveSymbols.taskAlt,
  StudioSign.entry: ExpressiveSymbols.timer,
  StudioSign.write: ExpressiveSymbols.edit,
  StudioSign.talks: ExpressiveSymbols.forum,
  StudioSign.folder: ExpressiveSymbols.folder,
  StudioSign.text: ExpressiveSymbols.article,
  StudioSign.map: ExpressiveSymbols.map,
  StudioSign.picture: ExpressiveSymbols.image,
  StudioSign.sheet: ExpressiveSymbols.gridView,
  StudioSign.today: ExpressiveSymbols.today,
  StudioSign.tasks: ExpressiveSymbols.taskAlt,
  StudioSign.projects: ExpressiveSymbols.folder,
  StudioSign.time: ExpressiveSymbols.schedule,
  StudioSign.chats: ExpressiveSymbols.chatBubble,
  StudioSign.settings: ExpressiveSymbols.settings,
  StudioSign.open: ExpressiveSymbols.radioButtonUnchecked,
  StudioSign.light: ExpressiveSymbols.lightMode,
  StudioSign.dark: ExpressiveSymbols.darkMode,
};

/// Stint's pages in the look's own parts: lists of rows that hang together, large
/// round cards, and figures that change when something does.
class _ExpressiveKit extends StudioKit {
  const _ExpressiveKit();

  // Room.

  @override
  double get gutter => 32;
  @override
  double get fieldsWidth => 340;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final type = context.type, colors = context.colors;
    final status = context.expressiveTheme.status;
    TextStyle on(TextStyle style, [Color? color]) =>
        style.copyWith(color: color ?? colors.onSurface);
    return StudioText(
      title: on(type.headlineSmallEmphasized),
      name: on(type.titleMediumEmphasized),
      row: on(type.bodyLarge),
      body: on(type.bodyLarge),
      reading: on(type.bodyMedium),
      quiet: on(type.bodyMedium, colors.onSurfaceVariant),
      small: on(type.labelMedium, colors.onSurfaceVariant),
      heading: on(type.titleSmallEmphasized),
      faint: colors.onSurfaceVariant,
      good: status.success.color,
      goodGround: status.success.container,
      bad: colors.error,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      ExpressiveIcon(_signs[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) {
    final (ground, ink) = who == null
        ? (
            context.colors.secondaryContainer,
            context.colors.onSecondaryContainer,
          )
        : _toneOf(context, everybody.indexOf(who));
    return SizedBox.square(
      dimension: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: ground,
          shape: const ExpressiveMaterialShapeBorder(
            ExpressiveMaterialShape.cookie4Sided,
          ),
        ),
        child: Center(
          child: ExpressiveIcon(_signs[sign]!, size: 20, color: ink),
        ),
      ),
    );
  }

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
  double get faceOverMarks => 24;

  @override
  double get signInset => 16;

  @override
  Color? nameColor(BuildContext context, String who) =>
      context.colors.onSurface;

  @override
  Widget dot(BuildContext context, String who) =>
      _Dot(_shadeOf(context, everybody.indexOf(who)));

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      ExpressiveWorkMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) =>
      ExpressiveBadge.count(count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => ExpressiveCounter(
    value,
    format: (value) => context.words.number(value.round()),
    style: text(context).quiet,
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
    mark: context.isPhone ? null : mark,
    back: back,
    acts: [?act],
    under: this.views(context, views),
    scroll: scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) => ExpressivePageRoute<void>(
    // Round a page's sheet the window's ground goes on.
    builder: (context) => ColoredBox(
      color: context.colors.surfaceContainer,
      child: builder(context),
    ),
  );

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Views(views, wide: wide || context.isPhone);

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    // A form's fields have grounds of their own; its files hang together.
    StudioCard.form => switch (child) {
      Column(children: [FileDropTarget(), ...]) => _Rows(child.children),
      _ => child,
    },
    StudioCard.picked => _Group(
      color: context.colors.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: child,
    ),
    _ => _Group(
      // On a message's own ground a card shows by a stronger one.
      color: kind == StudioCard.message
          ? context.colors.surfaceContainerHigh
          : null,
      padding: const EdgeInsets.all(20),
      child: child,
    ),
  };

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      _Heading(title, trailing: trailing),
      switch (child) {
        Lines(:final lines) => _Rows(lines, inset: true),
        // What Settings and a teammate's page say stands on a ground too.
        _ when const {Place.settings, Place.chats}.contains(context.place) =>
          _Group(padding: const EdgeInsets.all(20), child: child),
        _ => child,
      },
    ],
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      if (title != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _Heading(
            title,
            small: true,
            trailing: aside == null
                ? null
                : Text(aside, style: text(context).small),
          ),
        ),
      _Rows(rows),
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
    trailing: trailing,
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  @override
  Widget line(BuildContext context) => const ExpressiveDivider();

  /// Rows hang together with a hair between them, on no line.
  @override
  Widget? rule(BuildContext context) => null;

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: fields,
  );

  /// Each question stands on a ground of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 8),
    child: _Group(
      padding: EdgeInsets.all(context.isPhone ? 16 : 20),
      child: child,
    ),
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.surfaceContainerHighest,
      shape: _round(16),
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
  ) => ExpressiveAccordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        ExpressiveDisclosure(
          value: i,
          title: Text(fold.title),
          subtitle: Text(fold.facts),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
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
  }) => ExpressiveEmptyState(
    icon: sign == null
        ? const ExpressiveIcon(ExpressiveSymbols.inbox)
        : this.sign(sign),
    title: Text(title),
    body: stintText(body),
    actionLabel: stintText(act),
    onAction: onAct,
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExpressiveSkeleton.text(lines: 6),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => ExpressiveErrorState(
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
    final colors = context.colors;
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label, textAlign: TextAlign.center);
    return switch (act) {
      StudioAct.main => ExpressiveFilledButton(
        icon: icon,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.plain => ExpressiveFilledButton.tonal(
        icon: icon,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      // In a line of words its own words begin where the line does.
      StudioAct.quiet when small => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? 8 : -8,
          0,
        ),
        child: ExpressiveTextButton(
          style: const ExpressiveComponentThemeData(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 8),
            ),
            minimumSize: WidgetStatePropertyAll(Size(0, 40)),
          ),
          icon: icon,
          onPressed: onPressed,
          child: words,
        ),
      ),
      StudioAct.quiet => ExpressiveTextButton(
        icon: icon,
        expand: wide,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.danger => ExpressiveFilledButton(
        style: ExpressiveFilledButton.styleFrom(
          backgroundColor: colors.errorContainer,
          foregroundColor: colors.onErrorContainer,
        ),
        icon: icon,
        expand: wide,
        onPressed: onPressed,
        child: words,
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
  }) =>
      _SignAct(sign, label, onPressed, hint: hint, small: small, badge: badge);

  @override
  Widget run(List<Widget> buttons) =>
      RawChipGroup(spacing: 8, runSpacing: 8, children: buttons);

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
  }) {
    final quiet = text(context).quiet;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: _Told(
          label: label,
          shape: _round(8),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(child: Text(label, style: quiet)),
                ExpressiveSpringValue(
                  value: open ? .5 : 0,
                  motion: ExpressiveMotionKey.fastSpatial,
                  builder: (context, turns, child) => Transform.rotate(
                    angle: turns * 2 * math.pi,
                    child: child,
                  ),
                  child: ExpressiveIcon(
                    ExpressiveSymbols.expandMore,
                    size: 18,
                    color: quiet.color,
                  ),
                ),
              ],
            ),
          ),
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
  }) => _Told(label: label, onTap: onPressed, child: child);

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return ExpressiveMenu(
      label: label,
      entries: [
        for (final (option, name) in options)
          ExpressiveMenuRadioItem(
            Text(name),
            selected: option == value,
            onSelected: () => onChanged(option),
          ),
      ],
      builder: (context, menu) => ExpressiveFilledButton.tonal(
        semanticLabel: '$label: $name',
        trailingIcon: const ExpressiveIcon(ExpressiveSymbols.arrowDropDown),
        onPressed: menu.toggle,
        // As large as the name of what it sets, beside it.
        child: Text(
          name,
          style: context.type.bodyLarge.copyWith(height: 20 / 16),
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
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: run([
            for (final (option, name) in options)
              ExpressiveChip.filter(
                Text(name),
                morph: true,
                selected: option == value,
                onPressed: () => onChanged(option == value ? null : option),
              ),
          ]),
        )
      : _Views(
          StudioViews(
            label: label,
            names: [for (final (_, name) in options) name],
            open: options.indexWhere((o) => o.$1 == value),
            onChanged: (i) => onChanged(options[i].$1),
          ),
          wide: wide,
        );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => ExpressiveSwitchRow(
    // The switch says that it is on: its row isn't filled as a chosen one is.
    style: ExpressiveComponentThemeData(
      backgroundColor: const WidgetStatePropertyAll(Color(0x00000000)),
      foregroundColor: WidgetStatePropertyAll(
        context.expressiveTheme.colors.onSurface,
      ),
    ),
    label: Text(label),
    supportingText: stintText(note),
    contentPadding: EdgeInsets.zero,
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
  }) => _Slides(
    label: label,
    value: value,
    min: min,
    max: max,
    say: say,
    onChanged: onChanged,
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => remove != null
      ? Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: ExpressiveChip.filter(
            Text(label),
            selected: true,
            trailingIcon: const ExpressiveIcon(ExpressiveSymbols.close),
            onPressed: remove.$2,
          ),
        )
      : on == null
      ? ExpressiveChip.suggestion(Text(label), onPressed: onPressed)
      : ExpressiveChip.filter(
          Text(label),
          morph: true,
          selected: on,
          onPressed: onPressed,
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
            button: (option, name, focusNode) => ExpressiveChip.filter(
              Text(name),
              morph: true,
              selected: option == value,
              focusNode: focusNode,
              onPressed: () => onChanged(option),
            ),
            layout: run,
          ),
          role: SemanticsRole.radioGroup,
        )
      : type
      ? _Seeks<T>(
          label: label,
          hint: hint,
          error: error,
          value: value,
          options: options,
          onChanged: onChanged,
        )
      : ExpressiveSelect<T>(
          rounded: true,
          tonal: true,
          labelText: label,
          hintText: hint,
          errorText: error,
          value: value,
          options: [
            for (final (option, name) in options)
              ExpressiveSelectOption(option, name),
          ],
          onChanged: onChanged,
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
    run([
      for (final (value, name) in options)
        ExpressiveChip.filter(
          Text(name),
          morph: true,
          selected: values.contains(value),
          onPressed: () => onChanged([
            for (final (other, _) in options)
              if (values.contains(other) != (other == value)) other,
          ]),
        ),
    ]),
  );

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => _day(context, label: label, value: value, onChanged: onChanged);

  Widget _day(
    BuildContext context, {
    required String label,
    required DateTime value,
    DateTime? first,
    DateTime? last,
    required ValueChanged<DateTime> onChanged,
  }) => _Opens(
    label: label,
    value: context.words.shortDate(value),
    icon: ExpressiveSymbols.calendarMonth,
    onPressed: () async {
      final day = await showExpressiveDatePicker(
        context: context,
        title: label,
        initialDate: value,
        firstDate: first ?? DateTime(2020),
        lastDate: last ?? DateTime(2040, 12, 31),
        currentDate: studyToday,
      );
      if (day != null) onChanged(DateTime(day.year, day.month, day.day));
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
  }) {
    final w = context.words, end = value.end ?? value.start;
    return _Labelled(
      label,
      StintPair(
        first: _day(
          context,
          label: w.starts,
          value: value.start,
          first: first,
          last: last,
          onChanged: (day) =>
              onChanged(RawDateRange(day, end.isBefore(day) ? day : end)),
        ),
        second: _day(
          context,
          label: w.ends,
          value: end,
          first: value.start,
          last: last,
          onChanged: (day) => onChanged(RawDateRange(value.start, day)),
        ),
      ),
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
    icon: ExpressiveSymbols.schedule,
    onPressed: () async {
      final chosen = await _pickMinute(context, title: label, minute: minute);
      if (chosen != null) onChanged(chosen);
    },
  );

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
  }) => context.isPhone
      ? ExpressiveSearchField(
          hintText: hint,
          controller: controller,
          onChanged: onChanged,
        )
      : _SearchPill(
          hint: hint,
          clear: clear,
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
  }) => Builder(
    builder: (context) => this.button(context, button, () {
      final width = math.min(
        480 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3),
        MediaQuery.sizeOf(context).width - 72,
      );
      final box = context.findRenderObject()! as RenderBox;
      final at = box.localToGlobal(Offset.zero) & box.size;
      const padding = 20.0;
      // Its button stands at the end of the page, and so does the panel.
      final start = Directionality.of(context) == TextDirection.rtl
          ? at.left
          : at.right - width - 2 * padding;
      showExpressivePopover(
        context,
        label: label,
        padding: const EdgeInsets.all(padding),
        anchor: Rect.fromLTWH(start, at.top, width + 2 * padding, at.height),
        builder: (context) => SizedBox(
          width: width,
          // The panel takes the focus: a choice in it would look chosen.
          child: Focus(autofocus: true, child: Builder(builder: builder)),
        ),
      );
    }, sign: this.sign(sign)),
  );

  // A talk.

  @override
  double get talkWidth => 760;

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
      margins(context).copyWith(top: 12, bottom: 16);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 16, bottom: 16),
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
  }) => ExpressiveFollowEnd(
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
    final composer = _Composer(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
    );
    return triggers.isEmpty
        ? composer
        : ExpressiveMentions(triggers: triggers, child: composer);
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
        signButton(context, StudioSign.close, context.words.cancel, onCancel),
        Expanded(child: ExpressiveSoundBars.recording(level)),
        Text(
          length,
          style: context.type.labelLarge.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        ExpressiveIconButton.filled(
          const ExpressiveIcon(ExpressiveSymbols.arrowUpward),
          tooltip: context.words.send,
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
      spacing: 10,
      children: [
        ExpressiveIconButton.filled(
          ExpressiveIcon(
            playing ? ExpressiveSymbols.pause : ExpressiveSymbols.playArrow,
            selected: true,
          ),
          tooltip: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 170,
          child: ExpressiveSoundBars(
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
  }) {
    final starts =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.first;
    final ends =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.last;
    return ExpressiveMessageBubble(
      text: Text(text),
      side: own
          ? ExpressiveMessageSide.outgoing
          : ExpressiveMessageSide.incoming,
      position: switch (position) {
        RawChatRunPosition.first => ExpressiveMessagePosition.first,
        RawChatRunPosition.middle => ExpressiveMessagePosition.middle,
        RawChatRunPosition.last => ExpressiveMessagePosition.last,
        _ => ExpressiveMessagePosition.single,
      },
      author: own || !starts ? null : stintText(sender),
      timestamp: time == null || !ends
          ? null
          : Text(context.words.clock(minuteOfDay(time))),
      status: !own || !ends
          ? null
          : switch (status) {
              null => null,
              RawChatStatus.sending => ExpressiveMessageStatus.sending,
              RawChatStatus.failed => ExpressiveMessageStatus.failed,
              RawChatStatus.read => ExpressiveMessageStatus.read,
              _ => ExpressiveMessageStatus.sent,
            },
    );
  }

  /// What a teammate says stands on a ground with one corner by the speaker.
  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.surfaceContainer,
      shape: ExpressiveCornerBorder(
        topStart: ExpressiveCornerSize.dp(follows ? 20 : 4),
        topEnd: const ExpressiveCornerSize.dp(20),
        bottomStart: const ExpressiveCornerSize.dp(20),
        bottomEnd: const ExpressiveCornerSize.dp(20),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: words,
    ),
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => ExpressiveArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: context.still
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.scale(
          scale: .96 + .04 * v,
          alignment: Alignment.topLeft,
          child: child,
        ),
      ),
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
        context.type.headlineSmallEmphasized,
        around: 32,
      ),
      spacing: 8,
      children: [
        for (final figure in figures)
          _Group(
            padding: const EdgeInsets.all(16),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(figure.label, style: text(context).quiet),
                  Text(
                    figure.value ?? w.duration(figure.minutes!),
                    style: context.type.headlineSmallEmphasized,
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
      ExpressiveThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => ExpressiveSlideToConfirm(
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
  }) => _Row(
    leading: SizedBox(
      width: 48,
      child: Center(
        child: _Figure(
          over
              ? ExpressiveMaterialShape.softBurst
              : ExpressiveMaterialShape.cookie4Sided,
          size: 36,
          color: over
              ? context.colors.primary
              : context.colors.primaryContainer,
          child: ExpressiveIcon(
            ExpressiveSymbols.attachFile,
            size: 20,
            color: over
                ? context.colors.onPrimary
                : context.colors.onPrimaryContainer,
          ),
        ),
      ),
    ),
    title: label,
    facts: takesDrops ? context.words.dropFiles : hint,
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
  }) => LayoutBuilder(
    builder: (context, box) {
      const gaps = 36.0;
      final least = leastStage(context);
      // Where the stages don't all fit, they go on to the sheet's edges.
      final over = box.maxWidth >= 4 * least + gaps
          ? 0.0
          : _Page.marginOf(context);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: ExpressiveBoard<Task>(
              padding: EdgeInsets.symmetric(horizontal: over),
              semanticLabel: label,
              columns: columns,
              columnWidth: math.max(
                least,
                ((box.maxWidth - gaps) / 4).floorToDouble(),
              ),
              keyOf: (task) => task.id,
              labelOf: (task) => context.words.text(task.title),
              canMove: canMove,
              onMove: onMove,
              onActivate: onOpen,
              itemBuilder: (_, task) => card(task),
            ),
          ),
        ],
      );
    },
  );

  @override
  Widget lifted(BuildContext context, Widget child) => _Lifted(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: DefaultTextStyle.merge(
        style: context.type.bodyMedium,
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
    final colors = context.colors;
    return _Swells(
      over: over,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.type.labelMedium.copyWith(
            color: over
                ? colors.onPrimary
                : shut
                ? colors.onSurface.withValues(alpha: .38)
                : colors.onSecondaryContainer,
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
  }) => ExpressiveSwipeActions(
    key: key,
    trailing: [
      ExpressiveSwipeAction(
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
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => ExpressiveSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) {
    // Who is at work stands in one list; each question is one of its own.
    final listed = items is List<AtWork>;
    return ExpressiveAnimatedRows<T>(
      items: items,
      keyOf: keyOf,
      spacing: listed ? _Rows.gap : 0,
      itemBuilder: listed
          ? (context, item) => _InRows(
              first: items.isEmpty || keyOf(items.first) == keyOf(item),
              last: items.isEmpty || keyOf(items.last) == keyOf(item),
              child: builder(context, item),
            )
          : builder,
    );
  }

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    double wide(String words, TextStyle style) =>
        widthOfAll(context, [TextSpan(text: words)], style).ceilToDouble();
    // Its words and its act, and what a snack bar leaves round them.
    final after = act == null
        ? 0.0
        : math.max(58.0, wide(act.$1, context.type.labelLarge) + 24);
    final need = wide(text, context.type.bodyMedium) + after + 34;
    return showExpressiveSnackBar(
      context,
      text,
      actionLabel: act?.$1,
      onAction: act?.$2,
      style: ExpressiveComponentThemeData(
        maximumSize: WidgetStatePropertyAll(
          Size(need.clamp(208, 600), double.infinity),
        ),
      ),
    );
  }

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    final box = anchor.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero) & box.size;
    // A sign stands at the end of its line, and its menu ends there, too.
    final sign = at.width < 64 && standsAtEnd(anchor);
    final widest = [
      for (final choice in choices)
        widthOfAll(anchor, [
              TextSpan(text: choice.label),
            ], anchor.type.bodyLarge) +
            88,
    ].reduce(math.max);
    T? chosen;
    await showExpressiveMenu(
      anchor,
      label: label,
      anchor: !sign
          ? null
          : Directionality.of(anchor) == TextDirection.rtl
          ? Rect.fromLTWH(at.left, at.top, widest, at.height)
          : Rect.fromLTWH(at.right - widest, at.top, widest, at.height),
      matchAnchorWidth: sign,
      entries: [
        for (final choice in choices)
          if (choice.chosen)
            ExpressiveMenuRadioItem(
              Text(choice.label),
              selected: true,
              // After its words, which keep the others' edge.
              check: false,
              icon: choice.leading,
              onSelected: () => chosen = choice.value,
            )
          else
            ExpressiveMenuItem(
              Text(choice.label),
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
      ],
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
  }) => showExpressiveDialog<T>(
    context: context,
    builder: (dialog) => ExpressiveDialog(
      title: Text(title),
      text: stintText(message),
      actions: [
        for (final (value, label, act) in answers)
          ExpressiveDialogAction(
            Text(label),
            value: value,
            filled: act == StudioAct.main,
            isDestructiveAction: act == StudioAct.danger,
          ),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) =>
      showExpressiveImageViewer(context, images: pictures, initialIndex: first);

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
    _raise<void>(
      context,
      width: 960,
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

/// A place a card can be let go on; it swells and turns round under the card.
class _Swells extends StatelessWidget {
  const _Swells({required this.over, required this.child});

  final bool over;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExpressiveSpringValue(
    value: over ? 28 : 12,
    motion: ExpressiveMotionKey.fastSpatial,
    builder: (context, corner, child) => DecoratedBox(
      decoration: ShapeDecoration(
        color: over
            ? context.colors.primary
            : context.colors.secondaryContainer,
        shape: _round(math.max(0, corner)),
      ),
      child: child,
    ),
    child: child,
  );
}

/// The look's clock face over the page; it comes back with the minute of the day.
Future<int?> _pickMinute(
  BuildContext context, {
  required String title,
  required int minute,
}) async {
  final clock = ExpressiveTimePickerController(
    hour: minute ~/ 60,
    minute: minute % 60,
    is24Hour: true,
  );
  final chosen = await showExpressiveDialog<int>(
    context: context,
    builder: (dialog) => ExpressiveTimePickerDialog(
      title: Text(title),
      dismiss: ExpressiveTextButton(
        onPressed: () => Navigator.pop(dialog),
        child: Text(dialog.words.cancel),
      ),
      confirm: ExpressiveTextButton(
        onPressed: () => Navigator.pop(dialog, clock.hour * 60 + clock.minute),
        child: Text(dialog.words.apply),
      ),
      child: ExpressiveTimePicker(controller: clock),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => clock.dispose());
  return chosen;
}
