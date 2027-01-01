part of '../stint_liquid_glass_design.dart';

/// Stint's pages in Liquid Glass's parts. What is read and set lies on plain lists; glass is what floats over them.
class _GlassKit extends StudioKit {
  const _GlassKit({required this.desk});

  /// Whether its parts have a Mac's sizes.
  final bool desk;

  // Room.

  /// Lists and cards keep the room round them themselves, as Apple's sections do.
  @override
  double between(double gap) => gap > 12 ? 0 : gap;
  @override
  double get bare => desk ? 12 : 20;
  @override
  double get columnGap => 16;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop;
    final ink = _Ink.label.at(context), grey = _Ink.secondary.at(context), green = _Ink.green.at(context);
    TextStyle style(double size, double line, {FontWeight? weight, Color? color}) => TextStyle(fontSize: size, height: line / size, fontWeight: weight, color: color ?? ink);
    final small = (desk ? style(11, 14, color: grey) : style(13, 18.2, color: grey)).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return StudioText(
      title: desk ? style(17, 22, weight: FontWeight.w700) : style(22, 28, weight: FontWeight.w700),
      // A Mac's lines are 16 and 18 points high; a little more, which no line gets, keeps a browser's letters where Apple's stand.
      name: desk ? style(13, 16.13, weight: FontWeight.w700) : style(17, 22, weight: FontWeight.w600),
      row: desk ? style(13, 16.13) : style(17, 22),
      body: desk ? style(13, 18.2) : style(17, 22),
      reading: desk ? style(13, 18.2) : style(17, 24),
      quiet: desk ? style(11, 14, color: grey) : style(15, 20, color: grey),
      small: small,
      heading: desk ? style(13, 16.13, weight: FontWeight.w700) : style(15, 20, weight: FontWeight.w600),
      faint: grey,
      good: Color.lerp(green, _dark(context) ? const Color(0xFFFFFFFF) : const Color(0xFF000000), .35)!,
      goodGround: green.withValues(alpha: .18),
      bad: _Ink.red.at(context),
    );
  }

  @override
  TextStyle open(TextStyle style, double height) => style.copyWith(height: math.min(height, 1.4));

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) => Icon(_signs[sign], size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) {
    final color = who != null
        ? _hues[who]!
        : switch (sign) {
            StudioSign.map => _Ink.green,
            StudioSign.picture => _hues['noor']!,
            StudioSign.sheet => _Ink.orange,
            _ => _hues['maya']!,
          };
    // As wide as a teammate's picture and its gap, so that the words after the two begin on one line.
    return Padding(
      padding: EdgeInsetsDirectional.only(end: who == null ? 0 : 2),
      child: _Disc(_signs[sign]!, color.at(context), size: _markIn(context, 36)),
    );
  }

  @override
  Widget face(BuildContext context, String who, {double size = 36}) => _Face(who, size: _markIn(context, size));

  // On a Mac the mark before a row's words is no wider than its column, so that the words of all lists begin on one line.
  static double _markIn(BuildContext context, double size) => GlassDevice.of(context) == GlassDevice.desktop && size > 28 && size <= 36 ? 24 : size;

  @override
  double underMark(BuildContext context) => _markIn(context, 36) + 12;

  @override
  Widget projectMark(BuildContext context, String project, {bool small = false}) {
    final (sign, hue) = _projectSign(context, project);
    return _Disc(sign, hue.at(context), size: _markIn(context, small ? 30 : 36));
  }

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: _hues[who]!.at(context)),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) => GlassWorkMark(state: state, size: size, semanticLabel: label);

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => GlassCounter(value: value, format: (value) => context.words.number(value.round()));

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
  }) => Builder(
    builder: (context) => _SheetBar.maybeOf(context) != null
        ? _NewTask(back: back, create: footer, body: body)
        : _Page(
            // The board and the list are one page: its search keeps the keyboard from one to the other.
            key: title == context.words.tasks && back == null ? context.workspace._tasks : null,
            title: title, back: back, acts: acts, scroll: scroll, fills: body is _TalkFrame, footer: footer, tasks: title == context.words.tasks && back == null, most: whole || title == context.words.tasks ? 1200 : 760, body: body),
  );

  /// The tick in a sheet's head is what makes a new task, in every window.
  @override
  bool get createIsFooter => true;

  /// What belongs to a page has an inspector in a Mac's window; elsewhere the page has a view for it.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) {
    final host = context.workspace, w = context.words, project = host.c.place == Place.projects ? host.c.openedProject : null;
    return _Sided(
      side: side,
      title: host.openTask == null ? w.aboutIt : w.details,
      act: project == null ? null : _SignKey(StudioSign.edit, label: w.editProject, onPressed: () => host.editProject(project)),
      page: page(body),
    );
  }

  /// In an inspector its head says it, in the line of the page's bar.
  @override
  Widget factsHead(BuildContext context, String title, {Widget? act, bool next = false}) =>
      !next && StintPane.of(context) == StintPaneKind.side ? const SizedBox.shrink() : super.factsHead(context, title, act: act, next: next);

  @override
  bool hasRoomBeside(BuildContext context, double room, {required bool fits}) => _Sided.fits(context, room);

  @override
  bool get chatsHaveSide => true;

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
    facts: facts.join(context.words.dot),
    // How things stand now is the last of them. The others are under About.
    brief: facts.lastOrNull,
    mark: mark,
    back: back,
    acts: [?act],
    views: views.names.length > 1 ? views : null,
    scroll: scroll,
    fills: !scroll,
    talk: true,
    most: 760,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) => GlassPageRoute<void>(builder: builder);

  // Under the page that comes it goes along, and its bar's buttons become that page's.
  @override
  Route<void> listRoute(WidgetBuilder builder) => GlassPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) => _sides(context);

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) => _Views(views, wide: wide && context.isPhone);

  /// What the bar holds, the page does without: of what narrows its tasks down there are the filters that are on.
  @override
  Widget controls(BuildContext context, Widget child) {
    if (!_InBarToo.of(context)) return child;
    final c = context.host.c, w = context.words;
    if (c.filters.chosen == 0) return const SizedBox.shrink();
    return RawChipGroup(
      spacing: 8,
      runSpacing: 8,
      children: [for (final one in c.chosenFilters) chip(context, one.label, remove: (w.remove(one.label), one.clear))],
    );
  }

  /// The field for a comment floats over the page, which tells how much that covers.
  @override
  double atFoot(BuildContext context, {required bool footer}) => MediaQuery.paddingOf(context).bottom;

  /// It ends at the keyboard, and is drawn on under it.
  @override
  Widget scroller(BuildContext context, {required EdgeInsets padding, required Widget child}) {
    final keys = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keys),
      child: GlassList(
        background: false,
        padding: padding.copyWith(bottom: padding.bottom - keys),
        children: [child],
      ),
    );
  }

  /// What scrolls under a phone's stages fades out there rather than ends at a line.
  @override
  Widget under(BuildContext context, Widget list) => Stack(
    children: [
      Positioned.fill(child: list),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: 16,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: GlassLinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_Ink.ground.at(context), _Ink.ground.at(context).withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  // What a page is made of.

  @override
  Widget card(BuildContext context, StudioCard kind, Widget child, {String? project}) => switch (kind) {
    // A form is a list on a card already.
    StudioCard.form => child,
    StudioCard.message => _MessageCard(child: child),
    StudioCard.offer || StudioCard.picked => _Card(room: 6, child: child),
    _ => _Card(child: child),
  };

  /// A question is a card of its own, which a swipe puts off.
  @override
  Widget need(BuildContext context, Widget child, {required bool first, required bool last}) => _Need(last: last, child: child);

  @override
  Widget section(BuildContext context, {required String title, Widget? trailing, required Widget child}) =>
      _Section(title: title, end: trailing, bare: context.widget is NeedsYou, child: child);

  /// A row like the agents' under it, so that all faces stand on one line, and all names; enlarged the way to sign out has no room there.
  @override
  Widget account(BuildContext context, {required String name, required List<String> facts, required Widget signOut, required Widget card}) {
    if (largeText(context)) return card;
    return Lines([_Row(leading: ExcludeSemantics(child: face(context, 'maya')), title: name, facts: facts.join(' · '), act: signOut, faced: true)]);
  }

  @override
  Widget list(BuildContext context, {String? title, String? aside, required List<Widget> rows}) => GlassListSection(
    margin: EdgeInsets.zero,
    header: title == null ? null : _Head(title, end: stintText(aside)),
    children: rows,
  );

  @override
  Widget pickingList(
    BuildContext context, {
    required List<String> ids,
    required Set<String> picked,
    required bool picking,
    required ValueChanged<bool> onPicking,
    required ValueChanged<Set<String>> onPicked,
    required ValueChanged<Set<String>> onMarked,
    String? open,
    ValueChanged<String>? onOpen,
    required String Function(String id) nameOf,
    required Widget child,
  }) => _PickingList(
    ids: ids,
    picked: picked,
    picking: picking,
    onPicking: onPicking,
    onPicked: onPicked,
    onMarked: onMarked,
    open: open,
    onOpen: onOpen,
    nameOf: nameOf,
    child: child,
  );

  @override
  bool get rowsShowPicked => true;

  @override
  bool get menusHaveHeadings => true;

  @override
  Widget besideMarked(BuildContext context, {required int marked, required Widget task}) {
    final said = marked > 1 && GlassDevice.of(context) == GlassDevice.desktop;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Unseen it keeps what was written in it.
        Visibility(visible: !said, maintainState: true, maintainAnimation: true, maintainSize: true, child: task),
        if (said)
          Center(
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.words.tasksSelected(marked),
                textAlign: TextAlign.center,
                style: text(context).title.copyWith(color: text(context).faint),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget listedRow(BuildContext context, String id, Widget row) => context.dependOnInheritedWidgetOfExactType<_Listed>() == null
      ? row
      : RawListSelectionItem<String>(
          value: id,
          builder: (_, on) => _ListedRow(on, child: row),
        );

  @override
  Widget over(Widget words, Widget act) => Builder(
    // On the line of the titles under it.
    builder: (context) => Padding(padding: EdgeInsetsDirectional.only(start: _inset(context).left), child: super.over(words, act)),
  );

  /// A chat's time stands on the line of its name whether or not there is something under it.
  @override
  Widget ends(List<Widget> parts) => _Ends(parts);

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
  Widget line(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: rule(context));

  @override
  Widget rule(BuildContext context) => SizedBox(height: .5, child: ColoredBox(color: _Ink.line.at(context)));

  @override
  Widget well(BuildContext context, Widget child, {required EdgeInsets padding}) => DecoratedBox(
    decoration: ShapeDecoration(
      color: _Ink.fill.at(context),
      shape: const GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
    child: Padding(padding: padding, child: child),
  );

  @override
  Widget terms(BuildContext context, List<(String, String, VoidCallback?)> terms) => _Terms(terms);

  @override
  Widget folds(BuildContext context, List<({String title, String facts, Widget child})> folds) => _Folds(folds);

  @override
  Widget empty(BuildContext context, {required String title, String? body, String? act, StudioSign? sign, VoidCallback? onAct}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: GlassEmptyState(
        icon: sign == null ? null : this.sign(sign),
        title: Text(title),
        description: stintText(body),
        actions: [if (act != null) GlassEmptyStateAction(label: act, onPressed: onAct)],
      ),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: GlassSpinner(size: GlassSpinnerSize.large, semanticLabel: label),
    ),
  );

  @override
  Widget failed(BuildContext context, {required String title, required String help, required VoidCallback onRetry}) => Center(
    child: GlassEmptyState(
      icon: Icon(CupertinoIcons.exclamationmark_triangle, color: _Ink.red.at(context)),
      title: Text(title),
      description: Text(help),
      actions: [GlassEmptyStateAction(label: context.words.retry, onPressed: onRetry)],
    ),
  );

  // What a person presses.

  @override
  Widget button(BuildContext context, String label, VoidCallback? onPressed, {StudioAct act = StudioAct.plain, Widget? sign, bool small = false, bool wide = false}) =>
      _Button(label, onPressed, act: act, sign: sign, small: small, wide: wide);

  @override
  Widget signButton(BuildContext context, StudioSign sign, String label, VoidCallback? onPressed, {String? hint, bool small = false, (int, String)? badge}) =>
      _SignKey(sign, label: label, onPressed: onPressed, badge: badge, small: small);

  @override
  Widget rowMenu(BuildContext context, String label, {required Future<void> Function(BuildContext anchor) open}) =>
      Builder(builder: (anchor) => _SignKey(StudioSign.more, label: label, small: true, onPressed: () => open(anchor)));

  @override
  Widget ways(BuildContext context, {required (String, VoidCallback) other, required (String, VoidCallback) main}) => _Ways(other: other, main: main);

  @override
  bool get waysInHead => true;

  /// A form's tick sleeps until the form can be kept.
  @override
  Widget until(Widget ways, {required bool ready}) => ways is _Ways ? _Ways(other: ways.other, main: ways.main, ready: ready) : ways;

  @override
  Widget unfolds(BuildContext context, String label, {required bool open, required VoidCallback onPressed}) => _Fold(label, open: open, onPressed: onPressed);

  @override
  Widget press(BuildContext context, {required String label, required VoidCallback onPressed, required Widget child}) => Semantics(
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => RawTapTargetPadding(
        child: _Paler(
          states.contains(WidgetState.pressed) ? .5 : 1,
          duration: const Duration(milliseconds: 100),
          // On a phone and an iPad it turns into the menu that it opens, and the keyboard's ring with it.
          child: GlassSource(
            key: ValueKey(label),
            shape: const GlassShape.capsule(),
            child: GlassFocusRing(shown: states.contains(WidgetState.focused), child: child),
          ),
        ),
      ),
    ),
  );

  @override
  Widget pick<T>(BuildContext context, {required String label, required T value, required List<(T, String)> options, required ValueChanged<T> onChanged}) =>
      GlassMenuPicker<int>(
        semanticLabel: label,
        value: options.indexWhere((option) => option.$1 == value),
        options: [for (final (i, _) in options.indexed) i],
        labelOf: (i) => options[i].$2,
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
    if (clears) {
      return Semantics(
        label: label,
        container: true,
        explicitChildNodes: true,
        child: GlassChips(
          children: [
            for (final (option, name) in options) GlassChip(label: Text(name), selected: option == value, onSelected: (on) => onChanged(on ? option : null)),
          ],
        ),
      );
    }
    final control = GlassSegmentedControl<T>(
      semanticLabel: label,
      value: value ?? options.first.$1,
      onChanged: onChanged,
      children: {for (final (option, name) in options) option: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)},
    );
    return wide && context.isPhone ? SizedBox(width: double.infinity, child: control) : _Switch(control);
  }

  @override
  Widget toggle(BuildContext context, {required String label, String? note, required bool value, required ValueChanged<bool> onChanged}) =>
      _Toggle(label: label, note: note, value: value, onChanged: onChanged);

  @override
  Widget slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required String Function(double value) say,
    required ValueChanged<double> onChanged,
  }) => GlassSlider(value: value, min: min, max: max, step: 1, semanticLabel: label, semanticFormatterCallback: say, onChanged: onChanged);

  @override
  Widget chip(BuildContext context, String label, {bool? on, VoidCallback? onPressed, (String, VoidCallback)? remove}) => remove != null
      ? GlassTag(label: Text(label), onDeleted: remove.$2, deleteLabel: remove.$1)
      : GlassChip(label: Text(label), selected: on ?? false, onSelected: (_) => onPressed?.call());

  // What a person fills in.

  @override
  Widget fields(BuildContext context, List<Widget> fields) => _Together(fields);

  @override
  Widget form(BuildContext context, List<Widget> parts, {double gap = 14}) => _Form(parts);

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
  }) {
    if (open) return _Choices<T>(label: label, error: error, chosen: {?value}, options: options, onPressed: onChanged);
    final names = {for (final (option, name) in options) option: name};
    return _Field(
      label,
      error: error,
      GlassMenuPicker<T?>(
        semanticLabel: label,
        value: value,
        options: [...names.keys],
        labelOf: (option) => names[option] ?? hint ?? label,
        onChanged: (option) {
          if (option != null) onChanged(option);
        },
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
    if (open) {
      return _Choices<T>(
        label: label,
        error: error,
        chosen: {...values},
        options: options,
        onPressed: (option) => onChanged(values.contains(option) ? [...values.where((value) => value != option)] : [...values, option]),
      );
    }
    return _Several<T>(label: label, hint: hint, error: error, values: values, options: options, onChanged: onChanged);
  }

  static final _first = DateTime(2020), _last = DateTime(2040, 12, 31);

  @override
  Widget date(BuildContext context, {required String label, required DateTime value, required ValueChanged<DateTime> onChanged}) => _Field(
    label,
    GlassDatePicker(value: value, firstDate: _first, lastDate: _last, currentDate: studyToday, semanticLabel: label, onChanged: onChanged),
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => _Dates(label: label, value: value, first: first, last: last, onChanged: onChanged);

  @override
  Widget time(BuildContext context, {required String label, required int minute, required ValueChanged<int> onChanged}) => _Field(
    label,
    GlassDatePicker(
      value: atMinute(studyToday, minute),
      firstDate: _first,
      lastDate: _last,
      mode: GlassDatePickerMode.time,
      alwaysUse24HourFormat: true,
      semanticLabel: label,
      onChanged: (time) => onChanged(minuteOfDay(time)),
    ),
  );

  @override
  Widget labelled(BuildContext context, String label, Widget child, {bool parts = false}) => _Under(label, child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => _Search(hint: hint, clear: clear, controller: controller, onChanged: onChanged);

  @override
  Widget panel(BuildContext context, {required String label, required String button, required StudioSign sign, required WidgetBuilder builder}) =>
      _Panel(
        label: label,
        // As high as the search and the views it stands beside: a Mac's are 28.
        button: (onPressed) => _Button(button, onPressed, sign: Icon(_signs[sign]), tall: GlassDevice.of(context) == GlassDevice.desktop),
        builder: builder,
      );

  /// On an iPad what a key opens comes out of the key, as in Apple's apps there; on a phone it is a sheet.
  @override
  Widget? signPanel(BuildContext context, StudioSign sign, String label, {(int, String)? badge, required WidgetBuilder builder}) => context.isPhone
      ? null
      : _Panel(
          label: label,
          button: (onPressed) => _SignKey(sign, label: label, onPressed: onPressed, badge: badge, small: false),
          builder: builder,
        );

  // A talk.

  /// Clear of the switch over it: a list's card keeps that room itself.
  @override
  Widget threadAlone(BuildContext context, Widget thread) => Padding(padding: const EdgeInsets.only(top: 14), child: thread);

  /// As wide as a page of a talk, which a new one's form has too.
  @override
  double get talkWidth => 760;

  /// As in a window of a Mac: its toolbar goes from edge to edge, and the talk stands in the middle under it.
  @override
  bool get talkBarRunsOn => true;

  @override
  bool get newTaskInBar => true;

  /// Groups of as many choices beside each other, and everybody under them in pairs, so that all of it ends at one height.
  @override
  Widget filterGroups(BuildContext context, {Widget? status, Widget? sort, required Widget project, required Widget assignee, required Widget labels}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    // A list's card has room under it already.
    children: [
      Row(
        key: FilterFields.columns,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(child: _Form([?status, project])),
          Expanded(child: _Form([?sort, labels])),
        ],
      ),
      _Form([if (assignee case final _Choices choices) choices.inPairs else assignee]),
    ],
  );

  @override
  Widget talkFrame(BuildContext context, {required bool beside, required Widget talk, required Widget field}) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) {
    // Over the page, where one asks for its width, nothing floats.
    final room = _Room.maybeOf(context);
    if (room == null) return GlassListSection.marginOf(context);
    // It begins and ends with the field, beside an inspector too.
    final sides = _sides(context), safe = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(math.max(0, sides.left - safe.left), room.top, math.max(0, sides.right - safe.right), room.fieldHigh + 12);
  }

  @override
  Widget formOverField(BuildContext context, {required Widget form, required Widget field}) => _TalkFrame(talk: _OverField(form), field: field);

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => Builder(
    builder: (context) => GlassFollowEnd(
      controller: controller,
      newCount: newCount,
      margin: EdgeInsets.only(bottom: _Room.of(context).fieldHigh + 12),
      onFollowingChanged: onFollowing,
      child: child,
    ),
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
  }) => _TalkField(controller: controller, focusNode: focusNode, hint: hint, triggers: triggers, onSend: onSend, onVoice: onVoice);

  @override
  Widget speaking(BuildContext context, {required double level, required String length, required VoidCallback onCancel, required VoidCallback onSend}) =>
      _Speaking(level: level, length: length, onCancel: onCancel, onSend: onSend);

  @override
  Widget voice(
    BuildContext context, {
    required List<double> levels,
    required Duration position,
    required Duration length,
    required bool playing,
    required VoidCallback onPlay,
    required ValueChanged<Duration> onSeek,
  }) => _Voice(levels: levels, position: position, length: length, playing: playing, onPlay: onPlay, onSeek: onSeek);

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
    final said = GlassChatBubble(
      side: own ? RawChatSide.outgoing : RawChatSide.incoming,
      text: text,
      position: position,
      sender: own ? null : sender,
      time: time,
      status: status,
      menu: _copies(context, text),
    );
    final begins = position == RawChatRunPosition.single || position == RawChatRunPosition.first;
    if (own || sender == null || !begins) return said;
    // Who says it, over the first of what they say in one go, as in a chat of several.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10, bottom: 3),
            child: Text(sender, style: this.text(context).small),
          ),
        ),
        said,
      ],
    );
  }

  /// What an agent says comes in its bubble, as anybody's words do.
  @override
  Widget arriving(InlineSpan span, {required bool isNew, required TextStyle style}) => Builder(
    builder: (context) {
      final run = _InRun.maybeOf(context), text = span.toPlainText();
      final words = GlassArrivingText.rich(span, done: true, isNew: isNew, style: style);
      if (run == null || text.isEmpty) return words;
      return GlassChatBubble(
        side: RawChatSide.incoming,
        text: text,
        position: run.position,
        sender: context.crew.c.personName(run.message.who),
        time: run.message.at,
        menu: _copies(context, text),
        child: words,
      );
    },
  );

  @override
  Widget appear({required bool isNew, required Widget child}) => Builder(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: child,
    ),
  );

  @override
  Widget message(BuildContext context, MessageLine line) => _Message(line);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      GlassCodeBlock.lines(lines, wrap: true, textDirection: Directionality.of(context), copyable: false, style: text(context).body.copyWith(fontSize: GlassDevice.of(context) == GlassDevice.desktop ? 12 : 15));

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => GlassMeter.parts(
    semanticLabel: label,
    parts: [
      for (final share in shares)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: (share.who != null ? _hues[share.who]! : _projectSign(context, share.project!).$2).at(context),
        ),
    ],
    total: left == null ? null : shares.fold<double>(0, (sum, share) => sum + share.minutes) + left.$1,
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend ? GlassMeterLegend.names : GlassMeterLegend.none,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) => _Figures(figures);

  @override
  Widget hoursTable(BuildContext context, {required String label, required List<String> projects, required List<(String, List<int>)> rows}) =>
      _HoursTable(label: label, projects: projects, rows: rows);

  @override
  Widget days(BuildContext context, {required String label, required List<String> names, required List<int> minutes, required int today}) =>
      _DayBars(label: label, names: names, minutes: minutes);

  @override
  Widget steps(BuildContext context, {required List<String> names, required int now}) => GlassStepProgress(steps: names, index: now);

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) => GlassThumbnail(images: pictures, index: i, cornerRadius: 12);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => GlassSlideToConfirm(label: label, workingLabel: working, doneLabel: done, icon: this.sign(sign), onConfirm: onConfirm);

  // Files.

  @override
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  }) => _Upload(label: label, hint: hint, takesDrops: takesDrops, over: over, onPressed: onPressed);

  @override
  Widget fileMark(BuildContext context, Attachment file) => _FileMark(file);

  @override
  Widget files(BuildContext context, List<ProjectFile> files, {required ProjectFile chosen, required ValueChanged<ProjectFile> onChosen}) =>
      _FileTree(files, chosen: chosen, onChosen: onChosen);

  // Tasks.

  @override
  Widget board(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    List<StudioChoice<VoidCallback>> Function(Task task)? choices,
    required Widget Function(Task task) card,
  }) => LayoutBuilder(
    builder: (context, box) => Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: GlassBoard<Task>(
            semanticLabel: label,
            // A Mac's names are as large as the other headings in a page, and smaller than its title.
            columns: !desk
                ? columns
                : [
                    for (final one in columns) RawBoardColumn(id: one.id, label: one.label, items: one.items, labelWidget: Text(one.label, style: text(context).heading)),
                  ],
            columnWidth: math.max(largeText(context) ? 260 : 176, ((box.maxWidth - 60) / 4).floorToDouble()),
            keyOf: (task) => task.id,
            labelOf: (task) => context.words.text(task.title),
            canMove: canMove,
            onMove: onMove,
            onActivate: onOpen,
            menuOf: choices == null ? null : (task) => _menuItems(choices(task), (act) => act()),
            itemBuilder: (_, task) => card(task),
          ),
        ),
        // The columns go on under it: their cards fade out at its foot.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 18,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: GlassLinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_Ink.ground.at(context).withValues(alpha: 0), _Ink.ground.at(context)],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget boardWithMenus(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required List<StudioChoice<VoidCallback>> Function(Task task) choices,
    required Widget Function(Task task) card,
  }) => board(context, label: label, columns: columns, canMove: canMove, onMove: onMove, onOpen: onOpen, choices: choices, card: card);

  @override
  Widget lifted(BuildContext context, Widget child) => GlassCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: child);

  @override
  Widget held<T extends Object>(
    BuildContext context, {
    required T data,
    required String label,
    bool still = false,
    required List<StudioChoice<VoidCallback>> choices,
    required VoidCallback onLifted,
    required VoidCallback onLetGo,
    required Widget child,
  }) => GlassContextMenu(
    semanticLabel: label,
    items: _menuItems(choices, (act) => act()),
    child: GlassDraggable<T>(data: data, enabled: !still, onDragStarted: onLifted, onDragEnd: (_) => onLetGo(), child: child),
  );

  @override
  Widget heldInList(
    BuildContext context, {
    required String label,
    required List<StudioChoice<VoidCallback>> choices,
    required Widget child,
  }) => GlassContextMenu(semanticLabel: label, items: _menuItems(choices, (act) => act()), child: child);

  @override
  Widget dropPlace(BuildContext context, String label, {required bool over, required bool shut}) => _DropPlace(label, over: over, shut: shut);

  @override
  Widget swipe(BuildContext context, {Key? key, required String label, required VoidCallback onDelete, required Widget child}) => GlassSwipeRow(
    key: key,
    endActions: [GlassSwipeAction(label: label, icon: sign(StudioSign.delete), isDestructiveAction: true, onPressed: onDelete)],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => GlassSwap<T>(value: value, alignment: AlignmentDirectional.topStart, builder: builder);

  @override
  Widget rows<T>(List<T> items, {required Object? Function(T item) keyOf, required RawAnimatedRowBuilder<T> builder}) =>
      _Rows<T>(items, keyOf: keyOf, builder: builder);

  // What opens.

  @override
  void notice(BuildContext context, String text, {(String, VoidCallback)? act}) =>
      context.workspace.toaster.currentState?.show(RawToast(message: text, actionLabel: act?.$1, onAction: act?.$2));

  @override
  Future<T?> menu<T>(BuildContext anchor, {required String label, required List<StudioChoice<T>> choices}) => _menuAt<T>(anchor, label: label, choices: choices);

  @override
  Future<T?> sheet<T>(BuildContext context, {required String title, required List<Widget> Function(BuildContext context) builder}) =>
      _raise<T>(context, title: title, builder: builder);

  @override
  Future<T?> ask<T>(BuildContext context, {required String title, String? message, required List<(T?, String, StudioAct)> answers}) =>
      _ask<T>(context, title: title, message: message, answers: answers);

  @override
  void showPictures(BuildContext context, List<RawViewerImage> pictures, int first) => showGlassImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(BuildContext context, List<Attachment> files, int first, {required ValueChanged<Attachment> onRemove}) =>
      _view(context, files, first, onRemove: onRemove);
}

