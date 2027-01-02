part of '../stint_liquid_glass_design.dart';

// Cupertino's icons don't turn for Arabic by themselves, and these two are the other way round there.
const _questionSign = IconData(
  0xf78f,
  fontFamily: CupertinoIcons.iconFont,
  fontPackage: CupertinoIcons.iconFontPackage,
  matchTextDirection: true,
);
const _inspectorSign = IconData(
  0xf7d7,
  fontFamily: CupertinoIcons.iconFont,
  fontPackage: CupertinoIcons.iconFontPackage,
  matchTextDirection: true,
);

/// The signs of what can be done, of the places and of files, as Apple draws them.
const _signs = {
  StudioSign.add: CupertinoIcons.plus,
  StudioSign.back: CupertinoIcons.back,
  StudioSign.close: CupertinoIcons.xmark,
  StudioSign.check: CupertinoIcons.checkmark,
  StudioSign.again: CupertinoIcons.arrow_uturn_left,
  StudioSign.more: CupertinoIcons.ellipsis,
  StudioSign.edit: CupertinoIcons.pencil,
  StudioSign.delete: CupertinoIcons.trash,
  StudioSign.move: CupertinoIcons.folder,
  StudioSign.complete: CupertinoIcons.checkmark_circle,
  StudioSign.selectSeveral: CupertinoIcons.checkmark_circle,
  StudioSign.picked: CupertinoIcons.checkmark_circle_fill,
  StudioSign.notPicked: CupertinoIcons.circle,
  StudioSign.filters: CupertinoIcons.line_horizontal_3_decrease,
  StudioSign.play: CupertinoIcons.play_fill,
  StudioSign.pause: CupertinoIcons.pause_fill,
  StudioSign.printer: CupertinoIcons.printer_fill,
  StudioSign.tour: _questionSign,
  StudioSign.chat: CupertinoIcons.chat_bubble,
  StudioSign.project: CupertinoIcons.folder_badge_plus,
  StudioSign.task: CupertinoIcons.checkmark_circle,
  StudioSign.entry: CupertinoIcons.clock,
  StudioSign.write: CupertinoIcons.square_pencil,
  StudioSign.talks: CupertinoIcons.chat_bubble,
  StudioSign.folder: CupertinoIcons.folder,
  StudioSign.text: CupertinoIcons.doc_text_fill,
  StudioSign.map: CupertinoIcons.map_fill,
  StudioSign.picture: CupertinoIcons.photo_fill,
  StudioSign.sheet: CupertinoIcons.table_fill,
  StudioSign.today: CupertinoIcons.sun_max,
  StudioSign.tasks: CupertinoIcons.checkmark_circle,
  StudioSign.projects: CupertinoIcons.folder,
  StudioSign.time: CupertinoIcons.clock,
  StudioSign.chats: CupertinoIcons.chat_bubble_2,
  StudioSign.settings: CupertinoIcons.gear,
  StudioSign.open: CupertinoIcons.circle,
  StudioSign.light: CupertinoIcons.sun_max,
  StudioSign.dark: CupertinoIcons.moon,
};

/// Each teammate's colour, one of Apple's: of the picture, and in a bar.
const _hues = {
  'maya': _Pair(Color(0xFF0088FF), Color(0xFF0091FF)),
  'sam': _Pair(Color(0xFFFF8D28), Color(0xFFFF9230)),
  'noor': _Pair(Color(0xFFCB30E0), Color(0xFFDB34F2)),
  'inez': _Pair(Color(0xFF00C3D0), Color(0xFF00D2E0)),
  'leo': _Pair(Color(0xFFFF2D55), Color(0xFFFF375F)),
  'quill': _Pair(Color(0xFF6155F5), Color(0xFF6D7CFF)),
  'tally': _Pair(Color(0xFF34C759), Color(0xFF30D158)),
  'pin': _Pair(Color(0xFFAC7F5E), Color(0xFFB78A66)),
};

const _agentSigns = {'quill': CupertinoIcons.pencil_outline, 'tally': CupertinoIcons.chart_bar_alt_fill, 'pin': CupertinoIcons.pin_fill};

