import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawCarousel,
        RawCarouselController,
        RawChartValueFormat,
        RawDateRange,
        RawFocusShown,
        RawPlatformScope,
        RawSortDirection,
        RawTreeController,
        RawWidgetsLocalizations,
        rawLoadFonts;

import 'design/theme.dart';

part 'src/detail.dart';
part 'src/mac.dart';
part 'src/projects.dart';
part 'src/settings.dart';
part 'src/tasks.dart';
part 'src/time.dart';
part 'src/today.dart';

/// Stint in the Liquid Glass look, opened from [launch]. Loads the glass and the edition's faces first, so the first frame has them.
Future<Widget> openStintLiquidGlassDesign(StintLaunch launch) async {
  await Future.wait([loadGlass(), _loadFonts()]);
  return StintLiquidGlassDesign(launch: launch);
}

// The faces the edition's text asks for by name, Roboto and Noto Sans Arabic, from its own assets: under the package's name where another app
// embeds it, as the documentation site does, else as the app's own.
Future<void> _loadFonts() async {
  final listed = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
  String asset(String file) {
    final embedded = 'packages/stint_liquid_glass_design/assets/fonts/$file';
    return listed.contains(embedded) ? embedded : 'assets/fonts/$file';
  }

  await rawLoadFonts({
    'Roboto': [
      for (final face in const ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) asset('Roboto-$face.ttf'),
    ],
    'NotoSansArabic': [
      for (final weight in const [400, 700]) asset('NotoSansArabic-$weight.ttf'),
    ],
  });
}

/// Stint, the team planner, as an iPhone app in the Liquid Glass look: a tab bar of glass at the foot, a bar of glass buttons over each
/// page, and the work itself on plain cards over the grouped grey, as iOS keeps content off glass.
class StintLiquidGlassDesign extends StatefulWidget {
  const StintLiquidGlassDesign({this.launch = const StintLaunch(), this.repository, super.key});

  /// What the link asked for: the page, the language, light or dark.
  final StintLaunch launch;

  /// Where the workspace comes from; the launch's when null.
  final StintRepository? repository;

  @override
  State<StintLiquidGlassDesign> createState() => _AppState();
}

/// Blue, the look's own, then the five more of Apple's accent colours, for a host's palette menu.
final _palettes = [for (final palette in sitePalettes) StintPalette(palette.id, palette.swatches.first, label: palette.label)];

class _AppState extends State<StintLiquidGlassDesign> {
  late final c = StintController(widget.repository ?? widget.launch.createRepository(), launch: widget.launch, palettes: _palettes)..refresh();

