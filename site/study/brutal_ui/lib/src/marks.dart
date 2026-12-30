part of '../stint_brutal.dart';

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

/// The shade a teammate's hours are printed in, ink on paper from solid to
/// blank, a rule round each.
Color _shadeOf(BuildContext context, String? who, [int i = 0]) {
  final c = context.brutalTheme.colors;
  const shades = [0.0, .55, .28, .8, .42, .92, .14, .68];
  final at = who == null ? i : math.max(0, everybody.indexOf(who));
  return Color.lerp(c.foreground, c.surface, shades[at % shades.length])!;
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each project's sign.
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

/// A project's sign.
IconData _signOf(BuildContext context, String project) => switch (context.crew
    .signOf(project)) {
  (:final sign, hue: _)? => _newSigns[sign % _newSigns.length],
  null =>
    _projectSigns[math.max(0, everyProject.indexWhere((p) => p.id == project)) %
        _projectSigns.length],
};

/// The corners of a small square: none, or in a style whose pieces have them, a
/// little of them.
BorderRadius? _cornerOf(BuildContext context, double size) => context.sheet.cut
    ? BorderRadius.circular(
        cornerWith(context.brutalTheme.cornerScale, size * .2),
      )
    : null;

/// The room between two buttons, whose shadows keep off each other.
double _apart(BuildContext context) => math.max(
  BrutalSpacing.medium,
  context.brutalTheme.shadow.offset.dx + BrutalSpacing.small,
);

/// A framed square with a sign in it; [solid], in ink.
class _Tile extends StatelessWidget {
  const _Tile({required this.size, this.solid = false, required this.child});

  final double size;
  final bool solid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme, c = theme.colors;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: solid ? c.foreground : c.surface,
          borderRadius: _cornerOf(context, size),
          border: Border.all(
            color: c.foreground,
            width: math.min(2, theme.borderWidth),
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: solid ? c.paper : c.foreground),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// A teammate: a person is their initials in a frame, an agent its sign on a
/// solid square.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.brutalTheme.colors;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    return sign == null
        ? BrutalAvatar(
            name: context.words.avatarName(name),
            size: size,
            style: BrutalStyle(
              backgroundColor: WidgetStatePropertyAll(c.surface),
              foregroundColor: WidgetStatePropertyAll(c.foreground),
              // A thicker frame leaves the initials no room.
              side: WidgetStatePropertyAll(
                BorderSide(
                  color: c.foreground,
                  width: math.min(2, context.brutalTheme.borderWidth),
                ),
              ),
            ),
          )
        : Semantics(
            image: true,
            label: name,
            child: _Tile(
              size: size,
              solid: true,
              child: Icon(sign, size: size * .56),
            ),
          );
  }
}

/// What an agent is at. A question is on the colour, as all that waits is.
class _Mark extends StatelessWidget {
  const _Mark(this.state, {required this.size, this.label});

  final RawWorkState state;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme, c = theme.colors;
    final asks = state == RawWorkState.needsYou;
    return BrutalTheme(
      data: theme.copyWith(
        borderWidth: math.min(2, theme.borderWidth),
        colors: c.copyWith(
          signal: asks ? c.lead : c.foreground,
          onSignal: asks ? c.onBlock : c.paper,
          lead: asks ? c.lead : c.foreground,
          onBlock: asks ? c.onBlock : c.paper,
        ),
      ),
      child: BrutalWorkMark(state: state, size: size, semanticLabel: label),
    );
  }
}

/// How much there is: on the colour where it [waits] for Maya, in ink where it
/// is only new.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.waits = false, required this.label});

  final int count;
  final bool waits;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.brutalTheme.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return Semantics(
      label: label.isEmpty ? null : label,
      excludeSemantics: true,
      child: Container(
        height: 22 * scale,
        constraints: BoxConstraints(minWidth: 22 * scale),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: waits ? c.lead : c.foreground,
          borderRadius: _cornerOf(context, 22),
          border: Border.all(
            color: waits ? c.onBlock : c.foreground,
            width: 1.5,
          ),
        ),
        child: Text(
          context.words.number(count),
          maxLines: 1,
          textScaler: TextScaler.linear(scale),
          style: context.brutalTheme.textTheme.caption.copyWith(
            fontSize: 13,
            height: 1.1,
            letterSpacing: 0,
            color: waits ? c.onBlock : c.paper,
          ),
        ),
      ),
    );
  }
}

