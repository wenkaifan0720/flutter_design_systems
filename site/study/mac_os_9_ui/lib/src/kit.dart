part of '../stint_mac_os_9.dart';

/// Stint's pages in Mac OS 9's parts: windows, group boxes and lists, a question as
/// a letter that waits for its answer. Everything stands on [grid].
class _MacOs9Kit extends StudioKit {
  const _MacOs9Kit(this.grid);

  final MacOs9Grid grid;

  double _whole(double gap) =>
      gap <= 0 ? 0 : grid.size(math.max(1, grid.round(gap)));

  @override
  double down(double gap) => _whole(gap);

  @override
  double along(double gap) => _whole(gap);

  @override
  double get gutter => grid.size(12);

  @override
  double get columnGap => grid.size(10);

  @override
  double get bare => 0;

  @override
  double get fieldsWidth => grid.size(260);

  @override
  double get talkWidth => grid.size(620);

  @override
  double get markGap => grid.size(8);

  /// As large as Mac OS 9 draws a face.
  @override
  double underMark(BuildContext context) => grid.size(32) + along(markGap);

  @override
  Widget set(Text text) => MacOs9Text.rich(
    TextSpan(text: text.data, children: [?text.textSpan]),
    style: text.style,
    textAlign: text.textAlign,
    softWrap: text.softWrap,
    overflow: text.overflow,
    maxLines: text.maxLines,
    semanticsLabel: text.semanticsLabel,
  );

  /// The letters keep the lines they are drawn for.
  @override
  TextStyle open(TextStyle style, double height) => style;

