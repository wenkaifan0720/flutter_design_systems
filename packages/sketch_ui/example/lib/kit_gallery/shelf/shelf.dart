/// Shelf, a reading notebook set in Sketch: the Overview, the Books (the
/// list and a book side by side from 1024), a book with its notes, a form
/// to add one, a page lending one, the reading log, and Settings, moved between by the look's own navigation
/// (the row of places at a phone's foot, the rail from 600, the side
/// column from 1024).
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'add.dart';
import 'book.dart';
import 'books.dart';
import 'data.dart';
import 'lend.dart';
import 'messages.dart';
import 'overview.dart';
import 'progress.dart';
import 'settings.dart';
import 'shelf_state.dart';

/// Shelf's places, in its navigation's order.
enum ShelfPlace {
  /// The look's pitch, the reading now and the parts' index.
  overview,

  /// Every book.
  books,

  /// Settings.
  settings,
}

/// A moment inside a place, a link can open.
enum ShelfScene {
  /// The book being read, open.
  book,

  /// The book open, asking whether to remove it.
  delete,

  /// The form adding a book.
  add,

  /// The form, saved with no title.
  addError,

  /// The sheet sorting the books.
  sort,

  /// The page lending the book being read.
  lend,

  /// The reading log.
  progress,
}

/// Day, night, or the system's.
enum ShelfAppearance {
  /// Day.
  light,

  /// Night.
  dark,

  /// The system's.
  system,
}

/// The reader's preferences.
class ShelfPrefs extends ChangeNotifier {
  /// Preferences: Arabic when [locale] is, or when none is given and
  /// [direction] is right to left; Arabic reads right to left.
  ShelfPrefs({
    this.appearance = ShelfAppearance.light,
    TextDirection direction = TextDirection.ltr,
    Locale? locale,
    this.density,
    this.palette = 'blue',
    this.effects = SketchEffects.full,
  }) : locale =
           locale ??
           (direction == TextDirection.rtl
               ? const Locale('ar')
               : const Locale('en')),
       direction = locale?.languageCode == 'ar' ? TextDirection.rtl : direction;

  /// Day, night, or the system's.
  ShelfAppearance appearance;

  /// The app's language: English (`en`) or Arabic (`ar`).
  Locale locale;

  /// The reading direction.
  TextDirection direction;

  /// The controls' density; the platform's when null.
  SketchDensity? density;

  /// The palette's id.
  String palette;

  /// The look's effects: full, quiet, plain, or a mix.
  SketchEffects effects;

  /// Whether a reminder comes each evening.
  bool reminder = true;

  /// Whether the cards show how far a book is.
  bool showProgress = true;

  /// Minutes a day.
  double goal = 30;

  /// How the books are sorted.
  String sort = shelfSorts.first;

  /// Switches the language, and the reading direction with it.
  void setLocale(Locale next) => update((p) {
    p.locale = next;
    p.direction = next.languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;
  });

  /// Changes the preferences and tells the app.
  void update(void Function(ShelfPrefs prefs) change) {
    change(this);
    notifyListeners();
  }

  /// The preferences above [context].
  static ShelfPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShelfScope>()!.notifier!;
}

class _ShelfScope extends InheritedNotifier<ShelfPrefs> {
  const _ShelfScope({required ShelfPrefs prefs, required super.child})
    : super(notifier: prefs);
}

class _ShelfFrameScope extends InheritedWidget {
  const _ShelfFrameScope({required this.frame, required super.child});

  final GlobalKey<ShelfFrameState> frame;

  @override
  bool updateShouldNotify(_ShelfFrameScope old) => old.frame != frame;
}

/// A part's gallery page: its title and how to build it.
typedef ShelfPart = ({String title, Widget Function(Brightness) build});

/// The Shelf app.
class ShelfApp extends StatefulWidget {
  /// Shelf, opened on [initialPlace] (and [initialScene]).
  const ShelfApp({
    super.key,
    this.initialPlace = ShelfPlace.overview,
    this.initialScene,
    this.initialAppearance = ShelfAppearance.light,
    this.initialDirection = TextDirection.ltr,
    this.initialLocale,
    this.initialDensity,
    this.initialPalette,
    this.initialEffects = SketchEffects.full,
    this.textScale,
    this.parts = const [],
    this.initialPart,
  });