  // The site's Style chips choose the glass too: the launch's preset, then each one they set. A link's `glass` wins at launch.
  String? _preset;

  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters['glass'] != null) _preset = c.settings.preset;
    c.settings.addListener(_followPreset);
    _followPreset();
  }

  void _followPreset() {
    final preset = c.settings.preset;
    if (preset == _preset) return;
    _preset = preset;
    if (_styleNamed(preset) case final name?) glassStyle.value = name;
  }

  @override
  void dispose() {
    c.settings.removeListener(_followPreset);
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c.settings,
    builder: (context, _) {
      final s = c.settings;
      final asked = switch (s.appearance) {
        Appearance.night => Brightness.dark,
        Appearance.day => Brightness.light,
        Appearance.system => null,
      };
      return WidgetsApp(
        title: 'Stint · Liquid Glass',
        color: const Color(0xFF0088FF),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: StintLanguage.locales,
        locale: s.language.locale,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => GlassPageRoute<T>(settings: settings, builder: builder),
        builder: (context, child) {
          final dark = (asked ?? MediaQuery.platformBrightnessOf(context)) == Brightness.dark;
          // Stint is an iPhone and iPad app wherever it runs: in a browser on a Mac or a PC, phone or wide, it keeps iOS's rules (its touch
          // menus, a press's lens, its scrolling and indicator), and a mouse is answered as an iPad's pointer: nothing marks a part before a
          // press. Its sizes, and with them its menus, are a Mac's in a desktop's wide window ([_mac]).
          return RawPlatformScope(
            platform: TargetPlatform.iOS,
            // The look's scrolling, by the platform in force: a plain WidgetsApp's reads the device's, and a phone in a Mac's browser got
            // the desktop's bar.
            child: ScrollConfiguration(
              behavior: const GlassScrollBehavior(),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  platformBrightness: asked,
                  // Stint writes its times on the 24-hour clock.
                  alwaysUse24HourFormat: true,
                  textScaler: s.scale == null ? MediaQuery.textScalerOf(context) : TextScaler.linear(s.scale!),
                ),
                child: _Sizes(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([glassStyle, glassAmount, glassParts]),
                    // Off glass everywhere but on the main keys, which have settings of their own (see mainKey).
                    builder: (context, _) => GlassSettings(
                      glass: glassParts.value != GlassParts.main,
                      child: GlassHost(
                      brightness: asked,
                      accent: siteAccent(s.accent),
                      style: glassStyles[glassStyle.value],
                      tintAmount: glassAmount.value,
                      color: (_mac(context) ? _Mac.ground : _Ink.ground).of(dark),
                      textStyle: const TextStyle(fontFamily: 'Roboto', fontFamilyFallback: ['NotoSansArabic']),
                      child: StintTapTargets(settings: s, child: child!),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        home: _Workspace(c),
      );
    },
  );
}

/// A Mac's sizes in a desktop's wide window, over the app's routes too; a phone's and an iPad's elsewhere.
class _Sizes extends StatelessWidget {
  const _Sizes({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => _mac(context) ? GlassSizes.desktop(child: child) : GlassSizes.touch(child: child);
}

/// The glass styles by name, from the loosest to the most rigid.
const glassStyles = {
  'Soap bubble': GlassStyle.soapBubble,
  'Default': GlassStyle.standard,
  'Ice': GlassStyle.ice,
};

/// How tinted all glass is, from -1 to 1 as [GlassHost.tintAmount]: the link's `amount`, Apple's Tint Amount slider in per cent (50 its
/// default), else 0.
final glassAmount = ValueNotifier<double>(switch (double.tryParse(Uri.base.queryParameters['amount'] ?? '')) {
  final percent? => percent.clamp(0, 100) / 50 - 1,
  null => 0,
});

/// Which parts are glass, to try one part's own settings: all, only the main keys (Start, Switch and Stop on Today), or all but the
/// tabs, which are as glass is with Reduce Transparency then. The link's `parts` (`?parts=main`, `?parts=tabs`), else all.
enum GlassParts { all, main, tabs }

/// The parts in force, as [GlassParts] says.
final glassParts = ValueNotifier(switch (Uri.base.queryParameters['parts']) {
  'main' => GlassParts.main,
  'tabs' => GlassParts.tabs,
  _ => GlassParts.all,
});

/// [key], one of the main keys: glass also where nothing else is ([GlassParts.main]).
Widget mainKey(Widget key) => GlassSettings(glass: true, child: key);

/// [tabs], the tab bar, its strip or the sidebar of tabs: not glass where [GlassParts.tabs] is in force.
Widget tabsGlass(Widget tabs) => ValueListenableBuilder(
  valueListenable: glassParts,
  builder: (context, parts, child) => GlassSettings(glass: parts == GlassParts.tabs ? false : null, child: child!),
  child: tabs,
);

/// The style in force: the link's `glass` (`?glass=soap`, say: a name of [glassStyles] or the start of one), else the site's preset, else
/// Default.
final glassStyle = ValueNotifier(_styleNamed(Uri.base.queryParameters['glass']) ?? 'Default');

/// The link's `glass` where it names no style: Stint says so once it is up, and shows Default.
final String? unknownGlass = switch (Uri.base.queryParameters['glass']) {
  final asked? when asked.isNotEmpty && _styleNamed(asked) == null => asked,
  _ => null,
};

// Among [glassStyles], the one [asked] names: the same letters, else the only one that starts with them.
String? _styleNamed(String? asked) {
  final want = _letters(asked ?? '');
  if (want.isEmpty) return null;
  final starts = [
    for (final k in glassStyles.keys)
      if (_letters(k).startsWith(want)) k,
  ];
  return starts.where((k) => _letters(k) == want).firstOrNull ?? (starts.length == 1 ? starts.single : null);
}

String _letters(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

/// This edition's own words: the glass styles to try.
extension _GlassStyleWords on StintWords {
  String _say(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  /// The setting's name.
  String get glass => _say('Glass', 'الزجاج', '玻璃', 'Vidrio');

  /// The setting of [GlassParts].
  String get glassParts => _say('Glass on', 'الزجاج في', '玻璃用于', 'Vidrio en');

  /// One of [GlassParts] by its name.
  String glassPartsName(GlassParts parts) => switch (parts) {
    GlassParts.all => _say('Everything', 'كل شيء', '全部', 'Todo'),
    GlassParts.main => _say('Main buttons only', 'الأزرار الرئيسية فقط', '仅主要按钮', 'Solo los botones principales'),
    GlassParts.tabs => _say('All but the tabs', 'كل شيء عدا علامات التبويب', '除标签栏外全部', 'Todo menos las pestañas'),
  };

  /// A style of [glassStyles] by its name there.
  String glassStyleName(String name) => switch (name) {
    'Ice' => _say('Ice', 'جليد', '冰', 'Hielo'),
    'Soap bubble' => _say('Soap bubble', 'فقاعة صابون', '肥皂泡', 'Burbuja'),
    _ => _say('Default', 'افتراضي', '默认', 'Estándar'),
  };
}

/// A colour in light and dark mode.
@immutable
class _Pair {
  const _Pair(this.light, this.dark);
  final Color light, dark;
  Color of(bool dark) => dark ? this.dark : light;
  Color at(BuildContext context) => of(_dark(context));
}

bool _dark(BuildContext context) => MediaQuery.platformBrightnessOf(context) == Brightness.dark;

/// The colours of the page and of what lies on it, from Apple's published system colours.
abstract final class _Ink {
  static const ground = _Pair(Color(0xFFF2F2F7), Color(0xFF000000));
  static const secondary = _Pair(Color(0x993C3C43), Color(0x99EBEBF5));
  static const red = _Pair(Color(0xFFFF383C), Color(0xFFFF4245));
  static const orange = _Pair(Color(0xFFFF8D28), Color(0xFFFF9230));
  static const green = _Pair(Color(0xFF34C759), Color(0xFF30D158));
  static const grey = _Pair(Color(0xFF8E8E93), Color(0xFF8E8E93));

  static Color accent(BuildContext context) => GlassScope.accentOf(context);
}

/// How far a page's parts stand from the sides of the screen, in line with its title and its lists.
EdgeInsets _sides(BuildContext context) => GlassListSection.marginOf(context);

// An iPad's widest window, a 13-inch one on its side: there a form's rows run 20 points in from its edges, with no readable width to keep them
// narrower. In any wider window a page keeps to that width, in the middle.
const _widest = 1376.0;

/// Where the tabs are: on a window from 1024 points wide a sidebar, which Hide Sidebar turns into the strip, as an iPad's tab view with
/// .sidebarAdaptable does; from 600 a strip of names at the top, as an iPad's plain tab view: all of Stint's places are in it, so a sidebar
/// over the page would only say them again; on a phone, and under 600, the bar at the foot.
enum _Tabs { bar, strip, sidebar }

_Tabs _tabsFor(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  if (size.shortestSide < 600 || size.width < 600) return _Tabs.bar;
  if (size.width >= 1024) return _Tabs.sidebar;
  // Where the tabs and Tasks' keys can't both fit along the top, as with the largest text on the narrowest of these windows, the tabs go
  // along the foot, as on a phone: nothing in the bar is cut or covered.
  return context.findAncestorStateOfType<_Desk>()?.topFits(context) ?? true ? _Tabs.strip : _Tabs.bar;
}

class _Workspace extends StatefulWidget {
  const _Workspace(this.c);
  final StintController c;
  @override
  State<_Workspace> createState() => _Desk();
}

class _Desk extends State<_Workspace> {
  StintController get c => widget.c;
  StintWords get w => c.words;

  /// Each page's scroll, which its bar's large title goes up with.
  late final scrolls = {
    for (final p in Place.values)
      p: switch (p) {
        Place.tasks => _ScrollFrom(() => listStart),
        Place.projects => _ScrollFrom(() => math.max(listStart, _scrolledOf(teamScroll))),
        _ => _ScrollFrom(() => listStart),
      },
  };

  /// The team's, Projects' other view. Each of the two starts where the other is, so that the title and the control over both stay in place.
  late final ScrollController teamScroll = _ScrollFrom(() => _scrolledOf(scrolls[Place.projects]!));
  ScrollController get projectsScroll => c.projectView == ProjectView.team ? teamScroll : scrolls[Place.projects]!;

  final detailScroll = ScrollController();
  // The task's Details and Comments: one control over both, so that it moves when the page under it changes.
  final taskViews = GlobalKey(debugLabel: 'task views');
  // The task table's row that Tab comes to.
  final taskRow = ValueNotifier(0);
  final search = TextEditingController();
  final searchFocus = FocusNode();

  /// The parts the tour points at: the timer, the plan, the week and the key to every command.
  final tourTargets = List.generate(4, (i) => GlobalKey(debugLabel: 'tour $i'));

  // The Filters sheet: its own copy of the filters until Apply.
  bool filtersOpen = false;
  TaskFilters sheet = TaskFilters();

  // A wide window's Filters popover, which changes the list as it goes.
  bool filtersShown = false;

  // A wide window's sidebar of tabs, until Hide Sidebar.
  bool sidebarShown = true;

  // The tabs along the top and Tasks' keys, as wide as they were laid out last (until then an iPad's at its usual text size): where the
  // keys and a search field of 240 don't fit beside the tabs, the search folds into a key, as an iPad's does (at 1032
  // points: a key; at 1376: the field).
  double stripWide = 388, keysWide = 158;

  // A task's two views, as wide as they were laid out last.
  double viewsWide = 0;

  // The control over Projects' two views with the gap under it, as high as it was laid out last (until then as at the usual text size): the
  // room both views leave for it.
  double projectViewsHigh = 48;

  // The keys at the end of the bar of the page shown, each as wide as it was laid out last.
  List<double> trailParts = const [];

  // The folded search opened: its field at the end of the bar in place of the tabs and keys, until it is left empty (280 by 44, 10 from the edge).
  bool barSearch = false;

  // A page pushed inside a tab hides the tabs along the top, as an iPad hides a tab bar its pushed page asks to hide: they go at once as
  // the page comes, and come back at once when the page under it is back (gone in the push's first frame, back after the pop).
  bool _pushed = false, _tabsWait = false;
  Timer? _tabsBack;

  // The sheet for a new time entry.
  EntryDraft? entry;
  bool modal = false;

  // The draft as a save left it, while the bar says so under its title.
  TaskDraft? savedDraft;

  // A file just taken off the open task, until it is put back or another task opens: its row in the task's files offers Undo.
  ({String task, Attachment file})? removed;

  // A sheet of choices, and the last one shown, which stays in the sheet as it goes.
  _Choice? choice, shownChoice;

  // What Maya is writing on each task, and the words of the open task's fields.
  final comments = <String, TextEditingController>{};
  final fields = <String, TextEditingController>{};

  /// A timesheet day's fold, so a day the controller opens (the day of an entry just added) unfolds where it stands.
  final dayFolds = <DateTime, ExpansibleController>{};

  // What each project's page has of its own, as two show while one fades into the next: its budget as typed, the focus of that field, which a tap
  // anywhere on its row takes, and where it is scrolled.
  final projectPages = <String, ({BudgetText budget, FocusNode budgetFocus, ScrollController scroll})>{};
  ({BudgetText budget, FocusNode budgetFocus, ScrollController scroll}) ownOf(String project) =>
      projectPages.putIfAbsent(project, () => (budget: BudgetText(c)..showing(project), budgetFocus: FocusNode(), scroll: ScrollController()));

  // The projects under their clients, which open and which chosen; each client's fold in the outline; the page beside them while none is open.
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
  final clientFolds = <String, ExpansibleController>{};
  late final projectScroll = _ScrollFrom(() => listStart);

  // The calendar of the open project's dates, and the stretch picked on it.
  bool datesOpen = false;
  RawDateRange? datesPicked;

  @override
  void initState() {
    super.initState();
    searchFocus.addListener(() {
      if (!searchFocus.hasFocus && search.text.isEmpty && barSearch) setState(() => barSearch = false);
    });
    c.addListener(_drafted);
    PaintingBinding.instance.systemFonts.addListener(_fontArrived);
    if (unknownGlass case final asked?) {
      // ignore: avoid_print
      print('No glass style "$asked": showing Default. Known: ${glassStyles.keys.join(', ')}.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) GlassToaster.show(context, RawToast(message: 'No glass style “$asked”: showing Default'));
      });
    }
  }

  // In a browser a font such as the Chinese one comes after the first frame: what a page measured for its words, as the names of a chart's
  // weeks, is measured again.
  void _fontArrived() => setState(() {});

  void _drafted() {
    if (removed != null && c.draft?.task.id != removed!.task) removed = null;
    final pushed = c.place == Place.tasks && c.draft != null || projectPushed(context);
    if (!pushed) datesOpen = false;
    if (_pushed && !pushed) {
      _tabsBack?.cancel();
      _tabsWait = true;
      _tabsBack = Timer(_turn(context), () => mounted ? setState(() => _tabsWait = false) : null);
    }
    _pushed = pushed;
  }

  // How long one page takes to give way to another.
  Duration _turn(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260);

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontArrived);
    c.removeListener(_drafted);
    _tabsBack?.cancel();
    for (final f in dayFolds.values) {
      f.dispose();
    }
    for (final f in clientFolds.values) {
      f.dispose();
    }
    for (final own in projectPages.values) {
      own.budget.dispose();
      own.budgetFocus.dispose();
      own.scroll.dispose();
    }
    projectTree.dispose();
    projectScroll.dispose();
    for (final s in scrolls.values) {
      s.dispose();
    }
    teamScroll.dispose();
    detailScroll.dispose();
    search.dispose();
    searchFocus.dispose();
    taskRow.dispose();
    _keys.dispose();
    for (final f in [...comments.values, ...fields.values]) {
      f.dispose();
    }
    entry?.dispose();
    super.dispose();
  }

  // Rebuilds the page from the extensions, which can't call setState themselves.
  void redraw(VoidCallback change) => setState(change);

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (modal) return false;
    modal = true;
    String? choice;
    try {
      await showGlassAlert(
        context,
        title: w.dirty,
        message: w.leaveMessage,
        actions: [
          GlassAlertAction(label: w.save, onPressed: () => choice = 'save'),
          GlassAlertAction(label: w.discard, destructive: true, onPressed: () => choice = 'discard'),
          GlassAlertAction(label: w.keepEditing, cancel: true, onPressed: () {}),
        ],
      );
      return mounted && (choice == 'discard' || choice == 'save' && c.saveTask());
    } finally {
      modal = false;
    }
  }

  Future<void> go(Place p) async {
    if (p == c.place && c.draft == null) {
      // A second tap on the open tab takes its page back to the top, as iOS does.
      final scroll = p == Place.projects ? projectsScroll : scrolls[p]!;
      if (scroll.hasClients && scroll.positions.length == 1) {
        unawaited(scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic));
      }
      return;
    }
    if (await mayLeave() && mounted) c.navigate(p);
  }

  Future<void> open(Task t) async {
    if (c.draft?.task.id != t.id && await mayLeave() && mounted) _goIn(() => c.openTask(t));
  }

  // Back to where the task was opened from: Today, a project's page, Tasks.
  Future<void> back() async {
    final id = c.draft?.task.id;
    if (!await mayLeave() || !mounted) return;
    _comeBack(id, () {
      if (_from == Place.tasks) return c.openTask(null);
      c.navigate(_from);
      if (_fromProject case final project?) c.openProject(project);
    });
  }

  void openProject(String id) => _goIn(() => c.openProject(id));
  void closeProject() => _comeBack(c.openedProject, () => c.openProject(null));

  // What a row opens stands in the place of its list. The list comes back where it was, and one who goes in or comes back by keyboard goes on by
  // it: at the back key, then at the row.
  static const _backKey = 'back';
  double _listWas = 0, listStart = 0;
  Object? _leads;

  // Where the task open now was opened from, which its Back goes back to: a place, and the project whose page it was on.
  Place _from = Place.tasks;
  String? _fromProject;

  /// The place chosen in the tabs or the sidebar: where an open task was opened from, its page standing in for that place's.
  Place get shownPlace => c.place == Place.tasks && c.draft != null ? _from : c.place;

  // The scroll of the page that shows.
  ScrollController get _shownScroll => switch (c.place) {
    Place.projects => c.openedProject != null ? projectScroll : projectsScroll,
    final p => scrolls[p]!,
  };

  // Whether the last input was a key: what a part that always has the keyboard would show.
  final _keys = RawFocusShown((_) {})..onFocusChange(true);

  void _goIn(VoidCallback change) {
    // From a page rather than from another task: what Back comes back to, where it was.
    if (c.draft == null) {
      _from = c.place;
      _fromProject = c.place == Place.projects ? c.openedProject : null;
      _listWas = _scrolledOf(_shownScroll);
    }
    _turnTo(_backKey, 0, change);
    _freshFields();
  }

  void _comeBack(Object? row, VoidCallback change) => _turnTo(row, _listWas, change);

  void _turnTo(Object? leads, double start, VoidCallback change) {
    _leads = _keys.value ? leads : null;
    listStart = start;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _leads = null;
      listStart = 0;
    });
    change();
  }

  /// The row of [id], or what stands in it, or the back key: it takes the keyboard on the page that comes, where it is what leads there.
  Widget _led(Object id, Widget child) => _Led(key: ValueKey(('led', id)), asked: _leads == id, child: child);

  Widget _backGroup(VoidCallback onPressed) => _led(
    _backKey,
    GlassButtonGroup(
      items: [GlassBarItem.back(onPressed: onPressed, semanticLabel: w.back)],
    ),
  );

  void save() {
    // The key goes as the draft comes clean: focus leaves it first.
    if (c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      setState(() => savedDraft = c.draft);
    }
  }

  Future<void> commands() async {
    if (!c.signedIn || modal) return;
    modal = true;
    try {
      await showGlassCommandPalette(
        context,
        hintText: w.findCommand,
        emptyText: w.noCommands,
        semanticLabel: w.commands,
        commands: [
          for (final p in Place.values) GlassCommand(label: w.place(p), icon: Icon(_placeIcons[p.index]), onSelected: () => go(p)),
          GlassCommand(label: w.newTask, icon: const Icon(CupertinoIcons.plus), onSelected: newTask),
          GlassCommand(label: w.addEntry, icon: const Icon(CupertinoIcons.clock), onSelected: addTime),
          GlassCommand(label: w.takeTour, icon: const Icon(CupertinoIcons.question_circle), onSelected: c.startTour),
          if (c.draft != null) GlassCommand(label: w.save, icon: const Icon(CupertinoIcons.checkmark), onSelected: save),
        ],
      );
    } finally {
      modal = false;
    }
  }

  Future<void> newTask() async {
    if (await mayLeave() && mounted) _goIn(c.newTask);
  }

  /// The tour, over Today, from any place.
  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  /// The sidebar's More, as an iPad's apps keep commands there (Passwords' More…): what works from any place. Its second row is what Today's
  /// timer offers then: Switch task while one runs, Start a timer while none does.
  List<GlassMenuItem> moreItems() {
    final (:running, :pick, choices: _) = _timerChoice();
    return [
      GlassMenuItem(label: w.newTask, icon: const Icon(CupertinoIcons.plus), onSelected: newTask),
      GlassMenuItem(label: running ? w.switchTask : w.startTimer, icon: Icon(running ? CupertinoIcons.arrow_right_arrow_left : CupertinoIcons.play_fill), onSelected: pick),
      GlassMenuItem(label: w.takeTour, icon: const Icon(CupertinoIcons.question_circle), onSelected: takeTour),
    ];
  }

  static const _placeIcons = [CupertinoIcons.sun_max, CupertinoIcons.checkmark_circle, CupertinoIcons.folder, CupertinoIcons.clock, CupertinoIcons.gear];

  // An iPhone's tab bar fills the symbols that have a filled form; the gear has none.
  static const _barIcons = [CupertinoIcons.sun_max_fill, CupertinoIcons.checkmark_circle_fill, CupertinoIcons.folder_fill, CupertinoIcons.clock_fill, CupertinoIcons.gear];

  /// What a page shows while its data is loading or failed, else [ready].
  Widget data(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Center(
      child: GlassSpinner(size: GlassSpinnerSize.large, semanticLabel: w.loading),
    ),
    DataState.error => Center(
      child: GlassEmptyState(
        icon: Icon(CupertinoIcons.exclamationmark_triangle, color: _Ink.red.at(context)),
        title: Text(w.loadError),
        description: Text(w.retryHelp),
        actions: [GlassEmptyStateAction(label: w.retry, onPressed: c.refresh)],
      ),
    ),
  };

  /// A page under a bar of glass: [body] gets the room the bar and the tab bar take, as padding for what scrolls under them. A [middle] stands
  /// in the title's place in the bar, where a screen reader still hears the title. Without its [bar] it leaves the room for one that stands over it.
  Widget page({
    required ScrollController scroll,
    required String title,
    Widget? middle,
    Widget? subtitle,
    bool large = true,
    List<Widget> leading = const [],
    List<Widget> trailing = const [],
    bool foot = true,
    bool column = false,
    bool bar = true,
    required Widget Function(EdgeInsets room) body,
  }) => Builder(
    // The room the split view leaves beside its sidebar is in the page's own context.
    builder: (context) => _page(
      context,
      scroll: scroll,
      title: title,
      middle: middle,
      subtitle: subtitle,
      large: large,
      leading: leading,
      trailing: trailing,
      foot: foot,
      column: column,
      bar: bar,
      body: body,
    ),
  );

  // The heights a sheet rests at: a phone's, and on a window from 600 points wide one, as an iPad's .sheet is a form sheet in the middle of
  // the window, 580 wide, with no grabber, whatever heights it asks for (580 by about 656, round at every corner).
  List<double> sheetHeights(List<double> phone) => MediaQuery.sizeOf(context).shortestSide < 600 ? phone : const [1];

  /// Whether the tabs are along the top: on a window from 600 points wide, and where Hide Sidebar has hidden the sidebar; not over a page
  /// pushed inside a tab.
  bool stripShows(BuildContext context) {
    if (c.place == Place.tasks && c.draft != null || projectPushed(context) || _mac(context)) return false;
    final tabs = _tabsFor(context);
    return tabs == _Tabs.strip || (tabs == _Tabs.sidebar && !sidebarShown);
  }

  // The room on each side of the tabs along the top, less the gap to them and the bar's inset at its end.
  double _beside(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return (math.min(MediaQuery.sizeOf(context).width, _widest) - stripWide) / 2 - 12 - 10 - math.max(safe.left, safe.right);
  }

  // Tasks' list, where its keys are in the bar.
  bool get _taskKeys => c.place == Place.tasks && c.draft == null && !c.selecting;

  /// Whether Tasks' search is a key in the bar: its keys and a field of 240 don't fit beside the tabs along the top.
  bool searchFolds(BuildContext context) => _taskKeys && stripShows(context) && _beside(context) < keysWide + 12 + 240;

  /// Whether the tabs along the top start at the bar's start: the page's keys don't fit beside them in the middle.
  bool stripLeads(BuildContext context) => _beside(context) < trailWide;

  /// The keys at the end of the bar, 12 apart as the bar sets them: what the tabs along the top keep clear of.
  double get trailWide => trailParts.isEmpty ? 0 : trailParts.reduce((a, b) => a + b) + 12.0 * (trailParts.length - 1);

  /// Whether the tabs along the top, at the bar's start, and Tasks' keys with its search key (the widest a page has) fit in the bar side by
  /// side.
  bool topFits(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return MediaQuery.sizeOf(context).width - 20 - safe.left - safe.right >= stripWide + 12 + keysWide + 12 + 44;
  }

  void _trailPart(int i, int of, double width) {
    if (!mounted || (trailParts.length == of && trailParts[i] == width)) return;
    final parts = trailParts.length == of ? [...trailParts] : List.filled(of, 0.0);
    parts[i] = width;
    setState(() => trailParts = parts);
  }

  /// How many of Tasks' three keys stay in the bar beside the tabs along the top, from the first; the rest go into a More key after them, as
  /// iPadOS folds a bar's keys from the end once its search has folded (an 11-inch iPad upright: Filters, then More; an iPad mini: More
  /// alone). The tabs stay in the middle. All three until the keys have shown.
  int keysKept(BuildContext context) {
    if (!searchFolds(context) || keysWide == 0) return 3;
    final each = keysWide / 3, room = _beside(context) - 12 - 44;
    if (each * 3 <= room) return 3;
    for (var n = 2; n > 0; n--) {
      if (each * n + 12 + 44 <= room) return n;
    }
    return 0;
  }

  /// Whether the folded search is open.
  bool searchOpen(BuildContext context) => barSearch && searchFolds(context);

  void _measured({double? strip, double? keys, double? views}) {
    if (!mounted || ((strip ?? stripWide) == stripWide && (keys ?? keysWide) == keysWide && (views ?? viewsWide) == viewsWide)) return;
    setState(() {
      stripWide = strip ?? stripWide;
      keysWide = keys ?? keysWide;
      viewsWide = views ?? viewsWide;
    });
  }

  Widget _page(
    BuildContext context, {
    required ScrollController scroll,
    required String title,
    required Widget? middle,
    required Widget? subtitle,
    required bool large,
    required List<Widget> leading,
    required List<Widget> trailing,
    required bool foot,
    required bool column,
    required bool bar,
    required Widget Function(EdgeInsets room) body,
  }) {
    final safe = MediaQuery.paddingOf(context), tabs = _tabsFor(context);
    // A page with no keys at the end of its bar leaves the tabs along the top all the room; the list beside a page has its own bar.
    if (!column && trailing.isEmpty && trailParts.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => trailParts = const []);
      });
    }
    // On a wide window the tabs are at the top or in the sidebar, and only Select mode's bar is at the foot.
    foot = foot && (tabs == _Tabs.bar || (c.place == Place.tasks && c.selecting));
    // Under the tabs along the top a title that isn't large has a line of its own.
    final lined = !large && title.isNotEmpty && !column && stripShows(context);
    final top =
        GlassNavigationBar.topOf(context) + GlassBarPlace.top.height + (large ? GlassNavigationBar.largeHeightOf(context) : 0) + (lined ? GlassNavigationBar.lineHeight : 0) + 10;
    final bottom = (foot ? _footRoom(context) : safe.bottom) + 24;
    // Beside the sidebar the page's column starts after it, as the safe area says, its words 20 in as on a phone; no width caps it up to the widest an
    // iPad's is.
    final beside = tabs == _Tabs.bar ? EdgeInsets.zero : EdgeInsets.only(left: safe.left, right: safe.right);
    // By the page's own width: beside a list it is narrower than the window.
    return LayoutBuilder(
      builder: (context, box) => _paged(
        context,
        box.maxWidth - beside.horizontal,
        scroll: scroll,
        title: title,
        middle: middle,
        subtitle: subtitle,
        large: large,
        leading: leading,
        trailing: trailing,
        foot: foot,
        column: column,
        bar: bar,
        top: top,
        bottom: bottom,
        beside: beside,
        body: body,
      ),
    );
  }

  Widget _paged(
    BuildContext context,
    double wide, {
    required ScrollController scroll,
    required String title,
    required Widget? middle,
    required Widget? subtitle,
    required bool large,
    required List<Widget> leading,
    required List<Widget> trailing,
    required bool foot,
    required bool column,
    required bool bar,
    required double top,
    required double bottom,
    required EdgeInsets beside,
    required Widget Function(EdgeInsets room) body,
  }) {
    final safe = MediaQuery.paddingOf(context), tabs = _tabsFor(context);
    final over = math.max(0.0, (wide - _widest) / 2);
    return Stack(
      children: [
        Positioned.fill(
          // What scrolls here runs under the bars; its indicator keeps to the room between the shut bar and the tab bar, as iOS's does.
          child: Padding(
            padding: beside,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: safe.copyWith(
                  top: GlassNavigationBar.topOf(context) + GlassBarPlace.top.height,
                  bottom: foot ? _footRoom(context) : safe.bottom,
                  left: safe.left - beside.left,
                  right: safe.right - beside.right,
                ),
              ),
              child: body(EdgeInsets.only(left: over, top: top, right: over, bottom: bottom)),
            ),
          ),
        ),
        if (bar)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _PageWide(
              // Under the tabs along the top the page goes with no title in the bar's middle.
              child: GlassNavigationBar(
                title: middle != null
                    ? Semantics(label: title, child: middle)
                    : title.isEmpty
                    ? null
                    : _title(title, column: column),
                subtitle: subtitle,
                large: large,
                smallTitle: column || !stripShows(context),
                controller: scroll,
                leading: leading,
                trailing: tabs == _Tabs.bar || column
                    ? trailing
                    : [for (final (i, key) in trailing.indexed) _Measured(onSize: (size) => _trailPart(i, trailing.length, size.width), child: key)],
              ),
            ),
          ),
      ],
    );
  }

  // A page's title. The bar starts it 16 in over a list beside a page and 20 over a page, as an iPad does; where one bar goes from the one to
  // the other, as Projects' does, it glides. The bar has it twice, large and small, and each has a way of its own.
  Widget _title(String title, {required bool column}) {
    final start = column ? 16.0 : 20.0;
    return Builder(
      builder: (context) => TweenAnimationBuilder(
        tween: Tween(end: start),
        duration: _turn(context),
        curve: Curves.easeOutCubic,
        builder: (context, at, child) =>
            Transform.translate(offset: Offset(Directionality.of(context) == TextDirection.rtl ? start - at : at - start, 0), child: child),
        child: Text(title),
      ),
    );
  }

  /// One glass button in a bar.
  Widget barButton(String label, IconData icon, VoidCallback? onPressed, {Key? key}) => GlassButtonGroup(
    key: key,
    items: [GlassBarItem(icon: Icon(icon), semanticLabel: label, onPressed: onPressed)],
  );

  /// A button of words in a bar.
  Widget barWords(String label, VoidCallback? onPressed, {Key? key}) => GlassButtonGroup(
    key: key,
    items: [GlassBarItem(label: Text(label), onPressed: onPressed)],
  );

  Widget tabBar() => tabsGlass(GlassTabBar(
    semanticLabel: w.workspace,
    index: shownPlace.index,
    onChanged: (i) => go(Place.values[i]),
    // Projects by its short name, which fits the bar's slot in every language.
    tabs: [for (final p in Place.values) GlassTab(label: w.place(p), icon: Icon(_barIcons[p.index]))],
  ));

  /// Whether Show Sidebar is a key of its own at the start of a page's bar: where the sidebar is hidden and a pushed page has hidden the
  /// tabs along the top, whose first key it is. On a desktop the split view has it, in one place.
  bool sidebarKey(BuildContext context) => _tabsFor(context) == _Tabs.sidebar && !sidebarShown && !_mac(context);

  /// Show Sidebar, a key in glass of its own.
  Widget sidebarButton() => GlassButtonGroup(
    items: [GlassBarItem.sidebar(onPressed: showSidebar, semanticLabel: w.showSidebar)],
  );

  void showSidebar() => setState(() => sidebarShown = true);

  /// A wide window's tabs as names along the top, Show Sidebar first where the window has room for the sidebar beside the page.
  Widget tabStrip() => _Measured(
    onSize: (size) => _measured(strip: size.width),
    child: tabsGlass(GlassTabBar.strip(
      semanticLabel: w.workspace,
      index: shownPlace.index,
      onChanged: (i) => go(Place.values[i]),
      onShowSidebar: _tabsFor(context) == _Tabs.sidebar ? showSidebar : null,
      showSidebarLabel: w.showSidebar,
      tabs: [for (final p in Place.values) GlassTab(label: w.place(p))],
    )),
  );

  /// A wide window's tabs as a sidebar, More in its head before Hide Sidebar.
  Widget sidebar() => tabsGlass(GlassSidebar<Place>.tabs(
    semanticLabel: w.workspace,
    value: shownPlace,
    onChanged: (p) => go(p),
    buttons: [GlassMenu(semanticLabel: w.more, items: moreItems(), child: const Icon(CupertinoIcons.ellipsis))],
    sections: [
      GlassSidebarSection(
        items: [for (final p in Place.values) GlassSidebarItem(value: p, icon: Icon(_placeIcons[p.index]), label: Text(w.place(p)))],
      ),
    ],
  ));

  /// Brings one page in after another, whatever is on them fading as one; [key] tells them apart.
  Widget _fade(Object? key, Widget page) => AnimatedSwitcher(
    duration: _turn(context),
    switchInCurve: Curves.easeOutCubic,
    transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
    child: KeyedSubtree(key: ValueKey(key), child: page),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      if (!c.signedIn) return signedOut();
      final detail = c.place == Place.tasks && c.draft != null, pushed = detail || projectPushed(context);
      final body = switch (c.place) {
        Place.today => _mac(context) ? macToday() : today(),
        Place.tasks => detail ? (_mac(context) ? macTask() : taskDetail()) : (_mac(context) ? macTasks() : tasks()),
        Place.projects => projectsPlace(),
        Place.time => _mac(context) ? macTime() : time(),
        Place.settings => _mac(context) ? macSettings() : settings(),
      };
      final selecting = c.place == Place.tasks && c.selecting && !detail;
      final tabs = _tabsFor(context), strip = stripShows(context) && !_tabsWait;
      final foot = pushed ? null : (selecting ? (_mac(context) ? null : selectBar()) : (tabs == _Tabs.bar ? tabBar() : null));
      final safe = MediaQuery.paddingOf(context);
      Widget screen = Stack(
        children: [
          Positioned.fill(
            child: StintPane.body(policy: GlassTraversalPolicy(), child: _fade((c.place, pushed), body)),
          ),
          if (foot != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: selecting ? _PageWide(child: foot) : Padding(padding: EdgeInsets.fromLTRB(21, 0, 21, _footGap(safe)), child: foot),
            ),
          // In the bar's row of buttons, in its middle (44 high, 10 from the top).
          // Where Tasks' keys leave too little room in the middle, at the bar's start (a window under about 800 points).
          if (strip && !(c.place == Place.tasks && searchOpen(context)))
            Positioned(
              top: GlassNavigationBar.topOf(context) + 10,
              left: 0,
              right: 0,
              child: stripLeads(context)
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(start: 10 + (Directionality.of(context) == TextDirection.rtl ? safe.right : safe.left)),
                        child: tabStrip(),
                      ),
                    )
                  : Center(child: tabStrip()),
            ),
        ],
      );
      // From 1024 points the sidebar stands beside the page; under that the tabs along the top are all there is, in the same split view, so
      // that the page keeps its state as the window grows.
      if (tabs != _Tabs.bar) {
        final beside = tabs == _Tabs.sidebar;
        screen = GlassSplitView.tabs(
          columns: beside && sidebarShown ? GlassSplitColumns.all : GlassSplitColumns.detailOnly,
          onColumnsChanged: (columns) {
            if (beside) setState(() => sidebarShown = columns != GlassSplitColumns.detailOnly);
          },
          showSidebarLabel: w.showSidebar,
          hideSidebarLabel: w.hideSidebar,
          sidebar: sidebar(),
          detail: screen,
        );
      }
      screen = choiceSheet(filtersSheet(entrySheet(datesSheet(screen))));
      return CallbackShortcuts(
        bindings: {
          for (final cmd in [false, true]) ...{
            SingleActivator(LogicalKeyboardKey.keyK, control: !cmd, meta: cmd): commands,
            SingleActivator(LogicalKeyboardKey.keyS, control: !cmd, meta: cmd): save,
          },
        },
        child: Focus(
          autofocus: true,
          // It holds the shortcuts, and is no stop for Tab.
          skipTraversal: true,
          child: PopScope(
            canPop: c.draft == null && !projectPushed(context),
            onPopInvokedWithResult: (popped, _) {
              if (popped) return;
              if (c.draft != null) {
                back();
              } else if (projectPushed(context)) {
                closeProject();
              }
            },
            // The tips keep clear of the tab bar, by the room they keep from the sides: where a part has no room under it above the bar,
            // its tip stands over it, as a popover's does.
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: MediaQuery.paddingOf(context).copyWith(bottom: foot == null || selecting ? safe.bottom : math.max(safe.bottom, _footRoom(context)))),
              child: GlassTour(
                index: c.place == Place.today ? c.tourStep : null,
                onChanged: c.showTourStep,
                // On the phone in the page's order, top to bottom, then the search key: the timer, the week, the plan.
                steps: [
                  for (final i in MediaQuery.sizeOf(context).shortestSide < 600 ? const [0, 2, 1, 3] : const [0, 1, 2, 3])
                    GlassTourStep(target: tourTargets[i], title: w.tour[i].$1, message: w.tour[i].$2),
                ],
                child: MediaQuery(
                  data: MediaQuery.of(context),
                  child: ColoredBox(color: _groundOf(context), child: screen),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget signedOut() => ColoredBox(
    color: _Ink.ground.at(context),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(w.signedOut, textAlign: TextAlign.center),
            GlassButton(tint: _Ink.accent(context), onPressed: () => c.signIn(true), child: Text(w.returnToStudio)),
          ],
        ),
      ),
    ),
  );
}

