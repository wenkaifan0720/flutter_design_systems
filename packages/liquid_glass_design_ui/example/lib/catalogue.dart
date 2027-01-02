import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'assistant.dart';
import 'bars.dart' show menuOnly;
import 'input.dart';
import 'keys.dart';
import 'larger.dart';
import 'photographs.dart';
import 'styles.dart';

/// Every part of the look on one page, in groups, each live with its main variants and states, over photographs or the plain page.
///
/// Switches at the top, and behind the bar's round button, turn the whole page dark, its glass clear, its words right to left or twice as
/// large, and its motion calm. The page opens straight at the address `#/parts`.
class Catalogue extends StatefulWidget {
  /// The page, starting light or dark and with regular or clear glass as asked. [onClose] puts a back button in its bar.
  const Catalogue({
    super.key,
    this.brightness,
    this.kind = GlassKind.regular,
    this.photos = true,
    this.bar = true,
    this.style,
    this.onClose,
  });

  /// Whether the app was opened at the page's own address, `#/parts`.
  static bool get addressed => Uri.base.fragment.startsWith('/parts');

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// Regular or clear glass at first.
  final GlassKind kind;

  /// Whether the groups that lie on a photograph start on it; on the plain page when false.
  final bool photos;

  /// Whether the page's bar floats over its top; without it a test reads each part with nothing over it.
  final bool bar;

  /// The style of its glass at first; Apple's when null. The page's settings change it.
  final GlassStyle? style;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  State<Catalogue> createState() => _CatalogueState();
}

class _CatalogueState extends State<Catalogue> {
  // The address may ask for the page's settings and a group: #/parts/controls?dark&clear&rtl&big&calm, or
  // ?light for a light page whatever the system's setting.
  static final _asked = Uri.parse(Uri.base.fragment);
  static bool _says(String what) =>
      Catalogue.addressed && _asked.queryParameters.containsKey(what);

  late bool _dark =
      !_says('light') &&
      (_says('dark') ||
          (widget.brightness ??
                  WidgetsBinding
                      .instance
                      .platformDispatcher
                      .platformBrightness) ==
              Brightness.dark);
  late bool _clear = _says('clear') || widget.kind == GlassKind.clear;
  bool _rtl = _says('rtl'), _big = _says('big'), _calm = _says('calm');
  // The address may ask for a style too: #/parts?glass=ice.
  late GlassStyle _style =
      (Catalogue.addressed ? askedGlassStyle() : null) ??
      widget.style ??
      GlassStyle.standard;

  void _change(_Switch which, bool on) => setState(() {
    switch (which) {
      case _Switch.dark:
        _dark = on;
      case _Switch.clear:
        _clear = on;
      case _Switch.rtl:
        _rtl = on;
      case _Switch.big:
        _big = on;
      case _Switch.calm:
        _calm = on;
    }
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final brightness = _dark ? Brightness.dark : Brightness.light;
    return MediaQuery(
      data: media.copyWith(
        platformBrightness: brightness,
        textScaler: _big ? const TextScaler.linear(2) : media.textScaler,
      ),
      child: RawMotionScope(
        mode: _calm ? RawMotionMode.reduced : RawMotionMode.full,
        child: Directionality(
          textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
          child: _Look(
            dark: _dark,
            clear: _clear,
            rtl: _rtl,
            big: _big,
            calm: _calm,
            photos: widget.photos,
            bar: widget.bar,
            strong: media.highContrast,
            desk: GlassDevice.of(context) == GlassDevice.desktop,
            change: _change,
            style: _style,
            pick: (style) => setState(() => _style = style),
            onClose: widget.onClose,
            child: GlassHost(
              brightness: brightness,
              style: _style,
              pageColor: _dark
                  ? const Color(0xFF000000)
                  : const Color(0xFFF2F2F7),
              textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
              // A navigator of its own, for the alerts and the little app on the page.
              child: Navigator(
                onGenerateRoute: (settings) => PageRouteBuilder<void>(
                  settings: settings,
                  pageBuilder: (context, _, _) => const _Parts(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Switch { dark, clear, rtl, big, calm }

// What the switches have set, for everything on the page.
class _Look extends InheritedWidget {
  const _Look({
    required this.dark,
    required this.clear,
    required this.rtl,
    required this.big,
    required this.calm,
    required this.photos,
    required this.bar,
    required this.strong,
    required this.desk,
    required this.change,
    required this.style,
    required this.pick,
    required this.onClose,
    required super.child,
  });

  final bool dark, clear, rtl, big, calm, photos, bar;

  // The style of all the page's glass, and what changes it.
  final GlassStyle style;
  final ValueChanged<GlassStyle> pick;

  // Increase Contrast: the second ink darker in the light and lighter in the dark, as Apple's is.
  final bool strong;

  // Whether the parts have a Mac's sizes, so that what the page itself makes goes with them.
  final bool desk;
  final void Function(_Switch which, bool on) change;
  final VoidCallback? onClose;

  static _Look of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Look>()!;

  Brightness get brightness => dark ? Brightness.dark : Brightness.light;
  GlassKind get kind => clear ? GlassKind.clear : GlassKind.regular;
  Color get ink => dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  Color get second => switch ((dark, strong)) {
    (false, false) => const Color(0x993C3C43),
    (true, false) => const Color(0x99EBEBF5),
    (false, true) => const Color(0xCC3C3C43),
    (true, true) => const Color(0xB3EBEBF5),
  };
  Color get page => dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
  Color get card => switch (dark) {
    true when desk => const Color(0xFF252525),
    true => const Color(0xFF1C1C1E),
    false => const Color(0xFFFFFFFF),
  };

  // How large a note under a title is.
  double get note => desk ? 11 : 15;

  // How round a list's cards are: where a list is cut off in a card, it ends as round as they are.
  double get corner => desk ? 12 : 26;

  // Words an app puts on clear glass over a photograph are light, as on Apple's, and the photograph is a little darker for them.
  bool lightOn(bool photo) => !dark && clear && photo;
  Brightness over(bool photo) => lightOn(photo) ? Brightness.dark : brightness;

  bool on(_Switch which) => switch (which) {
    _Switch.dark => dark,
    _Switch.clear => clear,
    _Switch.rtl => rtl,
    _Switch.big => big,
    _Switch.calm => calm,
  };

  @override
  bool updateShouldNotify(_Look old) =>
      dark != old.dark ||
      clear != old.clear ||
      rtl != old.rtl ||
      big != old.big ||
      calm != old.calm ||
      photos != old.photos ||
      bar != old.bar ||
      strong != old.strong ||
      desk != old.desk ||
      style != old.style ||
      onClose != old.onClose;
}

enum _Group {
  glass('Glass', true),
  controls('Controls', true),
  bars('Bars', true),
  navigation('Navigation', false),
  dialogs('Dialogs and menus', true),
  fields('Fields', false),
  pickers('Pickers', false),
  progress('Progress', false),
  lists('Lists and data', false),
  charts('Charts', false),
  display('Display', false),
  overlays('Overlays', true),
  assistant('Assistant', false),
  input('Finger, mouse and keys', true);

  const _Group(this.title, this.photo);

  final String title;

  // Whether it starts over photographs.
  final bool photo;
}

// One part's place on the page: its name, a line on what is shown, and the part.
class _Tile {
  const _Tile(
    this.title,
    this.note,
    this.build, {
    this.wide = false,
    this.stage = true,
    this.off,
  });

  final String title;
  final String note;
  final Widget Function(bool photo) build;

  // Across the whole width.
  final bool wide;

  // On the group's backdrop; or in a frame of its own.
  final bool stage;

  // A switch beside the name that turns the part off, for parts too large to show twice.
  final String? off;
}

class _Parts extends StatefulWidget {
  const _Parts();

  @override
  State<_Parts> createState() => _PartsState();
}

class _PartsState extends State<_Parts> with WidgetsBindingObserver {
  static const _blue = Color(0xFF0A7AFF),
      _green = Color(0xFF30C552),
      _orange = Color(0xFFFF9500);
  static const _places = [
    'Chefchaouen',
    'Hobart',
    'Kyoto',
    'Lisbon',
    'Lofoten',
    'Matera',
    'Oaxaca',
    'Reykjavík',
    'Tbilisi',
    'Valparaíso',
  ];
  static const _stays = [
    ('Kyoto', 'Japan', 4),
    ('Lisbon', 'Portugal', 3),
    ('Hobart', 'Australia', 5),
    ('Matera', 'Italy', 3),
    ('Bergen', 'Norway', 2),
  ];

  final _scroll = ScrollController(),
      _mini = ScrollController(),
      _away = ScrollController();
  final _awayTab = ValueNotifier(0);
  final _keys = {
    for (final g in _Group.values) g: GlobalKey(debugLabel: g.title),
  };
  late final _photo = {
    for (final g in _Group.values) g: g.photo && _Look.of(context).photos,
  };
  final _offs = <String>{};
  bool _settings = false;

  // The values a drag, a wheel or a tab changes are notifiers, which only the parts that show them listen to ([_with]): the page holds
  // every part, all laid out, and a setState here rebuilds every one of them, each frame of a drag.

  // Glass.
  bool _star = true;
  final _pane = ValueNotifier<Offset?>(null),
      _drop = ValueNotifier<Offset?>(null);

  // Controls.
  bool _on = true, _off = false, _fab = false;
  final _level = ValueNotifier(.4),
      _steps = ValueNotifier(3.0),
      _marked = ValueNotifier(15.0),
      _named = ValueNotifier(.5),
      _balance = ValueNotifier(.3),
      _inset = ValueNotifier(8.0);
  final _span = ValueNotifier(const RawRangeValues(2, 7));
  final _turn = ValueNotifier(0.0);
  final _segment = ValueNotifier(1),
      _format = ValueNotifier({0, 2}),
      _meals = ValueNotifier({'Breakfast'}),
      _tab = ValueNotifier(0),
      _strip = ValueNotifier(1),
      _rail = ValueNotifier(0);
  final _chosen = <String>{'Water'};

  // Bars.
  bool _liked = false;
  int _day = 128;
  String _commanded = '';
  int _places2 = 6;
  bool _binAsks =
      false; // the bin of the bars' screen asks before it removes a place

  // Dialogs and menus.
  bool _confirm = false;
  final _select = FocusNode(debugLabel: 'Words to select');

  // Fields.
  final _name = TextEditingController(text: 'Mira Okafor');
  double _guests = 2, _nights = 3, _people = 2;
  String _titled = 'Coast trip';
  double? _price = 84.5;
  List<String> _tokens = const ['Lisbon', 'Mira'];
  String? _town = 'Lisbon';
  final _oldPassword = TextEditingController(text: 'lighthouse');
  List<String> _written = const ['Leaving the harbour now.'];
  bool _attached = false, _wrongPassword = false;

  // Lists.
  final _files = RawTreeController<String>(
    roots: const ['Walks', 'Photos', 'Notes.txt'],
    childrenOf: (name) => _folders[name] ?? const [],
    expanded: const ['Walks'],
  );
  bool _right = false;
  String? _wrong;
  int _round = 0;

  // Pickers.
  final _when = ValueNotifier(DateTime(2027, 3, 14, 15, 30));
  int _arrive = 2;
  final _colour = ValueNotifier(const Color(0xFF0A7AFF));
  GlassColorPickerMode _colourMode = GlassColorPickerMode.grid;
  bool _dropper = false;

  // Progress.
  double _done = .35;
  bool _loading = true;

  // Controls: page dots.
  final _page = ValueNotifier(1), _pages = ValueNotifier(4);

  // Lists and data.
  static const _letters = [
    ('Mira', 'The ferry leaves at nine'),
    ('Tomás', 'Photos from the ridge'),
    ('Ines', 'Dinner on Friday?'),
  ];
  var _mail = [..._letters];
  int _fetched = 0;

  static const _packed = [
    'Boots',
    'Tent',
    'Stove',
    'Gas',
    'Map',
    'Lamp',
    'Rope',
    'Cup',
    'Socks',
    'Soap',
    'Towel',
    'Matches',
    'Knife',
    'Whistle',
    'Tape',
  ];
  bool _packing = false;
  Set<String> _inBag = const {};

  String _stay = 'Kyoto';
  bool _remind = true, _up = true;
  int _sortBy = 0;
  String? _picked;

  // Overlays.
  bool _popover = false, _placed = false, _sheet = false, _unfold = false;
  // The sheet's height, whether the page answers under it, and whether only its button closes it.
  double _sheetHeight = .5;
  bool _pageAnswers = false, _sheetStays = false;
  String _order = 'Name'; // what Sort by is set to
  var _tools = ['Edit', 'Share', 'Like', 'Delete']; // in the bar, in order
  final _shown = {'Names'}; // what is checked under Show in the menu
  int _toasts = 0;

  // Controls: checkboxes, radio buttons, stars.
  bool _maps = true, _water = false;
  String _pace = 'Steady';
  double _stars = 4;

  // Display.
  int _now = 1;
  bool _sent = false;
  bool _update = true, _updated = false;
  static const _allTags = ['Hiking', 'Lakes', 'Family', 'Autumn'];
  var _tags = [..._allTags];
  int _opened = 0, _checkout = 2, _walk = 0;
  String _replied = '';
  bool _dragging = false;
  var _uploads = [
    ('ridge-map.pdf', '1.2 of 2.4 MB', .5),
    ('summit.jpg', '3.1 MB', 1.0),
  ];
  double _stored = 59;

  // Navigation.
  int _shelfNo = 0, _stayNo = 0, _pageNo = 4;
  bool _inspecting = false, _sharedShow = true, _collectionsShow = true;
  GlassSplitColumns _columns = GlassSplitColumns.all,
      _pictureColumns = GlassSplitColumns.all;
  int _walkNo = 0;
  GlassSplitColumns _tabColumns = GlassSplitColumns.detailOnly;
  int _tabPlace = 0;
  static const _path = ['Photos', '2026', 'Portugal', 'Coast', 'Nazaré'];
  List<String> _crumbs = _path;

  // Pickers and charts that came later.
  RawDateRange? _trip = RawDateRange(
    DateTime(2026, 7, 9),
    DateTime(2026, 7, 14),
  );
  Set<DateTime> _shifts = {
    for (final day in [7, 8, 11, 17]) DateTime(2026, 7, day),
  };

  // Overlays: the tour.
  int? _step;
  final _tourRating = GlobalKey(debugLabel: 'Tour: rating'),
      _tourLink = GlobalKey(debugLabel: 'Tour: link'),
      _tourStart = GlobalKey(debugLabel: 'Tour: start');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Straight to the group the address names.
    final group = _addressed(Uri.parse(Uri.base.fragment));
    if (group != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _jump(group, at: true),
      );
    }
  }

  // The group an address names, as #/parts/display does.
  static _Group? _addressed(Uri address) {
    final segments = address.pathSegments;
    return segments.length > 1 && segments.first == 'parts'
        ? _Group.values.where((g) => g.name == segments[1]).firstOrNull
        : null;
  }

  // An address opened in a tab that shows the page already changes only what follows #, and the page isn't loaded again: the group it
  // names is reached from here.
  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final group = _addressed(routeInformation.uri);
    if (group == null || !mounted) return false;
    _jump(group, at: true);
    return true;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    _mini.dispose();
    _away.dispose();
    _awayTab.dispose();
    _select.dispose();
    _name.dispose();
    _oldPassword.dispose();
    _files.dispose();
    for (final value in [
      _pane,
      _drop,
      _inset,
      _level,
      _steps,
      _marked,
      _named,
      _balance,
      _span,
      _segment,
      _format,
      _meals,
      _tab,
      _strip,
      _rail,
      _when,
      _colour,
      _page,
      _pages,
    ]) {
      value.dispose();
    }
    super.dispose();
  }

  // [build] with [value], again whenever it changes, and nothing round it.
  Widget _with<T>(ValueListenable<T> value, Widget Function(T value) build) =>
      ValueListenableBuilder<T>(
        valueListenable: value,
        builder: (context, value, _) => build(value),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final name in const ['meadow', 'cliffs', 'night']) {
      precacheImage(AssetImage('assets/$name.jpg'), context);
    }
  }

  // Brings a group's heading to just under the bar.
  void _jump(_Group group, {bool at = false}) {
    final box = _keys[group]!.currentContext?.findRenderObject();
    if (box == null || !_scroll.hasClients) return;
    final top = MediaQuery.paddingOf(context).top + 64;
    final position = _scroll.position;
    final to =
        (RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset - top)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (at || _Look.of(context).calm) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context);
    final inset = MediaQuery.paddingOf(context);
    return GlassSheet(
      open: _sheet,
      onOpenChanged: (open) => setState(() => _sheet = open),
      brightness: look.brightness,
      heights: const [280, .5, 1],
      height: _sheetHeight,
      onHeightChanged: (height) => setState(() => _sheetHeight = height),
      undimmedUpTo: _pageAnswers ? .5 : null,
      dismissible: !_sheetStays,
      semanticLabel: 'A sheet',
      content: _sheetContent,
      // The page has the keyboard from the start, before the little app on it can ask for it.
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        includeSemantics: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: look.page,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final width = math.min(box.maxWidth, 1240.0),
                        side = (box.maxWidth - width) / 2 + 16;
                    final columns = ((width - 32) / 380).floor().clamp(1, 3);
                    return ListView(
                      controller: _scroll,
                      // Every group is laid out, so that the index reaches it.
                      scrollCacheExtent: const ScrollCacheExtent.pixels(1e6),
                      padding: EdgeInsets.fromLTRB(
                        side,
                        inset.top + 128,
                        side,
                        inset.bottom + 96,
                      ),
                      children: [
                        Text(
                          'Every part of the look, live. The switches change the whole page; the round button in the bar has them too.${look.rtl ? '\u200E' : ''}',
                          style: TextStyle(color: look.second),
                        ),
                        const SizedBox(height: 18),
                        _switches(look),
                        const SizedBox(height: 22),
                        _index(look),
                        for (final group in _Group.values) ...[
                          _heading(look, group),
                          ..._rows(look, group, columns),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
            // On a wide screen the bar keeps to the column the parts are in.
            if (look.bar)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: _bar(look),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bar(_Look look) => GlassNavigationBar(
    title: const Text('All parts'),
    large: true,
    controller: _scroll,
    scrollEdgeColor: look.page,
    brightness: look.brightness,
    leading: [
      if (look.onClose != null)
        GlassButtonGroup(
          kind: look.kind,
          brightness: look.brightness,
          items: [GlassBarItem.back(onPressed: look.onClose!)],
        ),
    ],
    trailing: [
      GlassMenu(
        kind: look.kind,
        brightness: look.brightness,
        semanticLabel: 'Jump to',
        items: [
          for (final group in _Group.values)
            GlassMenuItem(label: group.title, onPressed: () => _jump(group)),
        ],
        child: SizedBox.square(
          dimension: look.desk ? 36 : 44,
          child: Center(child: _Icon(_Glyph.list, color: look.ink)),
        ),
      ),
      GlassPopover(
        open: _settings,
        onOpenChanged: (open) => setState(() => _settings = open),
        brightness: look.brightness,
        semanticLabel: 'Page settings',
        content: (context) => _switches(_Look.of(context), column: true),
        child: GlassButton.round(
          onPressed: () => setState(() => _settings = !_settings),
          diameter: look.desk ? 36 : 44,
          kind: look.kind,
          brightness: look.brightness,
          semanticLabel: 'Page settings',
          icon: const _Icon(_Glyph.dial),
        ),
      ),
    ],
  );

  // The page's five switches: in a row that wraps at the top of the page, in a column in the popover.
  Widget _switches(_Look look, {bool column = false}) {
    Widget one(String label, _Switch which) => MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // English words keep their own order on a right-to-left page: "Text 200 %", not "% Text 200".
          if (column)
            Expanded(child: Text(_ltr(look, label)))
          else
            Flexible(child: Text(_ltr(look, label))),
          const SizedBox(width: 12),
          GlassSwitch(
            value: look.on(which),
            onChanged: (on) => look.change(which, on),
            brightness: look.brightness,
            semanticLabel: label,
          ),
        ],
      ),
    );
    final all = [
      one('Dark', _Switch.dark),
      one('Clear glass', _Switch.clear),
      one('Right to left', _Switch.rtl),
      one('Text 200 %', _Switch.big),
      one('Reduce Motion', _Switch.calm),
      MergeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (column)
              const Expanded(child: Text('Glass style'))
            else
              const Flexible(child: Text('Glass style')),
            const SizedBox(width: 12),
            GlassMenuPicker<GlassStyle>(
              value: look.style,
              options: glassStyles.values.toList(),
              labelOf: glassStyleName,
              onChanged: look.pick,
              brightness: look.brightness,
              semanticLabel: 'Glass style',
            ),
          ],
        ),
      ),
    ];
    if (!column) {
      return Wrap(
        spacing: 30,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: all,
      );
    }
    return DefaultTextStyle.merge(
      style: TextStyle(color: look.ink),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: all,
          ),
        ),
      ),
    );
  }

  Widget _index(_Look look) => Wrap(
    spacing: 22,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text('Jump to', style: TextStyle(color: look.second)),
      for (final group in _Group.values)
        GlassLink(
          onPressed: () => _jump(group),
          brightness: look.brightness,
          child: Text(group.title),
        ),
    ],
  );

  Widget _heading(_Look look, _Group group) => Padding(
    key: _keys[group],
    padding: const EdgeInsets.only(top: 48, bottom: 16),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Semantics(
          header: true,
          child: Text(
            group.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
        ),
        GlassSegmentedControl<bool>(
          value: _photo[group]!,
          onChanged: (photo) => setState(() => _photo[group] = photo),
          brightness: look.brightness,
          semanticLabel: 'What lies under ${group.title.toLowerCase()}',
          tabs: true,
          children: const {true: Text('Photograph'), false: Text('Page')},
        ),
      ],
    ),
  );

