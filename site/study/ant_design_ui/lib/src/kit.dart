part of '../stint_ant_design.dart';

const _icons = {
  StudioSign.add: AntIcons.plusOutlined,
  StudioSign.back: AntIcons.leftOutlined,
  StudioSign.close: AntIcons.closeOutlined,
  StudioSign.check: AntIcons.checkOutlined,
  StudioSign.again: AntIcons.undoOutlined,
  StudioSign.more: AntIcons.moreOutlined,
  StudioSign.edit: AntIcons.editOutlined,
  StudioSign.delete: AntIcons.deleteOutlined,
  StudioSign.move: AntIcons.exportOutlined,
  StudioSign.complete: AntIcons.checkCircleOutlined,
  StudioSign.selectSeveral: AntIcons.checkSquareOutlined,
  StudioSign.picked: AntIcons.checkSquareFilled,
  StudioSign.notPicked: AntIcons.borderOutlined,
  StudioSign.filters: AntIcons.filterOutlined,
  StudioSign.play: AntIcons.caretRightOutlined,
  StudioSign.pause: AntIcons.pauseOutlined,
  StudioSign.printer: AntIcons.printerOutlined,
  StudioSign.tour: AntIcons.compassOutlined,
  StudioSign.chat: AntIcons.commentOutlined,
  StudioSign.project: AntIcons.folderAddOutlined,
  StudioSign.task: AntIcons.checkSquareOutlined,
  StudioSign.entry: AntIcons.clockCircleOutlined,
  StudioSign.write: AntIcons.formOutlined,
  StudioSign.talks: AntIcons.commentOutlined,
  StudioSign.folder: AntIcons.folderOutlined,
  StudioSign.text: AntIcons.fileTextOutlined,
  StudioSign.map: AntIcons.environmentOutlined,
  StudioSign.picture: AntIcons.fileImageOutlined,
  StudioSign.sheet: AntIcons.tableOutlined,
  StudioSign.today: AntIcons.homeOutlined,
  StudioSign.tasks: AntIcons.checkSquareOutlined,
  StudioSign.projects: AntIcons.projectOutlined,
  StudioSign.time: AntIcons.clockCircleOutlined,
  StudioSign.chats: AntIcons.commentOutlined,
  StudioSign.settings: AntIcons.settingOutlined,
  StudioSign.open: AntIcons.borderOutlined,
  StudioSign.light: AntIcons.sunOutlined,
  StudioSign.dark: AntIcons.moonOutlined,
};

/// Stint's pages in Ant Design's parts: everything stands in white cards on
/// grey, and the one blue button of a card is what to do with it.
class _AntKit extends StudioKit {
  const _AntKit();

  // Room.

  @override
  double get gutter => 24;
  @override
  double get bare => 0;
  @override
  double get fieldsWidth => 376;

  @override
  double get columnGap => 16;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final t = context.type, c = context.colors, phone = context.isPhone;
    final words = phone ? t.base.copyWith(fontSize: 14, height: 1.5) : t.base;
    final quiet = words.copyWith(color: c.textTertiary);
    final strong = words.copyWith(fontWeight: FontWeight.w600);
    return StudioText(
      title: phone ? t.heading4 : t.heading4,
      name: phone ? strong.copyWith(fontSize: 15) : strong,
      row: phone ? words.copyWith(fontSize: 15) : words,
      body: words,
      reading: words,
      quiet: quiet,
      small: quiet.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      heading: strong,
      faint: c.textTertiary,
      good: c.success.base,
      goodGround: c.success.bg,
      bad: c.error.base,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      AntIcon(_icons[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      this.sign(sign, size: 24, color: context.colors.primary.base);

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => AntIcon(
    _projectIcon(context, project),
    size: small ? 16 : 24,
    color: small ? context.colors.textSecondary : context.colors.primary.base,
  );

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: _tints[who]),
    ),
  );

  @override
  Widget state(RawWorkState state, {double? size, String? label}) {
    final sign = switch (state) {
      // As large as the other marks, which stand over and under it.
      RawWorkState.working => SizedBox.square(
        dimension: size ?? 14,
        child: const FittedBox(child: AntSpin(size: AntSize.small)),
      ),
      RawWorkState.needsYou => AntIcon(
        AntIcons.questionCircleOutlined,
        size: size ?? 14,
      ),
      _ => null,
    };
    return sign == null
        ? AntWorkMark(state: state, size: size ?? 14, semanticLabel: label)
        : Semantics(
            label: label,
            image: label != null,
            child: ExcludeSemantics(child: sign),
          );
  }