/// Parts in a page's bar, which are cells of it.
class _InBar extends InheritedWidget {
  const _InBar({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InBar>() != null;

  @override
  bool updateShouldNotify(_InBar oldWidget) => false;
}

/// A button. In a page's bar it is a cell of the bar; elsewhere it stands up
/// from the page by its shadow.
class _Act extends StatelessWidget {
  const _Act(
    this.label, {
    required this.onPressed,
    this.act = StudioAct.plain,
    this.sign,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final StudioAct act;
  final Widget? sign;
  final bool small;

  @override
  Widget build(BuildContext context) {
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    // Enlarged, long words take a second line.
    final words = largeText(context)
        ? Text.rich(
            TextSpan(text: label),
            textAlign: TextAlign.center,
            maxLines: 2,
          )
        : Text(label);
    if (_InBar.of(context)) {
      return _BarCell(
        label: label,
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrutalSpacing.regular,
          ),
          child: Builder(
            builder: (context) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: BrutalSpacing.small,
              children: [
                ?icon,
                Text(label, maxLines: 1, style: context.kit.text(context).name),
              ],
            ),
          ),
        ),
      );
    }
    final style = small ? _BrutalKit._small : null;
    return switch (act) {
      StudioAct.main => BrutalButton.filled(
        style: style,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      StudioAct.quiet => Padding(
        // The line under its words lifts them: here they stand on the line of
        // the words beside them.
        padding: EdgeInsets.only(top: small ? BrutalSpacing.tight : 0),
        child: BrutalButton.text(
          // In a line of small words it is no larger than they are.
          style: small
              ? BrutalStyle(
                  textStyle: WidgetStatePropertyAll(
                    context.brutalTheme.textTheme.secondary.copyWith(
                      color: context.brutalTheme.colors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : null,
          icon: icon,
          onPressed: onPressed,
          child: words,
        ),
      ),
      _ => BrutalButton(
        style: style,
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
  }
}

/// The same with a sign for its words, which stand beside it under a pointer.
class _Sign extends StatelessWidget {
  const _Sign(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.plain = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// Among a cell's words it has no frame.
  final bool plain;

  // The room round a sign without a frame, the same for a finger and a pointer.
  static const _slot = BrutalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(40)),
    tapTargetSize: Size.square(40),
  );

  @override
  Widget build(BuildContext context) => BrutalTooltip(
    message: hint ?? label,
    child: _InBar.of(context)
        ? _BarCell(
            label: label,
            onPressed: onPressed,
            width: _barHeight(context),
            child: Icon(icon, size: 22),
          )
        : plain || _InCell.of(context) != null
        ? BrutalIconButton.plain(
            style: _slot,
            tooltip: label,
            icon: Icon(icon),
            onPressed: onPressed,
          )
        : BrutalIconButton(
            tooltip: label,
            icon: Icon(icon),
            onPressed: onPressed,
          ),
  );
}

/// A plain sign at the end of a line: it ends where the words under it do, not
/// the room round it that takes the press.
class _AtEnd extends StatelessWidget {
  const _AtEnd({required this.child});

  /// How far that room runs past the sign.
  static const inset = 10.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(
      Directionality.of(context) == TextDirection.ltr ? inset : -inset,
      0,
    ),
    child: child,
  );
}

/// A cell of a bar: as high as the bar, [width] wide or as its words are.
class _BarCell extends StatelessWidget {
  const _BarCell({
    required this.label,
    required this.onPressed,
    this.width,
    required this.child,
  });

  final String label;
  final VoidCallback? onPressed;
  final double? width;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: _PressCell(
      label: label,
      onPressed: onPressed,
      child: Center(widthFactor: width == null ? 1 : null, child: child),
    ),
  );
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
        spacing: BrutalSpacing.medium,
        children: [
          for (final (name, value, onPressed) in terms)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: BrutalSpacing.medium,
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
                        : BrutalLink(Text(value), onPressed: onPressed),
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
    final c = context.brutalTheme.colors,
        quiet = context.kit.text(context).quiet;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: RawButton(
          onPressed: onPressed,
          semanticLabel: label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final near =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused);
            final ink = near ? c.foreground : c.textMuted;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: BrutalSpacing.tight,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  AnimatedRotation(
                    turns: !open
                        ? 0
                        : Directionality.of(context) == TextDirection.ltr
                        ? .25
                        : -.25,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 150),
                    child: Icon(
                      LucideIcons.chevronRightDir,
                      size: 16,
                      color: ink,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One of Stint's pages: a sheet from edge to edge, or in a very wide window in
/// the middle of it, a rule down each side.
class _Page extends StatelessWidget {
  const _Page({
    this.topBar,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  final Widget? topBar;
  final bool scroll;

  /// Whether the [body] keeps the page's margins itself.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  static const _widest = 1200.0;

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, theme = context.brutalTheme;
    final pad = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // A chat's sheet is as wide as its talk.
        final wide =
            box.maxWidth > _widest ||
            box.maxWidth == PageColumn.widthOf(context);
        final width = math.min(_widest, box.maxWidth);
        Widget foot(Widget foot) => RawToasterKeepClear(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrutalRule(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  kit.margin,
                  BrutalSpacing.medium,
                  kit.margin,
                  BrutalSpacing.regular + pad.bottom,
                ),
                child: foot,
              ),
            ],
          ),
        );
        final body = kit.cut && !bleeds
            ? StintRoom(
                padding: EdgeInsets.fromLTRB(
                  kit.margin,
                  BrutalSpacing.large,
                  kit.margin,
                  0,
                ),
                child: this.body,
              )
            : this.body;
        final page = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?topBar,
            Expanded(
              child: !scroll
                  ? body
                  : LayoutBuilder(
                      builder: (context, room) => StandsAtItsEnd(
                        child: SingleChildScrollView(
                          key: context.scrollKey,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: InsidePage(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: room.maxHeight,
                              ),
                              child: Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      BrutalSpacing.huge +
                                      (footer == null ? pad.bottom : 0),
                                ),
                                child: body,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            if (footer case final footer?) foot(footer),
          ],
        );
        return ColoredBox(
          color: theme.colors.paper,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Center(
              child: SizedBox(
                width: width,
                child: wide && !kit.cut
                    ? DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          border: Border.symmetric(
                            vertical: BorderSide(
                              color: theme.ruleColor,
                              width: theme.borderWidth,
                            ),
                          ),
                        ),
                        child: page,
                      )
                    : page,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How high a page's bar is, without a status bar over it.
/// Beside the rail of places it ends on the rail's first rule.
double _barHeight(BuildContext context) =>
    context.desk.beside ? 72 : BrutalAppBar.height;

/// The bar over a page: its name, the way back before it and what can be done
/// after it, each a cell.
Widget _barOf(
  BuildContext context, {
  Widget? mark,
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
  Widget? under,
}) {
  final text = context.kit.text(context), kit = context.sheet;
  final t = context.brutalTheme.textTheme;
  final one = StintTitle(
    title,
    style: context.desk.beside ? t.headline : t.title,
  );
  return ColoredBox(
    color: context.brutalTheme.colors.paper,
    child: Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _barHeight(context),
            child: _InBar(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (back != null) ...[
                    _Sign(
                      LucideIcons.arrowLeftDir,
                      label: RawWidgetsLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: back,
                    ),
                    const BrutalRule(vertical: true),
                    const SizedBox(width: BrutalSpacing.regular),
                  ] else
                    SizedBox(width: kit.margin),
                  if (mark != null && !context.isPhone) ...[
                    Center(child: mark),
                    const SizedBox(width: BrutalSpacing.regular),
                  ],
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: facts == null || barHasOneLine(context)
                            ? one
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  one,
                                  Text(
                                    facts,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.quiet,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: BrutalSpacing.small),
                  for (final act in acts) ...[
                    const BrutalRule(vertical: true),
                    act,
                  ],
                ],
              ),
            ),
          ),
          const BrutalRule(),
          ?under,
        ],
      ),
    ),
  );
}

/// The views of a page, on a line of their own under its bar.
class _Tabs extends StatelessWidget {
  const _Tabs({
    super.key,
    this.label,
    required this.open,
    required this.onChanged,
    required this.tabs,
  });

  final String? label;
  final int open;
  final ValueChanged<int> onChanged;

  /// Each view's name, how much is in it, and how much in it is new, with what
  /// is heard for that.
  final List<(String, String?, (int, String)?)> tabs;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: BrutalTabBar(
        // On a phone four of them have their words whole; in a wider window the
        // first begins where the page's title does.
        style: BrutalStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: context.isPhone && !largeText(context)
                  ? BrutalSpacing.tight
                  : context.sheet.margin,
            ),
          ),
        ),
        // Enlarged, four go on past the edge.
        expand: context.isPhone && !(tabs.length > 3 && largeText(context)),
        selectedIndex: open,
        onTap: onChanged,
        tabs: [
          for (final (name, count, badge) in tabs)
            switch (badge) {
              (final fresh, final said) => Text.rich(
                TextSpan(
                  text: '$name ${context.words.number(fresh)}',
                  semanticsLabel: '$name, $said',
                ),
                maxLines: 1,
              ),
              null => Text(
                count == null || context.isPhone ? name : '$name $count',
                maxLines: 1,
              ),
            },
        ],
      ),
    ),
  );
}

