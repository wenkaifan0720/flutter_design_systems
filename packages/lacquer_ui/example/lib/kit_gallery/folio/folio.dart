/// Folio, a reading log set in Lacquer: the look's Overview, then the
/// Library, Notes and Settings, moved between by the look's own navigation
/// (the places at a phone's foot, the rail from 600, the side column from
/// 1024), a book's page, the form that adds one, the dialog that removes
/// one and the sheet that moves one to another shelf.
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'data.dart';
import 'library.dart';
import 'progress.dart';
import 'notes.dart';
import 'overview.dart';
import 'settings.dart';
import 'words.dart';

export 'words.dart';

/// Folio's places, in its navigation's order.
enum FolioPlace {
  /// The shelves and the book being read.
  library,

  /// The notes kept in the books.
  notes,

  /// Settings.
  settings,

  /// The look's pitch and its parts' index (About, the last place).
  overview,
}

/// A moment inside a place, a link can open.
enum FolioScene {
  /// A book's page.
  book,

  /// The form that adds a book.
  add,

  /// The form, saved with no title.
  addError,

  /// A book's page asking whether to remove it.
  delete,

  /// The sheet moving a book to another shelf.
  move,

  /// The reader's progress: the week, the months, the kinds, the year.
  progress,
}

/// Day, night, or the system's.
enum FolioAppearance {
  /// Day.
  light,

  /// Night.
  dark,

  /// The system's.
  system,
}

/// The reader's preferences.
class FolioPrefs extends ChangeNotifier {
  /// Preferences.
  /// Preferences; Arabic ([locale] `ar`) reads right to left whatever
  /// [direction] says.
  FolioPrefs({
    this.appearance = FolioAppearance.dark,
    TextDirection direction = TextDirection.ltr,
    this.locale = const Locale('en'),
    this.palette = 'noire',
    this.ornament = LacquerOrnament.full,
  }) : direction = locale.languageCode == 'ar' ? TextDirection.rtl : direction;

  /// The language: English or Arabic.
  Locale locale;

  /// How much of the look's ornament the app wears (Settings → Effects,
  /// the live demo of [LacquerOrnament]).
  LacquerOrnament ornament;

  /// Day, night, or the system's.
  FolioAppearance appearance;

  /// The reading direction.
  TextDirection direction;

  /// The lacquer, one of [LacquerThemeData.presets].
  String palette;

  /// The words' size, as a factor.
  double textSize = 1;

  /// Whether a reminder comes each evening.
  bool reminder = true;

  /// Whether a book's progress shows on its row.
  bool progressOnRows = true;

  /// Whether audiobooks count as read.
  bool audiobooks = false;

  /// The day a reading week starts on.
  String weekStart = 'Monday';

  /// Changes the preferences and tells the app.
  void update(void Function(FolioPrefs prefs) change) {
    change(this);
    notifyListeners();
  }

  /// The preferences above [context].
  static FolioPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FolioScope>()!.notifier!;
}

class _FolioScope extends InheritedNotifier<FolioPrefs> {
  const _FolioScope({required FolioPrefs prefs, required super.child})
    : super(notifier: prefs);
}

// Rings each time the frame's state changes: the shelf shown, a book
// moved, read on, kept or removed.
class _FrameChanges extends ChangeNotifier {
  void ring() => notifyListeners();
}

// The frame, for the pages in it and those pushed over it; a page that reads
// it rebuilds when the frame changes, so the shelf's plaque, its rows and a
// book's details all follow one selection.
class _FolioFrameScope extends InheritedNotifier<_FrameChanges> {
  const _FolioFrameScope({
    required this.frame,
    required _FrameChanges changes,
    required super.child,
  }) : super(notifier: changes);

  final GlobalKey<FolioFrameState> frame;

  @override
  bool updateShouldNotify(_FolioFrameScope old) =>
      old.frame != frame || super.updateShouldNotify(old);
}

/// A part's gallery page: its title and how to build it.
typedef FolioPart = ({String title, Widget Function(Brightness) build});

/// The Folio app.
class FolioApp extends StatefulWidget {
  /// Folio, opened on [initialPlace] (and [initialScene]).
  const FolioApp({
    super.key,
    this.initialPlace = FolioPlace.overview,
    this.initialScene,
    this.initialAppearance = FolioAppearance.dark,
    this.initialDirection = TextDirection.ltr,
    this.initialLocale,
    this.localizationsDelegates,
    this.initialPalette = 'noire',
    this.initialOrnament = LacquerOrnament.full,
    this.textScale,
    this.parts = const [],
    this.initialPart,
  });