/// How far the tab bar and the toolbar stand from the foot: into the home indicator where there is one, as on an iPhone, else 12.
double _footGap(EdgeInsets safe) => safe.bottom > 0 ? math.max(safe.bottom - 6, 12) : 12;

/// The room the tab bar takes at the foot of a page.
double _footRoom(BuildContext context) => _footGap(MediaQuery.paddingOf(context)) + 62;

/// A page's bar, which keeps to the page's width in a window wider than that: a title stands over the first card, the keys at the page's ends.
class _PageWide extends StatelessWidget {
  const _PageWide({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final safe = MediaQuery.paddingOf(context), over = math.max(0.0, (box.maxWidth - safe.horizontal - _widest) / 2);
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: safe.copyWith(left: safe.left + over, right: safe.right + over),
        ),
        child: child,
      );
    },
  );
}

double _scrolledOf(ScrollController scroll) => scroll.hasClients ? scroll.positions.last.pixels : 0;

/// A page's scroll which starts at [from]: where the place's other view is, or where a list was left.
class _ScrollFrom extends ScrollController {
  _ScrollFrom(this.from);
  final double Function() from;
  @override
  double get initialScrollOffset => math.max(0, from());
}

/// Takes the keyboard as it comes in, where it is [asked] to: the [child], or what the child is in, such as the row of a title.
class _Led extends StatefulWidget {
  const _Led({super.key, required this.asked, required this.child});
  final bool asked;
  final Widget child;
  @override
  State<_Led> createState() => _LedState();
}

