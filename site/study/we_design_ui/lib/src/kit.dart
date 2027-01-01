part of '../stint_we_design.dart';

const _icons = {
  StudioSign.add: WeIcons.add,
  StudioSign.back: WeIcons.back,
  StudioSign.close: WeIcons.close,
  StudioSign.check: WeIcons.done,
  StudioSign.again: WeIcons.refresh,
  StudioSign.more: WeIcons.more,
  StudioSign.edit: WeIcons.pencil,
  StudioSign.delete: WeIcons.delete,
  StudioSign.move: WeIcons.transfer2,
  StudioSign.complete: WeIcons.done2,
  StudioSign.selectSeveral: WeIcons.checklist,
  StudioSign.picked: WeIcons.done2Filled,
  StudioSign.filters: WeIcons.filter,
  StudioSign.play: WeIcons.play,
  StudioSign.pause: WeIcons.pause,
  StudioSign.printer: WeIcons.send,
  StudioSign.tour: WeIcons.discover,
  StudioSign.chat: WeIcons.comment,
  StudioSign.project: WeIcons.folder,
  StudioSign.task: WeIcons.checklist,
  StudioSign.entry: WeIcons.time,
  StudioSign.write: WeIcons.pencil,
  StudioSign.talks: WeIcons.comment,
  StudioSign.folder: WeIcons.folder,
  StudioSign.text: WeIcons.note,
  StudioSign.map: WeIcons.location,
  StudioSign.picture: WeIcons.album,
  StudioSign.sheet: WeIcons.grid,
  StudioSign.today: WeIcons.home,
  StudioSign.tasks: WeIcons.checklist,
  StudioSign.projects: WeIcons.folder,
  StudioSign.time: WeIcons.time,
  StudioSign.chats: WeIcons.comment,
  StudioSign.settings: WeIcons.setting,
  StudioSign.light: WeIcons.lightMode,
  StudioSign.dark: WeIcons.darkMode,
};

/// Stint's pages in WeUI's parts: white cells on grey, a question as a notice
/// whose answers are its foot, and everything to choose from rising from the
/// bottom of a phone.
class _WeKit extends StudioKit {
  const _WeKit();

  // Room.