/// A talk over its field, a rule between them.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final margin = context.sheet.margin;
    final foot =
        RawShellInsets.of(context) + MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: talk),
        const BrutalRule(),
        WithKeyboard(
          // Over the window's foot, or over the keyboard that covers it.
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              BrutalSpacing.medium,
              margin,
              math.max(0, foot - keyboard) + BrutalSpacing.regular,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// A field and beside it the button that does something with what is in it.
class _WriteLine extends StatelessWidget {
  const _WriteLine({required this.field, required this.act});

  final Widget field, act;

  @override
  Widget build(BuildContext context) =>
      FieldAndButton(spacing: BrutalSpacing.medium, field: field, button: act);
}

/// The field one writes in, and beside it the button that sends, or listens
/// while there are no words.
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
    final field = BrutalTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      minLines: 1,
      maxLines: 6,
    );
    return _WriteLine(
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : BrutalMentions(triggers: triggers, child: field),
      ),
      act: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? BrutalTooltip(
                  message: context.words.speak,
                  child: BrutalIconButton(
                    // It ends where the talk over it does, without a shadow
                    // that reaches further.
                    style: const BrutalStyle(
                      shadows: WidgetStatePropertyAll([]),
                    ),
                    tooltip: context.words.speak,
                    icon: const Icon(LucideIcons.mic),
                    onPressed: onVoice,
                  ),
                )
              : _SendButton(onPressed: empty ? null : _send);
        },
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.brutalTheme.colors;
    return BrutalTooltip(
      message: context.words.send,
      child: BrutalIconButton(
        style: onPressed == null
            ? null
            : BrutalStyle(
                backgroundColor: WidgetStatePropertyAll(c.signal),
                foregroundColor: WidgetStatePropertyAll(c.onSignal),
              ),
        tooltip: context.words.send,
        icon: const Icon(LucideIcons.arrowUp),
        onPressed: onPressed,
      ),
    );
  }
}

