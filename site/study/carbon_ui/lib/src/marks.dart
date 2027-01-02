part of '../stint_carbon.dart';

/// The studio's own projects: a sign and a colour each.
const _projectSigns = [
  CarbonIcons.home,
  CarbonIcons.book,
  CarbonIcons.userMultiple,
  CarbonIcons.location,
  CarbonIcons.image,
];

/// The signs a new project can have.
const _newProjectSigns = [
  CarbonIcons.star,
  CarbonIcons.earth,
  CarbonIcons.catalog,
  CarbonIcons.notification,
  CarbonIcons.dashboard,
  CarbonIcons.calendar,
  CarbonIcons.location,
  CarbonIcons.grid,
];

/// Carbon's hues for what is told apart: each at its grade 60, which carries white
/// words, and lighter for a bar on a dark theme.
const _grade60 = [
  Color(0xFF0072C3),
  Color(0xFF007D79),
  Color(0xFF8A3FFC),
  Color(0xFFD02670),
  Color(0xFF0F62FE),
  Color(0xFF198038),
  Color(0xFFDA1E28),
  Color(0xFF4D5358),
];
const _onDark = [
  Color(0xFF33B1FF),
  Color(0xFF08BDBA),
  Color(0xFFA56EFF),
  Color(0xFFFF7EB6),
  Color(0xFF78A9FF),
  Color(0xFF42BE65),
  Color(0xFFFF8389),
  Color(0xFFA2A9B0),
];

Color _inkAt(BuildContext context, int at) =>
    (context.colors.brightness == Brightness.dark ? _onDark : _grade60)[at %
        _grade60.length];

/// Carbon's tag of the hue at [at]: its ground and what stands on it.
(Color, Color) _tagAt(CarbonColors c, int at) => switch (at % 8) {
  0 => (c.tagBackgroundCyan, c.tagColorCyan),
  1 => (c.tagBackgroundTeal, c.tagColorTeal),
  2 => (c.tagBackgroundPurple, c.tagColorPurple),
  3 => (c.tagBackgroundMagenta, c.tagColorMagenta),
  4 => (c.tagBackgroundBlue, c.tagColorBlue),
  5 => (c.tagBackgroundGreen, c.tagColorGreen),
  6 => (c.tagBackgroundRed, c.tagColorRed),
  _ => (c.tagBackgroundCoolGray, c.tagColorCoolGray),
};

/// Where each teammate's colour stands among the hues.
const _faceHues = {
  'maya': 4,
  'sam': 3,
  'noor': 2,
  'inez': 5,
  'leo': 0,
  'quill': 1,
  'tally': 7,
  'pin': 6,
};

Color _faceColor(BuildContext context, String who) =>
    _inkAt(context, _faceHues[who]!);

/// Each agent's sign for what it does.
const _agentSigns = {
  'quill': CarbonIcons.edit,
  'tally': CarbonIcons.timer,
  'pin': CarbonIcons.pin,
};

int _indexOf(String project) =>
    math.max(0, everyProject.indexWhere((p) => p.id == project));

int _projectHue(BuildContext context, String project) =>
    context.crew.signOf(project)?.hue ?? _indexOf(project);

Color _projectColor(BuildContext context, String project) =>
    _inkAt(context, _projectHue(context, project));

/// A sign on a square.
class _Square extends StatelessWidget {
  const _Square(
    this.icon, {
    required this.ground,
    required this.ink,
    this.size = 32,
  });

  final IconData icon;
  final Color ground, ink;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ColoredBox(
      color: ground,
      child: Center(
        child: CarbonIcon(
          icon,
          size: size >= 40
              ? 20
              : size >= 24
              ? 16
              : 12,
          color: ink,
        ),
      ),
    ),
  );
}

/// A project's sign in its colour.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.size = 32});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (ground, ink) = _tagAt(context.colors, _projectHue(context, project));
    return _Square(
      switch (context.crew.signOf(project)) {
        (:final sign, hue: _)? => _newProjectSigns[sign],
        null => _projectSigns[_indexOf(project)],
      },
      ground: ground,
      ink: ink,
      size: size,
    );
  }
}

/// The colour of a part of a bar: a teammate's, a project's or the next one.
Color _shadeOf(BuildContext context, StudioShare share, int at) =>
    switch (share) {
      StudioShare(:final who?) => _faceColor(context, who),
      StudioShare(:final project?) => _projectColor(context, project),
      _ => _inkAt(context, at),
    };