  @override
  double get gutter => 16;
  @override
  double get bare => 0;
  @override
  double get fieldsWidth => 376;
  @override
  double get columnGap => 16;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.type, c = context.colors;
    return StudioText(
      title: t.title,
      name: t.title,
      row: t.body,
      body: t.body,
      reading: t.reading,
      quiet: t.secondary,
      small: t.secondary.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      heading: t.heading,
      faint: c.inkMuted,
      good: c.accent,
      goodGround: c.accent.withValues(alpha: .1),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      switch (_icons[sign]) {
        final icon? => WeIcon(icon, size: size, color: color),
        // What is not picked, or not done.
        null => _Circle(size: size, color: color),
      };

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      Padding(
        // The words after it stand under those after a face.
        padding: const EdgeInsetsDirectional.only(end: 2),
        child: SizedBox.square(
          dimension: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.colors.fill,
              borderRadius: BorderRadius.circular(context.look.corners.tag),
            ),
            child: Center(child: this.sign(sign, size: 24)),
          ),
        ),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  /// Two small pictures on one grey one, as a chat app has them for a group.
  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.fill,
        borderRadius: BorderRadius.circular(size / 9),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: size / 18,
        children: [
          for (final who in members.take(2))
            face(context, who, size: size * 4 / 9),
        ],
      ),
    ),
  );

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) {
    final (icon, color) = _projectLook(context, project);
    return _Tile(icon, color, size: small ? 20 : 40);
  }

  @override
  Color? nameColor(BuildContext context, String who) => context.colors.link;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _tints[who],
        borderRadius: BorderRadius.circular(_agentIcons[who] == null ? 2 : 4),
      ),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      WeTaskMark(state: state, size: size ?? 20, semanticLabel: label);

  @override
  Widget badge(int count, String label) => Builder(
    builder: (context) =>
        WeBadge(label: context.words.number(count), semanticLabel: label),
  );

  @override
  Widget count(BuildContext context, int value) => WeCounter(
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
    bar: _barOf(context, title: title, back: back, acts: acts),
    head: _Head(title: title, back: back, acts: acts),
    scroll: scroll,
    // A talk has its own room at the sides.
    bare: body is _TalkFrame,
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
  }) => _TalkPage(
    mark: mark,
    title: title,
    facts: facts,
    views: views.names.length > 1 ? _tabs(context, views) : null,
    act: act,
    back: back,
    scroll: scroll,
    body: body,
  );

  /// What a project is about stands beside its talk, under one head.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => switch (page(body)) {
    PageEdges(child: final _TalkPage talk) => PageEdges(
      child: talk.beside(side),
    ),
    final alone when side == null => alone,
    _ => page(together(body, side)),
  };

  @override
  Route<void> route(WidgetBuilder builder) =>
      WePageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  /// The views of a page, one of them chosen: as wide as a phone's page, as wide
  /// as their names on a wider window.
  Widget _tabs(BuildContext context, StudioViews views) {
    String? newIn(int i) => switch (views.badges[i]) {
      (final count, _) => context.words.number(count),
      null => null,
    };
    return WeSegmentedButton<int>(
      semanticLabel: views.label,
      expand: context.isPhone,
      value: views.open,
      onChanged: views.onChanged,
      segments: [
        for (final (i, name) in views.names.indexed)
          WeSegment(
            value: i,
            label: [name, ?newIn(i)].join(' '),
            semanticLabel: [
              name,
              ?views.badges[i]?.$2,
            ].join(context.words.listSeparator),
          ),
      ],
    );
  }

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      context.isPhone
      ? _tabs(context, views)
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: _tabs(context, views),
        );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => switch (kind) {
    StudioCard.message => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SizedBox(
        width: double.infinity,
        child: _Notice(child: child),
      ),
    ),
    // Its fields are cells, white themselves.
    StudioCard.form when child is _Form => child,
    _ => _Block(child: child),
  };

  /// A question is a notice of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: _Notice(child: child),
  );

  /// Its answers are the notice's foot, so that nothing under the question is
  /// set in.
  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          face(context, who, size: 40),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question, style: text(context).name),
                Facts(facts),
              ],
            ),
          ),
          StintEdgeSign(sign: 16, child: open),
        ],
      ),
      body,
    ],
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    final end = switch (trailing) {
      // As large as the title it stands beside.
      Text(:final data?) => Text(data),
      _ => trailing,
    };
    // What was said about a task stands on the page itself, as every talk does.
    if (_OnGrey.of(context) || title == context.words.comments) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          _Title(title, end: end),
          child,
        ],
      );
    }
    return switch (child) {
      Lines(:final lines) => _Block(
        title: title,
        end: end,
        padding: const EdgeInsets.symmetric(horizontal: _side),
        child: _Lines(lines),
      ),
      // Its cells have their own room.
      WeTable() => _Block(
        title: title,
        end: end,
        padding: EdgeInsets.zero,
        child: child,
      ),
      _ when _InList.of(context) => _Block(
        title: title,
        end: end,
        padding: EdgeInsets.zero,
        child: child,
      ),
      _ => _Block(title: title, end: end, child: child),
    };
  }

  /// The key goes under the words where a word would break beside it.
  @override
  Widget over(Widget words, Widget act) => RawBesideOrUnder(
    spacing: along(12),
    underSpacing: down(8),
    end: act,
    child: words,
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      if (title != null) _Title([title, ?aside].join(context.words.dot)),
      _Group(children: rows),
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

  /// What stands under a question begins where its words do.
  @override
  double underMark(BuildContext context) => 52;

  /// A notice is as wide as its answers at every width.
  @override
  bool bodyAtEdge(BuildContext context) => true;

  /// The talk of a project has a list and what it is about beside it.
  @override
  bool namesInColumns(BuildContext context) =>
      MediaQuery.sizeOf(context).width /
          MediaQuery.textScalerOf(context).scale(1) >=
      1000;

  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) {
    final row = this.row(
      context,
      // So that the words begin where those of the questions do.
      leading: face(context, who),
      title: title,
      facts: facts,
      // Large type wraps the line rather than lose how far it is.
      factLines: 5,
      trailing: time,
      onPressed: onPressed,
    );
    return context.crew.atWork.firstOrNull?.who == who
        ? row
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const _Rule(inset: 68, reach: false), row],
          );
  }

  @override
  Widget line(BuildContext context) => const _Rule();

  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) => super.factsHead(
    context,
    title,
    act: act == null ? null : StintEdgeSign(sign: 16, child: act),
    next: next,
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => _Fields(fields);

  @override
  Widget form(BuildContext context, List<Widget> parts, {double gap = 14}) =>
      _Form(parts);

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.fill,
      borderRadius: BorderRadius.circular(context.look.corners.card),
    ),
    child: Padding(padding: padding, child: child),
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Group(
    children: [
      for (final (name, value, onPressed) in terms)
        WeListTile(
          title: Text(name),
          trailing: Text(value, textAlign: TextAlign.end),
          showChevron: onPressed != null,
          onTap: onPressed,
        ),
    ],
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => WeAccordion<int>(
    framed: !_OnWhite.of(context),
    children: [
      for (final (i, fold) in folds.indexed)
        WeDisclosure(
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
    child: WeStatusView(
      compact: true,
      title: Text(title),
      message: stintText(body),
      actions: [
        if (act != null)
          WeButton.primary(
            onPressed: onAct,
            size: WeButtonSize.medium,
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
    child: ExcludeSemantics(
      child: _Block(
        child: Column(
          spacing: 24,
          children: [
            for (var i = 0; i < 5; i++)
              const Row(
                spacing: 12,
                children: [
                  WeSkeleton.avatar(size: 40),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        WeSkeleton.text(width: 180),
                        WeSkeleton.text(width: 120),
                      ],
                    ),
                  ),
                ],
              ),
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
  }) => Center(
    child: WeStatusView(
      icon: const WeIcon(WeIcons.errorFilled),
      tone: WeTone.danger,
      title: Text(title),
      message: Text(help),
      actions: [
        WeButton.primary(onPressed: onRetry, child: Text(context.words.retry)),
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
    final across = wide && context.isPhone;
    // What a page begins with is its green key.
    if (label == context.words.newTask) act = StudioAct.main;
    final size = across ? WeButtonSize.large : WeButtonSize.small;
    // The words say it.
    final icon = sign == null
        ? null
        : ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(size: across ? 20 : 16),
              child: sign,
            ),
          );
    final button = switch (act) {
      StudioAct.main => WeButton.primary(
        onPressed: onPressed,
        size: size,
        expand: across,
        icon: icon,
        child: Text(label),
      ),
      StudioAct.quiet => WeButton.text(
        onPressed: onPressed,
        size: size,
        expand: across,
        icon: icon,
        child: Text(label),
      ),
      _ => WeButton(
        onPressed: onPressed,
        size: size,
        expand: across,
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        child: Text(label),
      ),
    };
    return wide && !across
        ? Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: button,
          )
        : button;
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
    Widget button = WeTooltip(
      message: hint ?? label,
      child: WeIconButton(
        icon: this.sign(sign),
        semanticLabel: label,
        onPressed: onPressed,
        style: small
            ? const WeStyle(
                iconSize: WidgetStatePropertyAll(20),
                minimumSize: WidgetStatePropertyAll(Size.square(32)),
              )
            : null,
      ),
    );
    // It ends the line of the search field.
    if (sign == StudioSign.filters) {
      button = StintEdgeSign(sign: 18, child: button);
    }
    return switch (badge) {
      (final count, final said) when count > 0 => WeBadge(
        label: context.words.number(count),
        semanticLabel: said,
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
      StintEdgeSign(sign: 15, child: super.rowMenu(context, label, open: open));

  @override
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) =>
      _OnWhite.of(context)
      ? _Answers(answers)
      : super.answers(context, answers);

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.isPhone;
    // A key as wide as the page has no width of its own to go by.
    Widget words(String label) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(label, style: context.type.label),
    );
    final no = button(context, other.$1, other.$2, wide: phone);
    final yes = button(
      context,
      main.$1,
      main.$2,
      act: StudioAct.main,
      wide: phone,
    );
    return phone
        ? StintPair(
            first: no,
            second: yes,
            measureFirst: words(other.$1),
            measureSecond: words(main.$1),
          )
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
        child: Opacity(
          opacity: states.contains(WidgetState.pressed) ? .5 : 1,
          child: WeSurface(
            face: WeFace(
              radius: context.look.corners.tag,
              focus: states.contains(WidgetState.focused),
            ),
            child: child,
          ),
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
    value: options
        .firstWhere((option) => option.$1 == value, orElse: () => options.first)
        .$2,
    onPressed: (anchor) async {
      final chosen = await menu<int>(
        anchor,
        label: label,
        choices: [
          for (final (i, (option, name)) in options.indexed)
            StudioChoice(i, name, chosen: option == value),
        ],
      );
      if (chosen != null) onChanged(options[chosen].$1);
    },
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
    // Over a wide page it hugs its words, as the views of a page do.
    final across = wide && (context.isPhone || _InList.of(context));
    return clears
        ? Semantics(
            container: true,
            explicitChildNodes: true,
            label: label,
            child: RawChipGroup(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (option, name) in options)
                  WeChip(
                    label: Text(name),
                    // As large as the words it stands beside.
                    style: _asWords(context),
                    selected: option == value,
                    onSelected: (on) => onChanged(on ? option : null),
                  ),
              ],
            ),
          )
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: WeSegmentedButton<T>(
              semanticLabel: label,
              expand: across,
              segments: [
                for (final (value, name) in options)
                  WeSegment(value: value, label: name),
              ],
              // Only a choice that clears may have none.
              value: value ?? options.first.$1,
              onChanged: onChanged,
            ),
          );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => _Cell(
    child: WeListTile.toggle(
      title: Text(label),
      subtitle: note == null ? null : Text(note, style: text(context).quiet),
      value: value,
      onChanged: onChanged,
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
  }) => WeSlider(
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
      ? WeChip(
          label: Text(label),
          selected: on ?? false,
          onSelected: onPressed == null ? null : (_) => onPressed(),
        )
      : WeChip(
          label: Text(label),
          onDeleted: remove.$2,
          deleteLabel: remove.$1,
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
          controller: controller,
          lines: lines,
          most: most,
          onChanged: onChanged,
        ),
      );
    }
    return _Cell(
      child: WeTextField(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        suffixText: unit,
        keyboardType: unit == null ? null : TextInputType.number,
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
      ),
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
    return open
        ? WeRadioGroup<T>(
            labelText: label,
            errorText: error,
            groupValue: value,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            onChanged: onChanged,
          )
        : _Cell(
            child: WeSelect<T>(
              labelText: label,
              hintText: hint,
              errorText: error,
              items: [
                for (final (value, name) in options)
                  WeSelectItem(value: value, label: name),
              ],
              value: value,
              onChanged: onChanged,
            ),
          );
  }

  @override
  StudioSeveral get several => StudioSeveral.row;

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
        ? WeCheckboxGroup<T>(
            labelText: label,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : _Cell(
            child: WeTagInput<T>(
              labelText: label,
              hintText: hint,
              errorText: error,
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
  }) => _Cell(
    child: WeDatePicker(
      labelText: label,
      value: value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040, 12, 31),
      currentDate: studyToday,
      onChanged: (date) {
        if (date != null) onChanged(date);
      },
    ),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => _Cell(
    child: WeDateRangePicker(
      labelText: label,
      value: WeDateRange(start: value.start, end: value.end ?? value.start),
      firstDate: first,
      lastDate: last,
      currentDate: studyToday,
      onChanged: (range) => onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => _Cell(
    child: WeTimeField(
      labelText: label,
      value: WeTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      alwaysUse24HourFormat: true,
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
  }) => _Cell(child: _Named(label, child: child));

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => WeSearchField(
    // As high as the buttons beside it.
    style: context.isPhone
        ? null
        : WeStyle(
            minimumSize: WidgetStatePropertyAll(
              Size(0, context.isDesktop ? 28 : 32),
            ),
          ),
    semanticLabel: hint,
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
  }) => WePopover(
    semanticLabel: label,
    // Two groups beside each other, each choice on one line.
    width: 480,
    alignEnd: true,
    builder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) =>
        _OnWhite(side: 16, child: Builder(builder: builder)),
  );

  // A talk.

  @override
  double get talkWidth => _besideList;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context), vertical: 16);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      child: StintRoom(
        padding: EdgeInsets.symmetric(
          horizontal: _Page.sideOf(context),
          vertical: 16,
        ),
        child: form,
      ),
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
  }) => WeFollowEnd(
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  /// While an agent works, the key that sends stops it.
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
    final crew = context.crew;
    final talk = context.findAncestorWidgetOfExactType<TalkView>()?.talk;
    final field = _Composer(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
      onStop: !(talk?.working ?? false)
          ? null
          : () {
              for (final message in talk!.messages) {
                if (!message.arrived && !message.stopped) crew.stop(message);
              }
            },
    );
    return triggers.isEmpty
        ? field
        : WeMentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => _ComposerFace(
    child: Row(
      spacing: 8,
      children: [
        _Tool(WeIcons.close, label: context.words.cancel, onPressed: onCancel),
        Expanded(child: WeSoundBars.recording(level)),
        Text(length, style: text(context).small),
        _SendKey(
          icon: WeIcons.arrowUp,
          label: context.words.send,
          onPressed: onSend,
        ),
      ],
    ),
  );

  /// Only Maya speaks: her voice stands in green, where her words do.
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
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 46),
      child: _Bubble(
        own: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            WeIconButton(
              icon: WeIcon(playing ? WeIcons.pauseFilled : WeIcons.playFilled),
              semanticLabel: playing ? w.pause : w.play,
              onPressed: onPlay,
              style: const WeStyle(
                foregroundColor: WidgetStatePropertyAll(_onGreen),
                minimumSize: WidgetStatePropertyAll(Size.square(24)),
              ),
            ),
            SizedBox(
              width: 150,
              child: WeSoundBars(
                levels: levels,
                position: position,
                duration: length,
                onSeek: onSeek,
                semanticLabel: w.voiceMessage,
              ),
            ),
            Text(
              w.playLength(length),
              style: text(context).small.copyWith(color: _onGreen),
            ),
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
  }) {
    final bubble = WeBubble(
      side: own ? WeBubbleSide.outgoing : WeBubbleSide.incoming,
      text: text,
      position: position,
      sender: sender,
      time: time,
      status: status,
      alwaysUse24HourFormat: true,
    );
    final c = context.crew.c;
    final picture = SizedBox(
      width: 36,
      child: switch (position) {
        RawChatRunPosition.single || RawChatRunPosition.first => face(
          context,
          own
              ? 'maya'
              : everybodyElse.firstWhere((id) => c.personName(id) == sender),
        ),
        _ => null,
      },
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: own
          ? [Expanded(child: bubble), picture]
          : [picture, Expanded(child: bubble)],
    );
  }

  /// Small keys under one another stand as far apart as beside one another.
  @override
  Widget run(List<Widget> buttons) => Builder(
    builder: (context) => Wrap(
      spacing: 8,
      runSpacing: math.max(0, 40 - RawTapTargets.of(context).sizeOn().height),
      children: buttons,
    ),
  );

  /// Maya's words stand at her side in a room too, as in every group.
  @override
  Widget message(BuildContext context, MessageLine line) =>
      line.message.who == 'maya'
      ? MessageLine(
          line.message,
          sides: true,
          follows: line.follows,
          followed: line.followed,
          startsDay: line.startsDay,
        )
      : _Said(line);

  @override
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) =>
      context.words.text(message.text).isEmpty ? words : _Bubble(child: words);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => WeArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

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
      WeCodeBlock.lines(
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
  }) => WeMeter.parts(
    [
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _tints[share.who],
        ),
    ],
    total: left == null
        ? null
        : shares.fold(left.$1.toDouble(), (sum, share) => sum! + share.minutes),
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
    semanticLabel: label,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return _Block(
      child: StintColumns(
        minWidth: context.isPhone ? 150 : 200,
        spacing: 16,
        children: [
          for (final figure in figures)
            WeStat(
              label: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              change: figure.change == 0
                  ? null
                  : w.duration(figure.change.abs()),
              trend: figure.change == 0
                  ? null
                  : figure.change > 0
                  ? WeStatTrend.up
                  : WeStatTrend.down,
              comparison: figure.change == 0 ? figure.note : figure.beside,
            ),
        ],
      ),
    );
  }

  @override
  HoursTableWords hoursTableWords(BuildContext context) {
    final type = context.type;
    return HoursTableWords(
      head: type.secondary,
      body: type.body.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      strong: type.label,
      cell: 16,
      around: 2 * (_side - 8),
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
    final strong = context.type.label;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Widget hours(int minutes, {bool strongly = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: strongly ? strong : null,
    );
    return WeTable(
      semanticLabel: label,
      columns: [
        WeTableColumn(label: Text(w.name), flex: 1.4),
        for (final project in projects)
          WeTableColumn(label: Text(c.projectName(project)), numeric: true),
        WeTableColumn(label: Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ExcludeSemantics(child: _Face(who, size: 24)),
                Flexible(child: Text(c.personName(who))),
              ],
            ),
            for (final minutes in minutes) hours(minutes),
            hours(sum(minutes), strongly: true),
          ],
        [
          Text(w.everybody, style: strong),
          for (final (i, _) in projects.indexed)
            hours(
              sum([for (final (_, minutes) in rows) minutes[i]]),
              strongly: true,
            ),
          hours(
            sum([for (final (_, minutes) in rows) sum(minutes)]),
            strongly: true,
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
  }) => _Bars(label: label, names: names, minutes: minutes, height: 180);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: WeStepProgress(steps: names, currentStep: now),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      WeThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => WeSlideToConfirm(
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
  }) => WeListTile(
    title: Text(label),
    subtitle: Text(
      takesDrops ? context.words.dropFiles : hint,
      style: text(context).quiet,
    ),
    trailing: WeIcon(
      WeIcons.add,
      size: 24,
      color: over ? context.colors.accent : null,
    ),
    selected: over,
    semanticLabel: label,
    onTap: onPressed,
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
    builder: (context, box) => WeBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        MediaQuery.textScalerOf(context).scale(190),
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
  Widget lifted(BuildContext context, Widget child) => WeSurface(
    face: WeFace(
      fill: context.colors.raised,
      radius: context.look.corners.tag,
      lift: 1,
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: DefaultTextStyle(style: context.type.body, child: child),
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
        color: over ? c.accent : c.raised,
        borderRadius: BorderRadius.circular(context.look.corners.tag),
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: context.type.label.copyWith(
            color: over
                ? c.onAccent
                : shut
                ? c.inkOff
                : c.ink,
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
  }) => WeSwipeActions(
    key: key,
    endActions: [
      WeSwipeAction(
        label: label,
        isDestructiveAction: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => WeSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => WeAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showWeToast(
    context,
    Text(text),
    duration: act == null ? null : const Duration(seconds: 6),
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
    // What there is to choose from rises from a phone's foot: one of several
    // with a tick, what can be done as WeUI's action sheet.
    if (anchor.isPhone) {
      if (choices.any((choice) => choice.chosen)) {
        return showWeBottomSheet<T>(
          context: anchor,
          title: Text(label),
          flush: true,
          builder: (sheet) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, choice) in choices.indexed) ...[
                if (i > 0) const _Rule(inset: 16, reach: false),
                WeListTile(
                  title: Text(choice.label),
                  trailing: choice.chosen
                      ? WeIcon(
                          WeIcons.done,
                          size: 20,
                          color: sheet.colors.accent,
                        )
                      : null,
                  onTap: () => Navigator.pop(sheet, choice.value),
                ),
              ],
            ],
          ),
        );
      }
      await showWeActionSheet(
        context: anchor,
        semanticLabel: label,
        actions: [
          for (final choice in choices)
            WeSheetAction(
              choice.label,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
      );
      return chosen;
    }
    final atEnd = standsAtEnd(anchor);
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => WeMenu(
        semanticLabel: label,
        alignEnd: atEnd,
        entries: [
          for (final choice in choices)
            WeMenuEntry(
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
  }) => showWeDialog<T>(
    context: context,
    isAlert: true,
    builder: (dialog) => WeDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          if (act == StudioAct.main)
            WeButton.primary(
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            )
          else
            WeButton(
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
  ) => showWeImageViewer(context, images: pictures, initialIndex: first);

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
    final pager = WeCarouselController(initialPage: first);
    _raise<void>(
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