class _LedState extends State<_Led> {
  final _node = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    if (widget.asked) WidgetsBinding.instance.addPostFrameCallback((_) => _take());
  }

  // A page that stayed built while a task was open over it, as Today does: asked again as Back comes to it.
  @override
  void didUpdateWidget(_Led old) {
    super.didUpdateWidget(old);
    if (widget.asked && !old.asked) WidgetsBinding.instance.addPostFrameCallback((_) => _take());
  }

  void _take() {
    if (!mounted) return;
    final inside = _node.traversalDescendants.toSet();
    // A row, not the circle on it.
    final to = inside.where((n) => !n.ancestors.any(inside.contains)).firstOrNull ?? _node.ancestors.firstWhere((n) => n.canRequestFocus && !n.skipTraversal);
    to.requestFocus();
    for (final edge in const [ScrollPositionAlignmentPolicy.keepVisibleAtEnd, ScrollPositionAlignmentPolicy.keepVisibleAtStart]) {
      Scrollable.ensureVisible(to.context!, alignmentPolicy: edge);
    }
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(focusNode: _node, includeSemantics: false, child: widget.child);
}

/// A part that stands over a page and goes with its [scroll], so that it can stay while the page under it changes. A finger, a wheel or a
/// trackpad on it moves the page. Where the keyboard or a screen reader comes to it while it is under the bar, the page goes back to [clear],
/// where it shows.
class _Riding extends StatelessWidget {
  const _Riding({required this.scroll, required this.clear, required this.child});
  final ScrollController scroll;
  final double clear;
  final Widget child;

