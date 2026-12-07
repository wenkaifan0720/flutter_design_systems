/// Roomtone: the example's product, a podcast player and recorder set in
/// Studio. Five places (the look's Overview, Home, Library, Record and
/// Settings) moved between by the look's own navigation: the key bank on a
/// phone, the rail on a tablet, the side panel from 1024.
///
/// Settings drives the app: its appearance, reading direction and density,
/// so every screen shows them as they are set.
library;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:ui_core/ui_core.dart';
import 'package:studio_ui/studio_ui.dart';

import '../kit.dart';
import 'data.dart';
import 'episode.dart';
import 'home.dart';
import 'library.dart';
import 'overview.dart';
import 'publish.dart';
import 'recorder.dart';
import 'search.dart';
import 'settings.dart';
import 'words.dart';

/// Where the app opens.
enum RoomtonePlace { overview, home, library, record, settings }

/// A state of a place Roomtone can open straight onto, as a link does, or
/// a test of its everyday screens.
enum RoomtoneScene {
  /// An episode's page with its player, over the Library.
  episode,

  /// The Library's search, with results.
  search,

  /// The Library's search, with nothing found.
  searchEmpty,

  /// The Library's downloads, with none left.
  downloadsEmpty,

  /// The publish form, over the recorder.
  publish,

  /// The publish form after an upload failed.
  uploadFailed,

  /// The recorder asking whether to discard the take.
  discard,

  /// The recorder's export sheet.
  export,
}

/// How the app is lit.
enum RoomtoneAppearance { light, dark, system }

/// What Settings sets for the whole app.
class RoomtonePrefs extends ChangeNotifier {
  /// Prefs as given.
  RoomtonePrefs({
    this.appearance = RoomtoneAppearance.light,
    this.direction = TextDirection.ltr,
    this.density = StudioDensity.standard,
  });

  /// Light, dark or the system's.
  RoomtoneAppearance appearance;

  /// Which way the pages read.
  TextDirection direction;

  /// How tightly the controls are set.
  StudioDensity density;

  /// How episodes are downloaded.
  String quality = 'high';

  /// Whether the sample account is signed in for this session.
  bool signedIn = true;

  /// Whether downloads may use mobile data.
  bool cellular = false;

  /// New episodes of followed shows.
  bool newEpisodes = true;

  /// A weekly digest by email.
  bool digest = false;

  /// Remove played episodes from the device.
  bool autoDelete = true;

  /// Whether every download has been removed from the device.
  bool downloadsRemoved = false;

  /// Changes the prefs and tells the app.
  void update(void Function(RoomtonePrefs prefs) change) {
    change(this);
    notifyListeners();
  }

  /// The prefs above [context].
  static RoomtonePrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RoomtoneScope>()!.notifier!;
}

class _RoomtoneScope extends InheritedNotifier<RoomtonePrefs> {
  const _RoomtoneScope({required RoomtonePrefs prefs, required super.child})
    : super(notifier: prefs);
}

class _RoomtoneFrameScope extends InheritedWidget {
  const _RoomtoneFrameScope({required this.frame, required super.child});

  final GlobalKey<RoomtoneFrameState> frame;

  @override
  bool updateShouldNotify(_RoomtoneFrameScope old) => old.frame != frame;
}

/// One entry of the Overview's index of parts.
typedef RoomtonePart = ({String title, Widget Function(Brightness) build});

/// The app, themed by [RoomtonePrefs], opening on [initialPlace].
class RoomtoneApp extends StatefulWidget {
  /// The app.
  const RoomtoneApp({
    super.key,
    this.initialPlace = RoomtonePlace.overview,
    this.initialScene,
    this.initialEpisodeId,
    this.initialAppearance = RoomtoneAppearance.light,
    this.initialDirection = TextDirection.ltr,
    this.initialDensity,
    this.textScale,
    this.parts = const [],
    this.initialPart,
    this.theme,
  });

  /// The place it opens on.
  final RoomtonePlace initialPlace;

  /// The state of [initialPlace] it opens on; null: as it first stands.
  final RoomtoneScene? initialScene;

  /// The episode selected by a shared link.
  final String? initialEpisodeId;

  /// How it is lit at first. Settings changes it after.
  final RoomtoneAppearance initialAppearance;

  /// The direction it reads at first.
  final TextDirection initialDirection;

  /// The density it opens at; null: standard.
  final StudioDensity? initialDensity;

  /// A text scale over the platform's; null keeps the platform's.
  final double? textScale;

  /// The package's parts, for the Overview's index.
  final List<RoomtonePart> parts;