  @override
  StudioText text(BuildContext context) {
    final t = context.look.textTheme, c = context.look.colors;
    final quiet = t.caption.copyWith(color: c.secondaryText);
    final list = t.list.copyWith(color: c.text);
    return StudioText(
      title: t.body.copyWith(color: c.text),
      name: t.body.copyWith(color: c.text),
      row: list,
      body: list,
      reading: list,
      quiet: quiet,
      small: quiet,
      heading: t.heading.copyWith(color: c.text),
      faint: c.secondaryText,
      good: c.isDark ? const Color(0xFF99CC99) : const Color(0xFF006600),
      goodGround: c.list,
      bad: c.error,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      MacOs9Icon(_signs[sign]!, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      _Tile(_signs[sign]!);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) => _Face(
    who,
    // A row under a mouse is as high as a small picture.
    size: size < 24 && !MacOs9Theme.isTouched(context) ? 16 : size,
  );

  /// As wide as a folder.
  @override
  double get faceOverMarks => 16;

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => _Folder(project, large: !small);

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) =>
      _Swatch(math.max(0, everybody.indexOf(who)));

  @override
  Widget share(BuildContext context, String who, int at) => _Swatch(at);

  @override
  Widget state(RawWorkState state, {double? size, String? label}) =>
      MacOs9WorkMark(state: state, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => MacOs9Counter(
    value: value,
    format: (value) => context.words.number(value.toInt()),
    textStyle: text(context).quiet,
  );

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
    facts: facts,
    back: back,
    acts: [?act],
    // One view is no choice.
    views: views.names.length < 2 ? null : views,
    scroll: scroll,
    talk: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      MacOs9PageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _Page.marginsOf(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      _Choice(
        label: views.label,
        menuLabel: context.words.view,
        names: _namesOf(context, views),
        short: views.names,
        said: [
          for (final (i, name) in views.names.indexed)
            [name, ?views.badges[i]?.$2].join(context.words.listSeparator),
        ],
        open: views.open,
        wide: wide || context.isPhone,
        onChanged: views.onChanged,
      );

  /// The names of some views, each with how much is new or how many are in it.
  static List<String> _namesOf(BuildContext context, StudioViews views) => [
    for (final (i, name) in views.names.indexed)
      switch ((views.badges[i], views.counts?[i])) {
        ((final count, _), _) => '$name (${context.words.number(count)})',
        (_, final count?) => '$name ($count)',
        _ => name,
      },
  ];

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) => _Plate(child: child);

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _Section(
    title,
    end: trailing,
    // What teammates say stands on the window, as in a chat.
    ground: title == context.words.comments ? _GroundOf.none : null,
    child: child,
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final box = MacOs9List(children: rows);
    return title == null
        ? box
        : _Section(
            title,
            end: stintText(aside),
            ground: _GroundOf.none,
            child: box,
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
    // Part of the row to a screen reader, as its words are.
    leading: onHold == null
        ? leading
        : Semantics(onLongPress: onHold, child: leading),
    title: Text(title, maxLines: titleLines, overflow: TextOverflow.ellipsis),
    facts: facts == null
        ? null
        : Text(
            facts,
            maxLines: factLines ?? 3,
            overflow: TextOverflow.ellipsis,
          ),
    selected: selected,
    onPressed: onPressed,
    act: act,
    trailing: trailing,
  );

  @override
  Widget line(BuildContext context) => const MacOs9Divider();

  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : down(10)),
    child: child,
  );

  @override
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => _Plate(
    child: _Letter(
      who: who,
      says: question,
      facts: facts,
      act: open,
      child: body,
    ),
  );

  @override
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) => _Row(
    onPressed: onPressed,
    leading: _Face(who, size: 32, named: false),
    trailing: time,
    title: Text(title),
    facts: Text(facts),
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => MacOs9List(
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(
          _whole(padding.left),
          _whole(padding.top),
          _whole(padding.right),
          _whole(padding.bottom),
        ),
        child: child,
      ),
    ],
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => card(
    context,
    StudioCard.facts,
    MacOs9DescriptionList(
      entries: [
        for (final (label, value, onPressed) in terms)
          MacOs9Description(
            label: label,
            value: onPressed == null
                ? Text(value)
                : MacOs9Link(
                    onPressed: onPressed,
                    semanticLabel: '$label, $value',
                    child: Text(value),
                  ),
          ),
      ],
    ),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => MacOs9Accordion<int>(
    children: [
      for (final (i, fold) in folds.indexed)
        MacOs9Disclosure(
          value: i,
          label: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KitText(fold.title, style: text(context).row),
              KitText(fold.facts, style: text(context).quiet),
            ],
          ),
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
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: down(32)),
    child: MacOs9StatusView(
      picture: sign == null ? null : _Tile(_signs[sign]!),
      title: Text(title),
      message: stintText(body),
      actions: [if (act != null) button(context, act, onAct)],
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: down(64)),
      child: Center(
        child: SizedBox(
          width: grid.size(180),
          child: const MacOs9ProgressBar(value: null),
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
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: down(32)),
    child: MacOs9StatusView(
      title: Text(title),
      message: Text(help),
      actions: [button(context, context.words.retry, onRetry)],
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
    final button = MacOs9Button(
      // The words say it.
      icon: sign == null ? null : ExcludeSemantics(child: sign),
      isDefault: act == StudioAct.main,
      onPressed: onPressed,
      child: Text(label),
    );
    // As wide as its words, as far as there is room.
    return wide ? button : IntrinsicWidth(child: button);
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
  }) => _IconAct(
    icon: _signs[sign]!,
    label: label,
    hint: hint,
    act: onPressed,
    bare: small || sign == StudioSign.more,
    badge: badge,
  );

  @override
  Widget run(List<Widget> buttons) =>
      RawChipGroup(spacing: along(10), runSpacing: down(8), children: buttons);

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    final phone = context.inHand;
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
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: along(12),
            runSpacing: down(8),
            children: [no, yes],
          );
  }

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => _Press(
    onPressed: onPressed,
    label: label,
    expanded: open,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: down(3)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: along(5),
        children: [
          SizedBox(
            width: grid.size(9),
            child: MacOs9Icon(
              open ? _Drawn.down : MacOs9Icons.next,
              color: context.look.colors.accent.deep,
            ),
          ),
          Flexible(child: KitText(label, style: text(context).quiet)),
        ],
      ),
    ),
  );

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => _Press(onPressed: onPressed, label: label, child: child);

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) => IntrinsicWidth(
    child: MacOs9Select<int>(
      semanticLabel: label,
      value: options.indexWhere((option) => option.$1 == value),
      items: [
        for (final (i, (_, name)) in options.indexed)
          MacOs9SelectItem(value: i, label: name),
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
      ? MacOs9ToggleGroup<T>(
          semanticLabel: label,
          multiSelectionEnabled: false,
          options: [
            for (final (value, name) in options)
              MacOs9Segment(value: value, label: name),
          ],
          selected: {?value},
          onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
        )
      : _Choice(
          label: label,
          names: [for (final (_, name) in options) name],
          open: options.indexWhere((option) => option.$1 == value),
          wide: wide,
          onChanged: (i) => onChanged(options[i].$1),
        );

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: down(2),
    children: [
      MacOs9Checkbox(
        value: value,
        onChanged: (on) => onChanged(on ?? false),
        label: Text(label),
      ),
      if (note != null)
        Padding(
          padding: EdgeInsetsDirectional.only(start: grid.size(18)),
          child: KitText(note, style: text(context).quiet),
        ),
    ],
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
  }) => MacOs9Slider(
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
  }) => remove != null
      ? MacOs9Chip(
          label: Text(label),
          onDeleted: remove.$2,
          deleteLabel: remove.$1,
        )
      : MacOs9Chip(
          label: Text(label),
          selected: on ?? false,
          onSelected: on == null || onPressed == null
              ? null
              : (_) => onPressed(),
          onPressed: on == null ? onPressed : null,
        );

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
    final grows = wraps && lines == 1 && context.inHand;
    return _Written(
      controller: controller,
      value: value,
      builder: (controller) => MacOs9TextField(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        minLines: lines > 1
            ? lines
            : grows
            ? 1
            : null,
        maxLines: lines > 1
            ? math.max(lines, most ?? lines)
            : grows
            ? 4
            : 1,
        // A title has no line breaks of its own.
        keyboardType: unit != null
            ? TextInputType.number
            : grows
            ? TextInputType.text
            : null,
        textInputAction: grows ? TextInputAction.done : null,
        trailing: unit == null ? null : Text(unit, style: text(context).quiet),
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
  }) => open
      ? MacOs9Field(
          labelText: label,
          errorText: error,
          child: _Choice(
            label: label,
            names: [for (final (_, name) in options) name],
            open: options.indexWhere((option) => option.$1 == value),
            onChanged: (i) => onChanged(options[i].$1),
          ),
        )
      : MacOs9Select<T>(
          labelText: label,
          errorText: error,
          helperText: value == null ? hint : null,
          value: value,
          items: [
            for (final (value, name) in options)
              MacOs9SelectItem(value: value, label: name),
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
  }) {
    final names = {for (final (value, name) in options) value: name};
    if (open) {
      return MacOs9CheckboxGroup<T>(
        labelText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        value: values.toSet(),
        onChanged: (chosen) => onChanged([...chosen]),
      );
    }
    // Everybody at once: quicker than a list to open.
    return MacOs9Field(
      labelText: label,
      errorText: error,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawChipGroup(
          spacing: along(6),
          runSpacing: down(6),
          children: [
            for (final MapEntry(key: value, value: name) in names.entries)
              chip(
                context,
                name,
                on: values.contains(value),
                onPressed: () => onChanged(
                  values.contains(value)
                      ? [...values.where((v) => v != value)]
                      : [...values, value],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => MacOs9DatePicker(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (day) {
      if (day != null) onChanged(calendarDay(day));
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
  }) => MacOs9DateRangePicker(
    labelText: label,
    value: MacOs9DateRange(start: value.start, end: value.end ?? value.start),
    firstDate: first,
    lastDate: last,
    onChanged: (range) => onChanged(RawDateRange(range.start, range.end)),
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => MacOs9TimeField(
    labelText: label,
    value: MacOs9TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    alwaysUse24HourFormat: true,
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: down(10),
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => MacOs9Field(labelText: label, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => MacOs9SearchField(
    semanticLabel: label,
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
  }) => MacOs9Popover(
    semanticLabel: label,
    width: 380,
    // Its button stands at the end of the page.
    alignEnd: true,
    builder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => _InWindow(child: Builder(builder: builder)),
  );

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      // Clear of the scroll bar.
      context.inHand
      ? EdgeInsets.symmetric(vertical: grid.size(10))
      : EdgeInsets.all(grid.size(10));

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: down(10)),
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
  }) {
    final talk = MacOs9FollowEnd(
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    );
    return context.inHand
        ? talk
        : MacOs9ScrollArea(controller: controller, child: talk);
  }

  @override
  Widget field(
    BuildContext context, {
    required TextEditingController controller,
    FocusNode? focusNode,
    required String hint,
    List<RawMentionTrigger> triggers = const [],
    required ValueChanged<String> onSend,
    VoidCallback? onVoice,
  }) => _Writes(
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
  }) =>
      _Speaks(level: level, length: length, onCancel: onCancel, onSend: onSend);

  /// As large as another face in a list.
  @override
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 32,
  }) => super.faces(context, members, size: math.min(size, 32));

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
    return _Plate(
      always: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: along(8),
        children: [
          signButton(
            context,
            playing ? StudioSign.pause : StudioSign.play,
            playing ? w.pause : w.play,
            onPlay,
          ),
          SizedBox(
            width: grid.size(150),
            child: MacOs9SoundBars(
              levels: levels,
              position: position,
              duration: length,
              onSeek: onSeek,
              semanticLabel: w.voiceMessage,
            ),
          ),
          KitText(w.playLength(length), style: text(context).small),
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
  }) => MacOs9ChatBubble(
    text: text,
    side: own ? MacOs9ChatSide.outgoing : MacOs9ChatSide.incoming,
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
      MacOs9ArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

  /// What is new stands there at once, as all did in such a window.
  @override
  Widget appear({required bool isNew, required Widget child}) => child;

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      MacOs9CodeBlock.lines(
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
  }) {
    final sum = shares.fold(0, (sum, share) => sum + share.minutes);
    return MacOs9Meter.parts(
      [
        for (final share in shares)
          RawMeterPart(share.name, share.minutes.toDouble()),
      ],
      label: label,
      total: left == null ? null : (sum + left.$1).toDouble(),
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      legend: legend,
    );
  }

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth / StintTextSize.of(context) >= 150 * figures.length;
        final plates = [
          for (final figure in figures)
            MergeSemantics(
              child: _Plate(
                always: true,
                child: MacOs9Stat(
                  label: figure.label,
                  value: figure.value ?? w.duration(figure.minutes!),
                  footnote: figure.change != 0
                      ? [
                          figure.change > 0 ? '+' : '−',
                          w.duration(figure.change.abs()),
                          if (figure.beside case final beside?) ' $beside',
                        ].join()
                      : figure.note,
                ),
              ),
            ),
        ];
        return wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gutter,
                  children: [
                    for (final plate in plates) Expanded(child: plate),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: down(10),
                children: plates,
              );
      },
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
    String say(int minutes) => minutes == 0 ? '–' : w.duration(minutes);
    return _HoursTable(
      label: label,
      head: [
        w.name,
        for (final project in projects) c.projectName(project),
        w.total,
      ],
      rows: [
        for (final (who, minutes) in rows)
          [
            c.personName(who),
            for (final minutes in minutes) say(minutes),
            say(sum(minutes)),
          ],
      ],
      total: [
        w.everybody,
        for (final i in projects.indexed)
          say(sum([for (final (_, minutes) in rows) minutes[i.$1]])),
        say(sum([for (final (_, minutes) in rows) sum(minutes)])),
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
  }) => _DayBars(label: label, names: names, minutes: minutes, lit: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: MacOs9StepProgress(steps: names, currentStep: now),
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      MacOs9Thumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => MacOs9SlideToConfirm(
    label: label,
    workingLabel: working,
    doneLabel: done,
    onConfirm: onConfirm,
  );

  @override
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  }) => MacOs9Field(
    labelText: label,
    child: MacOs9DropZone(
      semanticLabel: label,
      isDropTarget: over,
      child: Column(
        spacing: down(6),
        children: [
          button(context, context.words.addFiles, onPressed),
          KitText(
            hint,
            textAlign: TextAlign.center,
            style: text(context).quiet,
          ),
        ],
      ),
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
    builder: (context, box) => MacOs9Board<Task>(
      semanticLabel: label,
      columns: columns,
      // All four stand side by side in a window of 1,280.
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 3 * grid.size(12)) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) => _Raised(
    child: Padding(padding: EdgeInsets.all(grid.size(6)), child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final c = context.look.colors;
    return MacOs9Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, over ? c.selection : c.face)
        ..outline(
          0,
          0,
          canvas.width,
          canvas.height,
          shut ? c.disabledText : c.text,
        ),
      child: Center(
        child: KitText(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).small
              .copyWith(color: shut ? c.disabledText : c.text),
        ),
      ),
    );
  }

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => MacOs9Swap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => MacOs9AnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: items is List<AtWork>
        ? (context, item) => item == items.first
              ? builder(context, item)
              // As between the rows of other lists.
              : Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: context.look.colors.shades[11],
                        width: context.px(1),
                      ),
                    ),
                  ),
                  child: builder(context, item),
                )
        : builder,
  );

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) {
    final shown = showMacOs9Toast(
      context,
      Text(text),
      actionLabel: act == null ? null : Text(act.$1),
      onAction: act?.$2,
    );
    return StudioNotice(shown.closed, shown.dismiss);
  }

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
      closing: Duration.zero,
      menu: (context, builder) => MacOs9Menu(
        semanticLabel: label,
        entries: [
          for (final choice in choices)
            MacOs9MenuEntry(
              label: choice.label,
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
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
  }) => showMacOs9Dialog<T>(
    context: context,
    isAlert: true,
    semanticLabel: title,
    builder: (dialog) => MacOs9Alert(
      message: Text(title),
      detail: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          MacOs9Button(
            isDefault: act == StudioAct.main || act == StudioAct.danger,
            isCancel: value == null,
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
  ) => showMacOs9ImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) => showMacOs9Dialog<void>(
    context: context,
    builder: (_) => _Viewer(
      c: context.host.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  );
}