/// The studio's own projects: a sign and a colour each, as Reminders' lists have.
const _projects = [
  (CupertinoIcons.macwindow, _Pair(Color(0xFF0088FF), Color(0xFF0091FF))),
  (CupertinoIcons.book_fill, _Pair(Color(0xFF34C759), Color(0xFF30D158))),
  (CupertinoIcons.cube_box_fill, _Pair(Color(0xFFFF8D28), Color(0xFFFF9230))),
  (CupertinoIcons.location_solid, _Pair(Color(0xFF00C3D0), Color(0xFF00D2E0))),
  (CupertinoIcons.printer_fill, _Pair(Color(0xFF8E8E93), Color(0xFF8E8E93))),
];

/// The signs a new project can have, and the colours.
const _newSigns = [
  CupertinoIcons.compass_fill,
  CupertinoIcons.camera_fill,
  CupertinoIcons.paintbrush_fill,
  CupertinoIcons.speaker_2_fill,
  CupertinoIcons.briefcase_fill,
  CupertinoIcons.building_2_fill,
  CupertinoIcons.lightbulb_fill,
  CupertinoIcons.bookmark_fill,
];
const _newHues = [
  _Pair(Color(0xFFCB30E0), Color(0xFFDB34F2)),
  _Pair(Color(0xFFFF2D55), Color(0xFFFF375F)),
  _Pair(Color(0xFF6155F5), Color(0xFF6D7CFF)),
  _Pair(Color(0xFF00C8B3), Color(0xFF00DAC3)),
  _Pair(Color(0xFFAC7F5E), Color(0xFFB78A66)),
];

(IconData, _Pair) _projectSign(BuildContext context, String project) => switch (context.crew.signOf(project)) {
  (:final sign, :final hue)? => (_newSigns[sign], _newHues[(hue - 3) % _newHues.length]),
  null => _projects[math.max(0, everyProject.indexWhere((p) => p.id == project)) % _projects.length],
};

/// A teammate's picture: a person's initials on a disc, an agent as an app's icon, which nobody takes for a person.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), hue = _hues[who]?.at(context), sign = _agentSigns[who];
    if (sign == null) {
      return GlassAvatar(size: size, initials: initialsOf(context.words.avatarName(name)), color: hue, semanticLabel: name);
    }
    return Semantics(
      image: true,
      label: name,
      child: SizedBox.square(
        dimension: size,
        // A little smaller than a disc beside it, as it fills its corners.
        child: Padding(
          padding: EdgeInsets.all(size * .03),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              gradient: GlassLinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(hue, const Color(0xFFFFFFFF), .22)!, hue!],
              ),
              shape: GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.circular(size * .26)),
            ),
            child: Center(
              child: Icon(sign, size: size * .56, color: const Color(0xFFFFFFFF), applyTextScaling: false),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sign in white on a disc of its colour, as Reminders marks a list.
class _Disc extends StatelessWidget {
  const _Disc(this.sign, this.color, {required this.size});

  final IconData sign;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
    // In the search's rows there is room for a smaller one.
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: Center(
          child: Icon(sign, size: size * .54, color: const Color(0xFFFFFFFF), applyTextScaling: false),
        ),
      ),
    ),
  );
}

/// What stands on a bar's glass, together with the keys beside it.
abstract interface class _OnBar {
  GlassBarItem item(BuildContext context);
}

/// A sign for its words: on the bar a key of its glass, on a page plain, in the accent.
class _SignKey extends StatelessWidget implements _OnBar {
  const _SignKey(this.sign, {required this.label, required this.onPressed, this.badge, this.small = false});

  final Object sign;
  final String label;
  final VoidCallback? onPressed;
  final (int, String)? badge;
  final bool small;

  IconData get _icon => sign is IconData ? sign as IconData : _signs[sign]!;

  /// It as one of the keys on a bar's glass.
  @override
  GlassBarItem item(BuildContext context) => sign == StudioSign.filters
      // While one is on it lies on the accent, as Mail's.
      ? GlassBarItem(
          icon: Icon(_icon),
          selected: (badge?.$1 ?? 0) > 0,
          semanticLabel: (badge?.$1 ?? 0) > 0 ? badge!.$2 : label,
          onPressed: onPressed,
        )
      : GlassBarItem(
    icon: switch (badge) {
      (final count, final said) when count > 0 => GlassBadge(count: count, semanticLabel: said, child: Icon(_icon)),
      _ => Icon(_icon),
    },
    semanticLabel: label,
    onPressed: onPressed,
  );