  void _show() {
    if (_scrolledOf(scroll) > clear) scroll.jumpTo(clear);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: scroll,
    builder: (context, child) => Transform.translate(offset: Offset(0, -_scrolledOf(scroll)), child: child),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (on) {
        if (on) _show();
      },
      child: _Through(onShow: _show, child: child),
    ),
  );
}

// Takes what a pointer does and leaves it to what lies under it too, as a part in a page that scrolls does.
class _Through extends SingleChildRenderObjectWidget {
  const _Through({required this.onShow, required super.child});
  final VoidCallback onShow;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderThrough(onShow);
  @override
  void updateRenderObject(BuildContext context, _RenderThrough renderObject) => renderObject.onShow = onShow;
}

class _RenderThrough extends RenderProxyBox {
  _RenderThrough(this.onShow);
  VoidCallback onShow;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }

  @override
  void showOnScreen({RenderObject? descendant, Rect? rect, Duration duration = Duration.zero, Curve curve = Curves.ease}) {
    onShow();
    super.showOnScreen(descendant: descendant, rect: rect, duration: duration, curve: curve);
  }
}

/// A page that scrolls and builds all of itself: a screen reader hears the whole page, and the tour finds every part it points at.
class _Scroll extends StatelessWidget {
  const _Scroll({this.controller, this.padding, required this.children});
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: controller,
    padding: padding,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

/// A row of a form: its name, and the control that sets it at the row's end; where large text leaves no room beside the name, the control
/// goes under it, as a Form's rows do at the larger sizes.
class _Field extends StatelessWidget {
  const _Field(this.label, this.control, {this.info});
  final String label;
  final Widget control;
  final Widget? info;
  // A Form's row on iPhone: the words 20 points in, as every row's; 52 points high with a stepper or a menu, 10 over and
  // under a control taller than a line; on a Mac 32 high and 12 in. The control at the row's end where the row holds both, under the name where it doesn't.
  @override
  Widget build(BuildContext context) => Padding(
    padding: _mac(context) ? const EdgeInsets.symmetric(horizontal: _Mac.inset, vertical: 4) : const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
    child: DefaultTextStyle.merge(style: _mac(context) ? _Mac.body : null, child: _row(context)),
  );