  /// The index in [parts] of a part whose page opens after the first frame.
  final int? initialPart;

  /// Its theme by brightness, as a preset gives it; null: the look's own, at the density Settings picks.
  final StudioThemeData Function(Brightness brightness)? theme;

  @override
  State<RoomtoneApp> createState() => _RoomtoneAppState();
}

class _RoomtoneAppState extends State<RoomtoneApp> {
  late final RoomtonePrefs _prefs = RoomtonePrefs(
    appearance: widget.initialAppearance,
    direction: widget.initialDirection,
    density: widget.initialDensity ?? StudioDensity.standard,
  )..downloadsRemoved = widget.initialScene == RoomtoneScene.downloadsEmpty;
  final _frame = GlobalKey<RoomtoneFrameState>();

  @override
  void dispose() {
    _prefs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _prefs,
    builder: (context, _) {
      final frame = RoomtoneFrame(
        key: _frame,
        initialPlace: widget.initialPlace,
        initialScene: widget.initialScene,
        initialEpisodeId: widget.initialEpisodeId,
        parts: widget.parts,
        initialPart: widget.initialPart,
      );
      final appearance = switch (_prefs.appearance) {
        RoomtoneAppearance.light => Brightness.light,
        RoomtoneAppearance.dark => Brightness.dark,
        RoomtoneAppearance.system => null,
      };
      Widget app = StudioApp(
        debugShowCheckedModeBanner: false,
        title: 'Roomtone',
        theme:
            widget.theme?.call(Brightness.light) ??
            StudioThemeData.light(density: _prefs.density),
        darkTheme:
            widget.theme?.call(Brightness.dark) ??
            StudioThemeData.dark(density: _prefs.density),
        brightness: appearance,
        // Roomtone's own words, and the reading direction Settings picks
        // (the toasts and every route read it too).
        localizationsDelegates: [
          RoomtoneWords.delegate,
          _ReadingDirection(_prefs.direction),
        ],
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        onGenerateInitialRoutes: (_) => [
          StudioPageRoute<void>(builder: (_) => frame),
        ],
        onGenerateRoute: (_) => StudioPageRoute<void>(builder: (_) => frame),
        builder: (context, child) => _RoomtoneScope(
          prefs: _prefs,
          child: _RoomtoneFrameScope(
            frame: _frame,
            child: KitGalleryScope(child: child ?? const SizedBox.shrink()),
          ),
        ),
      );
      final scale = widget.textScale;
      if (scale != null) {
        final unscaled = app;
        app = Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: unscaled,
          ),
        );
      }
      return app;
    },
  );
}

/// [text] a listener can select and copy, as a read-only field named
/// [label]: its selection and its menu are the look's.
class RoomtoneCopyable extends StatefulWidget {
  /// [text] under [label].
  const RoomtoneCopyable(this.text, {super.key, required this.label});

  /// What is shown, to copy.
  final String text;

  /// The field's name.
  final String label;

  @override
  State<RoomtoneCopyable> createState() => _RoomtoneCopyableState();
}

class _RoomtoneCopyableState extends State<RoomtoneCopyable> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(RoomtoneCopyable old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _text.text = widget.text;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudioTextField(
    controller: _text,
    labelText: widget.label,
    readOnly: true,
  );
}

// The reading direction Settings picks, for the whole app: the app's own
// delegate, so it wins over the language's.
class _ReadingDirection extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ReadingDirection(this.direction);

  final TextDirection direction;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        direction == TextDirection.rtl
            ? const _RightToLeft()
            : const DefaultWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_ReadingDirection old) => old.direction != direction;
}

class _RightToLeft extends DefaultWidgetsLocalizations {
  const _RightToLeft();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

/// The app's frame: the current place under the look's navigation. From the
/// rail's width (600) a pushed page opens in the frame, beside the rail or
/// the side panel; on a phone it covers the key bank.
class RoomtoneFrame extends StatefulWidget {
  /// The frame.
  const RoomtoneFrame({
    super.key,
    this.initialPlace = RoomtonePlace.overview,
    this.initialScene,
    this.initialEpisodeId,
    this.parts = const [],
    this.initialPart,
  });

  /// As [RoomtoneApp.initialPlace].
  final RoomtonePlace initialPlace;

  /// As [RoomtoneApp.initialScene].
  final RoomtoneScene? initialScene;

  /// The episode selected by a shared link.
  final String? initialEpisodeId;

  /// As [RoomtoneApp.parts].
  final List<RoomtonePart> parts;