/// What came with a message, on a card on the talk's own page.
class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: _Ink.onTalk.at(context),
          shape: const GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
        ),
        child: Padding(padding: GlassDevice.of(context) == GlassDevice.desktop ? const EdgeInsets.all(14) : const EdgeInsets.all(16), child: _OnCard(child: child)),
      ),
    ),
  );
}

/// A question on a card of its own: a swipe puts it off, as one sends away a notification.
class _Need extends StatelessWidget {
  const _Need({required this.last, required this.child});

  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    final about = _About.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: GlassSwipeRow(
        endActions: [
          if (about case final Need need) GlassSwipeAction(label: w.later, icon: const Icon(CupertinoIcons.clock), color: _hues['quill']!.at(context), onPressed: () => host.later(need)),
        ],
        child: _Card(room: 0, child: _OnCard(child: child)),
      ),
    );
  }
}

/// Whether what is built here lies on a card that asks for an answer.
class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_OnCard>() != null;

  @override
  bool updateShouldNotify(_OnCard old) => false;
}

/// A button in words. Over the page it is glass; on a card it is Apple's plain one, grey, or in the accent what an agent would press.
class _Button extends StatelessWidget implements _OnBar {
  const _Button(this.label, this.onPressed, {this.act = StudioAct.plain, this.sign, this.small = false, this.tall = false, this.wide = false});