  @override
  Widget build(BuildContext context) {
    if (_InBar.of(context)) return GlassButtonGroup(items: [item(context)]);
    final desk = GlassDevice.of(context) == GlassDevice.desktop, quiet = sign == StudioSign.more || sign == StudioSign.close || sign == StudioSign.talks;
    // Beside the search it is glass as the field and the field's cross are, and as high.
    if (sign == StudioSign.filters && !desk) {
      final (count, said) = badge ?? (0, label);
      final key = GlassButton.round(diameter: 48, onPressed: onPressed, semanticLabel: count > 0 ? said : label, icon: Icon(_icon, size: 20));
      return GlassBadge(count: count, semanticLabel: '', child: key);
    }
    final key = _PlainKey(
      _icon,
      label: switch (badge) {
        (final count, final said) when count > 0 => said,
        _ => label,
      },
      side: desk
          ? 28
          : sign == StudioSign.filters
          ? 48
          : small
          ? 36
          : 44,
      quiet: quiet,
      ground: sign == StudioSign.filters,
      onPressed: onPressed,
    );
    // At the end of a card's line the sign one sees ends on the card's edge: the room of its key reaches past that.
    if (small && _bearings.containsKey(sign)) {
      final size = desk ? 15.0 : 20.0, out = ((desk ? 28 : 36) - size) / 2 + size * _bearings[sign]!;
      return Transform.translate(offset: Offset(Directionality.of(context) == TextDirection.rtl ? -out : out, 0), child: key);
    }
    return switch (badge) {
      (final count, _) when count > 0 => GlassBadge(count: count, semanticLabel: '', child: key),
      _ => key,
    };
  }

  /// How much of its size a sign leaves free at its end.
  static const _bearings = {StudioSign.talks: .06, StudioSign.edit: .16};
}

/// A sign in the accent, or in grey, with no glass under it, for a key inside the page: paler while it is held.
class _PlainKey extends StatelessWidget {
  const _PlainKey(this.icon, {required this.label, required this.onPressed, this.side = 44, this.quiet = false, this.ground = false});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double side;
  final bool quiet;

  /// Whether it stands on what the search beside it stands on.
  final bool ground;

  @override
  Widget build(BuildContext context) {
    final key = GlassButton.plain(
      onPressed: onPressed,
      semanticLabel: label,
      color: _OnAccent.of(context)
          ? const Color(0xFFFFFFFF)
          : quiet
          ? _Ink.secondary.at(context)
          : null,
      icon: SizedBox.square(
        dimension: side,
        child: Center(child: Icon(icon, size: side <= 28 ? 15 : 20)),
      ),
    );
    return ground ? GlassSettings(glass: false, child: Glass(child: key)) : key;
  }
}

/// [child] at [share] of its strength, paler while it is held or off. Flutter's own fades keep a layer at full strength too, and one in every row
/// cuts the picture of a list into as many pieces as it has rows; this one has a layer only while it shows.
class _Paler extends ImplicitlyAnimatedWidget {
  const _Paler(this.share, {super.duration = Duration.zero, required this.child});

  final double share;
  final Widget child;

  @override
  AnimatedWidgetBaseState<_Paler> createState() => _PalerState();
}

class _PalerState extends AnimatedWidgetBaseState<_Paler> {
  Tween<double>? _share;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) =>
      _share = visitor(_share, widget.share, (value) => Tween<double>(begin: value as double)) as Tween<double>?;

  @override
  Widget build(BuildContext context) => _Pale(_share!.evaluate(animation), child: widget.child);
}

class _Pale extends SingleChildRenderObjectWidget {
  const _Pale(this.share, {required super.child});

  final double share;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPale(share);

  @override
  void updateRenderObject(BuildContext context, _RenderPale renderObject) => renderObject.share = share;
}

class _RenderPale extends RenderProxyBox {
  _RenderPale(this._share);

  double _share;

  set share(double value) {
    if (value == _share) return;
    final layered = alwaysNeedsCompositing;
    _share = value;
    if (layered != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _share < 1;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_share >= 1) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushOpacity(offset, (255 * _share).round(), super.paint, oldLayer: layer as OpacityLayer?);
    }
  }
}

/// A switch as wide as its words; on a line of its own in the middle of it, where every page has its own.
class _Switch extends StatelessWidget {
  const _Switch(this.control);