  Widget _row(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) >= 1.3
      ? _stacked(context)
      : ConstrainedBox(
          constraints: BoxConstraints(minHeight: _mac(context) ? 24 : 34),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 6,
                children: [
                  Text(label),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (info case final info?)
                        DefaultTextStyle.merge(
                          style: TextStyle(color: _Ink.secondary.at(context)),
                          child: info,
                        ),
                      Flexible(child: control),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

  // From 130 %, as iOS's rows at the larger text sizes: the name and what it reads over the control.
  Widget _stacked(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Row(
        spacing: 8,
        children: [
          Expanded(child: Text(label)),
          if (info case final info?)
            DefaultTextStyle.merge(
              style: TextStyle(color: _Ink.secondary.at(context)),
              child: info,
            ),
        ],
      ),
      control,
    ],
  );
}

/// Tiles side by side, as wide as each other and as high as the tallest, as a row of iOS's tiles is. (IntrinsicHeight can't measure a
/// tile whose chart lays itself out by its room.)
class _Even extends MultiChildRenderObjectWidget {
  const _Even({this.wholeWords = false, required super.children});

  /// Whether they go one under another where a word would be broken side by side. Not for a tile with a chart, as above.
  final bool wholeWords;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEven(Directionality.of(context), wholeWords);

  @override
  void updateRenderObject(BuildContext context, _RenderEven renderObject) => renderObject.way = Directionality.of(context);
}

class _EvenData extends ContainerBoxParentData<RenderBox> {}

class _RenderEven extends RenderBox with ContainerRenderObjectMixin<RenderBox, _EvenData>, RenderBoxContainerDefaultsMixin<RenderBox, _EvenData> {
  _RenderEven(this._way, this._wholeWords);
  final bool _wholeWords;

