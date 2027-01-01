part of '../stint_neumorphism.dart';

const _signs = {
  StudioSign.add: LucideIcons.plus,
  StudioSign.back: LucideIcons.arrowLeftDir,
  StudioSign.close: LucideIcons.x,
  StudioSign.check: LucideIcons.check,
  StudioSign.again: LucideIcons.rotateCcw,
  StudioSign.more: LucideIcons.ellipsis,
  StudioSign.edit: LucideIcons.pencil,
  StudioSign.delete: LucideIcons.trash2,
  StudioSign.move: LucideIcons.folderInput,
  StudioSign.complete: LucideIcons.circleCheck,
  StudioSign.selectSeveral: LucideIcons.listChecks,
  StudioSign.picked: LucideIcons.squareCheck,
  StudioSign.notPicked: LucideIcons.square,
  StudioSign.filters: LucideIcons.listFilter,
  StudioSign.play: LucideIcons.play,
  StudioSign.pause: LucideIcons.pause,
  StudioSign.printer: LucideIcons.printer,
  StudioSign.tour: LucideIcons.signpost,
  StudioSign.chat: LucideIcons.messageCircle,
  StudioSign.project: LucideIcons.folderPlus,
  StudioSign.task: LucideIcons.listPlus,
  StudioSign.entry: LucideIcons.clock3,
  StudioSign.write: LucideIcons.squarePen,
  StudioSign.talks: LucideIcons.messagesSquare,
  StudioSign.folder: LucideIcons.folder,
  StudioSign.text: LucideIcons.fileText,
  StudioSign.map: LucideIcons.map,
  StudioSign.picture: LucideIcons.image,
  StudioSign.sheet: LucideIcons.fileSpreadsheet,
  StudioSign.today: LucideIcons.sun,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messageCircle,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.circleDashed,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

const _projectSigns = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

/// The signs a new project can have.
const _newSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

IconData _signOf(BuildContext context, String project) => switch (context.crew
    .signOf(project)) {
  (:final sign, hue: _)? => _newSigns[sign % _newSigns.length],
  null =>
    _projectSigns[math.max(0, everyProject.indexWhere((p) => p.id == project))],
};

/// How much is new or waits: a small cap in the pigment's ink.
class _Count extends StatelessWidget {
  const _Count(this.count, [this.label = '']);

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) =>
      NeumorphicBadge(count, semanticLabel: label, style: _countStyle);

  double widthOf(BuildContext context) =>
      NeumorphicBadge(count, style: _countStyle).plateSize(context).width;
}

const _countStyle = NeumorphicStyle(
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
);