  final String label;
  final VoidCallback? onPressed;
  final StudioAct act;
  final Widget? sign;
  final bool small, tall, wide;

  /// On a bar its sign says it, where it has one.
  @override
  GlassBarItem item(BuildContext context) => sign == null
      ? GlassBarItem(label: Text(label), onPressed: onPressed)
      : GlassBarItem(
          icon: ExcludeSemantics(child: sign),
          semanticLabel: label,
          onPressed: onPressed,
        );

  @override
  Widget build(BuildContext context) {
    final icon = sign == null ? null : ExcludeSemantics(child: sign), desk = GlassDevice.of(context) == GlassDevice.desktop;
    if (_InBar.of(context)) return GlassButtonGroup(items: [item(context)]);
    // In an inspector, which is grey itself, a grey button would not be seen.
    final inside = StintPane.of(context) == StintPaneKind.side && act == StudioAct.plain;
    // Beside quiet words it has their size.
    if (act == StudioAct.quiet || inside) return GlassLink(onPressed: onPressed, style: small ? context.kit.text(context).quiet : null, child: Text(label));
    final button = GlassButton(
      onPressed: onPressed,
      // The main way out of a sheet answers Return.
      isDefaultAction: act == StudioAct.main && _SheetBar.maybeOf(context) != null,
      // A Mac's small one is too little to answer with: on a card it is a large one, elsewhere the usual.
      size: wide || tall || desk && small && _OnCard.of(context)
          ? GlassButtonSize.large
          : small && !desk
          ? GlassButtonSize.small
          : GlassButtonSize.medium,
      tint: switch (act) {
        StudioAct.main => _Ink.accent(context),
        StudioAct.danger => _Ink.red.at(context),
        _ => null,
      },
      icon: icon,
      child: Text(label),
    );
    final made = _Floats.of(context) ? button : GlassSettings(glass: false, child: button);
    return wide ? SizedBox(width: double.infinity, child: made) : made;
  }
}

