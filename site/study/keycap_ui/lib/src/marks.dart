part of '../stint_keycap.dart';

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

/// The colour a teammate's hours are drawn in, all of one keyboard: its accent,
/// its legends' ink and what lies between them.
Color _capOf(BuildContext context, String who) {
  final c = context.keycapTheme.colors;
  Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
  final colors = [
    c.accentText,
    c.text,
    mix(c.accentText, c.page, .4),
    mix(c.text, c.page, .4),
    c.success,
    mix(c.accentText, c.text, .55),
    mix(c.success, c.page, .4),
    mix(c.text, c.page, .22),
  ];
  return colors[math.max(0, everybody.indexOf(who)) % colors.length];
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

/// A project's sign and which of the set's colours its tile has.
(IconData, int) _markOf(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (_newSigns[sign % _newSigns.length], hue),
      null => switch (math.max(
        0,
        everyProject.indexWhere((p) => p.id == project),
      )) {
        final i => (_projectSigns[i % _projectSigns.length], i),
      },
    };

/// A flat tile, the top of a cap seen from above: a mark, not a key.
class _Tile extends StatelessWidget {
  const _Tile({required this.size, required this.color, required this.child});

  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        // As an avatar: a quarter of its side, no rounder than a well.
        borderRadius: BorderRadius.circular(
          math.min(size / 4, context.keycapTheme.radius(RawCorner.medium)),
        ),
        border: Border.all(color: context.keycapTheme.colors.edge, width: .5),
      ),
      child: Center(child: child),
    ),
  );
}

/// A project's tile: its sign in one of the set's own colours.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.size = 40});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.keycapTheme.colors;
    final (icon, i) = _markOf(context, project);
    final colors = [
      c.text,
      Color.lerp(c.accentText, c.page, .72)!,
      c.modifier.top,
      Color.lerp(c.accentText, c.text, .5)!,
      Color.lerp(c.text, c.page, .82)!,
    ];
    final color = colors[i % colors.length];
    return _Tile(
      size: size,
      color: color,
      child: Icon(icon, size: size * .55, color: _inkOn(context, color)),
    );
  }
}

/// The ink that reads on [ground]: the page's or the text's.
Color _inkOn(BuildContext context, Color ground) {
  final c = context.keycapTheme.colors;
  final on = ground.computeLuminance();
  double apart(Color ink) {
    final it = ink.computeLuminance();
    return (math.max(on, it) + .05) / (math.min(on, it) + .05);
  }

  return apart(c.text) >= apart(c.page) ? c.text : c.page;
}

/// A teammate: a person is their initials on a tile, an agent its sign on a
/// dark one.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.keycapTheme.colors;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    return sign == null
        // With larger text, too, as wide as an agent's tile and the room it has.
        ? KeycapAvatar(
            name: context.words.avatarName(name),
            size: size,
            maxTextScale: 1,
          )
        : Semantics(
            image: true,
            label: name,
            child: _Tile(
              size: size,
              color: c.text,
              child: Icon(sign, size: size * .54, color: c.page),
            ),
          );
  }
}