  /// As [RoomtoneApp.initialPart].
  final int? initialPart;

  /// The frame above [context].
  static RoomtoneFrameState of(BuildContext context) =>
      context.findAncestorStateOfType<RoomtoneFrameState>() ??
      context
          .getInheritedWidgetOfExactType<_RoomtoneFrameScope>()!
          .frame
          .currentState!;

  @override
  State<RoomtoneFrame> createState() => RoomtoneFrameState();
}

/// [RoomtoneFrame]'s state: where a page opens, and the way between places.
class RoomtoneFrameState extends State<RoomtoneFrame> {
  late RoomtonePlace _place = widget.initialPlace;
  late RoomtoneScene? _scene = widget.initialScene;
  final _desk = GlobalKey<NavigatorState>();
  RoomtoneEpisode get _linkedEpisode =>
      roomtoneEpisodes
          .where((e) => e.id == widget.initialEpisodeId)
          .firstOrNull ??
      roomtoneNowPlaying;

  @override
  void initState() {
    super.initState();
    final scene = _scene;
    if (scene != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        switch (scene) {
          // On a desk the Library stands beside its player; below it the
          // episode's page opens over the list.
          case RoomtoneScene.episode:
            if (!desk) push(RoomtoneEpisodePage(episode: _linkedEpisode));
          case RoomtoneScene.search:
            push(const RoomtoneSearchPage(initialQuery: 'film'));
          case RoomtoneScene.searchEmpty:
            push(const RoomtoneSearchPage(initialQuery: 'zither'));
          case RoomtoneScene.publish:
            push(const RoomtonePublishPage());
          case RoomtoneScene.uploadFailed:
            push(const RoomtonePublishPage(failed: true));
          // The Library and the recorder open these themselves.
          case RoomtoneScene.downloadsEmpty ||
              RoomtoneScene.discard ||
              RoomtoneScene.export:
            break;
        }
      });
    }
    final part = widget.initialPart;
    if (part != null && part >= 0 && part < widget.parts.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          push(widget.parts[part].build(context.studioTheme.colors.brightness));
        }
      });
    }
  }

  /// Whether the frame stands beside a rail or a side panel.
  bool get wide => MediaQuery.sizeOf(context).width >= 600;

  /// Whether the Library stands beside its player.
  bool get desk => MediaQuery.sizeOf(context).width >= roomtoneDeskWidth;

  /// Opens [page] over the current place: in the frame from 600, over the
  /// whole app on a phone.
  void push(Widget page) {
    final route = StudioPageRoute<void>(builder: (_) => page);
    final desk = _desk.currentState;
    if (desk != null) {
      desk.push(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  /// Goes to [place], leaving what was pushed on the last one.
  void go(RoomtonePlace place) => setState(() {
    _place = place;
    _scene = null;
  });

  static const _places = [
    StudioDestination(
      icon: Icon(LucideIcons.audioLines),
      label: Text('Studio'),
    ),
    StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    StudioDestination(
      icon: Icon(LucideIcons.libraryBig),
      label: Text('Library'),
    ),
    StudioDestination(icon: Icon(LucideIcons.mic), label: Text('Record')),
    StudioDestination(
      icon: Icon(LucideIcons.slidersHorizontal),
      label: Text('Settings'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.studioTheme;
    final signedIn = RoomtonePrefs.of(context).signedIn;
    final page = switch (_place) {
      RoomtonePlace.home ||
      RoomtonePlace.library ||
      RoomtonePlace.record when !signedIn => RoomtonePage(
        title: (studioPlainText(_places[_place.index].label) ?? ''),
        children: [
          StudioStatusView(
            title: Text('Sign in to Roomtone'),
            message: Text(
              'Your library, drafts and recordings belong to your account.',
            ),
            actionLabel: Text('Sign in'),
            onAction: () => go(RoomtonePlace.settings),
          ),
        ],
      ),
      RoomtonePlace.overview => RoomtoneOverview(parts: widget.parts),
      RoomtonePlace.home => const RoomtoneHome(),
      RoomtonePlace.library => RoomtoneLibrary(
        open: _scene == RoomtoneScene.episode ? _linkedEpisode : null,
        downloadedOnly: _scene == RoomtoneScene.downloadsEmpty,
      ),
      RoomtonePlace.record => RoomtoneRecorder(
        asking: switch (_scene) {
          RoomtoneScene.discard => RoomtoneRecorderAsk.discard,
          RoomtoneScene.export => RoomtoneRecorderAsk.export,
          _ => null,
        },
      ),
      RoomtonePlace.settings => const RoomtoneSettings(),
    };
    final width = MediaQuery.sizeOf(context).width;
    return StudioScaffold(
      destinations: _places,
      selectedIndex: _place.index,
      onDestinationSelected: (i) => go(RoomtonePlace.values[i]),
      header: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StudioLamp(on: true),
          const SizedBox(width: StudioSpacing.small),
          Flexible(
            child: Text(
              width >= 1024 ? 'Roomtone' : 'RT',
              style: theme.textTheme.title.copyWith(color: theme.colors.legend),
            ),
          ),
        ],
      ),
      navigationFooter: !signedIn
          ? StudioListTile(
              title: Text('Sign in'),
              leading: const Icon(LucideIcons.userRound),
              onTap: () => go(RoomtonePlace.settings),
              showChevron: false,
            )
          : StudioListTile(
              title: Text(roomtoneListener.name),
              subtitle: Text(roomtoneBreakable(roomtoneListener.email)),
              leading: StudioAvatar(name: roomtoneListener.name, size: 32),
              onTap: () => go(RoomtonePlace.settings),
              showChevron: false,
            ),
      body: wide
          ? Navigator(
              key: _desk,
              // A place is swapped in place: no page change.
              pages: [_PlacePage(key: ValueKey(_place), child: page)],
              onDidRemovePage: (_) {},
            )
          : KeyedSubtree(key: ValueKey(_place), child: page),
    );
  }
}

/// One of Roomtone's pages: its faceplate bar, then its content down one
/// column that starts on the page's edge and stands at most [maxWidth] wide;
/// [bottom] pinned under it.
class RoomtonePage extends StatelessWidget {
  /// A page titled [title].
  const RoomtonePage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.maxWidth = StudioMetrics.readingWidth,
  });

  /// The page's name.
  final String title;

  /// What it holds, top to bottom.
  final List<Widget> children;

  /// Keys in its bar.
  final List<Widget> actions;

  /// What stands pinned at its foot: the main action.
  final Widget? bottom;

  /// The widest its column stands.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = context.studioTheme;
    final c = theme.colors;
    final margin = StudioSpacing.pageMargin(MediaQuery.sizeOf(context).width);
    final pad = MediaQuery.paddingOf(context);
    return StudioSurface(
      decoration: StudioDecoration(
        fill: c.panel,
        fillLow: c.panelLow,
        depth: StudioDepth.level,
        radius: 0,
        brushed: true,
        foreground: c.legend,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudioAppBar(title: Text(title), actions: actions),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  StudioSpacing.large,
                  margin,
                  StudioSpacing.huge + (bottom == null ? pad.bottom : 0),
                ),
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (bottom != null)
            StudioSurface(
              decoration: StudioDecoration(
                fill: c.bar,
                fillLow: c.barLow,
                depth: StudioDepth.level,
                radius: 0,
                brushed: true,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  StudioSpacing.medium,
                  margin,
                  StudioSpacing.medium + pad.bottom,
                ),
                // The width of the page on a phone, as StudioScreen's
                // footer; wider, at the end of the page's column, where a
                // desk's main key stands.
                child: MediaQuery.sizeOf(context).width < StudioMetrics.tablet
                    ? bottom
                    : Align(
                        alignment: AlignmentDirectional.topStart,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: bottom,
                          ),
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

/// From this window width the Library stands beside its player.
const double roomtoneDeskWidth = 1024;

/// A gap between groups on a page.
const roomtoneGroupGap = SizedBox(height: StudioSpacing.extraLarge);

/// Whether the window is a desk's: groups stand side by side.
bool roomtoneDesk(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= StudioMetrics.desk;

/// The column a page of groups takes: a reading width, or on a desk room
/// for two columns side by side.
double roomtonePageWidth(BuildContext context) =>
    roomtoneDesk(context) ? 1080 : StudioMetrics.readingWidth;

/// Two columns of groups side by side on a desk ([start] and [end]); below
/// it they stack, a group gap between them (guidance rule 11).
List<Widget> roomtoneColumns(
  BuildContext context,
  List<Widget> start,
  List<Widget> end,
) {
  if (!roomtoneDesk(context)) return [...start, roomtoneGroupGap, ...end];
  Widget column(List<Widget> children) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  return [
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        column(start),
        const SizedBox(width: StudioSpacing.extraLarge),
        column(end),
      ],
    ),
  ];
}

/// One of the app's places at the root of the frame's navigator: swapped in
/// place when the navigation changes it, never slid in.
class _PlacePage extends Page<void> {
  const _PlacePage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => child,
  );
}