  @override
  Widget badge(int count, String label) =>
      AntBadge(count: count, semanticLabel: label);

  @override
  Widget count(BuildContext context, int value) => _OnGrey.of(context)
      ? AntBadge(count: value)
      : AntCounter(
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
    // A new chat is as wide as what one writes in it, its name too.
    measure: body is _TalkFrame ? talkWidth : 1200,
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
    views: views.names.length > 1 ? this.views(context, views) : null,
    act: act,
    back: back,
    scroll: scroll,
    body: body,
  );

  @override
  bool get chatsHaveSide => true;

  /// What a talk is about has a card of its own; a task's fields stand beside
  /// it, and scroll with it.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) {
    final alone = page(body);
    if (_isTalk(alone)) return _Beside(side: side, child: alone);
    return side == null ? alone : page(together(body, side));
  }

  static bool _isTalk(Widget? page) => switch (page) {
    _TalkPage() => true,
    PageEdges(:final child) => _isTalk(child),
    TalkRoom(:final child) => _isTalk(child),
    _ => false,
  };

  @override
  Route<void> route(WidgetBuilder builder) =>
      AntPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.sideOf(context));

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) {
    final style = context.type.base;
    // How much is in each stands where all of them have room.
    final tabs = LayoutBuilder(
      builder: (context, box) {
        final counted = [
          if (views.counts case final counts?)
            for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
        ];
        final fits =
            counted.isNotEmpty &&
            widthOfAll(context, [
                      for (final name in counted) TextSpan(text: name),
                    ], style) +
                    32 * counted.length <=
                box.maxWidth;
        return AntTabs(
          semanticLabel: views.label,
          selectedIndex: views.open,
          onChanged: views.onChanged,
          tabs: [
            for (final (i, name) in views.names.indexed)
              AntTab(
                label: fits ? counted[i] : name,
                badge: switch (views.badges[i]) {
                  (final count, final said) => AntBadge(
                    count: count,
                    size: AntSize.small,
                    semanticLabel: said,
                  ),
                  null => null,
                },
              ),
          ],
        );
      },
    );
    return context.isPhone
        ? Builder(
            builder: (context) =>
                _InCard.of(context) ? tabs : _OnWhite(lined: true, child: tabs),
          )
        : tabs;
  }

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
        child: AntCard(size: AntSize.small, child: child),
      ),
    ),
    StudioCard.picked => AntCard(size: AntSize.small, child: child),
    _ => _Card(child: child),
  };

  /// A question is a card of its own.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : (context.isPhone ? 12 : 16)),
    child: AntCard(child: _InCard(child: child)),
  );

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => _OnGrey.of(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.isPhone ? 12 : 16,
          children: [
            _Title(title, end: trailing, close: true),
            child,
          ],
        )
      : _Card(title: title, end: trailing, child: child);

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) {
    final phone = context.isPhone, inCard = _InCard.of(context);
    if (phone && !inCard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                [title, ?aside].join(context.words.dot),
                style: text(context).quiet,
              ),
            ),
          AntCard(
            style: const AntStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
            ),
            child: _InCard(
              child: _InList(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, row) in rows.indexed) ...[
                      if (i > 0) const _Rule(inset: 12),
                      row,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
    return _Card(
      title: title,
      end: stintText(aside),
      padding: const EdgeInsets.all(12),
      child: inCard ? list : _InList(child: list),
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
        final phone = context.isPhone;
        final row = StintWholeRow(
          child: AntListItem(
            arrow: false,
            // Part of the row to a screen reader, as its words are.
            leading: onHold == null
                ? leading
                : Semantics(onLongPress: onHold, child: leading),
            title: Text(
              title,
              maxLines: titleLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: phone ? 15 : null,
                fontWeight: FontWeight.w400,
              ),
            ),
            description: facts == null
                ? null
                : Text(
                    facts,
                    maxLines: factLines ?? 3,
                    overflow: TextOverflow.ellipsis,
                  ),
            extra: switch (end) {
              [] => null,
              [final one] => one,
              _ => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: end,
              ),
            },
            isSelected: selected,
            onPressed: onPressed,
            style: phone
                ? null
                : AntStyle(
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    borderRadius: WidgetStatePropertyAll(
                      BorderRadius.circular(context.look.corners.base),
                    ),
                  ),
          ),
        );
        return _InList.of(context)
            ? row
            // In a card its words begin where the card's do, and its highlight
            // runs past them.
            : StintRow(
                reach: const EdgeInsets.symmetric(horizontal: 12),
                row: row,
              );
      },
    );
  }

  @override
  Widget line(BuildContext context) => const _Rule();

  /// Lines of a card stand under each other without one; a phone's have it.
  @override
  Widget? rule(BuildContext context) => context.isPhone ? line(context) : null;

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: between(14),
    children: fields,
  );

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.fillQuaternary,
      borderRadius: BorderRadius.circular(context.look.corners.lg),
    ),
    child: Padding(padding: padding, child: child),
  );

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Card(
    child: AntDescriptions(
      columns: 1,
      size: AntSize.small,
      items: [
        for (final (name, value, onPressed) in terms)
          AntDescription(
            label: Text(name),
            child: onPressed == null
                ? Text(value)
                : AntLink(onPressed: onPressed, child: Text(value)),
          ),
      ],
    ),
  );

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => AntCollapse<int>(
    panels: [
      for (final (i, fold) in folds.indexed)
        AntCollapsePanel(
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
  }) => _Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: AntEmpty(
          description: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: text(context).heading,
              ),
              if (body != null)
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: text(context).quiet,
                ),
            ],
          ),
          child: act == null
              ? null
              : AntButton(
                  type: AntButtonType.primary,
                  onPressed: onAct,
                  child: Text(act),
                ),
        ),
      ),
    ),
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          for (var i = 0; i < 3; i++)
            const _Card(child: AntSkeleton(avatar: true, rows: 2)),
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
  }) => _Card(
    child: AntResult(
      status: AntStatus.error,
      title: Text(title),
      subtitle: Text(help),
      actions: [
        AntButton(
          type: AntButtonType.primary,
          onPressed: onRetry,
          child: Text(context.words.retry),
        ),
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
    final phone = context.isPhone;
    final button = AntButton(
      type: switch (act) {
        StudioAct.main => AntButtonType.primary,
        StudioAct.quiet => phone ? AntButtonType.text : AntButtonType.link,
        _ => AntButtonType.standard,
      },
      danger: act == StudioAct.danger,
      // On a phone only a button as wide as its page is a large one.
      size:
          (context.look.isMobile && phone
              ? !wide
              : small && act == StudioAct.quiet)
          ? AntSize.small
          : AntSize.middle,
      // Only a phone's button is as wide as its page.
      block: wide && phone,
      // The words say it.
      icon: sign == null ? null : ExcludeSemantics(child: sign),
      onPressed: onPressed,
      // Quiet words stand in a line of others and have their size.
      style: act == StudioAct.quiet && small
          ? AntStyle(
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: text(context).body.fontSize),
              ),
            )
          : null,
      child: Text(label),
    );
    return wide && !phone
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
    final button = context.isPhone && !small && sign != StudioSign.filters
        ? AntNavBarAction(
            icon: this.sign(sign),
            semanticLabel: label,
            onPressed: onPressed,
          )
        : _Tool(
            _icons[sign]!,
            label: label,
            hint: hint,
            onPressed: onPressed,
            small: small,
          );
    return switch (badge) {
      (final count, final said) when count > 0 => AntBadge(
        count: count,
        size: AntSize.small,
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
      StintEdgeSign(sign: 3, child: super.rowMenu(context, label, open: open));

  @override
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) => super.factsHead(
    context,
    title,
    act: act == null ? null : StintEdgeSign(sign: 13, child: act),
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
    open: StintEdgeSign(sign: 13, child: open),
    body: body,
  );

  /// A question begins on the line of the lists under it, as Ant Design's rows
  /// do after their mark.
  @override
  double afterMark(BuildContext context) => context.isPhone ? 12 : 16;
  @override
  double underMark(BuildContext context) => 36 + afterMark(context);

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
        child: AntSurface(
          face: AntFace(
            radius: context.look.corners.base,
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
  }) {
    final select = AntSelect<int>(
      semanticLabel: label,
      variant: context.isPhone ? AntFieldVariant.borderless : null,
      popupMatchesWidth: false,
      // As large as the name of what it sets; on a phone it is the end of its
      // row, without a box in any preset.
      style: AntStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: text(context).row.fontSize),
        ),
        side: context.isPhone
            ? const WidgetStatePropertyAll(BorderSide.none)
            : null,
        padding: context.isPhone
            ? const WidgetStatePropertyAll(EdgeInsets.zero)
            : null,
      ),
      value: options.indexWhere((option) => option.$1 == value),
      options: [
        for (final (i, (_, name)) in options.indexed)
          AntSelectOption(value: i, label: name),
      ],
      onChanged: (i) => onChanged(options[i].$1),
    );
    return IntrinsicWidth(
      child: context.isPhone
          // Without a line round it, its arrow ends where the row does.
          ? StintRow(
              reach: EdgeInsetsDirectional.only(
                end: context.look.isMobile ? 16 : 0,
              ),
              row: select,
            )
          : select,
    );
  }

  /// A small thing to press shows that it is one before it is on, too.
  /// Its words have the size of those before it.
  AntStyle _outlined(BuildContext context) => AntStyle(
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: text(context).body.fontSize),
    ),
    sideColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? context.colors.primary.base
          : context.colors.border,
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
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: RawChipGroup(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (option, name) in options)
                AntCheckableTag(
                  checked: option == value,
                  style: _outlined(context),
                  onChanged: (on) => onChanged(on ? option : null),
                  child: Text(name),
                ),
            ],
          ),
        )
      : Builder(
          builder: (context) => AntSegmented<T>(
            semanticLabel: label,
            block: wide,
            // On the grey of the page its own grey would not be seen.
            style: _InCard.of(context)
                ? null
                : AntStyle(
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? null
                          : context.colors.fillSecondary,
                    ),
                  ),
            segments: [
              for (final (value, name) in options)
                AntSegment(value: value, label: name),
            ],
            // Only a choice that clears may have none.
            value: value ?? options.first.$1,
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          AntSwitch(semanticLabel: label, value: value, onChanged: onChanged),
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
  }) => AntSlider(
    semanticLabel: label,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
    marks: context.isPhone
        ? const []
        : [AntSliderMark(min, say(min)), AntSliderMark(max, say(max))],
    tooltip: say,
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
      ? AntCheckableTag(
          checked: on ?? false,
          style: _outlined(context),
          onChanged: onPressed == null ? null : (_) => onPressed(),
          child: Text(label),
        )
      : AntTag(onClose: remove.$2, closeLabel: remove.$1, child: Text(label));

  // What a person fills in.

  /// A field: in a phone's card it is a row of the form.
  Widget _entry(BuildContext context, Widget field) => context.isPhone
      ? Builder(
          builder: (context) =>
              _InCard.of(context) ? _FormRow(child: field) : field,
        )
      : field;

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
    return _entry(
      context,
      AntInput(
        labelText: label,
        hintText: hint,
        errorText: error,
        controller: controller,
        suffix: stintText(unit),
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
    if (open) {
      return AntRadioGroup<T>(
        labelText: label,
        errorText: error,
        direction: Axis.vertical,
        groupValue: value,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        onChanged: onChanged,
      );
    }
    return _entry(
      context,
      AntSelect<T>(
        labelText: label,
        hintText: hint,
        errorText: error,
        options: [
          for (final (value, name) in options)
            AntSelectOption(value: value, label: name),
        ],
        value: value,
        onChanged: onChanged,
      ),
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
        ? AntCheckboxGroup<T>(
            labelText: label,
            direction: Axis.vertical,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : _entry(
            context,
            AntMultiSelect<T>(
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
  }) => _entry(
    context,
    AntDatePicker(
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
  }) => _entry(
    context,
    AntDateRangePicker(
      labelText: label,
      value: AntDateRange(start: value.start, end: value.end ?? value.start),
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
  }) => _entry(
    context,
    AntTimePicker(
      labelText: label,
      value: AntTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      minuteStep: 5,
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
  }) {
    final field = AntField(
      labelText: label,
      mergeSemantics: !parts,
      child: child,
    );
    // It keeps no room round itself, as a field to fill in does.
    return context.isPhone
        ? Builder(
            builder: (context) => _InCard.of(context)
                ? _FormRow(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: field,
                    ),
                  )
                : field,
          )
        : field;
  }

  @override
  Widget controls(BuildContext context, Widget child) =>
      context.isPhone ? _OnWhite(child: child) : child;

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => context.isPhone
      ? Builder(
          builder: (context) => AntSearch(
            semanticLabel: hint,
            hintText: hint,
            controller: controller,
            // Its own grey would not be seen on the grey of the page.
            style: _OnWhite.of(context)
                ? null
                : AntStyle(
                    backgroundColor: WidgetStatePropertyAll(
                      context.colors.container,
                    ),
                  ),
            onChanged: onChanged,
          ),
        )
      : AntInput(
          semanticLabel: hint,
          hintText: hint,
          controller: controller,
          prefix: const AntIcon(AntIcons.searchOutlined),
          allowClear: true,
          onChanged: onChanged,
        );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => AntPopover(
    semanticLabel: label,
    width: 440,
    placement: AntPlacement.bottomEnd,
    arrow: false,
    builder: (context, anchor) =>
        this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => builder(context),
  );

  // A talk.

  @override
  double get talkWidth => 960;

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      EdgeInsets.symmetric(horizontal: context.isPhone ? 12 : 24, vertical: 16);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    onGrey: true,
    talk: SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: context.isPhone ? 12 : 0,
        vertical: 12,
      ),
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
  }) => AntFollowEnd(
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
    final w = context.words, crew = context.crew;
    final talk = context.findAncestorWidgetOfExactType<TalkView>()?.talk;
    final works = talk?.working ?? false;
    final field = AntSender(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      sendLabel: w.send,
      isGenerating: works,
      stopLabel: w.stopTimer,
      onStop: !works
          ? null
          : () {
              for (final message in talk!.messages) {
                if (!message.arrived && !message.stopped) crew.stop(message);
              }
            },
      // On one line in a low window, which has no room for a line of keys.
      leading: onVoice != null && context.isLow
          ? _Tool(AntIcons.audioOutlined, label: w.speak, onPressed: onVoice)
          : null,
      actions: [
        if (onVoice != null && !context.isLow)
          // It begins where the words over it do.
          StintEdgeSign(
            sign: 10,
            atStart: true,
            child: _Tool(
              AntIcons.audioOutlined,
              label: w.speak,
              onPressed: onVoice,
            ),
          ),
      ],
      onSubmitted: onSend,
    );
    return triggers.isEmpty
        ? field
        : AntMentions(triggers: triggers, child: field);
  }

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => AntCard(
    size: AntSize.small,
    child: Row(
      spacing: 8,
      children: [
        _Tool(
          AntIcons.closeOutlined,
          label: context.words.cancel,
          onPressed: onCancel,
        ),
        Expanded(child: AntSoundBars.recording(level)),
        Text(length, style: text(context).small),
        AntButton.icon(
          type: AntButtonType.primary,
          shape: AntButtonShape.circle,
          icon: const AntIcon(AntIcons.arrowUpOutlined),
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
        AntButton.icon(
          shape: AntButtonShape.circle,
          icon: sign(playing ? StudioSign.pause : StudioSign.play),
          semanticLabel: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 176,
          child: AntSoundBars(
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
  }) => AntChatBubble(
    side: own ? AntChatSide.outgoing : AntChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    alwaysUse24HourFormat: true,
  );

  @override
  Widget message(BuildContext context, MessageLine line) =>
      line.sides && line.message.who == 'maya' ? line : _Said(line);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => AntArrivingText.rich(span, done: true, isNew: isNew, textStyle: style);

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
      AntCodeBlock.lines(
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
  }) => AntMeter(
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
    thickness: 8,
    semanticLabel: label,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words, phone = context.isPhone;
    return StintColumns(
      minWidth: phone ? 150 : 220,
      spacing: phone ? 12 : 24,
      children: [
        for (final figure in figures)
          AntCard(
            child: AntStatistic(
              title: figure.label,
              value: figure.value ?? w.duration(figure.minutes!),
              change: figure.change == 0
                  ? null
                  : '${figure.change > 0 ? '+' : '−'}'
                        '${w.duration(figure.change.abs())}',
              trend: figure.change > 0 ? AntTrend.up : AntTrend.down,
              comparison: figure.change == 0 ? figure.note : figure.beside,
            ),
          ),
      ],
    );
  }

  @override
  HoursTableWords hoursTableWords(BuildContext context) {
    final body = context.type.base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return HoursTableWords(
      head: body.copyWith(fontWeight: FontWeight.w600),
      body: body,
      strong: text(context).heading,
      cell: 32,
      around: 50,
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
    final strong = text(context).heading;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Widget hours(int minutes, {bool strongly = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: strongly ? strong : null,
    );
    return AntTable(
      semanticLabel: label,
      columns: [
        AntTableColumn(title: Text(w.name)),
        for (final project in projects)
          AntTableColumn(title: Text(c.projectName(project)), numeric: true),
        AntTableColumn(title: Text(w.total), numeric: true),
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
  }) => AntSteps(
    direction: Axis.vertical,
    small: true,
    current: now,
    steps: [for (final name in names) AntStep(title: name)],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      AntImage(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => AntSlideToConfirm(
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
  }) => AntUploadZone(
    title: label,
    hint: takesDrops ? context.words.dropFiles : hint,
    isDropTarget: over,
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
  }) => LayoutBuilder(
    builder: (context, box) => AntBoard<Task>(
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        MediaQuery.textScalerOf(context).scale(160),
        ((box.maxWidth - 3 * 16) / 4).floorToDouble(),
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
  Widget lifted(BuildContext context, Widget child) {
    final c = context.colors;
    return AntSurface(
      face: AntFace(
        fill: c.elevated,
        radius: context.look.corners.lg,
        shadows: AntElevation.floating.shadows(isDark: c.isDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DefaultTextStyle(style: context.type.base, child: child),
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
    final c = context.colors;
    return AntSurface(
      face: AntFace(
        fill: over ? c.primary.bg : c.elevated,
        line: over ? c.primary.base : c.border,
        dashed: !over,
        radius: context.look.corners.base,
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).reading.copyWith(
            color: over
                ? c.primary.base
                : shut
                ? c.textQuaternary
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
  }) => AntSwipeAction(
    key: key,
    endActions: [
      AntSwipeButton(label: label, danger: true, onPressed: onDelete),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => AntSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) => _Rows(
    rows: AntAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder),
  );

  // What opens.

  @override
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showAntMessage(
    context,
    Text(text),
    type: AntMessageType.success,
    duration: act == null ? null : const Duration(seconds: 6),
    // A phone's notice is dark in every style: its button's word is light, as
    // the notice's own words are, where a style's main button has dark ones.
    actionLabel: act == null
        ? null
        : Text(
            act.$1,
            style: context.isPhone
                ? const TextStyle(color: Color(0xFFFFFFFF))
                : null,
          ),
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    T? chosen;
    // A phone's list comes from its foot.
    if (anchor.isPhone) {
      await showAntActionSheet(
        context: anchor,
        semanticLabel: label,
        actions: [
          for (final choice in choices)
            AntAction(
              choice.label,
              chosen: choice.chosen,
              danger: choice.danger,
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
      menu: (context, builder) => AntDropdown(
        semanticLabel: label,
        alignEnd: atEnd,
        items: [
          for (final choice in choices)
            AntDropdownItem(
              label: choice.label,
              // The words say it.
              icon: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              danger: choice.danger,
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
  }) => showAntModal<T>(
    context: context,
    builder: (dialog) => AntModal(
      width: 416,
      closable: false,
      title: Text(title),
      actions: [
        for (final (value, label, act) in answers.reversed)
          AntButton(
            type: act == StudioAct.plain
                ? AntButtonType.standard
                : AntButtonType.primary,
            danger: act == StudioAct.danger,
            onPressed: () => Navigator.pop(dialog, value),
            child: Text(label),
          ),
      ],
      child: message == null ? const SizedBox.shrink() : Text(message),
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showAntImageViewer(
    context: context,
    images: pictures,
    initialIndex: first,
  );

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
    final pager = AntCarouselController(initialPage: first);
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