  /// The place it opens on.
  final FolioPlace initialPlace;

  /// The moment it opens on.
  final FolioScene? initialScene;

  /// Day or night at first.
  final FolioAppearance initialAppearance;

  /// The reading direction at first.
  final TextDirection initialDirection;

  /// The language at first; when null, Arabic right to left and English
  /// left to right, as [initialDirection] says. English right to left is
  /// `Locale('en')` with [TextDirection.rtl].
  final Locale? initialLocale;

  /// The app's localizations delegates, in place of Folio's own: an app with
  /// material_ui passes `GlobalMaterialLocalizations.delegates` and
  /// `RawWidgetsLocalizations.delegate`. Folio's own give ui_core's words
  /// in its language and Flutter's in English.
  final List<LocalizationsDelegate<Object?>>? localizationsDelegates;

  /// The lacquer at first.
  final String initialPalette;

  /// How much ornament the app wears at first.
  final LacquerOrnament initialOrnament;

  /// The words' scale.
  final double? textScale;

  /// The gallery's part pages.
  final List<FolioPart> parts;

  /// A part page to open over the Overview.
  final int? initialPart;

  @override
  State<FolioApp> createState() => _FolioAppState();
}

class _FolioAppState extends State<FolioApp> {
  late final FolioPrefs _prefs = FolioPrefs(
    appearance: widget.initialAppearance,
    direction: widget.initialDirection,
    locale:
        widget.initialLocale ??
        (widget.initialDirection == TextDirection.rtl
            ? const Locale('ar')
            : const Locale('en')),
    palette: widget.initialPalette,
    ornament: widget.initialOrnament,
  )..textSize = widget.textScale ?? 1;
  final _frame = GlobalKey<FolioFrameState>();
  final _frameChanges = _FrameChanges();