  static const _gap = 12.0;

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EvenData) child.parentData = _EvenData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth, each = math.max(0.0, (width - _gap * (childCount - 1)) / childCount);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_wholeWords && child.getMinIntrinsicWidth(double.infinity) > each) return _stack(width);
    }
    var high = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: each), parentUsesSize: true);
      high = math.max(high, child.size.height);
    }
    var x = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: each, height: high));
      (child.parentData! as _EvenData).offset = Offset(_way == TextDirection.rtl ? width - x - each : x, 0);
      x += each + _gap;
    }
    size = constraints.constrain(Size(width, high));
  }

  // One under another, each as high as it is.
  void _stack(double width) {
    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      (child.parentData! as _EvenData).offset = Offset(0, y);
      y += child.size.height + _gap;
    }
    size = constraints.constrain(Size(width, math.max(0, y - _gap)));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

/// A plain card on the page, as iOS's inset lists draw theirs: content, not glass.
class _Card extends StatelessWidget {
  const _Card({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: _sides(context),
    child: GlassCard(shadow: false, child: child),
  );
}

/// The room between a card that isn't a list's and the section after it. A list's section has it under itself.
const _cardRoom = SizedBox(height: 17.5);

/// A chart or another thing that isn't rows, on a list's card under a list's heading.
class _Section extends StatelessWidget {
  const _Section({required this.header, required this.child});
  final String header;
  final Widget child;
  @override
  Widget build(BuildContext context) => GlassListSection(
    header: Text(header),
    children: [
      // Its sides are a row's, so that what it holds starts where its heading does.
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), child: child),
    ],
  );
}