/// A teammate's picture: a person's initials on a round of their colour, an
/// agent's sign in a square outlined as Carbon's AI label is.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 32});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), sign = _agentSigns[who];
    final c = context.colors;
    if (sign == null) {
      return CarbonAvatar(
        name: context.words.avatarName(name),
        size: size,
        style: CarbonStyle(
          backgroundColor: WidgetStatePropertyAll(_grade60[_faceHues[who]!]),
          foregroundColor: WidgetStatePropertyAll(c.textOnColor),
        ),
      );
    }
    return Semantics(
      label: name,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.background,
            border: Border.all(color: c.borderInverse),
          ),
          child: Center(
            child: CarbonIcon(
              sign,
              size: size >= 40
                  ? 20
                  : size >= 24
                  ? 16
                  : 12,
              color: c.iconPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Carbon's AI label: beside whoever is an agent, and what one has written.
class _AiLabel extends StatelessWidget {
  const _AiLabel();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox.square(
          dimension: 20,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: c.borderInverse),
            ),
            child: Center(
              child: Text(
                'AI',
                textDirection: TextDirection.ltr,
                style: context.type.label01.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What is pressed without being a button of Carbon's: lit under a pointer and
/// a finger, outlined for the keyboard.
class _Lit extends StatelessWidget {
  const _Lit(this.states, {this.ring = EdgeInsets.zero, required this.child});

  final Set<WidgetState> states;

  /// How far in from the edge the focus's ring lies.
  final EdgeInsets ring;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      inset: ring,
      child: ColoredBox(
        color: states.contains(WidgetState.pressed)
            ? c.backgroundActive
            : states.contains(WidgetState.hovered)
            ? c.backgroundHover
            : const Color(0x00000000),
        child: child,
      ),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    IconData this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.narrow = false,
  }) : glyph = null;

  /// With an icon that turns with the reading direction, as Carbon's own don't.
  const _Tool.turning(
    RawGlyph this.glyph, {
    required this.label,
    required this.onPressed,
  }) : icon = null,
       hint = null,
       narrow = false;

  final IconData? icon;
  final RawGlyph? glyph;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// Whether its slot is narrower than high, at the end of a row.
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final side = context.look.fieldHeight;
    return CarbonTooltip(
      message: hint ?? label,
      child: CarbonIconButton(
        icon: switch (glyph) {
          final glyph? => carbonGlyph(context, glyph),
          null => CarbonIcon(icon),
        },
        semanticLabel: label,
        style: CarbonStyle(
          fixedSize: WidgetStatePropertyAll(Size(narrow ? 32 : side, side)),
        ),
        onPressed: onPressed,
      ),
    );
  }
}

/// How many wait behind a sign, at its corner. Its words say it.
class _Counted extends StatelessWidget {
  const _Counted(this.count, {required this.child});

  final String count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          // Large text leaves it no room over the sign.
          top: largeText(context) ? 0 : -4,
          start: 12,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: MediaQuery.withNoTextScaling(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.supportError,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        count,
                        textAlign: TextAlign.center,
                        style: context.type.label01.copyWith(
                          color: c.textOnColor,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A value at a row's end that opens the others.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.names,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<String> names;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => CarbonMenu(
    semanticLabel: label,
    alignEnd: true,
    items: [
      for (final (i, name) in names.indexed)
        CarbonMenuItem(
          label: name,
          icon: i == value ? const CarbonIcon(CarbonIcons.checkmark) : null,
          onPressed: () => onChanged(i),
        ),
    ],
    builder: (context, toggle, open) => RawButton(
      onPressed: toggle,
      expanded: open,
      semanticLabel: label,
      semanticValue: names[value],
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: _Lit(
          states,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 0, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    names[value],
                    textAlign: TextAlign.end,
                    // As large as the name before it.
                    style: context.type.bodyCompact01.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                CarbonIcon(
                  CarbonIcons.chevronDown,
                  size: 16,
                  color: context.colors.iconPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A setting and its control, which says the name.
class _SettingRow extends StatelessWidget {
  const _SettingRow(this.name, this.control);

  final String name;
  final Widget control;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Text(name, style: context.type.bodyCompact01),
            ),
          ),
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1,
              child: control,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Names and what they are, as Carbon's structured list: a line between two.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final type = context.type, quiet = context.colors.textSecondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (name, value, onPressed)) in terms.indexed) ...[
          if (i > 0) const _Rule(),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      name,
                      style: type.bodyCompact01.copyWith(color: quiet),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: onPressed == null
                        ? Text(value, style: type.bodyCompact01)
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: CarbonLink(
                              Text(value),
                              onPressed: onPressed,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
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

/// What a line of words offers: a word of it, as Undo after what was done.
class _Word extends StatelessWidget {
  const _Word(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) => _Lit(
      states,
      child: Text(
        label,
        style: context.type.label01.copyWith(
          color: context.colors.linkPrimary,
          decoration: states.contains(WidgetState.hovered)
              ? TextDecoration.underline
              : null,
        ),
      ),
    ),
  );
}

/// What is open, for a list that doesn't know it itself.
class _OpenRow extends InheritedWidget {
  const _OpenRow(this.id, {required super.child});

  final String? id;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenRow>()?.id;

  @override
  bool updateShouldNotify(_OpenRow old) => id != old.id;
}

/// Says to the row in it that it is the open one.
class _IsOpen extends InheritedWidget {
  const _IsOpen({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IsOpen>() != null;

  @override
  bool updateShouldNotify(_IsOpen old) => false;
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.textPrimary : c.textSecondary;
          return _Lit(
            {if (states.contains(WidgetState.focused)) WidgetState.focused},
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  if (open)
                    Icon(CarbonIcons.chevronDown, size: 16, color: ink)
                  else
                    carbonGlyph(
                      context,
                      RawGlyph.chevronEnd,
                      size: 16,
                      color: ink,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A few days as columns, today's in the accent.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  static const double _height = 88;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.type, w = context.words;
    final most = minutes.fold(60, math.max);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, minutes) in minutes.indexed)
            Expanded(
              child: Semantics(
                container: true,
                label: names[i],
                value: w.duration(minutes),
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    SizedBox(
                      height: _height,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: 16,
                          height: math.max(1, _height * minutes / most),
                          child: ColoredBox(
                            color: minutes == 0
                                ? c.borderSubtle01
                                : i == today
                                ? c.interactive
                                : c.borderStrong01,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      names[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: type.label01.copyWith(
                        color: i == today ? c.textPrimary : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