  /// The place it opens on.
  final ShelfPlace initialPlace;

  /// The moment it opens on.
  final ShelfScene? initialScene;

  /// Day or night at first.
  final ShelfAppearance initialAppearance;

  /// The reading direction at first.
  final TextDirection initialDirection;

  /// The language at first; Arabic when null and [initialDirection] is
  /// right to left, else English.
  final Locale? initialLocale;

  /// The density at first.
  final SketchDensity? initialDensity;

  /// The palette at first; the gallery's preset when null.
  final String? initialPalette;

  /// The effects at first.
  final SketchEffects initialEffects;

  /// The words' scale.
  final double? textScale;

  /// The gallery's part pages.
  final List<ShelfPart> parts;

  /// A part page to open over the Overview.
  final int? initialPart;

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  late final ShelfPrefs _prefs = ShelfPrefs(
    appearance: widget.initialAppearance,
    direction: widget.initialDirection,
    locale: widget.initialLocale,
    density: widget.initialDensity,
    palette: widget.initialPalette ?? kitShownPreset,
    effects: widget.initialEffects,
  );
  final _library = ShelfLibrary();
  final _frame = GlobalKey<ShelfFrameState>();

  @override
  void dispose() {
    _prefs.dispose();
    _library.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _prefs,
    builder: (context, _) {
      final frame = ShelfFrame(
        key: _frame,
        initialPlace: widget.initialPlace,
        initialScene: widget.initialScene,
        parts: widget.parts,
        initialPart: widget.initialPart,
      );
      return Semantics(
        container: true,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: ShelfLocalizations(_prefs.locale).appTitle,
          // Shelf's routes are Material's, which read their page change from
          // Material's theme: Sketch's, given here.
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: sketchPageTransitions,
            ),
          ),
          locale: _prefs.locale,
          // Shelf's words and ui_core's (dates and digits too) in English
          // or Arabic; Material's and Cupertino's own few in English for both.
          localizationsDelegates: const [
            ShelfLocalizations.delegate,
            RawWidgetsLocalizations.delegate,
            _MaterialWords(),
            _CupertinoWords(),
            DefaultWidgetsLocalizations.delegate,
          ],
          supportedLocales: ShelfLocalizations.supportedLocales,
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(builder: (_) => frame),
          ],
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => frame),
          builder: (context, child) {
            final platform = MediaQuery.platformBrightnessOf(context);
            final brightness = switch (_prefs.appearance) {
              ShelfAppearance.light => Brightness.light,
              ShelfAppearance.dark => Brightness.dark,
              ShelfAppearance.system => platform,
            };
            final shown = kitShownTheme?.call(brightness);
            Widget app = AnimatedSketchTheme(
              data:
                  (shown ??
                          SketchThemeData.preset(
                            _prefs.palette,
                            brightness,
                            density: _prefs.density,
                          ))
                      .copyWith(effects: _prefs.effects),
              child: KitGalleryScope(
                child: SketchToaster(child: child ?? const SizedBox.shrink()),
              ),
            );
            final scale = widget.textScale;
            if (scale != null) {
              app = MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: app,
              );
            }
            return _ShelfScope(
              prefs: _prefs,
              child: ShelfLibraryScope(
                library: _library,
                child: _ShelfFrameScope(
                  frame: _frame,
                  child: Directionality(
                    textDirection: _prefs.direction,
                    child: app,
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

/// Shelf's frame: its places, its books, and the page open in it.
class ShelfFrame extends StatefulWidget {
  /// The frame.
  const ShelfFrame({
    super.key,
    this.initialPlace = ShelfPlace.overview,
    this.initialScene,
    this.parts = const [],
    this.initialPart,
  });

  /// The place it opens on.
  final ShelfPlace initialPlace;

  /// The moment it opens on.
  final ShelfScene? initialScene;

  /// The gallery's part pages.
  final List<ShelfPart> parts;

  /// A part page to open at first.
  final int? initialPart;

  /// The frame above [context] (or the app's, from a pushed page).
  static ShelfFrameState of(BuildContext context) =>
      context.findAncestorStateOfType<ShelfFrameState>() ??
      context
          .getInheritedWidgetOfExactType<_ShelfFrameScope>()!
          .frame
          .currentState!;

  @override
  State<ShelfFrame> createState() => ShelfFrameState();
}

/// The frame's state: the place, the page open in it, and the actions on
/// a book. The books themselves, the one chosen and the list's filter are
/// [ShelfLibrary]'s.
class ShelfFrameState extends State<ShelfFrame> {
  late ShelfPlace _place = widget.initialPlace;
  final _desk = GlobalKey<NavigatorState>();

  ShelfLibrary get _library => ShelfLibrary.read(context);

  /// Whether the window is wide enough for a rail or a side column.
  bool get wide => MediaQuery.sizeOf(context).width >= 600;

  /// Whether the list and a book stand side by side.
  bool get split => MediaQuery.sizeOf(context).width >= 1024;

  @override
  void initState() {
    super.initState();
    final scene = widget.initialScene;
    if (scene != null) {
      _place = scene == ShelfScene.progress
          ? ShelfPlace.overview
          : ShelfPlace.books;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        switch (scene) {
          case ShelfScene.book || ShelfScene.delete:
            final first = _library.books.first.id;
            open(first);
            if (scene == ShelfScene.delete) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  askRemove(_desk.currentContext ?? context, first);
                }
              });
            }
          case ShelfScene.add || ShelfScene.addError:
            push(ShelfAddPage(showErrors: scene == ShelfScene.addError));
          case ShelfScene.sort:
            askSort(_desk.currentContext ?? context);
          case ShelfScene.lend:
            lend(_library.books.first.id);
          case ShelfScene.progress:
            log();
        }
      });
    }
    final part = widget.initialPart;
    if (part != null && part >= 0 && part < widget.parts.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          push(
            widget.parts[part].build(SketchTheme.of(context).colors.brightness),
          );
        }
      });
    }
  }

  /// Pushes [page] over the place (inside the desk beside the places from
  /// 600).
  void push(Widget page) {
    final route = MaterialPageRoute<void>(builder: (_) => page);
    final desk = _desk.currentState;
    if (desk != null) {
      desk.push(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  /// Goes to [place].
  void go(ShelfPlace place) => setState(() => _place = place);

  /// Chooses book [id] and opens it: beside the list on a desktop, pushed
  /// elsewhere.
  void open(String id) {
    _library.choose(id);
    if (split) {
      if (_place != ShelfPlace.books) setState(() => _place = ShelfPlace.books);
    } else {
      push(ShelfBookPage(bookId: id));
    }
  }

  /// Opens the form adding a book.
  void add() => push(const ShelfAddPage());

  /// Opens the page lending book [id].
  void lend(String id) => push(ShelfLendPage(bookId: id));

  /// Opens the reading log.
  void log() => push(const ShelfProgressPage());

  /// Puts [book] on the shelf.
  void addBook(ShelfBook book) => _library.add(book);

  /// Moves book [id] on by [pages].
  void readOn(String id, int pages) {
    final b = _library.readOn(id, pages);
    if (b == null) return;
    showSketchToast(
      context,
      ShelfLocalizations.of(context).progressSaved(b.read, b.pages),
    );
  }

  /// Asks whether to remove book [id], and removes it if so.
  Future<void> askRemove(BuildContext context, String id) async {
    final doomed = _library.find(id);
    if (doomed == null) return;
    final words = ShelfLocalizations.of(context);
    final sure = await showSketchDialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => SketchDialog(
        title: words.removeTitle(doomed.title),
        content: Text(words.removeNote),
        actions: [
          SketchButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(words.keepIt),
          ),
          SketchButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(words.remove),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (!split && context.mounted) Navigator.of(context).maybePop();
    final library = _library;
    final at = library.remove(id);
    if (at < 0 || !mounted) return;
    showSketchToast(
      this.context,
      words.bookRemoved,
      actionLabel: words.undo,
      onAction: () => library.restore(at, doomed),
    );
  }

  /// Offers the orders the books can be in.
  Future<void> askSort(BuildContext context) async {
    final prefs = ShelfPrefs.of(this.context);
    final words = ShelfLocalizations.of(this.context);
    final choice = GlobalKey<_SortChoiceState>();
    // Done is the sheet's own key at its foot, so on a desk the dialog it
    // becomes has that one key and no second Close beside it.
    final sort = await showSketchBottomSheet<String>(
      context: context,
      title: words.sortBooksBy,
      footer: [
        Builder(
          builder: (context) => SketchButton.primary(
            onPressed: () =>
                Navigator.of(context)
                    .pop(choice.currentState?.sort ?? prefs.sort),
            child: Text(words.done),
          ),
        ),
      ],
      builder: (context) => _SortChoice(key: choice, initial: prefs.sort),
    );
    if (sort != null) prefs.update((p) => p.sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    final words = ShelfLocalizations.of(context);
    final places = [
      SketchDestination(icon: LucideIcons.house, label: words.overview),
      SketchDestination(icon: LucideIcons.libraryBig, label: words.books),
      SketchDestination(icon: LucideIcons.settings, label: words.settings),
    ];
    final page = switch (_place) {
      ShelfPlace.overview => ShelfOverview(parts: widget.parts),
      ShelfPlace.books => const ShelfBooks(),
      ShelfPlace.settings => const ShelfSettings(),
    };
    final books = ShelfLibrary.of(context).books;
    final reading = books.where((b) => b.status == ShelfStatus.reading).length;
    return SketchScaffold(
      destinations: places,
      selectedIndex: _place.index,
      onDestinationSelected: (i) => go(ShelfPlace.values[i]),
      header: const ShelfBrand(),
      action: SketchIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: words.addBook,
        onPressed: add,
      ),
      // The main action, filled with the ink, apart from the places under it.
      wideAction: SketchButton.primary(
        icon: const Icon(LucideIcons.plus),
        onPressed: add,
        child: Text(words.addBook),
      ),
      sideFooter: Padding(
        padding: const EdgeInsetsDirectional.only(start: SketchSpacing.medium),
        child: Text(
          words.shelfCount(books.length, reading),
          style: SketchTheme.of(context).textTheme.bodySmall,
        ),
      ),
      body: wide
          ? Semantics(
              container: true,
              child: Navigator(
                key: _desk,
                pages: [_PlacePage(key: ValueKey(_place), child: page)],
                onDidRemovePage: (_) {},
              ),
            )
          : KeyedSubtree(key: ValueKey(_place), child: page),
    );
  }
}

class _SortChoice extends StatefulWidget {
  const _SortChoice({super.key, required this.initial});

  final String initial;

  @override
  State<_SortChoice> createState() => _SortChoiceState();
}

class _SortChoiceState extends State<_SortChoice> {
  late String sort = widget.initial;

  @override
  Widget build(BuildContext context) {
    final words = ShelfLocalizations.of(context);
    return SketchRadioGroup<String>(
      semanticLabel: words.sortBooksBy,
      options: shelfSorts,
      groupValue: sort,
      labelOf: words.sortName,
      onChanged: (v) => setState(() => sort = v),
    );
  }
}

/// Shelf's mark: a book drawn in the ink, and its name in the hand.
class ShelfBrand extends StatelessWidget {
  /// The mark.
  const ShelfBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final name = ShelfLocalizations.of(context).appTitle;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(LucideIcons.bookMarked, size: 26, color: theme.colors.accent),
          const SizedBox(width: SketchSpacing.small),
          Text(name, style: theme.textTheme.headline),
        ],
      ),
    );
  }
}

/// A Shelf page: its top bar (a back key when it was pushed), its content
/// in a column at most [maxWidth] wide on the page's start edge.
class ShelfPage extends StatelessWidget {
  /// A page.
  const ShelfPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.footer,
    this.maxWidth = SketchScreen.pageWidth,
  });

  /// Its title.
  final String title;

  /// Its content.
  final List<Widget> children;

  /// Keys at the top bar's end.
  final List<Widget> actions;

  /// Keys at its foot.
  final Widget? footer;

  /// The widest its content stands.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final canPop = route?.canPop ?? false;
    return SketchScreen(
      maxWidth: maxWidth,
      topBar: SketchAppBar(
        title: title,
        onBack: canPop ? () => Navigator.of(context).maybePop() : null,
        actions: actions,
      ),
      footer: footer,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// The space between groups on a page.
const shelfGroupGap = SizedBox(height: SketchSpacing.section - 8);

// Material's few words (a route's semantics) in English for every locale
// Shelf speaks: its own words, and ui_core's, are Arabic in Arabic.
class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

// Cupertino's few words in English for any locale, as Material's.
class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}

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