/// How high a chart is that is [high] with words at their usual size: the words round its plot take 60 of it and grow, the plot stays.
double _chartHigh(BuildContext context, double high) => high - 60 + MediaQuery.textScalerOf(context).scale(60);

/// Tells its child's size after each layout that changes it.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onSize, required super.child});
  final ValueChanged<Size> onSize;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onSize);
  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onSize = onSize;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this._onSize);
  ValueChanged<Size> _onSize;
  Size? _told;

  // A new reader hears the size again, after the next layout.
  set onSize(ValueChanged<Size> value) {
    _onSize = value;
    _told = null;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final size = this.size;
    if (size == _told) return;
    _told = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSize(size));
  }
}

/// How large a bar draws an icon, which the two signs below fit: in a menu's row they shrink with its icons.
const _barIcon = 26.0;

/// The magnifier of a Search key in a wide window's bar, drawn as an iPad's (21, 23.5 and 26 points at Large, xLarge and
/// xxLarge): a ring as wide as the text is high, 17 points at the usual size, with a stroke of an eighth of that, and its handle out to the
/// lower corner. The key hugs it, 40 wide at the usual size and 46 at xxLarge.
class _SearchGlyph extends StatelessWidget {
  const _SearchGlyph();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context), size = theme.size ?? _barIcon;
    final scale = theme.applyTextScaling ?? false ? MediaQuery.textScalerOf(context).scale(size) / size : 1.0, text = 17 * scale * size / _barIcon;
    final ink = text * 21 / 17;
    // The key 40 wide at the usual size and under, 43.5 at xLarge and 46 at xxLarge, with 7 on each side of this.
    return SizedBox(
      width: math.max(size, ink + 5 + (text - 17).clamp(0.0, 1.0)),
      height: ink,
      child: CustomPaint(painter: _Magnifier(theme.color ?? const Color(0xFF000000), text)),
    );
  }
}

class _Magnifier extends CustomPainter {
  const _Magnifier(this.color, this.text);

  final Color color;
  final double text;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = text * 21 / 17, line = text / 8.5, at = Offset((size.width - ink) / 2, (size.height - ink) / 2);
    final middle = at + Offset(text / 2, text / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = line;
    canvas.drawCircle(middle, (text - line) / 2, paint);
    // The handle, a little heavier than the ring, from the ring's edge to the corner, its round end inside it.
    final handle = line * 1.2, out = math.sqrt1_2;
    canvas.drawLine(
      middle + Offset(out, out) * (text / 2 - line / 2),
      at + Offset(ink, ink) - Offset(out, out) * handle / 2,
      paint
        ..strokeWidth = handle
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Magnifier old) => old.color != color || old.text != text;
}

/// The question mark of a Help key in a wide window's bar, drawn as an iPad's (20.5, 22.5 and 25 points high at Large,
/// xLarge and xxLarge, 12 to 14.5 wide, a stroke of 2.25 to 2.8): a hook over a short stem, and a dot a little wider than the stroke. It sits
/// in a box 20 wide, so its key stays 36 wide at every text size, as an iPad's does.
class _HelpGlyph extends StatelessWidget {
  const _HelpGlyph();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context), size = theme.size ?? _barIcon;
    final scale = (theme.applyTextScaling ?? false ? MediaQuery.textScalerOf(context).scale(size) : size) / _barIcon;
    return SizedBox(
      width: size * 20 / _barIcon,
      height: 20.5 * scale,
      child: CustomPaint(painter: _Question(theme.color ?? const Color(0xFF000000), scale)),
    );
  }
}

class _Question extends CustomPainter {
  const _Question(this.color, this.scale);

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn at the usual size in a box 12 by 20.5, its middle on the key's.
    canvas
      ..translate(size.width / 2 - 6 * scale, 0)
      ..scale(scale);
    final hook = Path()
      ..addArc(Rect.fromCenter(center: const Offset(5.9, 5.25), width: 9.3, height: 8), math.pi - .1, math.pi + .55)
      ..cubicTo(9.6, 8.9, 5, 9.9, 5, 11.2)
      ..lineTo(5, 13.25);
    canvas
      ..drawPath(
        hook,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.25
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(const Offset(5, 19), 1.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Question old) => old.color != color || old.scale != scale;
}