/// A key with a sign for its words, which stand beside it under a pointer.
class _Key extends StatelessWidget {
  const _Key(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => KeycapTooltip(
    message: hint ?? label,
    child: KeycapIconButton(
      // As high as the fields and the keys it stands beside.
      style: KeycapButton.styleFrom(
        fixedSize: Size.square(
          keycapHeight(context.keycapTheme, KeycapStrength.half),
        ),
      ),
      semanticLabel: label,
      icon: Icon(icon, size: 19),
      onPressed: onPressed,
    ),
  );
}

/// The same where a key would stand among words: its sign printed on the page,
/// and the page under it pressed.
class _PrintedKey extends StatelessWidget {
  const _PrintedKey(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  static const _sign = 18.0, _room = 40.0;

  /// How far the room round its sign runs past it.
  static const inset = (_room - _sign) / 2;

  @override
  Widget build(BuildContext context) => KeycapTooltip(
    message: hint ?? label,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final theme = context.keycapTheme, c = theme.colors;
        final radius = BorderRadius.circular(theme.radius(RawCorner.small));
        final pressed = states.contains(WidgetState.pressed);
        return RawTapTargetPadding(
          child: SizedBox.square(
            dimension: _room,
            child: KeycapLit(
              lit: states.contains(WidgetState.focused),
              light: KeycapLight.floor,
              radius: radius,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.modifier.top.withValues(alpha: pressed ? .55 : 0),
                  borderRadius: radius,
                ),
                child: Icon(
                  icon,
                  size: _sign,
                  color: states.contains(WidgetState.disabled)
                      ? c.textDisabled
                      : c.textMuted,
                ),
              ),
            ),
          ),
        );
      },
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
        spacing: KeycapSpacing.medium,
        children: [
          for (final (name, value, onPressed) in terms)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KeycapSpacing.medium,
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
                        : KeycapLink(onPressed: onPressed, child: Text(value)),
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
    final c = context.keycapTheme.colors,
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
            final ink = near ? c.text : c.textMuted;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: KeycapSpacing.tight,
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

/// One of Stint's pages: in a wide window in the middle of its room, its bar and
/// its foot with it.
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

  static const _widest = 1120.0;

  static double marginOf(BuildContext context) =>
      KeycapSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final margin = marginOf(context);
    // [whole]: as high as its room.
    Widget middle(Widget child, {bool whole = false}) => Align(
      alignment: Alignment.topCenter,
      heightFactor: whole ? null : 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _widest + 2 * margin),
        child: child,
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => StandsAtItsEnd(
        child: KeyedSubtree(
          key: context.scrollKey,
          child: KeycapScreen(
            fullBleed: true,
            scroll: scroll,
            topBar: switch (topBar) {
              final bar? => InsidePage(child: middle(bar)),
              null => null,
            },
            // As wide as the page: a button there, or the field for a comment.
            footer: switch (footer) {
              final foot? => SizedBox(
                width: box.maxWidth - 2 * margin,
                child: Align(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _widest),
                    child: SizedBox(width: double.infinity, child: foot),
                  ),
                ),
              ),
              null => null,
            },
            body: InsidePage(
              child: Builder(
                builder: (context) => middle(
                  bleeds
                      ? body
                      : Padding(
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            // Beside the side list a page's name has room under it.
                            context.desk.beside
                                ? KeycapSpacing.large
                                : KeycapSpacing.medium,
                            margin,
                            scroll
                                ? KeycapSpacing.huge +
                                      (footer == null
                                          ? MediaQuery.paddingOf(context).bottom
                                          : 0)
                                : 0,
                          ),
                          child: body,
                        ),
                  whole: !scroll,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar over a page: its name, the way back before it and what can be done
/// after it.
Widget _barOf(
  BuildContext context, {
  Widget? mark,
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
  Widget? under,
}) {
  final text = context.kit.text(context);
  final one = StintTitle(
    title,
    style: context.keycapTheme.textTheme.title.copyWith(
      fontSize: context.isPhone ? 19 : null,
      height: context.isPhone ? 24 / 19 : null,
    ),
  );
  final name = Row(
    spacing: KeycapSpacing.medium,
    children: [
      if (!context.isPhone) ?mark,
      Expanded(
        child: facts == null || barHasOneLine(context)
            ? RawCapCenter(child: one)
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
    ],
  );
  return KeycapAppBar(
    style: KeycapButton.styleFrom(minimumSize: Size(0, context.barHeight)),
    leading: back == null
        ? null
        : _Key(
            _signs[StudioSign.back]!,
            label: context.words.back,
            onPressed: back,
          ),
    actions: acts,
    // On the line of the switch between the board and the list.
    bottom: under == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.medium),
            child: under,
          ),
    // Beside the side list a page's name stands on the line of the list's, what
    // is under it below that line.
    title: facts != null && mark == null && context.desk.beside
        ? RawCapCenter(child: name)
        : name,
  );
}

/// The switch between a page's views: keys, the one in view held down.
class _Switch extends StatelessWidget {
  const _Switch({
    super.key,
    this.label,
    required this.open,
    required this.onChanged,
    required this.tabs,
  });

  final String? label;
  final int open;
  final ValueChanged<int> onChanged;

  /// Each view's name, and what is heard for it where that says more.
  final List<(Widget, String?)> tabs;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    heightFactor: 1,
    child: KeycapTabBar<int>(
      semanticLabel: label,
      // Four stages have equal keys beside each other on a phone.
      style: context.isPhone && tabs.length > 3
          ? KeycapButton.styleFrom(
              padding: keycapLegendPadding(context.keycapTheme, 4),
              textStyle: const TextStyle(fontSize: 14),
            )
          : null,
      tabs: [
        for (final (i, (name, said)) in tabs.indexed)
          KeycapSegment(value: i, label: name, semanticLabel: said),
      ],
      value: open,
      onChanged: onChanged,
    ),
  );
}

/// A talk over its field. It runs over the page's margins, so that no key's
/// shadow is cut, and goes out softly over the field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final ground = context.keycapTheme.colors.background;
    final margin = _Page.marginOf(context);
    final dock =
        RawShellInsets.of(context) + MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              talk,
              for (final top in [true, false])
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: top ? 0 : null,
                  bottom: top ? null : 0,
                  height: KeycapSpacing.regular,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RawLinearGradient(
                          begin: top
                              ? Alignment.bottomCenter
                              : Alignment.topCenter,
                          end: top
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          colors: [ground.withValues(alpha: 0), ground],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        WithKeyboard(
          // Over the window's foot, or over the keyboard that covers it.
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              0,
              margin,
              math.max(0, dock - keyboard) + KeycapSpacing.regular,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The field one writes in, a well, and beside it the wide key that sends, or
/// the one that listens while there are no words.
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
    final field = _BesideKeys(
      field: KeycapTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
        minLines: 1,
        maxLines: 6,
      ),
    );
    return FieldAndButton(
      spacing: KeycapSpacing.small,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : KeycapMentions(triggers: triggers, child: field),
      ),
      button: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? _FieldKey(
                  LucideIcons.mic,
                  label: context.words.speak,
                  onPressed: onVoice,
                )
              : _SendKey(onPressed: empty ? null : _send);
        },
      ),
    );
  }
}