  final Widget control;

  @override
  Widget build(BuildContext context) => Align(widthFactor: 1, heightFactor: 1, child: control);
}

/// Round what stands on a chosen row, whose signs are white like its words while the row is in the accent.
class _OnAccent extends InheritedWidget {
  const _OnAccent({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnAccent>() != null && GlassSplitView.activeOf(context);

  @override
  bool updateShouldNotify(_OnAccent old) => false;
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style = context.kit.text(context).small;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: RawButton(
          onPressed: onPressed,
          semanticLabel: label,
          excludeSemantics: true,
          mouseCursor: SystemMouseCursors.click,
          builder: (context, states, _) => GlassFocusRing(
            shown: states.contains(WidgetState.focused),
            shape: const GlassShape.capsule(),
            child: _Paler(
              states.contains(WidgetState.pressed) ? .5 : 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Flexible(child: Text(label, style: style)),
                    AnimatedRotation(
                      turns: open ? .25 * (Directionality.of(context) == TextDirection.rtl ? -1 : 1) : 0,
                      duration: rawReduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 250),
                      child: Icon(CupertinoIcons.forward, size: 11, color: style.color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The views of a page: one control, as wide as a phone's page and as its words elsewhere, plain on the page, glass over it, and a pane of its bar.
class _Views extends StatelessWidget {
  const _Views(this.views, {required this.wide, this.floats = false, this.inBar = false});

  final StudioViews views;
  final bool wide, floats, inBar;

  @override
  Widget build(BuildContext context) {
    final views = this.views;
    if (inBar) return _control(context, counted: views.counts != null);
    return LayoutBuilder(
      builder: (context, box) {
        // How much is in each stands where all of them have room.
        final counts = views.counts;
        final style = const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
        final counted =
            counts != null &&
            [
              for (final (i, name) in views.names.indexed) widthOfAll(context, [TextSpan(text: '$name ${counts[i]}')], style),
            ].every((wide) => wide + 14 <= box.maxWidth / views.names.length);
        final control = _control(context, counted: counted);
        final line = wide ? SizedBox(width: double.infinity, child: control) : control;
        final over = floats ? Glass(child: Padding(padding: const EdgeInsets.all(2), child: line)) : line;
        return wide ? over : Center(heightFactor: 1, child: over);
      },
    );
  }

  Widget _control(BuildContext context, {required bool counted}) {
    final w = context.words, counts = views.counts;
    return GlassSegmentedControl<int>(
          value: views.open,
          semanticLabel: views.label,
          tabs: true,
          trackColor: floats ? const Color(0x00000000) : null,
          color: floats ? _Ink.fill.at(context) : null,
          onChanged: views.onChanged,
          children: {
            for (final (i, name) in views.names.indexed)
              i: switch (views.badges[i]) {
                (final count, final said) => Semantics(
                  label: [name, said].join(w.listSeparator),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      _Count(count),
                    ],
                  ),
                ),
                null when counted => Text.rich(
                  TextSpan(
                    text: name,
                    children: [
                      TextSpan(
                        text: ' ${counts![i]}',
                        style: TextStyle(color: _Ink.secondary.at(context), fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                  maxLines: 1,
                ),
                null => Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              },
          },
        );
  }
}

/// The tasks on a board or in a list, in the middle of a Mac's bar.
class _BoardOrList extends StatelessWidget {
  const _BoardOrList();

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    context.crew;
    return KeyedSubtree(
      key: host.taskViews,
      child: GlassSegmentedControl<Arrangement>(
        semanticLabel: w.view,
        value: host.c.arrangement,
        onChanged: host.arrange,
        children: {for (final one in Arrangement.values) one: Text(w.arrangementName(one))},
      ),
    );
  }
}

/// How much is new, white on red.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Container(
      constraints: const BoxConstraints(minWidth: 18.33, minHeight: 18.33),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: ShapeDecoration(color: _Ink.red.at(context), shape: const StadiumBorder()),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          context.words.number(count),
          maxLines: 1,
          style: TextStyle(fontSize: GlassDevice.of(context) == GlassDevice.desktop ? 11 : 12, height: 1.2, fontWeight: FontWeight.w500, color: const Color(0xFFFFFFFF)),
        ),
      ),
    ),
  );
}