  @override
  void dispose() {
    _prefs.dispose();
    _frameChanges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _prefs,
    builder: (context, _) {
      final frame = FolioFrame(
        key: _frame,
        arabic: FolioWords.forLocale(_prefs.locale).arabic,
        initialPlace: widget.initialPlace,
        initialScene: widget.initialScene,
        parts: widget.parts,
        initialPart: widget.initialPart,
      );
      return Semantics(
        container: true,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: FolioWords.forLocale(_prefs.locale).folio,
          locale: _prefs.locale,
          // Folio's routes are Material's, which read their page change
          // from Material's theme: Lacquer's, given here.
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: lacquerPageTransitions,
            ),
          ),
          localizationsDelegates:
              widget.localizationsDelegates ??
              const [
                RawWidgetsLocalizations.delegate,
                _MaterialInEnglish(),
                _CupertinoInEnglish(),
                _WidgetsInEnglish(),
              ],
          supportedLocales: FolioWords.supportedLocales,
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(builder: (_) => frame),
          ],
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => frame),
          builder: (context, child) {
            final platform = MediaQuery.platformBrightnessOf(context);
            final brightness = switch (_prefs.appearance) {
              FolioAppearance.light => Brightness.light,
              FolioAppearance.dark => Brightness.dark,
              FolioAppearance.system => platform,
            };
            Widget app = AnimatedLacquerTheme(
              data: LacquerThemeData.preset(
                _prefs.palette,
                brightness,
              ).copyWith(ornament: _prefs.ornament),
              child: KitGalleryScope(
                child: LacquerToaster(child: child ?? const SizedBox.shrink()),
              ),
            );
            if (_prefs.textSize != 1) {
              app = MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(_prefs.textSize)),
                child: app,
              );
            }
            return _FolioScope(
              prefs: _prefs,
              child: _FolioFrameScope(
                frame: _frame,
                changes: _frameChanges,
                child: Directionality(
                  textDirection: _prefs.direction,
                  child: app,
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

/// Folio's frame: its places, its shelves, and the page open in it.
class FolioFrame extends StatefulWidget {
  /// The frame.
  const FolioFrame({
    super.key,
    this.initialPlace = FolioPlace.overview,
    this.initialScene,
    this.parts = const [],
    this.initialPart,
    this.arabic = false,
  });

  /// The place it opens on.
  final FolioPlace initialPlace;

  /// The moment it opens on.
  final FolioScene? initialScene;

  /// The gallery's part pages.
  final List<FolioPart> parts;

  /// A part page to open at first.
  final int? initialPart;

  /// Whether its library opens with the books and notes in Arabic.
  final bool arabic;

  /// The frame above [context] (or the app's, from a pushed page); the
  /// caller rebuilds when the frame changes.
  static FolioFrameState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_FolioFrameScope>()!;
    return context.findAncestorStateOfType<FolioFrameState>() ??
        scope.frame.currentState!;
  }

  @override
  State<FolioFrame> createState() => FolioFrameState();
}

/// The frame's state: the place, the shelves, and the ways to change them.
class FolioFrameState extends State<FolioFrame> {
  late FolioPlace _place = widget.initialPlace;
  final _desk = GlobalKey<NavigatorState>();

  /// The books.
  late final List<FolioBook> books = [
    ...widget.arabic ? folioBooksArabic : folioBooks,
  ];

  /// The notes.
  late final List<FolioNote> notes = [
    ...widget.arabic ? folioNotesArabic : folioNotes,
  ];

  /// The shelf the library shows.
  FolioShelf shelf = FolioShelf.reading;

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    context.getInheritedWidgetOfExactType<_FolioFrameScope>()?.notifier?.ring();
  }

  /// Whether the window is wide enough for a rail or a side column.
  bool get wide => MediaQuery.sizeOf(context).width >= 600;

  /// The book [id].
  FolioBook book(String id) => books.firstWhere((b) => b.id == id);

  /// The books on [shelf].
  List<FolioBook> get shelved => [
    for (final b in books)
      if (b.shelf == shelf) b,
  ];

  @override
  void initState() {
    super.initState();
    final scene = widget.initialScene;
    if (scene != null) {
      _place = FolioPlace.library;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        switch (scene) {
          case FolioScene.add || FolioScene.addError:
            push(FolioAddBookPage(showErrors: scene == FolioScene.addError));
          case FolioScene.progress:
            push(const FolioProgressPage());
          case FolioScene.book || FolioScene.delete || FolioScene.move:
            push(const FolioBookPage(bookId: 'gatsby'));
            if (scene == FolioScene.book) return;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final at = _desk.currentContext ?? context;
              if (scene == FolioScene.delete) {
                askRemove(at, 'gatsby');
              } else {
                askMove(at, 'gatsby');
              }
            });
        }
      });
    }
    final part = widget.initialPart;
    if (part != null && part >= 0 && part < widget.parts.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          push(
            widget.parts[part].build(context.lacquerTheme.colors.brightness),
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
  void go(FolioPlace place) => setState(() => _place = place);

  /// Shows the books on [shelf].
  void showShelf(FolioShelf shelf) => setState(() => this.shelf = shelf);

  /// Opens book [id]'s page.
  void open(String id) => push(FolioBookPage(bookId: id));

  /// Opens the form that adds a book.
  void add() => push(const FolioAddBookPage());

  /// Puts [book] on its shelf and shows that shelf.
  void keep(FolioBook book) => setState(() {
    books.insert(0, book);
    shelf = book.shelf;
    _place = FolioPlace.library;
  });

  /// Moves book [id] ten pages on.
  void readOn(String id) {
    final at = books.indexWhere((b) => b.id == id);
    final was = books[at];
    final page = (was.page + 10).clamp(0, was.pages);
    setState(() => books[at] = was.copyWith(page: page));
    final w = FolioWords.of(context);
    showLacquerToast(
      context,
      w.pageOf(page, was.pages),
      title: w.progressSaved,
      actionLabel: w.undo,
      onAction: () => setState(() => books[at] = was),
    );
  }

  /// Asks whether to remove book [id], and removes it if so.
  Future<void> askRemove(BuildContext context, String id) async {
    final doomed = book(id);
    final w = FolioWords.of(context);
    // The title stands in the locale's quotation marks, isolated from the
    // sentence: it reads in its own order in either direction.
    final sure = await showLacquerDialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => LacquerDialog(
        title: w.removeTitle(doomed.title),
        content: Text(w.removeBody),
        actions: [
          LacquerButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(w.keep),
          ),
          LacquerButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(w.remove),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final at = books.indexWhere((b) => b.id == id);
    if (context.mounted) Navigator.of(context).maybePop();
    setState(() => books.removeAt(at));
    if (!mounted) return;
    showLacquerToast(
      this.context,
      w.removed(doomed.title),
      actionLabel: w.undo,
      onAction: () => setState(() => books.insert(at, doomed)),
    );
  }

  /// Offers the shelves to move book [id] to, and moves it.
  Future<void> askMove(BuildContext context, String id) async {
    final moving = book(id);
    final w = FolioWords.of(context);
    final to = await showLacquerBottomSheet<FolioShelf>(
      context: context,
      title: w.moveToShelf,
      builder: (context) => FolioShelfChoice(
        initial: moving.shelf,
        onChosen: (s) => Navigator.of(context).pop(s),
      ),
    );
    if (to == null || to == moving.shelf || !mounted) return;
    final at = books.indexWhere((b) => b.id == id);
    setState(() => books[at] = moving.copyWith(shelf: to));
    showLacquerToast(
      this.context,
      w.movedTo(to),
      actionLabel: w.undo,
      onAction: () => setState(() => books[at] = moving),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final w = FolioWords.of(context);
    final places = [
      LacquerDestination(icon: LucideIcons.libraryBig, label: w.library),
      LacquerDestination(icon: LucideIcons.notebookPen, label: w.notes),
      LacquerDestination(icon: LucideIcons.settings, label: w.settings),
      LacquerDestination(icon: LucideIcons.gem, label: w.about),
    ];
    final page = switch (_place) {
      FolioPlace.overview => FolioOverview(parts: widget.parts),
      FolioPlace.library => const FolioLibrary(),
      FolioPlace.notes => const FolioNotes(),
      FolioPlace.settings => const FolioSettings(),
    };
    final reading = books.where((b) => b.shelf == FolioShelf.reading).length;
    return LacquerScaffold(
      destinations: places,
      selectedIndex: _place.index,
      onDestinationSelected: (i) => go(FolioPlace.values[i]),
      header: const FolioBrand(large: true),
      sideFooter: Text(
        w.sideFooter(reading, books.length),
        style: theme.textTheme.secondary,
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

/// Folio's mark: a brass lozenge and, when [large], its name in Marcellus.
class FolioBrand extends StatelessWidget {
  /// The mark, with the name when [large].
  const FolioBrand({super.key, this.large = false});

  /// Whether the name stands beside the mark.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final name = FolioWords.of(context).folio;
    const mark = LacquerLozenge(size: 14);
    if (!large) return Semantics(label: name, child: mark);
    // Tracked in Latin; Arabic's letters join, so none right to left.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        children: [
          mark,
          const SizedBox(width: LacquerSpacing.medium),
          Text(
            name,
            style: theme.textTheme.title.copyWith(letterSpacing: rtl ? 0 : 1.2),
          ),
        ],
      ),
    );
  }
}

/// A Folio page: its top bar (a back button when it was pushed), its
/// content in a column at most [maxWidth] wide on the page's start edge.
class FolioPage extends StatelessWidget {
  /// A page.
  const FolioPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.footer,
    this.maxWidth = LacquerScreen.pageWidth,
  });

  /// Its title.
  final String title;

  /// Its content.
  final List<Widget> children;

  /// Buttons at the top bar's end.
  final List<Widget> actions;

  /// Buttons at its foot.
  final Widget? footer;

  /// The widest its content stands.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final canPop = route?.canPop ?? false;
    return LacquerScreen(
      maxWidth: maxWidth,
      topBar: LacquerAppBar(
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

/// How wide [words] stand in the body's face (or [style]) at the text
/// size in effect: what a layout reserves before it shares a row.
double folioWordsWidth(BuildContext context, String words, {TextStyle? style}) {
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: style ?? context.lacquerTheme.textTheme.body,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

/// The space between groups on a page.
const folioGroupGap = SizedBox(height: LacquerSpacing.extraLarge);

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

// Flutter's own words in English, whatever the locale, under Folio's
// default delegates: an app with material_ui gives its own (see
// [FolioApp.localizationsDelegates]); Lacquer's words come from ui_core's
// [RawWidgetsLocalizations], in Arabic too.
class _MaterialInEnglish extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialInEnglish();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialInEnglish old) => false;
}

class _CupertinoInEnglish
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoInEnglish();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoInEnglish old) => false;
}

// English's widget words, but the locale's direction.
class _WidgetsInEnglish extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsInEnglish();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _DirectedWidgetsLocalizations(
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        ),
      );

  @override
  bool shouldReload(_WidgetsInEnglish old) => false;
}

class _DirectedWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _DirectedWidgetsLocalizations(this.textDirection);

  @override
  final TextDirection textDirection;
}