/// A teammate. An agent at work stands out of the sheet and one with a question
/// for Maya is a hollow in it. The others, and people, lie level with it.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  static _Relief reliefOf(StintCrew crew, String who) => agentOf(who) == null
      ? _Relief.level
      : switch (crew.stateOf(who)) {
          RawWorkState.working => _Relief.out,
          RawWorkState.needsYou => _Relief.hollow,
          _ => _Relief.level,
        };

  @override
  Widget build(BuildContext context) {
    final theme = context.plaster, c = theme.colors, crew = context.crew;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    final relief = reliefOf(crew, who);
    final ink = relief == _Relief.out ? c.text : c.textSecondary;
    final inside = Center(
      child: sign != null
          ? Icon(sign, size: size * .5, color: ink)
          : Text(
              initialsOf(context.words.avatarName(name)),
              textScaler: TextScaler.noScaling,
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.micro.copyWith(
                fontSize: size * .34,
                height: 1,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
    );
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: switch (relief) {
            _Relief.level => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.text.withValues(alpha: c.dark ? .1 : .06),
              ),
              child: inside,
            ),
            _ => NeumorphicSurface(
              cast: relief == _Relief.out
                  ? NeumorphicSurfaceLevel.part
                  : NeumorphicSurfaceLevel.groove,
              merge: NeumorphicMerge.separate,
              round: true,
              child: inside,
            ),
          },
        ),
      ),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Key extends StatelessWidget {
  const _Key(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.plain = false,
    this.live = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// How far the room round a plain sign runs past it.
  static const inset = 11.0;

  /// As high as the fields and buttons it stands beside, before the density.
  static const size = 48.0;

  /// In a row it is its sign alone, and comes up under a pointer.
  final bool plain;

  /// In the accent: the one thing to press.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final c = context.plaster.colors;
    return NeumorphicTooltip(
      message: hint ?? label,
      child: plain
          ? NeumorphicTap(
              round: true,
              semanticLabel: label,
              onPressed: onPressed,
              child: SizedBox.square(
                dimension: 40,
                child: Icon(icon, size: 18, color: c.textSecondary),
              ),
            )
          : live
          ? NeumorphicRoundButton.filled(
              Icon(icon),
              size: size,
              semanticLabel: label,
              onPressed: onPressed,
            )
          : NeumorphicRoundButton(
              Icon(icon),
              size: size,
              iconSize: 18,
              semanticLabel: label,
              onPressed: onPressed,
            ),
    );
  }
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final (name, value, onPressed) in terms)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SizedBox(
                  width: box.maxWidth * .36,
                  child: Text(name, style: text.quiet),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: onPressed == null
                        ? Text(value, style: text.reading)
                        : NeumorphicLink(
                            onPressed: onPressed,
                            child: Text(value),
                          ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.plaster.colors, quiet = context.kit.text(context).quiet;
    return NeumorphicTap(
      onPressed: onPressed,
      semanticLabel: label,
      expanded: open,
      surfaceOutset: const EdgeInsets.symmetric(horizontal: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Flexible(child: Text(label, style: quiet)),
            AnimatedRotation(
              turns: !open
                  ? 0
                  : Directionality.of(context) == TextDirection.ltr
                  ? .25
                  : -.25,
              duration: rawReduceMotionOf(context)
                  ? Duration.zero
                  : context.plaster.motion.press,
              child: Icon(
                LucideIcons.chevronRightDir,
                size: 16,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of Stint's pages: its bar and what is on it, on the one sheet, in the
/// middle of a wide window.
class _Page extends StatelessWidget {
  const _Page({
    required this.bar,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  final Widget bar;
  final bool scroll;

  /// Whether the [body] keeps the page's margins itself.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  /// As wide as what is on a page gets.
  static const widest = 1080.0;

  static double marginOf(BuildContext context) =>
      switch (MediaQuery.sizeOf(context).width) {
        < 600 => 20,
        < 1040 => 28,
        _ => 40,
      };

  @override
  Widget build(BuildContext context) {
    final margin = marginOf(context), media = MediaQuery.of(context);
    final side = EdgeInsets.symmetric(horizontal: margin);
    Widget held(Widget child) => Align(
      alignment: Alignment.topCenter,
      heightFactor: scroll ? 1 : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widest + 2 * margin),
        child: child,
      ),
    );
    return NeumorphicScaffold(
      scroll: false,
      fullBleed: true,
      // The bar is painted over the page: the shade of its keys falls on it.
      body: Column(
        verticalDirection: VerticalDirection.up,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (footer case final footer?)
            SafeArea(
              top: false,
              child: Align(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widest + 2 * margin),
                  child: Padding(
                    padding: side.copyWith(top: 12, bottom: 20),
                    child: SizedBox(width: double.infinity, child: footer),
                  ),
                ),
              ),
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: _Fades(
                child: scroll
                    ? StandsAtItsEnd(
                        child: SingleChildScrollView(
                          key: context.scrollKey,
                          child: InsidePage(
                            child: held(
                              StintRoom(
                                padding: side.copyWith(
                                  top: 22,
                                  bottom: 40 + media.padding.bottom,
                                ),
                                child: body,
                              ),
                            ),
                          ),
                        ),
                      )
                    : held(
                        bleeds
                            ? body
                            : StintRoom(
                                padding: side.copyWith(top: 22),
                                child: body,
                              ),
                      ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widest + 2 * margin),
                child: bar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What scrolls under the bar goes out in the sheet, not at an edge.
class _Fades extends StatelessWidget {
  const _Fades({this.foot = false, required this.child});

  /// Whether it goes out at its foot too.
  final bool foot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ground = context.plaster.colors.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        for (final top in [true, if (foot) false])
          Positioned(
            left: 0,
            right: 0,
            top: top ? 0 : null,
            bottom: top ? null : 0,
            height: 12,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RawLinearGradient(
                    begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                    end: top ? Alignment.bottomCenter : Alignment.topCenter,
                    colors: [ground, ground.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The views of a page on one raised strip, the open one pressed in. As wide as
/// a phone; how many there are of each only where that fits.
class _Views extends StatefulWidget {
  const _Views(this.views, {super.key});

  final StudioViews views;

  @override
  State<_Views> createState() => _ViewsState();
}

class _ViewsState extends State<_Views> with TickerProviderStateMixin {
  late RawTabController tabs = _make();

  RawTabController _make() => RawTabController(
    length: widget.views.names.length,
    initialIndex: widget.views.open,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    if (tabs.index != widget.views.open) widget.views.onChanged(tabs.index);
  }

  @override
  void didUpdateWidget(_Views old) {
    super.didUpdateWidget(old);
    if (widget.views.names.length != tabs.length) {
      tabs.dispose();
      tabs = _make();
    } else if (tabs.index != widget.views.open) {
      tabs.animateTo(widget.views.open);
    }
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final views = widget.views, theme = context.plaster, c = theme.colors;
    // As the switch between the board and the list; a phone holds four of them.
    final style = theme.textTheme.body.copyWith(
      fontSize: context.isPhone ? 15 : null,
      fontWeight: FontWeight.w700,
    );
    final n = views.names.length;
    return LayoutBuilder(
      builder: (context, box) {
        double widest(Iterable<String> names) => names
            .map((name) => widthOfAll(context, [TextSpan(text: name)], style))
            .reduce(math.max);
        final counted = [
          for (final (i, name) in views.names.indexed)
            if (views.counts case final counts?) '$name ${counts[i]}' else name,
        ];
        final shown = n * (widest(counted) + 20) <= box.maxWidth
            ? counted
            : views.names;
        // What a count takes beside a name. It grows with the text.
        final beside = {
          if (views.counts == null)
            for (final MapEntry(key: i, value: (count, _))
                in views.badges.entries)
              i: 6 + _Count(count).widthOf(context),
        };
        Widget strip(BuildContext context) {
          final height =
              40 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6);
          final round = math.min(
            height / 2,
            context.plaster.shapes.corners.fullMaxRadius ?? double.infinity,
          );
          return SizedBox(
            height: height.toDouble(),
            child: NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.part,
              radius: round,
              child: RawTabBar(
                controller: tabs,
                semanticLabel: views.label,
                tabs: [
                  for (final (i, name) in shown.indexed)
                    RawTab(
                      label: switch (views.badges[i]) {
                        (_, final said) => '$name, $said',
                        null => name,
                      },
                      data: i,
                    ),
                ],
                indicatorBuilder: (context, _) => NeumorphicSurface(
                  cast: NeumorphicSurfaceLevel.groove,
                  radius: round,
                  live: true,
                  child: const SizedBox.expand(),
                ),
                tabBuilder: (context, tab, details) {
                  final i = tab.data! as int, open = details.selection >= .5;
                  final focused = details.states.contains(WidgetState.focused);
                  return Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              shown[i],
                              maxLines: 1,
                              style: style.copyWith(
                                color: open || focused
                                    ? c.text
                                    : c.textTertiary,
                                fontWeight: open ? null : FontWeight.w500,
                                decoration: focused
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        if (views.counts == null)
                          if (views.badges[i] case (final count, _))
                            _Count(count),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        final evenly = StintEvenly(
          names: shown,
          style: style,
          room: box.maxWidth / n - 12,
          beside: beside,
          child: Builder(builder: strip),
        );
        return context.isPhone
            ? evenly
            : Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: SizedBox(
                  width: math.min(
                    box.maxWidth,
                    n * (widest(shown) + 40 + beside.values.fold(0, math.max)),
                  ),
                  child: evenly,
                ),
              );
      },
    );
  }
}

/// The bar over a page: its name, the way back before it and what can be done
/// after it.
class _Bar extends StatelessWidget {
  const _Bar({
    this.mark,
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.under,
  });

  final Widget? mark;
  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The switch between the page's views.
  final Widget? under;

  static const height = 72.0;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), phone = context.isPhone;
    final margin = _Page.marginOf(context);
    final name = StintTitle(
      title,
      style: context.plaster.textTheme.page.copyWith(
        fontSize: phone ? 22 : 28,
        height: phone ? 28 / 22 : 34 / 28,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height),
            child: Row(
              spacing: 12,
              children: [
                if (back case final back?)
                  _Key(
                    _signs[StudioSign.back]!,
                    label: context.words.back,
                    onPressed: back,
                  ),
                if (!phone) ?mark,
                Expanded(
                  child: facts == null || largeText(context)
                      ? name
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name,
                            Text(
                              facts!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.quiet,
                            ),
                          ],
                        ),
                ),
                ...acts,
              ],
            ),
          ),
        ),
        if (under case final under?)
          Padding(
            // On the line of the switch between the board and the list.
            padding: phone
                ? EdgeInsets.fromLTRB(margin, 0, margin, 6)
                : EdgeInsets.fromLTRB(margin, 22, margin, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: phone
                  ? SizedBox(width: double.infinity, child: under)
                  : under,
            ),
          ),
      ],
    );
  }
}

/// A talk over its field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final margin = _Page.marginOf(context);
    final foot = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _Fades(foot: true, child: talk)),
        WithKeyboard(
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              4,
              margin,
              math.max(0, foot - keyboard) + 20,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The field one writes in, a hollow for the words, and beside it the button
/// that sends, or listens while there are no words.
class _WriteField extends StatelessWidget {
  const _WriteField({
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.triggers,
    required this.onSend,
    this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final words = controller.text.trim();
    if (words.isEmpty) return;
    controller.clear();
    onSend(words);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final field = Semantics(
      label: hint,
      child: NeumorphicTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        minLines: 1,
        maxLines: 6,
      ),
    );
    return FieldAndButton(
      spacing: 10,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : NeumorphicMentions(triggers: triggers, child: field),
      ),
      button: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return NeumorphicTooltip(
            message: empty && onVoice != null ? w.speak : w.send,
            child: empty && onVoice != null
                ? NeumorphicRoundButton(
                    const Icon(LucideIcons.mic),
                    size: _Key.size,
                    iconSize: 20,
                    semanticLabel: w.speak,
                    onPressed: onVoice,
                  )
                : NeumorphicRoundButton.filled(
                    const Icon(LucideIcons.arrowUp),
                    size: _Key.size,
                    semanticLabel: w.send,
                    onPressed: empty ? null : _send,
                  ),
          );
        },
      ),
    );
  }
}

/// [child], which swells out of the sheet when it [isNew].
class _Appears extends StatelessWidget {
  const _Appears({required this.isNew, required this.child});

  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = context.plaster.motion;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: isNew ? 0 : 1, end: 1),
      duration: rawReduceMotionOf(context) ? Duration.zero : motion.raise,
      curve: motion.enter,
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: child,
    );
  }
}