/// One of several, all of them shown.
class _Radios<T extends Object> extends StatelessWidget {
  const _Radios({
    required this.semanticLabel,
    required this.options,
    required this.labelOf,
    required this.groupValue,
    required this.onChanged,
  });

  final String semanticLabel;
  final List<T> options;
  final String Function(T option) labelOf;
  final T? groupValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) => onChanged(value!),
      child: RawRadioGroupTraversal<T>(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in options)
              MergeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(option),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      spacing: BrutalSpacing.medium,
                      children: [
                        BrutalRadio<T>(value: option),
                        Expanded(
                          child: Text(
                            labelOf(option),
                            style: context.kit.text(context).row,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// [child] itself, to be pressed: a teammate's picture on a task.
class _Pressed extends StatelessWidget {
  const _Pressed(this.label, {required this.onPressed, required this.child});

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    // A control of its own on a piece that is one too.
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final theme = context.brutalTheme;
        return RawTapTargetPadding(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: states.contains(WidgetState.pressed)
                  ? theme.colors.foreground.withValues(alpha: .3)
                  : null,
              border: states.contains(WidgetState.focused)
                  ? Border.all(color: theme.focusColor, width: 3)
                  : null,
            ),
            child: child,
          ),
        );
      },
    ),
  );
}

/// [child], which is pasted on when it [isNew].
class _Appears extends StatelessWidget {
  const _Appears({required this.isNew, required this.child});

  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isNew ? 0 : 1, end: 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120),
    builder: (context, v, child) => Opacity(
      opacity: v < .5 ? 0 : 1,
      child: Transform.translate(offset: Offset(0, 8 - 8 * v), child: child),
    ),
    child: child,
  );
}