  // The tiles of a group, in rows of as many as fit; a wide one has a row of its own.
  List<Widget> _rows(_Look look, _Group group, int columns) {
    final tiles = _tiles(look, group), rows = <List<(_Tile, int)>>[];
    var row = <(_Tile, int)>[];
    for (final (i, tile) in tiles.indexed) {
      if (tile.wide || row.length == columns) {
        if (row.isNotEmpty) rows.add(row);
        row = [];
      }
      row.add((tile, i));
      if (tile.wide) {
        rows.add(row);
        row = [];
      }
    }
    if (row.isNotEmpty) rows.add(row);
    return [
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 26),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              for (final (tile, i) in row)
                Expanded(child: _tile(look, group, tile, i)),
              if (!row.first.$1.wide)
                for (var k = row.length; k < columns; k++)
                  const Expanded(child: SizedBox()),
            ],
          ),
        ),
    ];
  }

  Widget _tile(_Look look, _Group group, _Tile tile, int i) {
    final photo = tile.stage && _photo[group]!;
    final off = tile.off;
    // Tab goes through a part's own controls before it moves on: tiles side by side would otherwise share one reading order.
    return FocusTraversalGroup(
      child: Column(
        // For a test to find each part by its name.
        key: ValueKey(('part', tile.title)),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      tile.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    // The notes are English: on a right-to-left page a mark keeps their full stop at their end.
                    Text(
                      look.rtl ? '\u200E${tile.note}\u200E' : tile.note,
                      style: TextStyle(fontSize: look.note, color: look.second),
                    ),
                  ],
                ),
              ),
              if (off != null) ...[
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    // The switch says it: "Badge off".
                    ExcludeSemantics(
                      child: Text(
                        'Off',
                        style: TextStyle(
                          fontSize: look.note,
                          color: look.second,
                        ),
                      ),
                    ),
                    GlassSwitch(
                      value: _offs.contains(off),
                      onChanged: (on) => setState(
                        () => on ? _offs.add(off) : _offs.remove(off),
                      ),
                      brightness: look.brightness,
                      semanticLabel: '${tile.title} off',
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          tile.stage
              ? _stage(look, photo, i, tile.build(photo))
              : tile.build(false),
        ],
      ),
    );
  }

  // Where a part lies: a photograph under it, or the page itself.
  Widget _stage(_Look look, bool photo, int i, Widget child) {
    final body = Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.all(22),
      alignment: Alignment.center,
      child: child,
    );
    if (!photo) return body;
    final name = look.dark ? 'night' : (i.isEven ? 'meadow' : 'cliffs');
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/$name.jpg',
              fit: BoxFit.cover,
              alignment: Alignment(-1 + (i % 5) / 2, -.6 + (i % 3) * .6),
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
          if (look.lightOn(true))
            const Positioned.fill(child: ColoredBox(color: Color(0x59000000))),
          body,
        ],
      ),
    );
  }

  // A plain surface, as a grouped list's card: for parts without glass, which would be lost on a photograph, and for words beside a control.
  Widget _card(
    _Look look,
    Widget child, {
    EdgeInsets padding = const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 8,
    ),
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: look.card,
      borderRadius: BorderRadius.circular(look.corner),
    ),
    child: Padding(padding: padding, child: child),
  );

  // Words on a glass button: the button's own ink, but light on clear glass over a photograph.
  TextStyle? _words(_Look look, bool photo) =>
      look.lightOn(photo) ? const TextStyle(color: Color(0xFFFFFFFF)) : null;
  Color _glassInk(_Look look, bool photo) => look.dark || look.lightOn(photo)
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF000000);

  List<_Tile> _tiles(_Look look, _Group group) {
    final b = look.brightness, k = look.kind;
    switch (group) {
      case _Group.glass:
        return [
          _Tile(
            'Panes that flow together',
            'Drag the drop to the pane, and away again.',
            (photo) => _flow(look, photo),
          ),
          _Tile(
            'Shapes and tints',
            'A capsule, a circle and a rounded rectangle, plain and tinted; press them.',
            (photo) => Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Glass(
                  kind: k,
                  brightness: b,
                  touch: const GlassTouch(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Text(
                      'Capsule',
                      style: TextStyle(color: _glassInk(look, photo)),
                    ),
                  ),
                ),
                Glass(
                  kind: k,
                  brightness: b,
                  touch: const GlassTouch(),
                  child: SizedBox.square(
                    dimension: 52,
                    child: _Icon(_Glyph.drop, color: _glassInk(look, photo)),
                  ),
                ),
                Glass(
                  kind: k,
                  brightness: b,
                  touch: const GlassTouch(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 22,
                    ),
                    child: Text(
                      'Rounded',
                      style: TextStyle(color: _glassInk(look, photo)),
                    ),
                  ),
                ),
                for (final (tint, name) in const [
                  (_blue, 'Blue'),
                  (_green, 'Green'),
                  (_orange, 'Orange'),
                ])
                  Glass(
                    kind: k,
                    brightness: b,
                    tint: tint,
                    touch: const GlassTouch(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _Tile(
            'Text of glass',
            'Figures of one width keep the clock still as the time changes.',
            (photo) => FittedBox(
              fit: BoxFit.scaleDown,
              child: GlassText(
                '9:41',
                kind: k,
                brightness: b,
                style: const TextStyle(
                  fontSize: 88,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          _Tile(
            'Drawing of glass',
            'Tap the star to turn it into a heart and back.',
            (photo) => GlassButton.plain(
              semanticLabel: _star ? 'Show a heart' : 'Show a star',
              onPressed: () => setState(() => _star = !_star),
              child: GlassSilhouette(
                value: _star,
                kind: k,
                brightness: b,
                stroke: 1.9 / 24,
                child: _Icon(_star ? _Glyph.star : _Glyph.heart, size: 96),
              ),
            ),
          ),
        ];
      case _Group.controls:
        return [
          _Tile(
            'Button',
            'Small, medium and large; with an icon; tinted; the last two can’t be used.',
            (photo) => Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GlassButton(
                  onPressed: () {},
                  size: GlassButtonSize.small,
                  kind: k,
                  brightness: b,
                  child: Text('Small', style: _words(look, photo)),
                ),
                GlassButton(
                  onPressed: () {},
                  kind: k,
                  brightness: b,
                  child: Text('Medium', style: _words(look, photo)),
                ),
                GlassButton(
                  onPressed: () {},
                  size: GlassButtonSize.large,
                  kind: k,
                  brightness: b,
                  child: Text('Large', style: _words(look, photo)),
                ),
                GlassButton(
                  onPressed: () {},
                  kind: k,
                  brightness: b,
                  icon: _Icon(
                    _Glyph.star,
                    color: look.lightOn(photo) ? const Color(0xFFFFFFFF) : null,
                  ),
                  child: Text('Save', style: _words(look, photo)),
                ),
                GlassButton(
                  onPressed: () {},
                  kind: k,
                  brightness: b,
                  tint: _blue,
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                GlassButton(
                  onPressed: null,
                  kind: k,
                  brightness: b,
                  child: const Text('Off'),
                ),
                GlassButton(
                  onPressed: null,
                  kind: k,
                  brightness: b,
                  tint: _blue,
                  child: const Text(
                    'Off',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            'Round button',
            'Plain, tinted, and one that can’t be used.',
            (photo) => Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                GlassButton.round(
                  onPressed: () {},
                  diameter: 48,
                  kind: k,
                  brightness: b,
                  semanticLabel: 'Add',
                  icon: _Icon(
                    _Glyph.plus,
                    color: look.lightOn(photo) ? const Color(0xFFFFFFFF) : null,
                  ),
                ),
                GlassButton.round(
                  onPressed: () {},
                  diameter: 48,
                  kind: k,
                  brightness: b,
                  tint: _blue,
                  semanticLabel: 'Like',
                  icon: const _Icon(_Glyph.heart),
                ),
                GlassButton.round(
                  onPressed: null,
                  diameter: 48,
                  kind: k,
                  brightness: b,
                  semanticLabel: 'Share',
                  icon: const _Icon(_Glyph.share),
                ),
              ],
            ),
          ),
          _Tile(
            'Button that repeats',
            'Hold one: the days go by, slowly at first.',
            (photo) => _card(
              look,
              Column(
                spacing: 14,
                children: [
                  Text(
                    'Day $_day',
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final by in const [-1, 1])
                        GlassButton(
                          onPressed: _day + by < 1 || _day + by > 365
                              ? null
                              : () => setState(() => _day += by),
                          repeats: true,
                          brightness: b,
                          child: Text(by < 0 ? 'Earlier' : 'Later'),
                        ),
                    ],
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Split button',
            'An action and, past a hairline on the same glass, an arrow that opens a menu of the others.',
            (photo) => Column(
              spacing: 14,
              children: [
                GlassSplitButton(
                  label: const Text('Reply'),
                  onPressed: _offs.contains('split')
                      ? null
                      : () => setState(() => _replied = 'Replied'),
                  items: [
                    GlassMenuItem(
                      label: 'Reply All',
                      onPressed: () =>
                          setState(() => _replied = 'Replied to all'),
                    ),
                    GlassMenuItem(
                      label: 'Forward',
                      onPressed: () => setState(() => _replied = 'Forwarded'),
                    ),
                  ],
                  kind: k,
                  brightness: b,
                ),
                Text(
                  _replied.isEmpty ? ' ' : _replied,
                  style: _words(look, photo),
                ),
              ],
            ),
            off: 'split',
          ),
          _Tile(
            'Switch',
            'On, off, and both that can’t be used.',
            (photo) => _card(
              look,
              Wrap(
                spacing: 20,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  GlassSwitch(
                    value: _on,
                    onChanged: (on) => setState(() => _on = on),
                    brightness: b,
                    semanticLabel: 'Wi-Fi',
                  ),
                  GlassSwitch(
                    value: _off,
                    onChanged: (on) => setState(() => _off = on),
                    brightness: b,
                    semanticLabel: 'Bluetooth',
                  ),
                  GlassSwitch(
                    value: true,
                    onChanged: null,
                    brightness: b,
                    semanticLabel: 'Location',
                  ),
                  GlassSwitch(
                    value: false,
                    onChanged: null,
                    brightness: b,
                    semanticLabel: 'Hotspot',
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Slider',
            'Free, in five steps, on marks, stopping at marks with names, from the middle, and without a knob; the last can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 18,
                children: [
                  _with(
                    _level,
                    (level) => GlassSlider(
                      value: level,
                      onChanged: (v) => _level.value = v,
                      brightness: b,
                      semanticLabel: 'Volume',
                    ),
                  ),
                  _with(
                    _steps,
                    (steps) => GlassSlider(
                      value: steps,
                      min: 0,
                      max: 5,
                      step: 1,
                      onChanged: (v) => _steps.value = v,
                      brightness: b,
                      semanticLabel: 'Stars',
                    ),
                  ),
                  _with(
                    _marked,
                    (marked) => GlassSlider(
                      value: marked,
                      max: 60,
                      ticks: const [
                        GlassSliderTick(0),
                        GlassSliderTick(5),
                        GlassSliderTick(15),
                        GlassSliderTick(30),
                        GlassSliderTick(60),
                      ],
                      onChanged: (v) => _marked.value = v,
                      brightness: b,
                      semanticLabel: 'Remind me before',
                      semanticFormatterCallback: (v) => '${v.round()} minutes',
                    ),
                  ),
                  _with(
                    _named,
                    (named) => GlassSlider(
                      value: named,
                      ticks: const [
                        GlassSliderTick(0, label: 'Slow'),
                        GlassSliderTick(.5, label: 'Normal'),
                        GlassSliderTick(1, label: 'Fast'),
                      ],
                      onChanged: (v) => _named.value = v,
                      brightness: b,
                      semanticLabel: 'Speed',
                    ),
                  ),
                  _with(
                    _balance,
                    (balance) => GlassSlider(
                      value: balance,
                      min: -1,
                      neutralValue: 0,
                      onChanged: (v) => _balance.value = v,
                      brightness: b,
                      semanticLabel: 'Balance',
                    ),
                  ),
                  _with(
                    _level,
                    (level) => GlassSlider(
                      value: level,
                      showThumb: false,
                      onChanged: (v) => _level.value = v,
                      brightness: b,
                      semanticLabel: 'Volume without a knob',
                    ),
                  ),
                  GlassSlider(
                    value: .6,
                    onChanged: null,
                    brightness: b,
                    semanticLabel: 'Brightness',
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Range slider',
            'Two knobs with the span between them; the second can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 18,
                children: [
                  _with(
                    _span,
                    (span) => GlassRangeSlider(
                      values: span,
                      min: 1,
                      max: 12,
                      step: 1,
                      minGap: 1,
                      brightness: b,
                      startLabel: 'Shortest',
                      endLabel: 'Longest',
                      semanticFormatterCallback: (v) => '${v.round()} km',
                      spanLabel: (v) =>
                          '${v.start.round()} to ${v.end.round()} km',
                      onChanged: (v) => _span.value = v,
                    ),
                  ),
                  GlassRangeSlider(
                    values: const RawRangeValues(.2, .7),
                    onChanged: null,
                    brightness: b,
                    startLabel: 'From',
                    endLabel: 'To',
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Ruler',
            'A turn set on a scale that slides under its lit mark, as Photos’ straighten scale; the app shows the value. Below, one that can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 12,
                children: [
                  _with(
                    _turn,
                    (turn) => Column(
                      spacing: 6,
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            '${turn.floor()}°',
                            style: const TextStyle(
                              fontSize: 15,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        GlassRulerPicker(
                          value: turn,
                          min: -45,
                          max: 45,
                          step: 1,
                          origin: 0,
                          brightness: b,
                          semanticLabel: 'Straighten',
                          semanticFormatterCallback: (v) => '${v.floor()}°',
                          onChanged: (v) => _turn.value = v,
                        ),
                      ],
                    ),
                  ),
                  GlassRulerPicker(
                    value: 9,
                    min: -45,
                    max: 45,
                    origin: 0,
                    brightness: b,
                    semanticLabel: 'Straighten',
                    onChanged: null,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Segmented control',
            'One of a few; below, one that can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 18,
                children: [
                  _with(
                    _segment,
                    (segment) => GlassSegmentedControl<int>(
                      value: segment,
                      onChanged: (i) => _segment.value = i,
                      brightness: b,
                      semanticLabel: 'Period',
                      children: const {
                        0: Text('Day'),
                        1: Text('Week'),
                        2: Text('Month'),
                      },
                    ),
                  ),
                  GlassSegmentedControl<int>(
                    value: 0,
                    onChanged: null,
                    brightness: b,
                    semanticLabel: 'Map',
                    children: const {
                      0: Text('Map'),
                      1: Text('Transit'),
                      2: Text('Satellite'),
                    },
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Segmented control in a bar',
            'A pane of the bar’s glass there.',
            (photo) => _with(
              _segment,
              (segment) => GlassToolbar(
                children: [
                  GlassSegmentedControl<int>(
                    value: segment,
                    onChanged: (i) => _segment.value = i,
                    brightness: b,
                    semanticLabel: 'Period in a bar',
                    children: const {
                      0: Text('Day'),
                      1: Text('Week'),
                      2: Text('Month'),
                    },
                  ),
                ],
              ),
            ),
          ),
          _Tile(
            'Toggle group',
            'Any number on at once: a text’s look, and meals that come with a stay.',
            (photo) => _card(
              look,
              Column(
                spacing: 18,
                children: [
                  _with(
                    _format,
                    (format) => GlassToggleGroup<int>(
                      values: format,
                      onChanged: (values) => _format.value = values,
                      brightness: b,
                      semanticLabel: 'Format',
                      semanticLabels: const {
                        0: 'Bold',
                        1: 'Italic',
                        2: 'Underline',
                        3: 'Strikethrough',
                      },
                      children: const {
                        0: Text(
                          'B',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        1: Text(
                          'I',
                          style: TextStyle(fontStyle: FontStyle.italic),
                        ),
                        2: Text(
                          'U',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        3: Text(
                          'S',
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      },
                    ),
                  ),
                  _with(
                    _meals,
                    (meals) => GlassToggleGroup<String>(
                      values: meals,
                      onChanged: (values) => _meals.value = values,
                      brightness: b,
                      semanticLabel: 'Meals',
                      children: const {
                        'Breakfast': Text('Breakfast'),
                        'Lunch': Text('Lunch'),
                        'Dinner': Text('Dinner'),
                      },
                    ),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Chips',
            'Filters that are on or off; one tinted; the last can’t be used.',
            (photo) => GlassChips(
              alignment: WrapAlignment.center,
              children: [
                for (final kind in const ['Flowers', 'Water', 'Night', 'Peaks'])
                  GlassChip(
                    label: Text(kind),
                    selected: _chosen.contains(kind),
                    brightness: b,
                    onSelected: (on) => setState(
                      () => on ? _chosen.add(kind) : _chosen.remove(kind),
                    ),
                  ),
                GlassChip(
                  label: const Text('Moss'),
                  selected: _chosen.contains('Moss'),
                  tint: _green,
                  brightness: b,
                  onSelected: (on) => setState(
                    () => on ? _chosen.add('Moss') : _chosen.remove('Moss'),
                  ),
                ),
                GlassChip(
                  label: const Text('Snow'),
                  selected: false,
                  brightness: b,
                  onSelected: null,
                ),
              ],
            ),
          ),
          _Tile(
            'Floating button',
            'Parts into its actions towards the start, and takes them back.',
            (photo) => SizedBox(
              height: 72,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GlassFab(
                  open: _fab,
                  onOpenChanged: (open) => setState(() => _fab = open),
                  direction: look.rtl
                      ? AxisDirection.right
                      : AxisDirection.left,
                  kind: k,
                  brightness: b,
                  tint: _blue,
                  semanticLabel: 'New',
                  icon: const _Icon(_Glyph.plus, color: Color(0xFFFFFFFF)),
                  openIcon: const _Icon(_Glyph.close, color: Color(0xFFFFFFFF)),
                  actions: [
                    for (final (glyph, label) in const [
                      (_Glyph.photo, 'Photo'),
                      (_Glyph.pen, 'Note'),
                    ])
                      GlassFabAction(
                        label: label,
                        icon: _Icon(glyph, color: _glassInk(look, photo)),
                        onPressed: () => setState(() => _fab = false),
                      ),
                  ],
                ),
              ),
            ),
          ),
          _Tile(
            'Page dots',
            'Tap beside the current dot to turn a page, or hold and drag along the dots.',
            (photo) {
              // White on a photograph, as Apple's; on the plain page, in the ink.
              final dim = photo ? null : look.ink.withValues(alpha: .25),
                  now = photo ? null : look.ink;
              return Column(
                spacing: 18,
                children: [
                  _with(
                    _page,
                    (page) => GlassPageDots(
                      count: 5,
                      index: page,
                      onChanged: (page) => _page.value = page,
                      color: dim,
                      currentColor: now,
                      brightness: b,
                      semanticLabel: 'Photos',
                    ),
                  ),
                  _with(
                    _pages,
                    (page) => GlassPageDots(
                      count: 12,
                      index: page,
                      onChanged: (page) => _pages.value = page,
                      color: dim,
                      currentColor: now,
                      brightness: b,
                      semanticLabel: 'Pages',
                    ),
                  ),
                  _with(
                    _page,
                    (page) => GlassPageDots(
                      count: 5,
                      index: page,
                      onChanged: (page) => _page.value = page,
                      background: GlassPageDotsBackground.prominent,
                      brightness: b,
                      semanticLabel: 'Photos, on a platter',
                    ),
                  ),
                ],
              );
            },
          ),
          _Tile(
            'Checkbox and radio',
            'A Mac’s checkboxes and radio buttons, with a box that checks or clears both.',
            (photo) {
              final off = _offs.contains('checks');
              void both(bool on) => setState(() => _maps = _water = on);
              return _card(
                look,
                padding: const EdgeInsets.all(18),
                // The boxes stand as close as what a tap reaches lets them: that is their room apart.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassCheckbox(
                      value: _maps && _water
                          ? true
                          : (_maps || _water ? null : false),
                      tristate: true,
                      onChanged: off ? null : both,
                      label: const Text('All gear'),
                      brightness: b,
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GlassCheckbox(
                            value: _maps,
                            onChanged: off
                                ? null
                                : (on) => setState(() => _maps = on),
                            label: const Text('Maps'),
                            brightness: b,
                          ),
                          GlassCheckbox(
                            value: _water,
                            onChanged: off
                                ? null
                                : (on) => setState(() => _water = on),
                            label: const Text('Water'),
                            brightness: b,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    GlassRadioGroup<String>(
                      groupValue: _pace,
                      onChanged: off
                          ? null
                          : (pace) => setState(() => _pace = pace ?? _pace),
                      label: const Text('Pace'),
                      brightness: b,
                      children: [
                        for (final pace in const ['Easy', 'Steady', 'Brisk'])
                          GlassRadio(
                            value: pace,
                            label: Text(pace),
                            brightness: b,
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
            stage: false,
            off: 'checks',
          ),
          _Tile(
            'Rating',
            'Tap a star or slide along them; the word under the stars says what the rating means.',
            (photo) {
              final off = _offs.contains('rating');
              return _card(
                look,
                padding: const EdgeInsets.all(18),
                Column(
                  spacing: 18,
                  children: [
                    GlassRating(
                      value: _stars,
                      onChanged: off
                          ? null
                          : (stars) => setState(() => _stars = stars),
                      labels: const [
                        'Poor',
                        'Fair',
                        'Good',
                        'Very good',
                        'Excellent',
                      ],
                      brightness: b,
                      semanticLabel: 'Rating',
                    ),
                    GlassRating(
                      value: 3.7,
                      onChanged: null,
                      readOnly: true,
                      size: 18,
                      brightness: b,
                      semanticLabel: 'Average rating',
                    ),
                  ],
                ),
              );
            },
            stage: false,
            off: 'rating',
          ),
          _Tile(
            'Confirm',
            'A knob slid to its end, and a button held until it is full: for what should not happen by accident.',
            (_) => _card(
              look,
              const ConfirmTrial(),
              padding: const EdgeInsets.all(20),
            ),
            wide: false,
            stage: false,
          ),
        ];
      case _Group.bars:
        return [
          _Tile(
            'Navigation bar, toolbar and scroll edge',
            'Scroll under the bars, and the large title goes up with a soft edge under them.',
            (photo) => _screen(look),
            wide: true,
            stage: false,
          ),
          _Tile(
            'Button group',
            'Buttons that share one glass, where ··· opens a menu.',
            (photo) => Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                GlassButtonGroup(
                  kind: k,
                  brightness: look.over(photo),
                  items: [
                    GlassBarItem(
                      icon: const _Icon(_Glyph.share),
                      semanticLabel: 'Share',
                      onPressed: () {},
                    ),
                  ],
                ),
                // More opens a menu out of the group, as a bar's ··· does.
                GlassButtonGroup(
                  kind: k,
                  brightness: look.over(photo),
                  items: [
                    GlassBarItem(
                      icon: const _Icon(_Glyph.star),
                      semanticLabel: 'Like',
                      onPressed: () {},
                    ),
                    GlassBarItem(
                      icon: const _Icon(_Glyph.pen),
                      semanticLabel: 'Edit',
                      onPressed: () {},
                    ),
                    GlassBarItem.menu(
                      icon: const _Icon(_Glyph.dots),
                      semanticLabel: 'More',
                      menu: [
                        GlassMenuItem(
                          label: 'Duplicate',
                          icon: const _Icon(_Glyph.plus),
                          onPressed: () {},
                        ),
                        GlassMenuItem(
                          label: 'Share',
                          icon: const _Icon(_Glyph.share),
                          onPressed: () {},
                        ),
                        GlassMenuItem(
                          label: 'Delete',
                          icon: const _Icon(_Glyph.trash),
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                GlassButtonGroup(
                  kind: k,
                  brightness: look.over(photo),
                  items: [
                    GlassBarItem(label: const Text('Edit'), onPressed: () {}),
                  ],
                ),
                GlassButtonGroup(
                  kind: k,
                  brightness: look.over(photo),
                  tint: _blue,
                  items: [
                    GlassBarItem(
                      icon: const _Icon(_Glyph.check),
                      semanticLabel: 'Done',
                      onPressed: () {},
                    ),
                  ],
                ),
                GlassButtonGroup(
                  kind: k,
                  brightness: look.over(photo),
                  items: [
                    GlassBarItem(
                      icon: const _Icon(_Glyph.trash),
                      semanticLabel: 'Delete',
                      onPressed: null,
                    ),
                    GlassBarItem(
                      icon: const _Icon(_Glyph.plus),
                      semanticLabel: 'Add',
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Tile(
            'Toolbar each person arranges',
            'As on a Mac: drag a tool with Command held, or right-click the bar. Customize opens all tools.',
            (photo) => GlassDeviceScope(
              device: GlassDevice.desktop,
              child: Column(
                spacing: 18,
                children: [
                  GlassToolbar(
                    semanticLabel: 'Tools',
                    children: [
                      GlassCustomizableGroup(
                        kind: k,
                        brightness: look.over(photo),
                        order: _tools,
                        onOrderChanged: (ids) => setState(() => _tools = ids),
                        items: [
                          for (final (i, (glyph, name)) in const [
                            (_Glyph.pen, 'Edit'),
                            (_Glyph.share, 'Share'),
                            (_Glyph.star, 'Like'),
                            (_Glyph.trash, 'Delete'),
                            (_Glyph.photo, 'Photo'),
                            (_Glyph.folder, 'Move'),
                            (_Glyph.list, 'List'),
                          ].indexed)
                            GlassCustomizableItem(
                              id: name,
                              shownAtFirst: i < 4,
                              item: GlassBarItem(
                                icon: _Icon(glyph),
                                semanticLabel: name,
                                onPressed: () {},
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Builder(
                    builder: (context) => GlassButton(
                      kind: k,
                      brightness: look.over(photo),
                      onPressed: () =>
                          GlassCustomizableGroup.customize(context),
                      child: const Text('Customize'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Tile(
            'Tab bar',
            'Along the bottom of a phone, to tap or to drag along; the second can’t be used.',
            (photo) => Column(
              spacing: 18,
              children: [
                _with(
                  _tab,
                  (tab) => GlassTabBar(
                    tabs: _tabs,
                    index: tab,
                    onChanged: (i) => _tab.value = i,
                    kind: k,
                    brightness: look.over(photo),
                    semanticLabel: 'Sections',
                  ),
                ),
                GlassTabBar(
                  tabs: _tabs,
                  index: 0,
                  onChanged: null,
                  kind: k,
                  brightness: look.over(photo),
                  semanticLabel: 'Sections, off',
                ),
              ],
            ),
          ),
          _Tile(
            'Tab strip',
            'Along the top of a wide screen.',
            (photo) => _with(
              _strip,
              (strip) => GlassTabBar.strip(
                tabs: _tabs,
                index: strip,
                onChanged: (i) => _strip.value = i,
                search: const GlassSearchTab(),
                kind: k,
                brightness: look.over(photo),
                semanticLabel: 'Views',
              ),
            ),
          ),
          _Tile(
            'Tab rail',
            'Upright at the side of a tablet’s or a desktop’s window.',
            (photo) => _with(
              _rail,
              (rail) => GlassTabBar.rail(
                tabs: _tabs,
                index: rail,
                onChanged: (i) => _rail.value = i,
                kind: k,
                brightness: look.over(photo),
                semanticLabel: 'Places',
              ),
            ),
          ),
          _Tile(
            'Badge',
            'A count or a word on a tab’s icon and on a bar button.',
            (photo) => Column(
              spacing: 18,
              children: [
                _with(
                  _tab,
                  (tab) => GlassTabBar(
                    tabs: [
                      for (final (i, (glyph, label, count, word)) in const [
                        (_Glyph.home, 'Today', null, null),
                        (_Glyph.grid, 'Places', 3, null),
                        (_Glyph.drop, 'Glass', null, null),
                        (_Glyph.person, 'You', null, 'New'),
                      ].indexed)
                        GlassTab(
                          label: label,
                          icon: i == 1 || i == 3
                              ? GlassBadge(
                                  count: count,
                                  label: word,
                                  place: GlassBadgePlace.icon,
                                  brightness: b,
                                  child: _Icon(glyph, size: 26),
                                )
                              : _Icon(glyph, size: 26),
                        ),
                    ],
                    index: tab,
                    onChanged: (i) => _tab.value = i,
                    kind: k,
                    brightness: look.over(photo),
                    semanticLabel: 'Sections with badges',
                  ),
                ),
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    GlassBadge(
                      count: 3,
                      brightness: b,
                      child: GlassButton.round(
                        onPressed: () {},
                        kind: k,
                        brightness: look.over(photo),
                        semanticLabel: 'Notifications',
                        icon: _Icon(
                          _Glyph.bell,
                          color: look.lightOn(photo)
                              ? const Color(0xFFFFFFFF)
                              : null,
                        ),
                      ),
                    ),
                    GlassBadge(
                      count: 128,
                      brightness: b,
                      child: GlassButton.round(
                        onPressed: () {},
                        kind: k,
                        brightness: look.over(photo),
                        semanticLabel: 'Photos',
                        icon: _Icon(
                          _Glyph.photo,
                          color: look.lightOn(photo)
                              ? const Color(0xFFFFFFFF)
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Tile(
            'App shell',
            'Pages come in from the side; swipe from the frame’s edge, or tap Back, to go back.',
            (photo) => _app(look),
            stage: false,
          ),
          _Tile(
            'Bars that give way',
            'Scroll down: the bar at the top goes and the tab bar shrinks, as on an iPhone. Scroll up: the bar at the top comes back; the tab bar at the top, or with a tap of its circle.',
            (photo) => _givingWay(look),
            wide: true,
            stage: false,
          ),
        ];
      case _Group.navigation:
        final (city, country, nights) = _stays[_stayNo];
        const photos = [
          'assets/meadow.jpg',
          'assets/cliffs.jpg',
          'assets/night.jpg',
        ];
        Widget bar(String title, {List<Widget> trailing = const []}) =>
            GlassNavigationBar(
              title: Text(title),
              scrollEdgeColor: look.page,
              trailing: trailing,
              brightness: b,
            );
        Widget detail(String name, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(name, style: TextStyle(color: look.second)),
              ),
              Text(value, style: TextStyle(color: look.ink)),
            ],
          ),
        );
        return [
          _Tile(
            'Picture under the sidebar',
            'The picture at the top of the page goes on under the sidebar’s glass, mirrored and blurred, as on an iPad, and the words over it stay beside the sidebar. Hide the sidebar and the picture is as wide as the page.',
            (photo) => _framed(
              look,
              compact: 420,
              wide: 560,
              // No safe area, and its own page for the glass to look through.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                removeLeft: true,
                removeRight: true,
                child: GlassScope(
                  child: ColoredBox(
                    color: look.page,
                    child: GlassSplitView(
                      columns: _pictureColumns,
                      onColumnsChanged: (columns) =>
                          setState(() => _pictureColumns = columns),
                      sidebar: GlassSidebar<int>(
                        title: const Text('Walks'),
                        value: _walkNo,
                        onChanged: (walk) => setState(() => _walkNo = walk),
                        brightness: b,
                        sections: const [
                          GlassSidebarSection(
                            items: [
                              GlassSidebarItem(
                                value: 0,
                                icon: _Icon(_Glyph.home),
                                label: Text('Coast'),
                              ),
                              GlassSidebarItem(
                                value: 1,
                                icon: _Icon(_Glyph.star),
                                label: Text('Hills'),
                              ),
                              GlassSidebarItem(
                                value: 2,
                                icon: _Icon(_Glyph.photo),
                                label: Text('Towns'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      detail: Stack(
                        children: [
                          Positioned.fill(
                            child: ListView(
                              padding: EdgeInsets.only(top: _underBar(context)),
                              children: [
                                // The words lie over the picture, not in it, and keep beside the sidebar.
                                Stack(
                                  children: [
                                    GlassBackgroundExtension(
                                      child: Image.asset(
                                        'assets/cliffs.jpg',
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: SafeArea(
                                        top: false,
                                        bottom: false,
                                        child: Padding(
                                          padding: EdgeInsets.fromLTRB(
                                            20,
                                            0,
                                            20,
                                            14,
                                          ),
                                          child: Text(
                                            'Coast path',
                                            style: TextStyle(
                                              color: Color(0xFFFFFFFF),
                                              fontSize: 28,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                for (var i = 1; i <= 8; i++)
                                  SafeArea(
                                    top: false,
                                    bottom: false,
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        12,
                                        20,
                                        12,
                                      ),
                                      child: Text(
                                        'Stop $i',
                                        style: TextStyle(color: look.ink),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: bar('Coast'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            wide: true,
            stage: false,
          ),
          _Tile(
            'Tabs that become a sidebar',
            'An iPad’s tabs along the top, which open into the sidebar with Show Sidebar. Where they don’t fit they come in pages, Search at the end of each; the Collections section is one tab of them.',
            (photo) {
              const names = ['Today', 'Places', 'Friends', 'Activity', 'You'],
                  glyphs = [
                    _Glyph.home,
                    _Glyph.grid,
                    _Glyph.person,
                    _Glyph.dial,
                    _Glyph.star,
                  ],
                  kept = ['Coast', 'Hills', 'Towns'];
              // The places: the five tabs, Coast, Hills and Towns in Collections, and Search.
              final place = _tabPlace,
                  title = place == 8
                      ? 'Search'
                      : place >= 5
                      ? kept[place - 5]
                      : names[place];
              final shown = _tabColumns != GlassSplitColumns.detailOnly;
              return _framed(
                look,
                compact: 420,
                wide: 560,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  removeLeft: true,
                  removeRight: true,
                  child: GlassScope(
                    child: ColoredBox(
                      color: look.page,
                      child: GlassSplitView.tabs(
                        columns: _tabColumns,
                        onColumnsChanged: (columns) =>
                            setState(() => _tabColumns = columns),
                        sidebar: GlassSidebar<int>.tabs(
                          header: const Text('Walks'),
                          value: place,
                          onChanged: (p) => setState(() => _tabPlace = p),
                          brightness: b,
                          sections: [
                            GlassSidebarSection(
                              items: [
                                for (final (i, name) in names.indexed)
                                  GlassSidebarItem(
                                    value: i,
                                    icon: _Icon(glyphs[i]),
                                    label: Text(name),
                                  ),
                                const GlassSidebarItem(
                                  value: 8,
                                  icon: _Icon(_Glyph.search),
                                  label: Text('Search'),
                                ),
                              ],
                            ),
                            GlassSidebarSection(
                              title: const Text('Collections'),
                              expanded: _collectionsShow,
                              onExpansionChanged: (show) =>
                                  setState(() => _collectionsShow = show),
                              items: [
                                for (final (i, name) in kept.indexed)
                                  GlassSidebarItem(
                                    value: 5 + i,
                                    icon: const _Icon(_Glyph.drop),
                                    label: Text(name),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        detail: Stack(
                          children: [
                            Positioned.fill(
                              child: ListView(
                                padding: EdgeInsets.only(
                                  top: _underBar(context),
                                ),
                                children: [
                                  GlassBackgroundExtension(
                                    child: Image.asset(
                                      'assets/cliffs.jpg',
                                      height: 160,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  for (var i = 1; i <= 8; i++)
                                    SafeArea(
                                      top: false,
                                      bottom: false,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          20,
                                          12,
                                          20,
                                          12,
                                        ),
                                        child: Text(
                                          '$title $i',
                                          style: TextStyle(color: look.ink),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: shown
                                  ? bar(title)
                                  // With the sidebar hidden the tabs are along the top, Collections one of them.
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Center(
                                        child: GlassTabBar.strip(
                                          tabs: [
                                            for (final name in names)
                                              GlassTab(label: name),
                                            const GlassTab(
                                              label: 'Collections',
                                            ),
                                          ],
                                          index: place == 8
                                              ? 6
                                              : place >= 5
                                              ? 5
                                              : place,
                                          // Collections chosen opens its first place.
                                          onChanged: (i) => setState(
                                            () => _tabPlace = i == 6
                                                ? 8
                                                : i == 5
                                                ? (place >= 5 && place < 8
                                                      ? place
                                                      : 5)
                                                : i,
                                          ),
                                          onShowSidebar: () => setState(
                                            () => _tabColumns =
                                                GlassSplitColumns.all,
                                          ),
                                          search: const GlassSearchTab(),
                                          brightness: b,
                                          semanticLabel: 'Walks',
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            wide: true,
            stage: false,
          ),
          _Tile(
            'Sidebar, list and page',
            'An iPad’s split view of a sidebar, a list and a page, which becomes a stack on a phone.',
            (photo) => _framed(
              look,
              compact: 420,
              wide: 560,
              // No safe area, and its own page for the glass to look through.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                removeLeft: true,
                removeRight: true,
                child: GlassScope(
                  child: ColoredBox(
                    color: look.page,
                    child: GlassSplitView(
                      // All three as on a landscape iPad, whatever the shape of the window; the sidebar's head hides it.
                      columns: _columns,
                      onColumnsChanged: (columns) =>
                          setState(() => _columns = columns),
                      sidebar: GlassSidebar<int>(
                        title: const Text('Trips'),
                        value: _shelfNo,
                        onChanged: (shelf) => setState(() => _shelfNo = shelf),
                        brightness: b,
                        sections: [
                          const GlassSidebarSection(
                            items: [
                              GlassSidebarItem(
                                value: 0,
                                icon: _Icon(_Glyph.home),
                                label: Text('Stays'),
                              ),
                              GlassSidebarItem(
                                value: 1,
                                icon: _Icon(_Glyph.star),
                                label: Text('Liked'),
                              ),
                            ],
                          ),
                          GlassSidebarSection(
                            title: const Text('Shared'),
                            expanded: _sharedShow,
                            onExpansionChanged: (show) =>
                                setState(() => _sharedShow = show),
                            items: const [
                              GlassSidebarItem(
                                value: 2,
                                icon: _Icon(_Glyph.person),
                                label: Text('With Mira'),
                                badge: Text('3'),
                              ),
                              GlassSidebarItem(
                                value: 3,
                                icon: _Icon(_Glyph.photo),
                                label: Text('Photographs'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      content: Stack(
                        children: [
                          Positioned.fill(
                            child: GlassColumnList<int>(
                              items: [
                                for (final (i, (city, country, nights))
                                    in _stays.indexed)
                                  GlassColumnItem(
                                    value: i,
                                    title: Text(city),
                                    subtitle: Text('$country · $nights nights'),
                                  ),
                              ],
                              value: _stayNo,
                              onChanged: (i) => setState(() => _stayNo = i),
                              // Its first row starts under the bar's soft edge, as the page's words do; its last has room for the keyboard's ring.
                              padding: EdgeInsets.only(
                                top: _underBar(context),
                                bottom: 8,
                              ),
                              brightness: b,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: bar('Stays'),
                          ),
                        ],
                      ),
                      detail: GlassInspector(
                        open: _inspecting,
                        onOpenChanged: (open) =>
                            setState(() => _inspecting = open),
                        brightness: b,
                        inspector: Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            GlassBarPlace.top.height,
                            20,
                            20,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: look.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              detail('Country', country),
                              detail('Nights', '$nights'),
                              detail('Booked', 'Yes'),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ColoredBox(
                                color: look.page,
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    20,
                                    _underBar(context),
                                    20,
                                    20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 4,
                                    children: [
                                      Text(
                                        '$country · $nights nights',
                                        style: TextStyle(color: look.second),
                                      ),
                                      const SizedBox(height: 10),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: Image.asset(
                                            photos[_stayNo % photos.length],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: bar(
                                city,
                                trailing: [
                                  GlassButtonGroup(
                                    kind: k,
                                    brightness: b,
                                    items: [
                                      GlassBarItem(
                                        icon: const _Icon(_Glyph.list),
                                        semanticLabel: _inspecting
                                            ? 'Hide the details'
                                            : 'Details',
                                        onPressed: () => setState(
                                          () => _inspecting = !_inspecting,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            wide: true,
            stage: false,
          ),
          _Tile(
            'Breadcrumb',
            'Where a page lies: tap a place above it to go there, or … for the places folded away.',
            (photo) {
              final go = _offs.contains('crumbs')
                  ? null
                  : (int i) =>
                        setState(() => _crumbs = _crumbs.sublist(0, i + 1));
              return _card(
                look,
                padding: const EdgeInsets.all(18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    GlassBreadcrumb(
                      items: _crumbs,
                      onSelected: go,
                      brightness: b,
                    ),
                    SizedBox(
                      width: 200,
                      child: GlassBreadcrumb(
                        items: _crumbs,
                        onSelected: go,
                        brightness: b,
                      ),
                    ),
                    GlassButton(
                      onPressed: _crumbs.length == _path.length
                          ? null
                          : () => setState(() => _crumbs = _path),
                      brightness: b,
                      child: const Text('Back to Nazaré'),
                    ),
                  ],
                ),
              );
            },
            stage: false,
            off: 'crumbs',
          ),
          _Tile(
            'Pagination',
            'Pages between a step back and on: on an iPad or a Mac places on glass, the page shown a drop that goes where you touch; on a phone "3 of 12" with a menu.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                spacing: 12,
                children: [
                  GlassPagination(
                    index: _pageNo,
                    count: 12,
                    onChanged: (page) => setState(() => _pageNo = page),
                    brightness: b,
                  ),
                  Text(
                    'Page ${_pageNo + 1} of 12',
                    style: TextStyle(fontSize: look.note, color: look.second),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
        ];
      case _Group.dialogs:
        return [
          _Tile(
            'Alert',
            'In the middle of the screen: two actions, three, or a field.',
            (photo) => Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                Builder(
                  builder: (context) => GlassButton(
                    onPressed: () => showGlassAlert(
                      context,
                      title: 'Clear the list?',
                      message: 'The places you added are removed.',
                      brightness: b,
                      actions: [
                        GlassAlertAction(
                          label: 'Cancel',
                          cancel: true,
                          onPressed: () {},
                        ),
                        GlassAlertAction(
                          label: 'Clear',
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    kind: k,
                    brightness: b,
                    child: Text('Two actions', style: _words(look, photo)),
                  ),
                ),
                Builder(
                  builder: (context) => GlassButton(
                    onPressed: () => showGlassAlert(
                      context,
                      title: 'Save the changes?',
                      message: 'You can keep editing or leave them.',
                      brightness: b,
                      actions: [
                        GlassAlertAction(label: 'Save', onPressed: () {}),
                        GlassAlertAction(
                          label: 'Don’t save',
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                        GlassAlertAction(
                          label: 'Cancel',
                          cancel: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    kind: k,
                    brightness: b,
                    child: Text('Three actions', style: _words(look, photo)),
                  ),
                ),
                Builder(
                  builder: (context) => GlassButton(
                    onPressed: () => showGlassAlert(
                      context,
                      title: 'Name the album',
                      brightness: b,
                      content: GlassTextField(
                        hintText: 'Album',
                        semanticLabel: 'Album',
                        autofocus: true,
                        brightness: b,
                      ),
                      actions: [
                        GlassAlertAction(
                          label: 'Cancel',
                          cancel: true,
                          onPressed: () {},
                        ),
                        GlassAlertAction(
                          label: 'Save',
                          isDefaultAction: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    kind: k,
                    brightness: b,
                    child: Text('With a field', style: _words(look, photo)),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            'Confirmation dialog',
            'Comes out of the button that asked.',
            (photo) => GlassConfirmationDialog(
              open: _confirm,
              onOpenChanged: (open) => setState(() => _confirm = open),
              title: 'Remove the last place?',
              brightness: b,
              actions: [
                GlassAlertAction(
                  label: 'Remove',
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  onPressed: () {},
                ),
              ],
              child: GlassButton(
                onPressed: () => setState(() => _confirm = true),
                kind: k,
                brightness: b,
                child: Text('Remove…', style: _words(look, photo)),
              ),
            ),
          ),
          _Tile(
            'Menu',
            'Opens out of its button after a tap, or while a finger holds it. A check under Show leaves it open.',
            (photo) => Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GlassMenu(
                  kind: k,
                  brightness: b,
                  semanticLabel: 'Options',
                  items: _menuItems,
                  child: SizedBox.square(
                    dimension: look.desk ? 28 : 48,
                    child: Center(
                      child: _Icon(_Glyph.dots, color: _glassInk(look, photo)),
                    ),
                  ),
                ),
                GlassMenu(
                  kind: k,
                  brightness: b,
                  semanticLabel: 'Sort by',
                  items: [
                    for (final by in const ['Name', 'Date', 'Size'])
                      GlassMenuItem(
                        label: by,
                        checked: _order == by,
                        onPressed: () => setState(() => _order = by),
                      ),
                  ],
                  child: Padding(
                    padding: look.desk
                        ? const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          )
                        : const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                    child: Text(
                      'Sort by',
                      style: TextStyle(color: _glassInk(look, photo)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            'Context menu',
            'Press and hold the photograph, or right-click it.',
            (photo) => GlassContextMenu(
              brightness: b,
              semanticLabel: 'Photograph',
              previewShape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              items: [
                GlassMenuItem(
                  label: _liked ? 'Unlike' : 'Like',
                  icon: const _Icon(_Glyph.heart),
                  onPressed: () => setState(() => _liked = !_liked),
                ),
                GlassMenuItem(
                  label: 'Share',
                  icon: const _Icon(_Glyph.share),
                  onPressed: () {},
                ),
                GlassMenuItem.submenu(
                  label: 'Move to',
                  icon: const _Icon(_Glyph.list),
                  items: [
                    for (final album in const ['Holidays', 'Family', 'Work'])
                      GlassMenuItem(label: album, onPressed: () {}),
                  ],
                ),
                const GlassMenuItem.divider(),
                GlassMenuItem(
                  label: 'Delete',
                  icon: const _Icon(_Glyph.trash),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/cliffs.jpg',
                  width: 220,
                  height: 140,
                  fit: BoxFit.cover,
                  semanticLabel: 'Cliffs at low tide',
                ),
              ),
            ),
          ),
          _Tile(
            'Edit menu',
            'Select words, then press and hold or right-click them.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SelectableRegion(
                  focusNode: _select,
                  selectionControls: menuOnly,
                  contextMenuBuilder: (context, region) =>
                      GlassEditMenu.selectableRegion(
                        selectableRegionState: region,
                        brightness: b,
                      ),
                  child: Text(
                    'We walked up in the morning while the slope was still in shade. By ten the far ridge had turned from blue to green.',
                    style: TextStyle(color: look.ink),
                  ),
                ),
              ),
            ),
          ),
          _Tile(
            'Command palette',
            'Type part of a command’s name, then choose it with the arrows and Return.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Row(
                spacing: 12,
                children: [
                  GlassButton(
                    onPressed: () {
                      void did(String what) =>
                          setState(() => _commanded = what);
                      showGlassCommandPalette(
                        context,
                        brightness: b,
                        commands: [
                          GlassCommand(
                            label: 'New Album',
                            icon: const _Icon(_Glyph.plus),
                            shortcut: commandWith(LogicalKeyboardKey.keyN),
                            onPressed: () => did('A new album.'),
                          ),
                          GlassCommand(
                            label: _liked ? 'Unlike' : 'Like',
                            icon: const _Icon(_Glyph.heart),
                            keywords: const ['favourite', 'love'],
                            shortcut: const SingleActivator(
                              LogicalKeyboardKey.period,
                            ),
                            onPressed: () => setState(() {
                              _liked = !_liked;
                              _commanded = _liked
                                  ? 'Liked.'
                                  : 'No longer liked.';
                            }),
                          ),
                          GlassCommand(
                            label: 'Share…',
                            icon: const _Icon(_Glyph.share),
                            shortcut: commandWith(
                              LogicalKeyboardKey.keyS,
                              shift: true,
                            ),
                            onPressed: null,
                          ),
                          GlassCommand(
                            label: 'Show as Grid',
                            icon: const _Icon(_Glyph.grid),
                            keywords: const ['view'],
                            shortcut: commandWith(LogicalKeyboardKey.digit1),
                            onPressed: () => did('Shown as a grid.'),
                          ),
                          GlassCommand(
                            label: 'Show as List',
                            icon: const _Icon(_Glyph.list),
                            keywords: const ['view'],
                            shortcut: commandWith(LogicalKeyboardKey.digit2),
                            onPressed: () => did('Shown as a list.'),
                          ),
                          GlassCommand(
                            label: 'Delete Album',
                            icon: const _Icon(_Glyph.trash),
                            isDestructiveAction: true,
                            shortcut: onApple
                                ? commandWith(LogicalKeyboardKey.backspace)
                                : const SingleActivator(
                                    LogicalKeyboardKey.delete,
                                  ),
                            onPressed: () => did('The album would be gone.'),
                          ),
                        ],
                      );
                    },
                    kind: k,
                    brightness: b,
                    child: const Text('Commands'),
                  ),
                  Expanded(
                    child: Text(
                      _commanded,
                      style: TextStyle(fontSize: look.note, color: look.second),
                    ),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
        ];
      case _Group.fields:
        Widget placeList(List<String> places) => ListView(
          padding: EdgeInsets.fromLTRB(0, GlassBarPlace.top.height + 12, 0, 16),
          children: [
            GlassListSection(
              brightness: b,
              children: [
                for (final place in places)
                  GlassListRow(title: Text(place), onTap: () {}),
              ],
            ),
          ],
        );
        return [
          _Tile(
            'Text field',
            'A name; a password; several lines; one that can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 14,
                children: [
                  GlassTextField(
                    controller: _name,
                    hintText: 'Name',
                    semanticLabel: 'Name',
                    brightness: b,
                  ),
                  GlassTextField(
                    hintText: 'Password',
                    semanticLabel: 'Password',
                    obscureText: true,
                    brightness: b,
                  ),
                  GlassTextField(
                    hintText: 'Notes',
                    semanticLabel: 'Notes',
                    minLines: 3,
                    maxLines: 5,
                    brightness: b,
                  ),
                  GlassTextField(
                    hintText: 'Not now',
                    semanticLabel: 'Not now',
                    enabled: false,
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Bordered text field',
            'As laid on a page; below, one that can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 14,
                children: [
                  GlassTextField(
                    hintText: 'Email',
                    semanticLabel: 'Email',
                    fieldStyle: GlassTextFieldStyle.bordered,
                    keyboardType: TextInputType.emailAddress,
                    brightness: b,
                  ),
                  GlassTextField(
                    hintText: 'Phone',
                    semanticLabel: 'Phone',
                    fieldStyle: GlassTextFieldStyle.bordered,
                    enabled: false,
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Search field',
            'Tap it, and a round button grows out of it to end the search; the second can’t be used.',
            (photo) => Column(
              spacing: 18,
              children: [
                GlassSearchField(kind: k, brightness: look.over(photo)),
                GlassSearchField(
                  kind: k,
                  brightness: look.over(photo),
                  enabled: false,
                  hintText: 'Search places',
                ),
              ],
            ),
          ),
          _Tile(
            'Buttons over the keyboard',
            'Tap a field: Bold, Italic and List ride on the keyboard’s top, from one field to the next, and Done puts the keyboard away. In a desktop browser a drawn keyboard stands in for a phone’s.',
            (photo) => _overKeys(look),
            stage: false,
          ),
          _Tile(
            'Search in a bar',
            'The search key grows into a field across the bar, and the results take the page’s place.',
            (photo) => ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                height: 440,
                // A screen of its own: no safe area, and its own page for the glass to look through.
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  removeLeft: true,
                  removeRight: true,
                  child: GlassScope(
                    child: ColoredBox(
                      color: look.page,
                      child: GlassBarSearch(
                        hintText: 'Search places',
                        enabled: !_offs.contains('bar search'),
                        kind: k,
                        brightness: b,
                        barBuilder: (context, open) => GlassNavigationBar(
                          title: const Text('Places'),
                          scrollEdgeColor: look.page,
                          brightness: b,
                          trailing: [
                            GlassButtonGroup(
                              kind: k,
                              brightness: b,
                              items: [
                                GlassBarItem(
                                  icon: const _Icon(_Glyph.search),
                                  semanticLabel: 'Search',
                                  onPressed: open,
                                ),
                              ],
                            ),
                          ],
                        ),
                        resultsBuilder: (context, words) {
                          final found = [
                            for (final place in _places)
                              if (place.toLowerCase().contains(
                                words.trim().toLowerCase(),
                              ))
                                place,
                          ];
                          return found.isEmpty
                              ? Padding(
                                  padding: EdgeInsets.only(
                                    top: GlassBarPlace.top.height,
                                  ),
                                  child: GlassEmptyState.search(
                                    text: words,
                                    brightness: b,
                                  ),
                                )
                              : placeList(found);
                        },
                        child: placeList(_places),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            stage: false,
            off: 'bar search',
          ),
          _Tile(
            'A title with a menu',
            'The disc after the title says that it opens a menu. Rename puts a field in its place: Return or a press beside it keeps the new name, Escape the old one.',
            (photo) => ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                height: 280,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  removeLeft: true,
                  removeRight: true,
                  child: GlassScope(
                    child: ColoredBox(
                      color: look.page,
                      child: Stack(
                        children: [
                          placeList(_places),
                          GlassNavigationBar(
                            title: Text(_titled),
                            scrollEdgeColor: look.page,
                            brightness: b,
                            titleMenu: [
                              GlassMenuItem(
                                label: 'Duplicate',
                                onPressed: () =>
                                    setState(() => _titled = '$_titled copy'),
                              ),
                            ],
                            rename: GlassRename(
                              name: _titled,
                              onRenamed: (name) =>
                                  setState(() => _titled = name),
                            ),
                            trailing: [
                              GlassButtonGroup(
                                kind: k,
                                brightness: b,
                                items: [
                                  GlassBarItem(
                                    icon: const _Icon(_Glyph.search),
                                    semanticLabel: 'Search',
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Stepper',
            'Up and down by one; the last can’t be used.',
            (photo) => _card(
              look,
              Column(
                children: [
                  _count(
                    look,
                    'Guests',
                    _guests,
                    (v) => setState(() => _guests = v),
                    min: 1,
                  ),
                  _count(
                    look,
                    'Nights',
                    _nights,
                    (v) => setState(() => _nights = v),
                    min: 1,
                    max: 30,
                  ),
                  _count(look, 'Rooms', 1, null, min: 1),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Number field',
            'Typed, or stepped with the stepper or the arrow keys; a price by halves; the last can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 12,
                children: [
                  GlassNumberField(
                    label: const Text('Guests'),
                    value: _people,
                    min: 1,
                    max: 12,
                    brightness: b,
                    onChanged: (v) => setState(() => _people = v ?? 1),
                  ),
                  GlassNumberField(
                    label: const Text('Price'),
                    value: _price,
                    min: 0,
                    max: 9999,
                    step: .5,
                    brightness: b,
                    onChanged: (v) => setState(() => _price = v),
                  ),
                  GlassNumberField(
                    label: const Text('Rooms'),
                    value: 1,
                    onChanged: null,
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Tag input',
            'Type to find a place or a person, or a word of your own and Enter; Backspace removes the last tag (on a phone or an iPad it marks it first). The second can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 12,
                children: [
                  GlassTagInput<String>(
                    values: _tokens,
                    onChanged: (v) => setState(() => _tokens = v),
                    options: const [
                      'Lisbon',
                      'Lagos',
                      'Porto',
                      'Sintra',
                      'Évora',
                      'Faro',
                      'Mira',
                      'Ana',
                    ],
                    // People have a mark, places none.
                    iconOf: (v) => v == 'Mira' || v == 'Ana'
                        ? const _Icon(_Glyph.person)
                        : null,
                    onCreate: (text) =>
                        text.trim().isEmpty ? null : text.trim(),
                    hintText: 'Places',
                    semanticLabel: 'Places and people',
                    brightness: b,
                  ),
                  GlassTagInput<String>(
                    values: const ['Photos', 'Sea'],
                    onChanged: null,
                    semanticLabel: 'Kinds',
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Combo box',
            'Choose a town from the list, or type to narrow it; the chevron opens and closes it. The second can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 12,
                children: [
                  GlassComboBox<String>(
                    options: const [
                      'Lisbon',
                      'Lagos',
                      'Leiria',
                      'Lousã',
                      'Porto',
                      'Sintra',
                    ],
                    value: _town,
                    onSelected: (v) => setState(() => _town = v),
                    hintText: 'Town',
                    semanticLabel: 'Town',
                    brightness: b,
                  ),
                  GlassComboBox<String>(
                    options: const ['Lisbon'],
                    value: 'Lisbon',
                    semanticLabel: 'Home town',
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Password',
            'The eye at its end shows what is typed and hides it again; it hides by itself when you leave the field. Return with “glass” is a right password, any other a wrong one. The second can’t be used.',
            (photo) => _card(
              look,
              Column(
                spacing: 12,
                children: [
                  GlassPasswordField(
                    hintText: 'Password',
                    semanticLabel: 'Password',
                    errorText: _wrongPassword ? 'Wrong password' : null,
                    onChanged: (_) {
                      if (_wrongPassword) {
                        setState(() => _wrongPassword = false);
                      }
                    },
                    onSubmitted: (password) =>
                        setState(() => _wrongPassword = password != 'glass'),
                    brightness: b,
                  ),
                  GlassPasswordField(
                    controller: _oldPassword,
                    enabled: false,
                    semanticLabel: 'Old password',
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'One-time code',
            'Type 482913 for a right code and any other for a wrong one; the second can’t be used.',
            (photo) => Column(
              spacing: 18,
              children: [
                GlassOtpField(
                  key: ValueKey(_round),
                  kind: k,
                  brightness: b,
                  verified: _right,
                  errorText: _wrong,
                  semanticLabel: 'Code',
                  onCompleted: (code) => setState(() {
                    _right = code == '482913';
                    _wrong = _right
                        ? null
                        : 'That code is not right. Try again.';
                  }),
                ),
                GlassButton(
                  onPressed: () => setState(() {
                    _round++;
                    _right = false;
                    _wrong = null;
                  }),
                  size: GlassButtonSize.small,
                  kind: k,
                  brightness: b,
                  child: Text('Start again', style: _words(look, photo)),
                ),
                GlassOtpField(
                  kind: k,
                  brightness: b,
                  enabled: false,
                  semanticLabel: 'Code, off',
                ),
              ],
            ),
          ),
          _Tile(
            'File drop and uploads',
            'A place to drop or choose files, where the switch shows a file held over it.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  GlassFileDrop(
                    onChoose: _offs.contains('upload')
                        ? null
                        : () => setState(
                            () => _uploads = [
                              ..._uploads,
                              (
                                'notes-${_uploads.length + 1}.txt',
                                '4 of 12 KB',
                                .3,
                              ),
                            ],
                          ),
                    dragging: _dragging,
                    brightness: b,
                  ),
                  for (final (name, detail, progress) in _uploads)
                    GlassUploadRow(
                      key: ValueKey(name),
                      name: Text(name),
                      detail: Text(_ltr(look, detail)),
                      progress: progress,
                      onCancel: () => setState(
                        () => _uploads = [
                          for (final u in _uploads)
                            if (u.$1 != name) u,
                        ],
                      ),
                      brightness: b,
                    ),
                  Row(
                    spacing: 12,
                    children: [
                      GlassSwitch(
                        value: _dragging,
                        onChanged: (on) => setState(() => _dragging = on),
                        semanticLabel: 'A file over it',
                        brightness: b,
                      ),
                      Expanded(
                        child: Text(
                          'A file over it',
                          style: TextStyle(
                            fontSize: look.note,
                            color: look.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            stage: false,
            off: 'upload',
          ),
          _Tile(
            'Suggested text',
            'How the text could go on, in grey: Tab takes it, a finger has a small key.',
            (_) => _card(
              look,
              const SuggestTrial(),
              padding: const EdgeInsets.all(20),
            ),
            wide: false,
            stage: false,
          ),
          _Tile(
            'Mentions',
            'People after an @, commands after a /, each one piece of the text.',
            (_) => _card(
              look,
              const MentionsTrial(),
              padding: const EdgeInsets.all(20),
            ),
            wide: false,
            stage: false,
          ),
        ];
      case _Group.pickers:
        return [
          _Tile(
            'Calendar',
            'A month of days: tap one, or page with the arrows.',
            (photo) => _card(
              look,
              _with(
                _when,
                (when) => GlassCalendar(
                  value: when,
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2028, 12, 31),
                  onChanged: _offs.contains('calendar')
                      ? null
                      : (day) => _when.value = DateTime(
                          day.year,
                          day.month,
                          day.day,
                          when.hour,
                          when.minute,
                        ),
                  brightness: b,
                ),
              ),
            ),
            off: 'calendar',
          ),
          _Tile(
            'Calendar for a stretch of days',
            'The first tap is the first day, the next the last; a tap before the first starts again.',
            (photo) => _card(
              look,
              GlassCalendar.range(
                range: _trip,
                firstDate: DateTime(2026),
                lastDate: DateTime(2028, 12, 31),
                onRangeChanged: _offs.contains('range')
                    ? null
                    : (stretch) => setState(() => _trip = stretch),
                brightness: b,
              ),
            ),
            off: 'range',
          ),
          _Tile(
            'Calendar for several days',
            'Each tap chooses a day more, or lets a chosen one go.',
            (photo) => _card(
              look,
              GlassCalendar.multiple(
                days: _shifts,
                firstDate: DateTime(2026),
                lastDate: DateTime(2028, 12, 31),
                onDaysChanged: _offs.contains('days')
                    ? null
                    : (days) => setState(() => _shifts = days),
                brightness: b,
              ),
            ),
            off: 'days',
          ),
          _Tile(
            'Wheel picker',
            'One of many words on a wheel.',
            (photo) => _card(
              look,
              GlassPicker(
                items: _places,
                value: _arrive,
                onChanged: _offs.contains('picker')
                    ? null
                    : (i) => setState(() => _arrive = i),
                semanticLabel: 'Arrive in',
                brightness: b,
              ),
            ),
            off: 'picker',
          ),
          _Tile(
            'Compact date picker',
            'Grey capsules that open a calendar or the time wheels on glass; on a desktop the day and the time are typed.',
            (photo) => _card(
              look,
              // As rows of a form: the capsules at the rows' end.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (mode, name) in const [
                    (GlassDatePickerMode.date, 'Starts'),
                    (GlassDatePickerMode.dateAndTime, 'Ends'),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      // The capsules go under the word where they don't fit beside it.
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Text(name, style: TextStyle(color: look.ink)),
                          _with(
                            _when,
                            (when) => GlassDatePicker(
                              mode: mode,
                              value: when,
                              firstDate: DateTime(2026),
                              lastDate: DateTime(2028, 12, 31),
                              onChanged: _offs.contains('compact')
                                  ? null
                                  : (when) => _when.value = when,
                              semanticLabel: name,
                              brightness: b,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            off: 'compact',
          ),
          // The wheels are as wide as Apple's, 320 points: side by side where they fit, and with the whole width of a phone.
          _Tile(
            'Date wheels',
            'The date; the time; the day with the time.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.symmetric(vertical: 8),
              Wrap(
                alignment: WrapAlignment.spaceEvenly,
                runSpacing: 8,
                children: [
                  for (final mode in GlassDatePickerMode.values)
                    SizedBox(
                      width: 320,
                      child: _with(
                        _when,
                        (when) => GlassDateWheel(
                          mode: mode,
                          value: when,
                          firstDate: DateTime(2026),
                          lastDate: DateTime(2028, 12, 31),
                          onChanged: _offs.contains('wheels')
                              ? null
                              : (when) => _when.value = when,
                          semanticLabel: switch (mode) {
                            GlassDatePickerMode.date => 'Date',
                            GlassDatePickerMode.time => 'Time',
                            GlassDatePickerMode.dateAndTime => 'Date and time',
                          },
                          brightness: b,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            wide: true,
            stage: false,
            off: 'wheels',
          ),
          _Tile(
            'Colour well',
            'Opens the colour picker, on a sheet on a phone and in a popover on a wider screen.',
            (photo) => _card(
              look,
              Wrap(
                spacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  _with(
                    _colour,
                    (colour) => GlassColorWell(
                      value: colour,
                      onChanged: (colour) => _colour.value = colour,
                      title: 'Colour',
                      semanticLabel: 'Colour',
                      brightness: b,
                    ),
                  ),
                  GlassColorWell(
                    value: const Color(0xFF30C552),
                    onChanged: null,
                    semanticLabel: 'Colour, off',
                    brightness: b,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Colour picker',
            'A grid, a spectrum or sliders, with opacity, saved colours and an eyedropper.',
            (photo) => GlassEyedropper(
              active: _dropper,
              onPicked: (colour) {
                _colour.value = colour;
                setState(() => _dropper = false);
              },
              onCancelled: () => setState(() => _dropper = false),
              child: _card(
                look,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: _with(
                    _colour,
                    (colour) => GlassColorPicker(
                      title: 'Colour',
                      value: colour,
                      onChanged: (colour) => _colour.value = colour,
                      onEyedropper: () => setState(() => _dropper = true),
                      mode: _colourMode,
                      onModeChanged: (mode) =>
                          setState(() => _colourMode = mode),
                      brightness: b,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];
      case _Group.progress:
        return [
          _Tile(
            'Progress bar',
            'With its words, and without.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassProgressBar(
                      value: _done,
                      label: const Text('Packing'),
                      valueLabel: Text('${(_done * 100).round()} %'),
                      brightness: b,
                    ),
                    GlassProgressBar(
                      value: _done,
                      semanticLabel: 'Packing',
                      brightness: b,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 12,
                      children: [
                        GlassButton(
                          onPressed: _done <= 0
                              ? null
                              : () => setState(
                                  () => _done = math.max(0, _done - .1),
                                ),
                          size: GlassButtonSize.small,
                          brightness: b,
                          child: const Text('Less'),
                        ),
                        GlassButton(
                          onPressed: _done >= 1
                              ? null
                              : () => setState(
                                  () => _done = math.min(1, _done + .1),
                                ),
                          size: GlassButtonSize.small,
                          brightness: b,
                          child: const Text('More'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          _Tile(
            'Spinner',
            'Small, regular and large; with a word.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Wrap(
                  spacing: 30,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final size in GlassSpinnerSize.values)
                      GlassSpinner(
                        size: size,
                        semanticLabel: 'Loading',
                        brightness: b,
                      ),
                    GlassSpinner(label: const Text('Loading'), brightness: b),
                  ],
                ),
              ),
            ),
          ),
          _Tile(
            'Gauge',
            'Its five styles, at the same value as the bar.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassGauge(
                      value: _done,
                      label: const Text('Storage'),
                      valueLabel: Text('${(_done * 100).round()} %'),
                      minLabel: const Text('0'),
                      maxLabel: const Text('100'),
                      brightness: b,
                    ),
                    GlassGauge(
                      value: _done,
                      style: GlassGaugeStyle.accessoryLinear,
                      semanticLabel: 'Storage',
                      brightness: b,
                    ),
                    GlassGauge(
                      value: _done,
                      label: const Text('Storage'),
                      style: GlassGaugeStyle.accessoryLinearCapacity,
                      brightness: b,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GlassGauge(
                          value: _done,
                          label: const Text('Disk'),
                          valueLabel: Text('${(_done * 100).round()}'),
                          style: GlassGaugeStyle.accessoryCircular,
                          brightness: b,
                        ),
                        GlassGauge(
                          value: _done,
                          valueLabel: Text('${(_done * 100).round()}'),
                          semanticLabel: 'Disk',
                          style: GlassGaugeStyle.accessoryCircularCapacity,
                          brightness: b,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          _Tile(
            'Meter',
            'A level on a known scale that turns yellow past its warning and red past its critical value.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassMeter(
                      value: _stored,
                      max: 128,
                      warningValue: 96,
                      criticalValue: 115,
                      label: const Text('Storage'),
                      valueLabel: Text(
                        _ltr(look, '${_stored.round()} GB of 128 GB'),
                      ),
                      caption: Text(
                        _stored < 96
                            ? 'Plenty of room'
                            : (_stored < 115 ? 'Getting full' : 'Almost full'),
                      ),
                      brightness: b,
                    ),
                    GlassMeter(
                      value: 18,
                      max: 100,
                      warningValue: 20,
                      criticalValue: 10,
                      label: const Text('Battery'),
                      valueLabel: Text(_ltr(look, '18 %')),
                      caption: const Text('Low: charge it soon'),
                      brightness: b,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlassButton(
                        onPressed: () =>
                            setState(() => _stored = _stored < 100 ? 120 : 59),
                        brightness: b,
                        child: Text(
                          _stored < 100 ? 'Fill it up' : 'Clear it out',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Step progress',
            'Where a task of a few steps has got to; a step that is done can be gone back to.',
            (photo) => _card(
              look,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassStepProgress(
                      steps: const ['Cart', 'Address', 'Payment', 'Done'],
                      index: _checkout,
                      onStepPressed: (step) => setState(() => _checkout = step),
                      enabled: !_offs.contains('steps'),
                      brightness: b,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlassButton(
                        onPressed: _offs.contains('steps')
                            ? null
                            : () => setState(
                                () => _checkout = _checkout < 4
                                    ? _checkout + 1
                                    : 0,
                              ),
                        brightness: b,
                        child: Text(
                          _checkout < 4 ? 'Next step' : 'Start again',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            stage: false,
            off: 'steps',
          ),
          _Tile(
            'Redacted placeholder',
            'Shapes in place of what is still coming in; tap to switch.',
            (photo) => GestureDetector(
              onTap: () => setState(() => _loading = !_loading),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: _card(
                  look,
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: GlassRedacted(
                      redacted: _loading,
                      semanticLabel: 'Loading',
                      brightness: b,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 16,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/meadow.jpg',
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  'Night market',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: look.ink,
                                  ),
                                ),
                                Text(
                                  'Old town, open until late, with food from every corner.',
                                  style: TextStyle(
                                    fontSize: look.note,
                                    color: look.second,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _Tile(
            'Meter with parts',
            'Point at a part or its name, or tap it, to see how much it takes.',
            (_) => _card(
              look,
              const PartsTrial(),
              padding: const EdgeInsets.all(20),
            ),
            wide: false,
            stage: false,
          ),
        ];
      case _Group.lists:
        final off = _offs.contains('list');
        return [
          _Tile(
            'Inset list with rows and sections',
            'Rows in sections, with values, badges, chevrons, choices, actions and switches.',
            (photo) => Column(
              children: [
                GlassListSection(
                  margin: EdgeInsets.zero,
                  header: const Text('Trip'),
                  footer: const Text('Stops show on the map in this order.'),
                  brightness: b,
                  children: [
                    const GlassListRow(
                      title: Text('Name'),
                      additionalInfo: Text('Mira Okafor'),
                    ),
                    GlassListRow(
                      title: const Text('Places'),
                      badge: const Text('4'),
                      accessory: GlassRowAccessory.chevron,
                      onTap: off ? null : () {},
                      enabled: !off,
                    ),
                    const GlassListRow(
                      title: Text('Night market'),
                      subtitle: Text('Old town, open until late'),
                    ),
                    for (final city in const ['Kyoto', 'Osaka'])
                      GlassListRow(
                        title: Text(city),
                        accessory: _stay == city
                            ? GlassRowAccessory.checkmark
                            : GlassRowAccessory.none,
                        onTap: () => setState(() => _stay = city),
                        enabled: !off,
                      ),
                    GlassListRow(
                      title: const Text('Add a stop'),
                      role: GlassRowRole.action,
                      onTap: () {},
                      enabled: !off,
                    ),
                  ],
                ),
                GlassListSection(
                  margin: EdgeInsets.zero,
                  header: const Text('More'),
                  brightness: b,
                  children: [
                    GlassListRow(
                      title: const Text('Reminders'),
                      trailing: GlassSwitch(
                        value: _remind,
                        semanticLabel: 'Reminders',
                        onChanged: off
                            ? null
                            : (v) => setState(() => _remind = v),
                        brightness: b,
                      ),
                    ),
                    GlassListRow(
                      title: const Text('Archive'),
                      accessory: GlassRowAccessory.chevron,
                      onTap: () {},
                      enabled: false,
                    ),
                  ],
                ),
                GlassListSection(
                  margin: EdgeInsets.zero,
                  brightness: b,
                  children: [
                    GlassListRow(
                      title: const Text('Sign out'),
                      role: GlassRowRole.destructive,
                      onTap: () {},
                      enabled: !off,
                    ),
                  ],
                ),
              ],
            ),
            stage: false,
            off: 'list',
          ),
          _Tile(
            'Disclosure group',
            'Rows that open and close under a title.',
            (photo) => GlassListSection(
              margin: EdgeInsets.zero,
              brightness: b,
              children: [
                GlassDisclosure(
                  title: const Text('Details'),
                  initiallyExpanded: true,
                  enabled: !_offs.contains('disclosure'),
                  brightness: b,
                  children: const [
                    GlassListRow(title: Text('Check-in 15:00')),
                    GlassListRow(title: Text('Check-out 11:00')),
                  ],
                ),
                GlassDisclosure(
                  title: const Text('House rules'),
                  enabled: !_offs.contains('disclosure'),
                  brightness: b,
                  children: const [
                    GlassListRow(title: Text('No parties')),
                    GlassListRow(title: Text('Quiet after ten')),
                  ],
                ),
              ],
            ),
            off: 'disclosure',
          ),
          _Tile(
            'Tree',
            'Folders that open where they are: tap one to open or close it, a file to choose it. With the keys, Right opens and Left closes.',
            (photo) => GlassListSection(
              margin: EdgeInsets.zero,
              brightness: b,
              children: [
                GlassTree<String>(
                  controller: _files,
                  labelOf: (name) => name,
                  iconOf: (name) => _Icon(
                    _files.hasChildren(name) ? _Glyph.folder : _Glyph.file,
                  ),
                  semanticLabel: 'Files',
                  brightness: b,
                ),
              ],
            ),
          ),
          _Tile(
            'Table',
            'Tap a heading to sort by it and a row to choose it; at a phone’s width it becomes a list.',
            // At a phone's width a list as tall as its rows, on a card like the lists around it.
            (photo) => LayoutBuilder(
              builder: (context, box) => box.maxWidth < 600
                  ? GlassClipRSuperellipse(
                      borderRadius: BorderRadius.circular(26),
                      child: _table(look),
                    )
                  : SizedBox(
                      height: 320,
                      child: _table(look, ground: photo ? true : null),
                    ),
            ),
            wide: true,
            off: 'table',
          ),
          _Tile(
            'Swipe actions',
            'Swipe a row towards its start for Delete and Flag, or towards its end for Unread.',
            (photo) => GlassListSection(
              margin: EdgeInsets.zero,
              brightness: b,
              children: [
                for (final letter in _mail)
                  GlassSwipeRow(
                    key: ValueKey(letter),
                    startActions: [
                      GlassSwipeAction(
                        label: 'Unread',
                        icon: const _Icon(_Glyph.bell),
                        color: _blue,
                        onPressed: () {},
                      ),
                    ],
                    endActions: [
                      GlassSwipeAction(
                        label: 'Delete',
                        icon: const _Icon(_Glyph.trash),
                        isDestructiveAction: true,
                        onPressed: () =>
                            setState(() => _mail = [..._mail]..remove(letter)),
                      ),
                      GlassSwipeAction(
                        label: 'Flag',
                        icon: const _Icon(_Glyph.star),
                        color: _orange,
                        onPressed: () {},
                      ),
                    ],
                    brightness: b,
                    child: GlassListRow(
                      title: Text(letter.$1),
                      subtitle: Text(letter.$2),
                      brightness: b,
                    ),
                  ),
                if (_mail.length < _letters.length)
                  GlassListRow(
                    key: const ValueKey('bring back'),
                    title: const Text('Bring them back'),
                    role: GlassRowRole.action,
                    onTap: () => setState(() => _mail = [..._letters]),
                    brightness: b,
                  ),
              ],
            ),
          ),
          _Tile(
            'Choosing several rows',
            'Tap Edit and draw a finger along the circles, back and forth and past the end; or go over the rows with two fingers.',
            (photo) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _inBag.isEmpty
                              ? 'Nothing chosen'
                              : '${_inBag.length} chosen',
                        ),
                      ),
                      GlassButton(
                        onPressed: () => setState(() {
                          _packing = !_packing;
                          if (!_packing) _inBag = const {};
                        }),
                        brightness: b,
                        child: Text(_packing ? 'Done' : 'Edit'),
                      ),
                    ],
                  ),
                ),
                GlassClipRSuperellipse(
                  borderRadius: BorderRadius.circular(look.corner),
                  child: SizedBox(
                    height: 340,
                    child: RawListSelection<String>(
                      values: _packed,
                      selected: _inBag,
                      multiple: true,
                      editing: _packing,
                      onEditingChanged: (on) => setState(() => _packing = on),
                      onChanged: (now) => setState(() => _inBag = now),
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          GlassListSection(
                            margin: EdgeInsets.zero,
                            brightness: b,
                            children: [
                              for (final thing in _packed)
                                RawListSelectionItem<String>(
                                  key: ValueKey(thing),
                                  value: thing,
                                  builder: (context, row) => GlassListRow(
                                    title: Text(thing),
                                    focusNode: row.focusNode,
                                    onTap: row.editing ? row.press : () {},
                                    brightness: b,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            'Choosing photographs',
            'With a mouse, press beside a photograph and draw a frame over some; with Shift or Command it adds and takes away. With a finger, tap Select and go sideways over them. The arrow keys go from one to the next.',
            wide: true,
            (photo) => PhotographsTrial(brightness: b),
          ),
          _Tile(
            'Pull to refresh',
            'Pull the list down past its top until the spinner turns, and it fetches.',
            (photo) => GlassClipRSuperellipse(
              borderRadius: BorderRadius.circular(look.corner),
              child: SizedBox(
                height: 280,
                child: GlassRefreshControl(
                  onRefresh: () async {
                    await Future<void>.delayed(const Duration(seconds: 2));
                    if (mounted) setState(() => _fetched++);
                  },
                  brightness: b,
                  child: ListView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    children: [
                      GlassListSection(
                        margin: EdgeInsets.zero,
                        brightness: b,
                        children: [
                          GlassListRow(
                            title: const Text('Fetched'),
                            additionalInfo: Text(
                              _fetched == 1 ? 'once' : '$_fetched times',
                            ),
                            brightness: b,
                          ),
                          for (final (who, what) in _letters)
                            GlassListRow(
                              title: Text(who),
                              subtitle: Text(what),
                              brightness: b,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _Tile(
            'Empty state',
            'What a list shows with nothing in it: a large grey picture, a title, words, and an action.',
            (photo) => _card(
              look,
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 300),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: GlassEmptyState(
                      icon: const _Icon(_Glyph.photo),
                      title: const Text('No Walks'),
                      description: const Text('Walks you save show here.'),
                      actions: [
                        GlassEmptyStateAction(
                          label: 'Plan a Walk',
                          onPressed: () {},
                        ),
                      ],
                      brightness: b,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _Tile(
            'Rows that open',
            'The arrow opens what is inside; so do the arrow keys.',
            (_) => _card(
              look,
              const OpenRowsTrial(),
              padding: const EdgeInsets.all(0),
            ),
            wide: true,
            stage: false,
          ),
          _Tile(
            'Board',
            'Drag a card to another column; with the keyboard, Space picks it up.',
            (_) => _card(
              look,
              const BoardTrial(),
              padding: const EdgeInsets.all(20),
            ),
            wide: true,
            stage: false,
          ),
        ];
      case _Group.charts:
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        Widget framed(Widget chart, {double height = 260}) => _card(
          look,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          SizedBox(height: height, child: chart),
        );
        return [
          _Tile(
            'Bar chart',
            'A week of walking and running, stacked; touch or drag to read a bar.',
            (photo) => framed(
              GlassBarChart(
                semanticLabel: 'Steps by day',
                categories: days,
                series: const [
                  GlassChartSeries(
                    label: 'Walking',
                    values: [5200, 8400, 6100, 7300, 9100, 12400, 4300],
                  ),
                  GlassChartSeries(
                    label: 'Running',
                    values: [0, 2100, 0, 3200, 0, 4800, 1500],
                  ),
                ],
                enabled: !_offs.contains('bars'),
                brightness: b,
              ),
            ),
            off: 'bars',
          ),
          _Tile(
            'Scrolling bar chart',
            'A month of days with a week in view; tap a bar to read it.',
            (photo) => framed(
              GlassBarChart(
                semanticLabel: 'Minutes outside by day',
                categories: [for (var day = 1; day <= 30; day++) '$day'],
                series: [
                  GlassChartSeries(
                    label: 'Minutes outside',
                    values: [
                      for (var day = 1; day <= 30; day++)
                        (40 + 35 * math.sin(day / 3) + 4 * (day % 5))
                            .roundToDouble(),
                    ],
                  ),
                ],
                visibleCount: 7,
                initialCategory: 23,
                brightness: b,
              ),
            ),
          ),
          _Tile(
            'Line chart',
            'Two cities through a year, each value marked; drag along a line to read the nearest value.',
            (photo) => framed(
              GlassLineChart(
                semanticLabel: 'Highest temperature by month',
                categories: months,
                series: const [
                  GlassChartSeries(
                    label: 'Lisbon',
                    values: [15, 16, 18, 20, 22, 26, 28, 28, 27, 23, 18, 15],
                  ),
                  GlassChartSeries(
                    label: 'Hobart',
                    values: [22, 22, 20, 17, 15, 12, 12, 13, 15, 17, 19, 21],
                  ),
                ],
                showSymbols: true,
                includesZero: false,
                enabled: !_offs.contains('line'),
                brightness: b,
              ),
            ),
            off: 'line',
          ),
          _Tile(
            'Area chart',
            'The area under one line.',
            (photo) => framed(
              GlassLineChart(
                semanticLabel: 'Visitors by month',
                categories: months,
                series: const [
                  GlassChartSeries(
                    label: 'Visitors',
                    values: [
                      120,
                      140,
                      210,
                      380,
                      520,
                      760,
                      940,
                      910,
                      640,
                      400,
                      210,
                      160,
                    ],
                  ),
                ],
                showArea: true,
                brightness: b,
              ),
            ),
          ),
          _Tile(
            'Sparkline',
            'A small line beside a number, plain and with its area.',
            (photo) => _card(
              look,
              Column(
                children: [
                  for (final (name, values, area) in const [
                    (
                      'Heart rate',
                      <double>[62, 64, 61, 66, 70, 68, 65, 63],
                      false,
                    ),
                    (
                      'Sleep',
                      <double>[6.5, 7.2, 6.8, 7.9, 7.4, 8.1, 7.6, 7.8],
                      true,
                    ),
                    (
                      'Weight',
                      <double>[71.4, 71.2, 71.3, 70.9, 70.8, 70.6, 70.7, 70.4],
                      false,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      // At large text the line goes under the name and its number, as a list row's detail does, so neither breaks.
                      child: Builder(
                        builder: (context) {
                          final line = SizedBox(
                            width: 110,
                            height: 32,
                            child: GlassSparkline(
                              semanticLabel: name,
                              values: values,
                              showArea: area,
                              brightness: b,
                            ),
                          );
                          final words = [
                            Expanded(
                              child: Text(
                                name,
                                style: TextStyle(color: look.ink),
                              ),
                            ),
                            if (!look.big) line,
                            SizedBox(
                              width: look.big ? null : 52,
                              child: Text(
                                values.last.toString(),
                                textAlign: TextAlign.end,
                                softWrap: false,
                                style: TextStyle(color: look.second),
                              ),
                            ),
                          ];
                          if (!look.big) {
                            return Row(spacing: 16, children: words);
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Row(spacing: 16, children: words),
                              SizedBox(
                                width: double.infinity,
                                height: 40,
                                child: line.child,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          _Tile(
            'Pie and donut chart',
            'Spending as slices; touch and hold one to see its name and amount in the hole.',
            (photo) {
              const spend = [
                GlassPieSlice(label: 'Rent', value: 1200),
                GlassPieSlice(label: 'Food', value: 600),
                GlassPieSlice(label: 'Travel', value: 450),
                GlassPieSlice(label: 'Fun', value: 250),
                GlassPieSlice(label: 'Other', value: 150),
              ];
              // Amounts in the reader's digits, grouped: $2,650.
              const money = RawChartValueFormat(
                prefix: r'$',
                fractionDigits: 0,
              );
              return framed(
                GlassPieChart(
                  semanticLabel: 'Spending this month',
                  innerRadius: .618,
                  angularInset: 1.5,
                  cornerRadius: 5,
                  slices: spend,
                  valueFormat: money,
                  enabled: !_offs.contains('pie'),
                  centerBuilder: (context, i) {
                    final (name, value) = i == null
                        ? ('Total', spend.fold(0.0, (sum, s) => sum + s.value))
                        : (spend[i].label, spend[i].value);
                    // Large text shrinks to the hole rather than spill out of it.
                    return FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: TextStyle(fontSize: 13, color: look.second),
                          ),
                          Text(
                            money.format(
                              value,
                              RawWidgetsLocalizations.of(context),
                            ),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: look.ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  brightness: b,
                ),
                height: 300,
              );
            },
            off: 'pie',
          ),
          _Tile(
            'Scatter chart',
            'Walkers and runners by height and stride; touch and hold to read the nearest point.',
            (photo) => framed(
              GlassScatterChart(
                semanticLabel: 'Height and stride',
                includesZero: false,
                valueFormat: const RawChartValueFormat(suffix: ' cm'),
                series: const [
                  GlassChartSeries(
                    label: 'Walkers',
                    x: [152, 158, 163, 167, 171, 176, 181, 186],
                    values: [61, 64, 66, 69, 70, 73, 76, 78],
                  ),
                  GlassChartSeries(
                    label: 'Runners',
                    x: [155, 160, 166, 170, 174, 179, 184, 189],
                    values: [92, 97, 103, 106, 110, 114, 119, 123],
                  ),
                ],
                brightness: b,
              ),
              height: 280,
            ),
          ),
          _Tile(
            'Heatmap',
            'Busy hours as colour, pale to the accent; touch and hold a cell to read it.',
            (photo) => framed(
              GlassHeatmap(
                semanticLabel: 'Busy hours by day',
                rowLabels: days,
                columnLabels: const ['8', '10', '12', '14', '16', '18', '20'],
                values: [
                  for (var day = 0; day < 7; day++)
                    [
                      for (var hour = 0; hour < 7; hour++)
                        (2 +
                                6 *
                                    math.sin((hour + 1) / 2.4) *
                                    (day >= 5 ? 1.4 : 1) +
                                (day + hour) % 3)
                            .roundToDouble(),
                    ],
                ],
                brightness: b,
              ),
              height: 300,
            ),
          ),
        ];
      case _Group.display:
        final green = look.dark
            ? const Color(0xFF30D158)
            : const Color(0xFF34C759);
        final menu = [
          GlassMenuItem(label: 'Copy', onPressed: () {}),
          GlassMenuItem(label: 'Reply', onPressed: () {}),
        ];
        Widget bubble(
          String words,
          RawChatSide side,
          RawChatRunPosition position, {
          RawChatStatus? status,
          VoidCallback? onRetry,
        }) => GlassChatBubble(
          side: side,
          // English on a right-to-left page: marks keep its punctuation at its end.
          text: look.rtl ? '\u200E$words\u200E' : words,
          position: position,
          sender: side == RawChatSide.incoming ? 'Mira' : null,
          status: status,
          onRetry: onRetry,
          menu: menu,
          brightness: b,
        );
        return [
          _Tile(
            'Avatar',
            'A photograph or initials with a dot for who is here, and a group that counts the rest.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      GlassAvatar(
                        initials: 'MO',
                        color: const Color(0xFF0088FF),
                        size: 44,
                        presenceColor: green,
                        onPressed: () {},
                        semanticLabel: 'Mira Okafor, online',
                        brightness: b,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mira Okafor',
                              style: TextStyle(color: look.ink),
                            ),
                            Text(
                              'Online',
                              style: TextStyle(
                                fontSize: 13,
                                color: look.second,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  GlassAvatarGroup(
                    semanticLabel: 'Tomás, Ines, Jon, Ana, Kai and 3 more',
                    brightness: b,
                    children: [
                      for (final (name, initials, hue) in const [
                        ('meadow', 'TB', null),
                        ('cliffs', 'IR', null),
                        ('night', 'JK', null),
                        (null, 'AL', Color(0xFF34C759)),
                        (null, 'KS', Color(0xFFFF8D28)),
                        (null, 'EV', null),
                        (null, 'RN', null),
                        (null, 'OP', null),
                      ])
                        GlassAvatar(
                          image: name == null
                              ? null
                              : AssetImage('assets/$name.jpg'),
                          initials: initials,
                          color: hue,
                          brightness: b,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Link',
            'Words in the accent that open something, on their own or in running text.',
            (photo) {
              final go = _offs.contains('link') ? null : () {};
              return _card(
                look,
                padding: const EdgeInsets.all(18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: TextStyle(color: look.ink),
                        children: [
                          const TextSpan(text: 'Read the '),
                          GlassLinkSpan(
                            text: 'trail notes',
                            onPressed: go,
                            brightness: b,
                          ),
                          const TextSpan(text: ' before you go, or see the '),
                          GlassLinkSpan(
                            text: 'map',
                            onPressed: go,
                            brightness: b,
                          ),
                          // English on a right-to-left page: a mark keeps the full stop at its end.
                          TextSpan(
                            text: look.rtl
                                ? ' for parking.\u200E'
                                : ' for parking.',
                          ),
                        ],
                      ),
                    ),
                    GlassLink(
                      onPressed: go,
                      brightness: b,
                      child: const Text('How glass works'),
                    ),
                  ],
                ),
              );
            },
            stage: false,
            off: 'link',
          ),
          _Tile(
            'Key cap',
            'A shortcut’s keys, each on a small cap that sinks while the keys are held.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                spacing: 12,
                children: [
                  for (final (words, shortcut) in [
                    ('Search', commandWith(LogicalKeyboardKey.keyK)),
                    ('New note', commandWith(LogicalKeyboardKey.keyN)),
                    (
                      'Close all',
                      commandWith(LogicalKeyboardKey.keyW, shift: true),
                    ),
                  ])
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Text(words, style: TextStyle(color: look.ink)),
                        ),
                        GlassShortcut(activator: shortcut, brightness: b),
                      ],
                    ),
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Text(
                          'Close the sheet',
                          style: TextStyle(color: look.ink),
                        ),
                      ),
                      _EscCap(brightness: b),
                    ],
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Timeline',
            'Moments down a line, what has passed in the accent and what is to come as rings.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  GlassTimeline(
                    index: _now == 4 ? null : _now,
                    brightness: b,
                    entries: [
                      for (final (time, what) in const [
                        ('08:10', 'Left the hut'),
                        ('11:40', 'Summit'),
                        ('14:00', 'Lake'),
                        ('16:30', 'Bus home'),
                      ])
                        GlassTimelineEntry(time: Text(time), title: Text(what)),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GlassButton(
                      onPressed: () => setState(() => _now = (_now + 1) % 5),
                      brightness: b,
                      child: Text(_now == 4 ? 'Start again' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Chat bubble',
            'Mine in the accent and theirs in grey; hold one for its menu.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  bubble(
                    'Are you on the ridge yet?',
                    RawChatSide.incoming,
                    RawChatRunPosition.single,
                  ),
                  const SizedBox(height: 9),
                  bubble(
                    'Nearly. The last mile is steep.',
                    RawChatSide.outgoing,
                    RawChatRunPosition.first,
                    status: RawChatStatus.delivered,
                  ),
                  const SizedBox(height: 3),
                  // Sent again, the last joins the run, and only it says Delivered.
                  bubble(
                    'See you at the lookout.',
                    RawChatSide.outgoing,
                    _sent ? RawChatRunPosition.middle : RawChatRunPosition.last,
                    status: _sent ? null : RawChatStatus.delivered,
                  ),
                  SizedBox(height: _sent ? 3 : 9),
                  bubble(
                    'Bring water.',
                    RawChatSide.outgoing,
                    _sent ? RawChatRunPosition.last : RawChatRunPosition.single,
                    status: _sent
                        ? RawChatStatus.delivered
                        : RawChatStatus.failed,
                    onRetry: () => setState(() => _sent = true),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Composer',
            'Write and send: Return sends on a keyboard and Shift-Return starts a new line; the field grows with the words, at the foot of a conversation up to the bar at the top, here up to six lines. + attaches a photo, its × takes it away.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.symmetric(vertical: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, words) in _written.indexed)
                    Padding(
                      padding: EdgeInsets.fromLTRB(14, i == 0 ? 0 : 3, 14, 0),
                      child: bubble(
                        words,
                        RawChatSide.outgoing,
                        _written.length == 1
                            ? RawChatRunPosition.single
                            : i == 0
                            ? RawChatRunPosition.first
                            : i == _written.length - 1
                            ? RawChatRunPosition.last
                            : RawChatRunPosition.middle,
                        status: i == _written.length - 1
                            ? RawChatStatus.delivered
                            : null,
                      ),
                    ),
                  const SizedBox(height: 14),
                  GlassComposer(
                    hintText: _attached ? 'Add comment or Send' : 'Message',
                    maxLines: 6,
                    onAdd: () => setState(() => _attached = true),
                    attachments: [
                      if (_attached)
                        GlassComposerAttachment(
                          semanticLabel: 'Photo',
                          onRemove: () => setState(() => _attached = false),
                          child: Image.asset(
                            'assets/meadow.jpg',
                            height: 155,
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                    onSend: (words) => setState(() {
                      _written = [
                        ..._written,
                        if (_attached) 'Photo',
                        if (words.isNotEmpty) words,
                      ];
                      _attached = false;
                    }),
                    brightness: b,
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Banner',
            'A notice under the bar with an action and a close button; the rows move to make room.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.symmetric(vertical: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassBanner(
                    visible: _update,
                    icon: const _Icon(_Glyph.bell),
                    message: Text(
                      _ltr(look, 'A new version of Places is ready.'),
                    ),
                    actionLabel: const Text('Update'),
                    onAction: () => setState(() {
                      _update = false;
                      _updated = true;
                    }),
                    onClose: () => setState(() => _update = false),
                    brightness: b,
                  ),
                  for (final place in _places.take(3))
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      child: Text(place, style: TextStyle(color: look.ink)),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      children: [
                        Text(
                          _updated ? _ltr(look, 'Places is up to date.') : '',
                          style: TextStyle(
                            fontSize: look.note,
                            color: look.second,
                          ),
                        ),
                        GlassButton(
                          onPressed: _update
                              ? null
                              : () => setState(() {
                                  _update = true;
                                  _updated = false;
                                }),
                          brightness: b,
                          child: const Text('Show it again'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Card',
            'Content on a plain card; the first opens something when tapped.',
            (photo) => Column(
              spacing: 14,
              children: [
                GlassCard(
                  onPressed: () => setState(() => _opened++),
                  enabled: !_offs.contains('card'),
                  brightness: b,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/meadow.jpg',
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              'Ridge path',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: look.ink,
                              ),
                            ),
                            Text(
                              _ltr(
                                look,
                                _opened == 0
                                    ? '5.8 km · 2 h 10 min'
                                    : 'Opened ${_opened == 1 ? 'once' : '$_opened times'}',
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                color: look.second,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _ltr(
                                look,
                                'Along the ridge to the lookout, with a steep last mile.',
                              ),
                              style: TextStyle(
                                fontSize: look.note,
                                color: look.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GlassCard(
                  brightness: b,
                  child: Text(
                    _ltr(
                      look,
                      'The car park fills by nine on a fine weekend; the bus from the station is quicker.',
                    ),
                    style: TextStyle(color: look.ink),
                  ),
                ),
              ],
            ),
            off: 'card',
          ),
          _Tile(
            'Concentric corners',
            'The picture and the buttons follow the corners of their card, the farther in the less round.',
            (photo) => _with(
              _inset,
              (inset) => Column(
                spacing: 18,
                children: [
                  GlassCard(
                    brightness: b,
                    padding: EdgeInsets.all(inset),
                    child: Column(
                      spacing: 8,
                      children: [
                        GlassConcentricClip(
                          minimum: 10,
                          child: Image.asset(
                            'assets/cliffs.jpg',
                            width: double.infinity,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Row(
                          spacing: 8,
                          children: [
                            for (final words in ['Save', 'Share'])
                              Expanded(
                                child: GlassButton(
                                  onPressed: () {},
                                  shape: const GlassShape.concentric(
                                    minimum: 10,
                                    uniform: true,
                                  ),
                                  brightness: b,
                                  child: Text(words),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GlassSlider(
                    value: inset,
                    min: 0,
                    max: 18,
                    onChanged: (v) => _inset.value = v,
                    brightness: b,
                    semanticLabel: 'Distance to the card’s sides',
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Stat',
            'A key figure with its trend over the week; the second is a cost, so less is good.',
            (photo) => Column(
              spacing: 14,
              children: [
                GlassStat(
                  label: 'Steps today',
                  value: '8,412',
                  change: '12 %',
                  trend: RawStatTrend.up,
                  comparison: _ltr(look, 'more than last week'),
                  history: const [5200, 6100, 5800, 7300, 6900, 8100, 8412],
                  historySummary: 'rising all week',
                  onPressed: () {},
                  enabled: !_offs.contains('stat'),
                  brightness: b,
                ),
                GlassStat(
                  label: 'Spent on the trip',
                  value: r'$412',
                  change: r'$38',
                  trend: RawStatTrend.down,
                  increaseIsPositive: false,
                  comparison: _ltr(look, 'less than planned'),
                  footnote: _ltr(look, 'Updated 5 min ago'),
                  enabled: !_offs.contains('stat'),
                  brightness: b,
                ),
              ],
            ),
            off: 'stat',
          ),
          _Tile(
            'Tag',
            'Words on a capsule of the accent; the cross removes one.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in _tags)
                        GlassTag(
                          label: Text(tag),
                          deleteLabel: 'Remove $tag',
                          onDeleted: tag == 'Autumn'
                              ? null
                              : () => setState(() => _tags.remove(tag)),
                          enabled: !_offs.contains('tags'),
                          brightness: b,
                        ),
                    ],
                  ),
                  GlassButton(
                    onPressed: _tags.length == _allTags.length
                        ? null
                        : () => setState(() => _tags = [..._allTags]),
                    brightness: b,
                    child: const Text('Put them back'),
                  ),
                ],
              ),
            ),
            stage: false,
            off: 'tags',
          ),
          _Tile(
            'Description list',
            'Terms and their details in rows; at the largest text sizes each detail goes under its term.',
            (photo) => GlassDescriptionList(
              margin: EdgeInsets.zero,
              header: const Text('The path'),
              items: const [
                GlassDescription(term: Text('Length'), detail: Text('5.8 km')),
                GlassDescription(term: Text('Climb'), detail: Text('412 m')),
                GlassDescription(
                  term: Text('Surface'),
                  detail: Text('Earth and boardwalk'),
                ),
                GlassDescription(term: Text('Dogs'), detail: Text('On a lead')),
              ],
              brightness: b,
            ),
            stage: false,
          ),
          _Tile(
            'Carousel',
            'A row of pictures that turns a page at a time, by a swipe, its buttons, the arrow keys or the dots.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.symmetric(vertical: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  GlassCarousel(
                    itemCount: 3,
                    itemBuilder: (context, i) => Image.asset(
                      'assets/${const ['meadow', 'cliffs', 'night'][i]}.jpg',
                      fit: BoxFit.cover,
                    ),
                    titleBuilder: (context, i) => Text(
                      const ['Ridge path', 'Coast walk', 'Night market'][i],
                    ),
                    onPageChanged: (page) => setState(() => _walk = page),
                    semanticLabel: 'Walks',
                    brightness: b,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      'Page ${_walk + 1}',
                      style: TextStyle(fontSize: 13, color: look.second),
                    ),
                  ),
                ],
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Picture viewer',
            'A picture opens out of its small one, to turn, zoom and pull away.',
            (_) => _card(
              look,
              const ViewerTrial(),
              padding: const EdgeInsets.all(0),
            ),
            wide: false,
            stage: false,
          ),
        ];
      case _Group.overlays:
        return [
          _Tile(
            'Hover card',
            'Rest the pointer on the name, or hold it, and its card comes out of it.',
            (photo) => _card(
              look,
              padding: const EdgeInsets.all(18),
              Text.rich(
                TextSpan(
                  style: TextStyle(color: look.ink),
                  children: [
                    const TextSpan(text: 'Up on '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GlassHoverCard(
                        brightness: b,
                        kind: k,
                        onPressed: () {},
                        content: (context) => SizedBox(
                          width: 240,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  'Hurricane Ridge',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: look.ink,
                                  ),
                                ),
                                Text(
                                  '1,598 m. The road is open from dawn to dusk.',
                                  style: TextStyle(
                                    fontSize: look.note,
                                    color: look.second,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // A span scales what is in it already.
                        child: const Text(
                          'Hurricane Ridge',
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                    ),
                    TextSpan(text: look.rtl ? ' at dawn.\u200E' : ' at dawn.'),
                  ],
                ),
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Tour',
            'A walk over the parts of a screen, one tip at a time.',
            (photo) => GlassTour(
              index: _step,
              onChanged: (step) => setState(() => _step = step),
              brightness: b,
              steps: [
                GlassTourStep(
                  target: _tourRating,
                  title: 'Rate the walk',
                  message: 'Tap a star or slide along them.',
                ),
                GlassTourStep(
                  target: _tourLink,
                  title: 'Read the notes',
                  message: 'All about the path, before you go.',
                ),
                GlassTourStep(
                  target: _tourStart,
                  title: 'Start again',
                  message: 'The tour runs as often as you like.',
                ),
              ],
              child: _card(
                look,
                padding: const EdgeInsets.all(18),
                Column(
                  spacing: 14,
                  children: [
                    KeyedSubtree(
                      key: _tourRating,
                      child: GlassRating(
                        value: 3,
                        onChanged: (_) {},
                        size: 20,
                        brightness: b,
                        semanticLabel: 'Walk rating',
                      ),
                    ),
                    KeyedSubtree(
                      key: _tourLink,
                      child: GlassLink(
                        onPressed: () {},
                        brightness: b,
                        child: const Text('Trail notes'),
                      ),
                    ),
                    KeyedSubtree(
                      key: _tourStart,
                      child: GlassButton(
                        onPressed: () => setState(() => _step = 0),
                        brightness: b,
                        child: const Text('Start the tour'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            stage: false,
          ),
          _Tile(
            'Popover',
            'Comes out of what it points at; the second is placed by its caller, without a tail.',
            (photo) => Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                GlassPopover(
                  open: _popover,
                  onOpenChanged: (open) => setState(() => _popover = open),
                  brightness: b,
                  semanticLabel: 'About this walk',
                  content: (context) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Text(
                      'Three walks, twelve photographs',
                      style: TextStyle(color: look.ink),
                    ),
                  ),
                  child: GlassButton(
                    onPressed: () => setState(() => _popover = !_popover),
                    kind: k,
                    brightness: b,
                    child: Text('With a tail', style: _words(look, photo)),
                  ),
                ),
                GlassPopover(
                  open: _placed,
                  onOpenChanged: (open) => setState(() => _placed = open),
                  brightness: b,
                  semanticLabel: 'Placed above',
                  place: (anchor, glass, room) {
                    final left = (anchor.center.dx - glass.width / 2)
                        .clamp(
                          room.left,
                          math.max(room.left, room.right - glass.width),
                        )
                        .toDouble();
                    final top = anchor.top - 12 - glass.height < room.top
                        ? anchor.bottom + 12
                        : anchor.top - 12 - glass.height;
                    return (
                      topLeft: Offset(left, top),
                      growsFrom: anchor.center,
                    );
                  },
                  content: (context) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Text(
                      'Placed above its button',
                      style: TextStyle(color: look.ink),
                    ),
                  ),
                  child: GlassButton(
                    onPressed: () => setState(() => _placed = !_placed),
                    kind: k,
                    brightness: b,
                    child: Text('Placed', style: _words(look, photo)),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            'Sheet',
            'Comes up from the bottom, or as a card on a wide screen; pull it away. Its height can be set while it is open.',
            (photo) => _card(
              look,
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  GlassSegmentedControl<double>(
                    value: _sheetHeight,
                    onChanged: (height) =>
                        setState(() => _sheetHeight = height),
                    brightness: b,
                    semanticLabel: 'Height',
                    children: {
                      280: const Text('280 points'),
                      .5: const Text('Half'),
                      1: const Text('Full'),
                    },
                  ),
                  for (final (label, on, change) in [
                    (
                      'The page answers up to half',
                      _pageAnswers,
                      (bool on) => _pageAnswers = on,
                    ),
                    (
                      'Only Done closes it',
                      _sheetStays,
                      (bool on) => _sheetStays = on,
                    ),
                  ])
                    MergeSemantics(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(label, style: _words(look, photo)),
                          ),
                          const SizedBox(width: 12),
                          GlassSwitch(
                            value: on,
                            onChanged: (on) => setState(() => change(on)),
                            brightness: b,
                            semanticLabel: label,
                          ),
                        ],
                      ),
                    ),
                  GlassButton(
                    onPressed: () => setState(() => _sheet = true),
                    kind: k,
                    brightness: b,
                    child: Text('Open a sheet', style: _words(look, photo)),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
            ),
            stage: false,
          ),
          _Tile(
            'Toast',
            'Comes out of the button that caused it, and goes back into it on Undo.',
            (photo) => GlassToastAnchor(
              tag: 'archive',
              child: Builder(
                builder: (context) => GlassButton(
                  onPressed: () => GlassToaster.show(
                    context,
                    RawToast(
                      id: 'archive${_toasts++}',
                      message: 'Archived',
                      actionLabel: 'Undo',
                      onAction: () {},
                    ),
                    from: 'archive',
                  ),
                  kind: k,
                  brightness: b,
                  icon: _Icon(
                    _Glyph.trash,
                    color: look.lightOn(photo) ? const Color(0xFFFFFFFF) : null,
                  ),
                  child: Text('Archive', style: _words(look, photo)),
                ),
              ),
            ),
          ),
          _Tile(
            'Glass that opens out of a button',
            'The glass a menu is made of, with rows of its own.',
            (photo) => GlassUnfold(
              open: _unfold,
              onOpenChanged: (open) => setState(() => _unfold = open),
              kind: _unfold ? GlassKind.regular : k,
              brightness: b,
              semanticLabel: 'Share',
              content: (context) => SizedBox(
                width: 240,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: GlassRows(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final what in const [
                          'Copy link',
                          'Send a copy',
                          'Add to album',
                        ])
                          GlassRow(
                            onTap: () => setState(() => _unfold = false),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: look.desk ? 5 : 11,
                              ),
                              child: Text(
                                what,
                                style: TextStyle(color: look.ink),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              child: Padding(
                padding: look.desk
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 5)
                    : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    _Icon(_Glyph.share, color: _glassInk(look, photo)),
                    Text(
                      'Share',
                      style: TextStyle(color: _glassInk(look, photo)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ];
      case _Group.assistant:
        return [
          for (final (name, note, part, wide) in const [
            (
              'Swap',
              'One thing turns into another where it stands: a sign is replaced, words cross.',
              SwapTrial(),
              false,
            ),
            (
              'Counter',
              'Only the digits that change roll, up as the number grows and down as it falls.',
              CounterTrial(),
              false,
            ),
            (
              'Animated rows',
              'Rows come, go and move; the circle takes one out.',
              RowsTrial(),
              false,
            ),
            (
              'Arriving text',
              'New words clear out of a blur, and the rest stands still.',
              ArrivingTrial(),
              false,
            ),
            (
              'Follow the end',
              'Stays at the newest message until you scroll up; the round key goes back.',
              FollowTrial(),
              false,
            ),
            (
              'Work mark',
              'Where a piece of work stands, each state in a shape of its own.',
              MarkTrial(),
              false,
            ),
            (
              'Code block',
              'Code to copy, and a change to look through.',
              CodeTrial(),
              false,
            ),
            (
              'Sound bars',
              'A voice message to play and move through, and one being recorded.',
              SoundTrial(),
              false,
            ),
          ])
            _Tile(
              name,
              note,
              (_) => _card(look, part, padding: const EdgeInsets.all(20)),
              wide: wide,
              stage: false,
            ),
        ];
      case _Group.input:
        return [
          _Tile(
            'Device and input',
            'The device decides how the parts look; a finger, a mouse or the keyboard, each time, how they answer.',
            (_) => _card(
              look,
              InputTrial(
                brightness: b,
                kind: k,
                icon: const _Icon(_Glyph.heart),
                photo: _photo[group]!
                    ? AssetImage('assets/${look.dark ? 'night' : 'meadow'}.jpg')
                    : null,
              ),
              padding: const EdgeInsets.all(22),
            ),
            wide: true,
            stage: false,
          ),
        ];
    }
  }

  static final _tabs = [
    for (final (glyph, label) in const [
      (_Glyph.home, 'Today'),
      (_Glyph.grid, 'Places'),
      (_Glyph.drop, 'Glass'),
      (_Glyph.person, 'You'),
    ])
      GlassTab(label: label, icon: _Icon(glyph, size: 26)),
  ];

  List<GlassMenuItem> get _menuItems => [
    GlassMenuItem.icons([
      GlassMenuItem(
        label: 'Share',
        icon: const _Icon(_Glyph.share),
        onPressed: () {},
      ),
      GlassMenuItem(
        label: 'Duplicate',
        icon: const _Icon(_Glyph.plus),
        onPressed: () {},
      ),
      GlassMenuItem(
        label: 'Like',
        icon: const _Icon(_Glyph.heart),
        checked: _liked,
        onPressed: () => setState(() => _liked = !_liked),
      ),
    ]),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const _Icon(_Glyph.list),
      items: [
        for (final album in const ['Holidays', 'Family', 'Work'])
          GlassMenuItem(label: album, onPressed: () {}),
      ],
    ),
    const GlassMenuItem(
      label: 'Rename',
      icon: _Icon(_Glyph.pen),
      onPressed: null,
    ),
    const GlassMenuItem.heading('Show'),
    for (final what in const ['Names', 'Dates'])
      GlassMenuItem(
        label: what,
        checked: _shown.contains(what),
        closeOnActivate: false,
        onPressed: () => setState(
          () => _shown.contains(what) ? _shown.remove(what) : _shown.add(what),
        ),
      ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: 'Delete',
      icon: const _Icon(_Glyph.trash),
      isDestructiveAction: true,
      onPressed: () {},
    ),
  ];

  Widget _count(
    _Look look,
    String name,
    double value,
    ValueChanged<double>? onChanged, {
    double min = 0,
    double max = 12,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            '$name: ${value.toInt()}',
            style: TextStyle(color: look.ink),
          ),
        ),
        GlassStepper(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
          semanticLabel: name,
          brightness: look.brightness,
        ),
      ],
    ),
  );

  // Panes in one group: the drop flows into the pane when they come close.
  Widget _flow(_Look look, bool photo) => SizedBox(
    height: 220,
    child: LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: Listenable.merge([_pane, _drop]),
        builder: (context, _) {
          const pane = Size(200, 116), drop = 64.0;
          Offset keep(Offset at, Size size) => Offset(
            at.dx.clamp(0.0, math.max(0.0, box.maxWidth - size.width)),
            at.dy.clamp(0.0, math.max(0.0, box.maxHeight - size.height)),
          );
          final p = keep(
            _pane.value ?? Offset(box.maxWidth / 2 - pane.width - 6, 20),
            pane,
          );
          final d = keep(
            _drop.value ?? Offset(box.maxWidth / 2 + 40, 120),
            const Size.square(drop),
          );
          final ink = _glassInk(look, photo);
          return GlassGroup(
            spacing: 40,
            child: Stack(
              children: [
                Positioned(
                  left: p.dx,
                  top: p.dy,
                  child: _Grab(
                    onMove: (by) => _pane.value = keep(p + by, pane),
                    child: Glass(
                      kind: look.kind,
                      brightness: look.brightness,
                      shape: const GlassShape.rounded(30),
                      touch: const GlassTouch(),
                      child: SizedBox.fromSize(
                        size: pane,
                        child: Center(
                          child: Text(
                            'Drag me',
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: d.dx,
                  top: d.dy,
                  child: _Grab(
                    onMove: (by) =>
                        _drop.value = keep(d + by, const Size.square(drop)),
                    child: Glass(
                      kind: look.kind,
                      brightness: look.brightness,
                      touch: const GlassTouch(),
                      child: SizedBox.square(
                        dimension: drop,
                        child: _Icon(_Glyph.drop, color: ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );

  // A small screen of its own: a navigation bar with a large title over a list, and a toolbar at the foot.
  Widget _screen(_Look look) {
    final b = look.brightness, k = look.kind;
    GlassBarItem item(_Glyph glyph, String name, VoidCallback? onPressed) =>
        GlassBarItem(
          icon: _Icon(glyph),
          semanticLabel: name,
          onPressed: onPressed,
        );
    return _framed(
      look,
      compact: 520,
      wide: 520,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: ColoredBox(
          color: look.page,
          child: Stack(
            children: [
              ListView.builder(
                controller: _mini,
                padding: const EdgeInsets.only(top: 124, bottom: 110),
                itemCount: 12,
                itemBuilder: (context, i) => i.isEven
                    ? Padding(
                        padding: GlassListSection.marginOf(context)
                            .copyWith(top: 6, bottom: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/${const ['meadow', 'cliffs', 'night'][i ~/ 2 % 3]}.jpg',
                            height: 200,
                            fit: BoxFit.cover,
                            semanticLabel: 'Place ${i ~/ 2 + 1}',
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
                        child: Text(
                          'Place ${i ~/ 2 + 1}, seen on a walk',
                          style: TextStyle(color: look.ink),
                        ),
                      ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GlassNavigationBar(
                  title: const Text('Places'),
                  large: true,
                  controller: _mini,
                  scrollEdgeColor: look.page,
                  brightness: b,
                  leading: [
                    GlassButtonGroup(
                      kind: k,
                      brightness: b,
                      items: [GlassBarItem.back(onPressed: () {})],
                    ),
                  ],
                  trailing: [
                    GlassButtonGroup(
                      kind: k,
                      brightness: b,
                      items: [
                        item(
                          _Glyph.star,
                          _liked ? 'Liked' : 'Like',
                          () => setState(() => _liked = !_liked),
                        ),
                        item(_Glyph.dots, 'More', () {}),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: GlassToolbar(
                  semanticLabel: 'Places',
                  children: [
                    GlassConfirmationDialog(
                      open: _binAsks,
                      onOpenChanged: (open) => setState(() => _binAsks = open),
                      title: 'Remove the last place?',
                      brightness: b,
                      actions: [
                        GlassAlertAction(
                          label: 'Remove Place',
                          isDestructiveAction: true,
                          onPressed: () => setState(
                            () => _places2 = math.max(0, _places2 - 1),
                          ),
                        ),
                        GlassAlertAction(
                          label: 'Cancel',
                          cancel: true,
                          onPressed: () {},
                        ),
                      ],
                      child: GlassButtonGroup(
                        kind: k,
                        brightness: b,
                        items: [
                          item(
                            _Glyph.trash,
                            'Remove a place',
                            _places2 > 0
                                ? () => setState(() => _binAsks = true)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const GlassBarSpacer(),
                    GlassBarStatus(
                      kind: k,
                      brightness: b,
                      child: Text('$_places2 places'),
                    ),
                    const GlassBarSpacer(),
                    GlassButtonGroup(
                      kind: k,
                      brightness: b,
                      items: [
                        item(
                          _Glyph.plus,
                          'Add a place',
                          () => setState(() => _places2++),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A small screen whose bars give way while its page scrolls: the bar at the top hides, the tab bar shrinks, with what is playing and
  // search beside it.
  // A phone's form with a row of buttons over its keyboard. In a desktop browser, where there is none, the frame is a phone's and draws one.
  Widget _overKeys(_Look look) {
    final b = look.brightness, k = look.kind;
    Widget field(String hint) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GlassTextField(hintText: hint),
    );
    final form = Builder(
      builder: (context) => Padding(
        // The page keeps clear of the keyboard and the row on it, so that the field typed in shows over them.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListView(
          // Its first field starts under the bar's soft edge, so that its ring shows whole.
          padding: EdgeInsets.only(top: _underBar(context), bottom: 16),
          children: [
            field('Name'),
            field('Place'),
            for (var i = 1; i <= 6; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Text(
                  'Stop $i',
                  style: TextStyle(color: look.ink, fontSize: 17),
                ),
              ),
            field('Note'),
          ],
        ),
      ),
    );
    return _framed(
      look,
      compact: 520,
      wide: 520,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: GlassDeviceScope(
          device: GlassDevice.mobile,
          child: ColoredBox(
            color: look.page,
            child: _FrameKeys(
              drawn: look.desk,
              dark: look.dark,
              child: Stack(
                children: [
                  GlassKeyboardToolbar(
                    semanticLabel: 'Formatting',
                    items: [
                      GlassButtonGroup(
                        kind: k,
                        brightness: b,
                        items: [
                          GlassBarItem(
                            icon: const Text(
                              'B',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            semanticLabel: 'Bold',
                            onPressed: () {},
                          ),
                          GlassBarItem(
                            icon: const Text(
                              'I',
                              style: TextStyle(
                                fontSize: 19,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            semanticLabel: 'Italic',
                            onPressed: () {},
                          ),
                          GlassBarItem(
                            icon: const _Icon(_Glyph.list),
                            semanticLabel: 'List',
                            onPressed: () {},
                          ),
                        ],
                      ),
                      const GlassBarSpacer(),
                      GlassButtonGroup(
                        kind: k,
                        brightness: b,
                        items: [
                          GlassBarItem(
                            icon: const _Icon(_Glyph.check),
                            semanticLabel: 'Done',
                            onPressed: () =>
                                FocusManager.instance.primaryFocus?.unfocus(),
                          ),
                        ],
                      ),
                    ],
                    child: form,
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: GlassNavigationBar(
                      title: const Text('Walk'),
                      scrollEdgeColor: look.page,
                      brightness: b,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _givingWay(_Look look) {
    final b = look.brightness, k = look.kind;
    return _framed(
      look,
      compact: 560,
      wide: 560,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: ColoredBox(
          color: look.page,
          child: Stack(
            children: [
              ListView.builder(
                controller: _away,
                padding: const EdgeInsets.only(top: 64, bottom: 140),
                itemCount: 40,
                itemBuilder: (context, i) => SizedBox(
                  height: 64,
                  child: Row(
                    children: [
                      const SizedBox(width: 20),
                      SizedBox.square(
                        dimension: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const [_blue, _green, _orange][i % 3],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Walk ${i + 1}',
                        style: TextStyle(color: look.ink, fontSize: 17),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GlassNavigationBar(
                  title: const Text('Walks'),
                  controller: _away,
                  hidesOnScroll: true,
                  scrollEdgeColor: look.page,
                  brightness: b,
                  trailing: [
                    GlassButtonGroup(
                      kind: k,
                      brightness: b,
                      items: [
                        GlassBarItem(
                          icon: const _Icon(_Glyph.plus),
                          semanticLabel: 'Add a walk',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _with(
                  _awayTab,
                  (tab) => GlassTabBar(
                    tabs: _tabs,
                    index: tab,
                    onChanged: (i) => _awayTab.value = i,
                    kind: k,
                    brightness: b,
                    semanticLabel: 'Sections',
                    controller: _away,
                    shrinksOnScroll: true,
                    search: const GlassSearchTab(),
                    accessory: Builder(
                      builder: (context) {
                        final inline =
                            GlassTabBar.accessoryPlaceOf(context) ==
                            GlassAccessoryPlace.inline;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  inline
                                      ? 'Coast path'
                                      : 'Coast path, 4 km of 9',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: look.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const _Icon(_Glyph.drop),
                            ],
                          ),
                        );
                      },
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

  // A little app in a frame: GlassHost, and pages that come in from the side.
  Widget _app(_Look look) => _framed(
    look,
    compact: 320,
    wide: 320,
    child: MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: GlassHost(
        brightness: look.brightness,
        pageColor: look.page,
        textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
        toasts: false,
        // A node of its own: the barrier under its route hides from a screen reader what was painted before it in the same node.
        child: Semantics(
          container: true,
          child: Navigator(
            onGenerateRoute: (settings) => GlassPageRoute<void>(
              settings: settings,
              // The page round it keeps the keyboard; the pages it opens take it.
              requestFocus: false,
              builder: (context) => const _Walks(),
            ),
          ),
        ),
      ),
    ),
  );

  // A screen of its own on the page, as high as what it shows: [compact] on a phone, [wide] on a wider screen. Its edge is drawn, so that
  // it reads as one screen and a swipe from that edge finds it.
  Widget _framed(
    _Look look, {
    required double compact,
    required double wide,
    required Widget child,
  }) {
    const corners = BorderRadius.all(Radius.circular(26));
    return LayoutBuilder(
      builder: (context, box) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: GlassRoundedSuperellipseBorder(
            borderRadius: corners,
            side: BorderSide(
              color: look.dark
                  ? const Color(0xFF48484A)
                  : const Color(0xFFC6C6C8),
            ),
          ),
        ),
        child: GlassClipRSuperellipse(
          borderRadius: corners,
          child: SizedBox(
            height: box.maxWidth < 600 ? compact : wide,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _table(_Look look, {bool? ground}) {
    final rows = [..._stays]
      ..sort((a, b) {
        final c = switch (_sortBy) {
          1 => a.$2.compareTo(b.$2),
          2 => a.$3.compareTo(b.$3),
          _ => a.$1.compareTo(b.$1),
        };
        return _up ? c : -c;
      });
    void sortBy(int column, bool up) => setState(() {
      _sortBy = column;
      _up = up;
    });
    return GlassTable(
      brightness: look.brightness,
      enabled: !_offs.contains('table'),
      background: ground,
      sortColumnIndex: _sortBy,
      sortAscending: _up,
      columns: [
        GlassTableColumn(label: const Text('Place'), onSort: sortBy),
        GlassTableColumn(label: const Text('Country'), onSort: sortBy),
        GlassTableColumn(label: const Text('Nights'), onSort: sortBy),
      ],
      rows: [
        for (final (place, country, nights) in rows)
          GlassTableRow(
            key: ValueKey(place),
            selected: _picked == place,
            onSelectChanged: (on) =>
                setState(() => _picked = on ? place : null),
            cells: [Text(place), Text(country), Text('$nights')],
          ),
      ],
    );
  }

  Widget _sheetContent(BuildContext context) {
    final look = _Look.of(context);
    return DefaultTextStyle.merge(
      style: TextStyle(color: look.ink),
      // With large text it is higher than the lowest height.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 30, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'A sheet',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pull it up to the top or down to put it away; push it up and feel it give.',
            ),
            const SizedBox(height: 22),
            _with(
              _level,
              (level) => GlassSlider(
                value: level,
                onChanged: (v) => _level.value = v,
                brightness: look.brightness,
                semanticLabel: 'Volume',
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: GlassButton(
                onPressed: () => setState(() => _sheet = false),
                tint: _blue,
                brightness: look.brightness,
                size: GlassButtonSize.large,
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The first page of the little app: three walks, each opening a page of its own.
// How far down a page's words start under a GlassNavigationBar: under its buttons, which are 64 high on an iPad and 44 on a phone, where
// they start under the safe area's top; then 12 more.
double _underBar(BuildContext context) =>
    GlassNavigationBar.topOf(context) +
    (MediaQuery.sizeOf(context).shortestSide >= 600
        ? 64
        : GlassBarPlace.top.height) +
    12;

class _Walks extends StatefulWidget {
  const _Walks();

  @override
  State<_Walks> createState() => _WalksState();
}

class _WalksState extends State<_Walks> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context);
    return Stack(
      children: [
        ListView(
          controller: _scroll,
          padding: EdgeInsets.only(top: _underBar(context), bottom: 20),
          children: [
            GlassListSection(
              header: const Text('Walks'),
              brightness: look.brightness,
              children: [
                for (final (name, photo) in const [
                  ('Meadow above the pass', 'meadow'),
                  ('Cliffs at low tide', 'cliffs'),
                  ('Night on the ridge', 'night'),
                ])
                  GlassListRow(
                    title: Text(name),
                    accessory: GlassRowAccessory.chevron,
                    onTap: () => Navigator.of(context).push(
                      GlassPageRoute<void>(
                        builder: (context) => _Walk(name: name, photo: photo),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlassNavigationBar(
            title: const Text('Walks'),
            controller: _scroll,
            scrollEdgeColor: look.page,
            brightness: look.brightness,
          ),
        ),
      ],
    );
  }
}

class _Walk extends StatelessWidget {
  const _Walk({required this.name, required this.photo});

  final String name, photo;

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/$photo.jpg',
            fit: BoxFit.cover,
            semanticLabel: name,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlassNavigationBar(
            title: Text(
              name,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                shadows: [Shadow(blurRadius: 8, color: Color(0x99000000))],
              ),
            ),
            scrollEdge: false,
            brightness: look.brightness,
            leading: [
              GlassButtonGroup(
                kind: look.kind,
                brightness: look.brightness,
                items: [
                  GlassBarItem.back(
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// The tree's files: folders and what is in them.
const _folders = {
  'Walks': ['Coast', 'Hills', 'Route.gpx'],
  'Coast': ['Nazaré', 'Peniche'],
  'Hills': ['Sintra'],
  'Photos': ['Summer', 'Winter'],
};

enum _Glyph {
  plus,
  close,
  star,
  heart,
  share,
  trash,
  pen,
  dots,
  check,
  list,
  dial,
  drop,
  home,
  grid,
  person,
  photo,
  bell,
  search,
  folder,
  file,
}

// Plain line marks on a 24-point grid, in the colour of the icons around them unless given one.
class _Icon extends StatelessWidget {
  const _Icon(this.glyph, {this.color, this.size});

  final _Glyph glyph;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 22;
    return SizedBox.square(
      dimension: MediaQuery.textScalerOf(context).scale(side),
      child: CustomPaint(
        painter: _GlyphPainter(
          glyph,
          color ??
              theme.color ??
              DefaultTextStyle.of(context).style.color ??
              const Color(0xFF000000),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas
      ..translate((size.width - 24 * s) / 2, (size.height - 24 * s) / 2)
      ..scale(s);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (glyph) {
      case _Glyph.plus:
        canvas
          ..drawLine(const Offset(12, 5), const Offset(12, 19), pen)
          ..drawLine(const Offset(5, 12), const Offset(19, 12), pen);
      case _Glyph.close:
        canvas
          ..drawLine(const Offset(7, 7), const Offset(17, 17), pen)
          ..drawLine(const Offset(17, 7), const Offset(7, 17), pen);
      case _Glyph.star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 9.0 : 4.0, a = -math.pi / 2 + i * math.pi / 5;
          final p = Offset(12 + r * math.cos(a), 12.6 + r * math.sin(a));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path..close(), pen);
      case _Glyph.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 19.5)
            ..cubicTo(4, 14, 3.5, 9.5, 5.5, 7)
            ..cubicTo(7.5, 4.6, 10.6, 5, 12, 8)
            ..cubicTo(13.4, 5, 16.5, 4.6, 18.5, 7)
            ..cubicTo(20.5, 9.5, 20, 14, 12, 19.5)
            ..close(),
          pen,
        );
      case _Glyph.share:
        canvas
          ..drawLine(const Offset(12, 3.5), const Offset(12, 14), pen)
          ..drawPath(
            Path()
              ..moveTo(8.5, 7)
              ..lineTo(12, 3.5)
              ..lineTo(15.5, 7),
            pen,
          )
          ..drawPath(
            Path()
              ..moveTo(9, 10)
              ..lineTo(6, 10)
              ..lineTo(6, 20)
              ..lineTo(18, 20)
              ..lineTo(18, 10)
              ..lineTo(15, 10),
            pen,
          );
      case _Glyph.trash:
        canvas
          ..drawLine(const Offset(4.5, 6.5), const Offset(19.5, 6.5), pen)
          ..drawLine(const Offset(9.5, 3.8), const Offset(14.5, 3.8), pen)
          ..drawRRect(
            RRect.fromLTRBR(6.5, 6.5, 17.5, 20.5, const Radius.circular(2)),
            pen,
          );
      case _Glyph.pen:
        canvas.drawPath(
          Path()
            ..moveTo(5, 19)
            ..lineTo(5.6, 15.4)
            ..lineTo(15.5, 5.5)
            ..lineTo(18.5, 8.5)
            ..lineTo(8.6, 18.4)
            ..close(),
          pen,
        );
      case _Glyph.dots:
        for (final x in const [5.5, 12.0, 18.5]) {
          canvas.drawCircle(Offset(x, 12), 1.9, fill);
        }
      case _Glyph.check:
        canvas.drawPath(
          Path()
            ..moveTo(5, 12.5)
            ..lineTo(10, 17.5)
            ..lineTo(19, 7),
          pen,
        );
      case _Glyph.list:
        for (final y in const [6.5, 12.0, 17.5]) {
          canvas
            ..drawCircle(Offset(5.5, y), 1.3, fill)
            ..drawLine(Offset(9.5, y), Offset(19.5, y), pen);
        }
      case _Glyph.dial:
        for (final (y, x) in const [(7.0, 15.0), (12.0, 8.5), (17.0, 13.0)]) {
          canvas
            ..drawLine(Offset(4, y), Offset(20, y), pen)
            ..drawCircle(Offset(x, y), 2.4, fill);
        }
      case _Glyph.drop:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.5)
            ..cubicTo(15.5, 8, 18, 11, 18, 14.3)
            ..arcToPoint(
              const Offset(6, 14.3),
              radius: const Radius.circular(6),
            )
            ..cubicTo(6, 11, 8.5, 8, 12, 3.5)
            ..close(),
          pen,
        );
      case _Glyph.home:
        canvas.drawPath(
          Path()
            ..moveTo(4, 11)
            ..lineTo(12, 4.2)
            ..lineTo(20, 11)
            ..moveTo(6, 9.6)
            ..lineTo(6, 19.5)
            ..lineTo(18, 19.5)
            ..lineTo(18, 9.6),
          pen,
        );
      case _Glyph.grid:
        for (final o in const [
          Offset(4.5, 4.5),
          Offset(13.5, 4.5),
          Offset(4.5, 13.5),
          Offset(13.5, 13.5),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              o & const Size(6, 6),
              const Radius.circular(1.6),
            ),
            pen,
          );
        }
      case _Glyph.person:
        canvas
          ..drawCircle(const Offset(12, 8.2), 3.7, pen)
          ..drawPath(
            Path()
              ..moveTo(4.8, 19.8)
              ..cubicTo(5.6, 15.4, 8.6, 14.2, 12, 14.2)
              ..cubicTo(15.4, 14.2, 18.4, 15.4, 19.2, 19.8),
            pen,
          );
      case _Glyph.photo:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(3.5, 5.5, 20.5, 18.5, const Radius.circular(2.5)),
            pen,
          )
          ..drawCircle(const Offset(9, 10), 1.6, pen)
          ..drawPath(
            Path()
              ..moveTo(4, 17)
              ..lineTo(10, 12.5)
              ..lineTo(14, 15.5)
              ..lineTo(16.5, 13.5)
              ..lineTo(20, 16.5),
            pen,
          );
      case _Glyph.bell:
        canvas
          ..drawPath(
            Path()
              ..moveTo(6, 17)
              ..lineTo(6, 11)
              ..cubicTo(6, 7, 8.5, 4.5, 12, 4.5)
              ..cubicTo(15.5, 4.5, 18, 7, 18, 11)
              ..lineTo(18, 17)
              ..close(),
            pen,
          )
          ..drawLine(const Offset(4.5, 17), const Offset(19.5, 17), pen)
          ..drawLine(const Offset(10.5, 20), const Offset(13.5, 20), pen);
      case _Glyph.search:
        canvas
          ..drawCircle(const Offset(10.5, 10.5), 6, pen)
          ..drawLine(const Offset(15, 15), const Offset(19.5, 19.5), pen);
      case _Glyph.folder:
        canvas.drawPath(
          Path()
            ..moveTo(3, 18)
            ..lineTo(3, 6.5)
            ..quadraticBezierTo(3, 5, 4.5, 5)
            ..lineTo(9, 5)
            ..lineTo(11, 7.5)
            ..lineTo(19.5, 7.5)
            ..quadraticBezierTo(21, 7.5, 21, 9)
            ..lineTo(21, 18)
            ..quadraticBezierTo(21, 19.5, 19.5, 19.5)
            ..lineTo(4.5, 19.5)
            ..quadraticBezierTo(3, 19.5, 3, 18)
            ..close(),
          pen,
        );
      case _Glyph.file:
        canvas
          ..drawPath(
            Path()
              ..moveTo(14, 3)
              ..lineTo(7, 3)
              ..quadraticBezierTo(5.5, 3, 5.5, 4.5)
              ..lineTo(5.5, 19.5)
              ..quadraticBezierTo(5.5, 21, 7, 21)
              ..lineTo(17, 21)
              ..quadraticBezierTo(18.5, 21, 18.5, 19.5)
              ..lineTo(18.5, 7.5)
              ..close(),
            pen,
          )
          ..drawPath(
            Path()
              ..moveTo(14, 3)
              ..lineTo(14, 7.5)
              ..lineTo(18.5, 7.5),
            pen,
          );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}

// English words kept in their order on a right-to-left page: a full stop or a figure stays where it was written.
String _ltr(_Look look, String words) =>
    look.rtl ? '\u200E$words\u200E' : words;

// The Esc key's cap, held while the key is: a cap alone doesn't know the keyboard.
class _EscCap extends StatefulWidget {
  const _EscCap({required this.brightness});

  final Brightness? brightness;

  @override
  State<_EscCap> createState() => _EscCapState();
}

class _EscCapState extends State<_EscCap> {
  bool _held = false;

  bool _key(KeyEvent event) {
    final held = HardwareKeyboard.instance.logicalKeysPressed.contains(
      LogicalKeyboardKey.escape,
    );
    if (held != _held) setState(() => _held = held);
    return false;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlassKeyCap(
    held: _held,
    brightness: widget.brightness,
    child: const Text('Esc'),
  );
}

// Moves [child] by as much as a finger, a mouse or a pen drags it. It takes the drag as the finger comes down, in any direction, so that
// the page under it doesn't scroll instead; two fingers on a trackpad still scroll the page.
class _Grab extends StatefulWidget {
  const _Grab({required this.onMove, required this.child});

  final ValueChanged<Offset> onMove;
  final Widget child;

  @override
  State<_Grab> createState() => _GrabState();
}

class _GrabState extends State<_Grab> {
  bool _held = false;

  void _hold(bool held) => setState(() => _held = held);

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: _held ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
    child: RawGestureDetector(
      gestures: {
        _AtOnce: GestureRecognizerFactoryWithHandlers<_AtOnce>(
          _AtOnce.new,
          (drag) => drag
            ..onStart = ((_) => _hold(true))
            ..onUpdate = ((move) => widget.onMove(move.delta))
            ..onEnd = ((_) => _hold(false))
            ..onCancel = (() => _hold(false)),
        ),
      },
      child: widget.child,
    ),
  );
}

class _AtOnce extends PanGestureRecognizer {
  _AtOnce()
    : super(
        supportedDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      );

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

// The keyboard of the screen in a frame: on a phone what of the real one comes over the frame, in a desktop browser a drawn one that comes up
// while a field in it is typed in (in .27 s, down in .22, as iOS 27.2's), so that what rides on it shows there too.
class _FrameKeys extends StatefulWidget {
  const _FrameKeys({
    required this.drawn,
    required this.dark,
    required this.child,
  });

  final bool drawn, dark;
  final Widget child;

  @override
  State<_FrameKeys> createState() => _FrameKeysState();
}

class _FrameKeysState extends State<_FrameKeys>
    with SingleTickerProviderStateMixin {
  // A phone's keyboard of letters, as high as iOS 27.2's on an iPhone 17 Pro with its suggestions (546 to 874, less the home indicator's 34).
  static const _high = 294.0;

  late final _up = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 270),
    reverseDuration: const Duration(milliseconds: 220),
  );

  // How far the frame's foot stands over the screen's.
  double _below = 0;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focus);
    _up.dispose();
    super.dispose();
  }

  void _focus() {
    final focused = FocusManager.instance.primaryFocus?.context;
    var inside = false;
    if (focused != null &&
        focused.mounted &&
        focused.findAncestorWidgetOfExactType<EditableText>() != null) {
      focused.visitAncestorElements((e) {
        inside = e == context;
        return !inside;
      });
    }
    if (inside) {
      _up.forward();
    } else {
      _up.reverse();
    }
  }

  void _measure(Duration _) {
    final box = context.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !box.hasSize) return;
    final below =
        MediaQuery.sizeOf(context).height -
        box.localToGlobal(Offset(0, box.size.height)).dy;
    if ((below - _below).abs() > .5) setState(() => _below = below);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!widget.drawn) {
      final real = media.viewInsets.bottom;
      if (real > 0) WidgetsBinding.instance.addPostFrameCallback(_measure);
      return MediaQuery(
        data: media.copyWith(
          viewInsets: EdgeInsets.only(bottom: math.max(0, real - _below)),
        ),
        child: widget.child,
      );
    }
    return AnimatedBuilder(
      animation: _up,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_up.value), keys = _high * t;
        return Stack(
          children: [
            MediaQuery(
              data: media.copyWith(viewInsets: EdgeInsets.only(bottom: keys)),
              child: child!,
            ),
            if (keys > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: keys - _high,
                height: _high,
                child: ExcludeSemantics(child: _DrawnKeys(dark: widget.dark)),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

// A plain keyboard of letters, drawn: what stands in for a phone's where there is none.
class _DrawnKeys extends StatelessWidget {
  const _DrawnKeys({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final cap = dark ? const Color(0xFF6C6C70) : const Color(0xFFFFFFFF),
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    Widget key(String letter, {int flex = 1, double size = 22}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cap,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              letter,
              style: TextStyle(color: ink, fontSize: size),
            ),
          ),
        ),
      ),
    );
    Widget line(String letters, {double inset = 0}) => Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(3 + inset, 6, 3 + inset, 6),
        child: Row(
          children: [for (final letter in letters.split('')) key(letter)],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF2C2C2E) : const Color(0xFFD1D3D9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 44, 0, 34),
        child: Column(
          children: [
            line('QWERTYUIOP'),
            line('ASDFGHJKL', inset: 18),
            line('ZXCVBNM', inset: 54),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(3, 6, 3, 6),
                child: Row(
                  children: [
                    key('123', flex: 2, size: 15),
                    key('space', flex: 6, size: 15),
                    key('return', flex: 2, size: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