/// The search over a page's tasks: glass, as Apple's under a title.
class _Search extends StatelessWidget {
  const _Search({required this.hint, required this.clear, required this.controller, required this.onChanged});

  final String hint, clear;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      void close() {
        controller.clear();
        onChanged('');
      }

      // A Mac's has no button beside it that ends the search.
      return GlassSearchField(
        controller: controller,
        hintText: hint,
        clearLabel: clear,
        onChanged: onChanged,
        onClose: GlassDevice.of(context) == GlassDevice.desktop ? null : close,
      );
    },
  );
}

/// Several values: in a form a row that opens all there is to choose from, by itself the line that says whom a message is to, tokens in a
/// field that finds more as one types, as in Messages.
class _Several<T extends Object> extends StatelessWidget implements _Bleeds {
  const _Several({required this.label, this.hint, this.error, required this.values, required this.options, required this.onChanged});

  final String label;
  final String? hint, error;
  final List<T> values;
  final List<(T, String)> options;
  final ValueChanged<List<T>> onChanged;

  @override
  Widget build(BuildContext context) {
    final names = {for (final (option, name) in options) option: name}, w = context.words;
    if (_InForm.of(context)) {
      return _Opens(
        label: label,
        value: values.isEmpty ? hint ?? '' : values.map((value) => names[value]).join(w.listSeparator),
        quiet: values.isEmpty,
        error: error,
        child: _Choices<T>(
          label: label,
          named: false,
          chosen: {...values},
          options: options,
          onPressed: (option) => onChanged(values.contains(option) ? [...values.where((value) => value != option)] : [...values, option]),
        ),
      );
    }
    final text = context.kit.text(context), side = _inset(context).left;
    return GlassListSection(
      margin: EdgeInsets.zero,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(start: side),
                  child: ExcludeSemantics(
                    child: Text(label, style: text.row.copyWith(color: text.faint)),
                  ),
                ),
                Expanded(
                  child: GlassTagInput<T>(
                    semanticLabel: label,
                    hintText: hint,
                    fieldStyle: GlassTextFieldStyle.plain,
                    values: values,
                    options: [...names.keys],
                    labelOf: (option) => names[option]!,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
            if (error case final error?) Padding(padding: EdgeInsets.fromLTRB(side, 0, side, 10), child: _Wrong(error)),
          ],
        ),
      ],
    );
  }
}

/// A button that opens a panel of glass under itself.
class _Panel extends StatefulWidget {
  const _Panel({required this.label, required this.button, required this.builder});

  final String label;
  final Widget Function(VoidCallback onPressed) button;
  final WidgetBuilder builder;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: open,
    onOpenChanged: (to) => setState(() => open = to),
    semanticLabel: widget.label,
    content: (context) => SizedBox(
      width: 440,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: widget.builder(context)),
    ),
    child: widget.button(() => setState(() => open = !open)),
  );
}

/// A stage as the place to let go of a task.
class _DropPlace extends StatelessWidget {
  const _DropPlace(this.label, {required this.over, required this.shut});

  final String label;
  final bool over, shut;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    decoration: ShapeDecoration(color: over ? _Ink.accent(context) : _Ink.fill.at(context), shape: const StadiumBorder()),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: over
            ? const Color(0xFFFFFFFF)
            : shut
            ? _Ink.secondary.at(context).withValues(alpha: .3)
            : null,
      ),
    ),
  );
}