/// What Enter does.
class _SendKey extends StatelessWidget {
  const _SendKey({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _FieldKey(
    // On a phone's own keyboard Enter begins a new line.
    context.isPhone ? LucideIcons.arrowUp : LucideIcons.cornerDownLeft,
    label: context.words.send,
    accent: true,
    onPressed: onPressed,
  );
}

/// A [field] in a row with low keys, as high as they are: by the theme's
/// density, for a field with a size of its own style is one node to a screen
/// reader, and its clear key is lost in it.
class _BesideKeys extends StatelessWidget {
  const _BesideKeys({required this.field});

  final Widget field;

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme;
    final density = theme.density;
    final over = theme.controlHeight - keycapHeight(theme, KeycapStrength.half);
    return KeycapTheme(
      data: theme.copyWith(
        density: density.copyWith(
          vertical: density.vertical - over / density.heightStep,
        ),
      ),
      child: field,
    );
  }
}

class _FieldKey extends StatelessWidget {
  const _FieldKey(
    this.icon, {
    required this.label,
    this.accent = false,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool accent;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => KeycapTooltip(
    message: label,
    child: KeycapIconButton(
      style: KeycapButton.styleFrom(
        fixedSize: Size.square(
          keycapHeight(context.keycapTheme, KeycapStrength.half),
        ),
      ),
      semanticLabel: label,
      accent: accent,
      icon: Icon(icon),
      onPressed: onPressed,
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
    // A control of its own on a key that is one too.
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: KeycapLit(
          lit: states.contains(WidgetState.focused),
          radius: BorderRadius.circular(
            context.keycapTheme.radius(RawCorner.small),
          ),
          child: AnimatedScale(
            scale: states.contains(WidgetState.pressed) ? .94 : 1,
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 90),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// [child], set on the case when it [isNew].
class _Appears extends StatelessWidget {
  const _Appears({required this.isNew, required this.child});

  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isNew ? 0 : 1, end: 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    curve: Curves.easeOutCubic,
    builder: (context, v, child) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 6 - 6 * v), child: child),
    ),
    child: child,
  );
}
