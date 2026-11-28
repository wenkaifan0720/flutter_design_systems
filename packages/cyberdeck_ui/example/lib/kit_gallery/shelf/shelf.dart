/// Shelf, a reading list set in Cyberdeck: the look's Overview, then Books,
/// a book's page, Add book and Settings, moved between by the look's own
/// navigation (the bar at a phone's foot, the rail from 600, the side
/// column from 1024), a delete that asks first and a toast that undoes it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'add_book.dart';
import 'book.dart';
import 'books.dart';
import 'data.dart';
import 'l10n.dart';
import 'overview.dart';
import 'settings.dart';

export 'l10n.dart';

/// Shelf's places, in its navigation's order.
enum ShelfPlace {
  /// The look's pitch and its parts' index.
  overview,

  /// The books.
  books,

  /// A new book's form.
  add,

  /// Settings.
  settings,
}

/// A moment inside a place, a link can open.
enum ShelfScene {
  /// A book's page, pushed over the books (or focused in the desk pane).
  book,

  /// A book's page asking whether to delete it.
  delete,

  /// The books just after a delete, its toast offering an undo.
  undo,

  /// Add book after a save with no title.
  addInvalid,

  /// The books with the Sort bottom sheet open (standing on the bar on phone,
  /// centered dialog on desktop).
  sort,

  /// The books in an offline / empty filtered state with a banner and empty
  /// schematic state.
  empty,
}

/// The reader's preferences.
class ShelfPrefs extends ChangeNotifier {
  /// Preferences.
  ShelfPrefs({
    this.brightness = Brightness.dark,
    TextDirection direction = TextDirection.ltr,
    Locale? locale,
    String? palette,
    this.effects = CyberdeckEffects.full,
  }) : locale =
           locale ??
           (direction == TextDirection.rtl
               ? const Locale('ar')
               : const Locale('en')),
       direction = locale?.languageCode == 'ar' ? TextDirection.rtl : direction,
       palette = palette ?? CyberdeckThemeData.presets.first;

  /// Night or day; null: the platform's.
  Brightness? brightness;

  /// The app's active locale (`en`, `ar`, or regional English such as `en_GB`).
  Locale locale;

  /// The reading direction.
  TextDirection direction;

  /// The palette's id, one of [CyberdeckThemeData.presets].
  String palette;

  /// Which decorative HUD layers are painted.
  CyberdeckEffects effects;

  /// Whether reminders come.
  bool reminders = true;

  /// Whether finished books show on the shelf.
  bool showFinished = true;

  /// Books to read this year.
  double goal = 24;

  /// Where a new book goes.
  String defaultShelf = 'fiction';

  /// Switches the app's language and reading direction together.
  void setLocale(Locale next) {
    locale = next;
    direction = next.languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;
    notifyListeners();
  }

  /// Changes the preferences and tells the app.
  void update(void Function(ShelfPrefs prefs) change) {
    change(this);
    notifyListeners();
  }

  /// The preferences above [context].
  static ShelfPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PrefsScope>()!.notifier!;
}

class _PrefsScope extends InheritedNotifier<ShelfPrefs> {
  const _PrefsScope({required ShelfPrefs prefs, required super.child})
    : super(notifier: prefs);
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
    this.initialBrightness = Brightness.dark,
    this.initialPalette,
    this.initialEffects = CyberdeckEffects.full,
    this.initialDirection = TextDirection.ltr,
    this.initialLocale,
    this.localizationsDelegates,
    this.textScale,
    this.parts = const [],
    this.initialPart,
  });

  /// The place it opens on.
  final ShelfPlace initialPlace;

  /// The moment it opens on.
  final ShelfScene? initialScene;

  /// Night or day at first; null: the device's.
  final Brightness? initialBrightness;

  /// The palette at first, one of [CyberdeckThemeData.presets].
  final String? initialPalette;

  /// The effects preset at first; defaults to [CyberdeckEffects.full].
  final CyberdeckEffects initialEffects;

  /// The reading direction at first.
  final TextDirection initialDirection;

  /// The locale at first; defaults to `ar` when [initialDirection] is RTL,
  /// else `en`.
  final Locale? initialLocale;

  /// Optional override for `MaterialApp.localizationsDelegates` (the standalone
  /// package gallery passes `GlobalMaterialLocalizations.delegates` here).
  final List<LocalizationsDelegate<Object?>>? localizationsDelegates;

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
    brightness: widget.initialBrightness,
    direction: widget.initialDirection,
    locale: widget.initialLocale,
    palette: widget.initialPalette,
    effects: widget.initialEffects,
  );

  @override
  void dispose() {
    _prefs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _prefs,
    builder: (context, _) => MaterialApp(
      title: ShelfLocalizations.forLocale(_prefs.locale).appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: cyberdeckPageTransitions,
        ),
      ),
      locale: _prefs.locale,
      localizationsDelegates:
          widget.localizationsDelegates ??
          const [
            ShelfLocalizations.delegate,
            RawWidgetsLocalizations.delegate,
            _ShelfMaterialFallbackDelegate(),
            _ShelfCupertinoFallbackDelegate(),
            _ShelfWidgetsFallbackDelegate(),
          ],
      supportedLocales: const [
        ...ShelfLocalizations.supportedLocales,
        Locale('en', 'GB'),
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final scale = widget.textScale;
        final brightness = _prefs.brightness ?? media.platformBrightness;
        Widget app = _PrefsScope(
          prefs: _prefs,
          child: AnimatedCyberdeckTheme(
            data: CyberdeckThemeData.preset(
              _prefs.palette,
              brightness,
              effects: _prefs.effects,
            ),
            child: CyberdeckToaster(child: child!),
          ),
        );
        app = Directionality(textDirection: _prefs.direction, child: app);
        if (scale != null) {
          app = MediaQuery(
            data: media.copyWith(textScaler: TextScaler.linear(scale)),
            child: app,
          );
        }
        return app;
      },
      home: ShelfFrame(
        initialPlace: widget.initialPlace,
        initialScene: widget.initialScene,
        parts: widget.parts,
        initialPart: widget.initialPart,
      ),
    ),
  );
}

/// The frame: the shelf's books and its places.
class ShelfFrame extends StatefulWidget {
  /// The frame, on [initialPlace].
  const ShelfFrame({
    super.key,
    required this.initialPlace,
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

  /// A part page to open over the Overview.
  final int? initialPart;

  /// The frame above [context].
  static ShelfFrameState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShelfScope>()!.state;

  @override
  State<ShelfFrame> createState() => ShelfFrameState();
}

class _ShelfScope extends InheritedWidget {
  const _ShelfScope({
    required this.version,
    required this.state,
    required super.child,
  });

  final int version;
  final ShelfFrameState state;

  @override
  bool updateShouldNotify(_ShelfScope old) =>
      old.version != version || old.state != state;
}

/// The frame's state: what the pages read and do.
class ShelfFrameState extends State<ShelfFrame> {
  /// The books.
  final List<Book> books = shelfBooks();

  int _booksVersion = 0;

  /// Selected book's id for the wide (`>= 1200`) Books list-detail pane.
  String? selectedBookId;

  late ShelfPlace _place = switch (widget.initialScene) {
    ShelfScene.book ||
    ShelfScene.delete ||
    ShelfScene.undo ||
    ShelfScene.sort ||
    ShelfScene.empty => ShelfPlace.books,
    ShelfScene.addInvalid => ShelfPlace.add,
    null => widget.initialPlace,
  };

  /// Sort order for the books list (`title`, `author`, `progress`).
  String sortOrder = 'title';

  /// Whether Books opens in its offline / empty filter scene.
  bool get booksShowsEmpty => widget.initialScene == ShelfScene.empty;

  final _navigators = [
    for (final _ in ShelfPlace.values) GlobalKey<NavigatorState>(),
  ];

  /// Whether Add book opens showing what a save without a title says.
  bool get addShowsErrors => widget.initialScene == ShelfScene.addInvalid;

  /// The gallery's part pages.
  List<ShelfPart> get parts => widget.parts;

  bool get _isWide =>
      MediaQuery.sizeOf(context).width >= CyberdeckMetrics.wideWidth;

  /// Opens the Sort bottom sheet (on phone, standing on the shell's navigation
  /// bar) or centered dialog (on tablet and desktop).
  Future<void> openSortSheet(BuildContext sheetContext) async {
    final l10n = ShelfLocalizations.of(sheetContext);
    var chosen = sortOrder;
    await showCyberdeckBottomSheet<void>(
      context: sheetContext,
      title: l10n.sortBooks,
      builder: (context) => StatefulBuilder(
        builder: (context, setModal) => CyberdeckRadioGroup<String>(
          options: const ['title', 'author', 'progress'],
          groupValue: chosen,
          labelOf: l10n.sortOption,
          onChanged: (v) {
            setModal(() => chosen = v);
            setState(() {
              sortOrder = v;
              _booksVersion++;
            });
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    selectedBookId = books.isNotEmpty ? books.first.id : null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openScene());
  }

  Future<void> _openScene() async {
    if (!mounted) return;
    final part = widget.initialPart;
    if (part != null && part < widget.parts.length) {
      openPart(widget.parts[part]);
      return;
    }
    switch (widget.initialScene) {
      case ShelfScene.book:
        open(books.first);
      case ShelfScene.delete:
        final piranesi = books.firstWhere((b) => b.id == 'piranesi');
        final wide = _isWide;
        open(piranesi);
        if (!wide) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
        final page = _navigators[ShelfPlace.books.index].currentContext;
        if (page != null && page.mounted) {
          await confirmDelete(page, piranesi, popPage: !wide);
        }
      case ShelfScene.undo:
        final piranesi = books.firstWhere((b) => b.id == 'piranesi');
        _deleted(context, piranesi);
      case ShelfScene.sort:
        final page = _navigators[ShelfPlace.books.index].currentContext;
        if (page != null && page.mounted) await openSortSheet(page);
      case ShelfScene.empty || ShelfScene.addInvalid || null:
        break;
    }
  }

  /// Goes to [place].
  void go(ShelfPlace place) => setState(() => _place = place);

  /// Selects [book] in the wide detail pane without pushing a route.
  void selectBook(Book book) {
    if (selectedBookId == book.id) return;
    setState(() {
      selectedBookId = book.id;
      _booksVersion++;
    });
  }

  /// Opens [book]: on wide desktops (`>= 1200`) shows it in the side-by-side
  /// detail pane; below that breakpoint pushes a standalone [BookPage].
  void open(Book book) {
    if (_place != ShelfPlace.books) go(ShelfPlace.books);
    if (_isWide) {
      setState(() {
        selectedBookId = book.id;
        _booksVersion++;
      });
      return;
    }
    final navigator = _navigators[ShelfPlace.books.index].currentState;
    if (navigator == null) return;
    setState(() {
      selectedBookId = book.id;
      _booksVersion++;
    });
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (context) => BookPage(book: book)),
      ),
    );
  }

  /// Opens a part's gallery page over the Overview.
  void openPart(ShelfPart part) {
    final brightness = CyberdeckTheme.of(context).colors.brightness;
    final navigator = _navigators[ShelfPlace.overview.index].currentState;
    if (navigator == null) return;
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (context) => KitGalleryScope(child: part.build(brightness)),
        ),
      ),
    );
  }

  /// Opens a dialog to update [book]'s reading progress and applies the change
  /// live in both the list and the detail view.
  Future<void> updateProgress(BuildContext dialogContext, Book book) async {
    final l10n = ShelfLocalizations.of(dialogContext);
    final total = math.max(1, book.pages);
    var pagesRead = math.max(0, math.min(book.read, total));
    final saved = await showCyberdeckDialog<int>(
      context: dialogContext,
      builder: (context) => StatefulBuilder(
        builder: (context, setModal) {
          final theme = context.cyberdeckTheme;
          return CyberdeckDialog(
            title: l10n.updateProgress,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.bookTitle(book), style: theme.textTheme.bodyStrong),
                const SizedBox(height: CyberdeckSpacing.small),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.pageOf(pagesRead, total),
                        style: theme.textTheme.mono.copyWith(
                          color: theme.colors.ink,
                        ),
                      ),
                    ),
                    Text(
                      l10n.percent((pagesRead / total * 100).round()),
                      style: theme.textTheme.mono.copyWith(
                        color: theme.colors.fillEdge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CyberdeckSpacing.small),
                CyberdeckSlider(
                  value: pagesRead.toDouble(),
                  min: 0,
                  max: total.toDouble(),
                  divisions: total,
                  semanticLabel: l10n.updateProgress,
                  valueText: (v) => l10n.pageOf(v.round(), total),
                  onChanged: (v) => setModal(() => pagesRead = v.round()),
                ),
                const SizedBox(height: CyberdeckSpacing.small),
                Wrap(
                  spacing: CyberdeckSpacing.small,
                  runSpacing: CyberdeckSpacing.small,
                  children: [
                    CyberdeckButton(
                      onPressed: pagesRead >= total
                          ? null
                          : () => setModal(
                              () => pagesRead = math.min(total, pagesRead + 25),
                            ),
                      child: Text(l10n.plus25Pages),
                    ),
                    CyberdeckButton(
                      onPressed: pagesRead >= total
                          ? null
                          : () => setModal(() => pagesRead = total),
                      child: Text(l10n.markFinished),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              CyberdeckButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              CyberdeckButton.primary(
                onPressed: () => Navigator.of(context).pop(pagesRead),
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
    if (saved == null || !mounted) return;
    setState(() {
      book.read = saved;
      if (book.pages > 0 && saved >= book.pages) {
        book.status = BookStatus.finished;
      } else if (saved == 0) {
        book.status = BookStatus.toRead;
      } else if (book.status == BookStatus.toRead ||
          book.status == BookStatus.finished) {
        book.status = BookStatus.reading;
      }
      _booksVersion++;
    });
    showCyberdeckToast(context, l10n.updatedToast(l10n.bookTitle(book)));
  }

  /// Asks whether to delete [book]; a yes takes it off the shelf, pops its
  /// standalone page when [popPage] is true, and offers an undo toast.
  Future<void> confirmDelete(
    BuildContext context,
    Book book, {
    bool popPage = true,
  }) async {
    final l10n = ShelfLocalizations.of(context);
    final displayTitle = l10n.bookTitle(book);
    final yes = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: l10n.deleteDialogTitle(displayTitle),
        isDestructive: true,
        content: Text(l10n.deleteDialogBody(book.notes)),
        actions: [
          CyberdeckButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          CyberdeckButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    if (popPage && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (mounted) _deleted(this.context, book);
  }

  void _deleted(BuildContext context, Book book) {
    final l10n = ShelfLocalizations.of(context);
    final at = books.indexOf(book);
    setState(() {
      books.remove(book);
      if (selectedBookId == book.id) {
        selectedBookId = books.isNotEmpty
            ? books[math.min(at, books.length - 1)].id
            : null;
      }
      _booksVersion++;
    });
    showCyberdeckToast(
      context,
      l10n.deletedToast(l10n.bookTitle(book)),
      actionLabel: l10n.undo,
      duration: null,
      onAction: () => setState(() {
        final insertAt = math.max(0, math.min(at, books.length));
        books.insert(insertAt, book);
        selectedBookId = book.id;
        _booksVersion++;
      }),
    );
  }

  /// Adds [book] to the shelf.
  void add(Book book) => setState(() {
    books.insert(0, book);
    selectedBookId = book.id;
    _booksVersion++;
  });

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final l10n = ShelfLocalizations.of(context);
    return _ShelfScope(
      version: _booksVersion,
      state: this,
      child: CyberdeckScaffold.branches(
        navigatorKeys: _navigators,
        header: Semantics(
          header: true,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 28,
                color: theme.colors.brightness == Brightness.dark
                    ? theme.colors.fill
                    : theme.colors.fillEdge,
              ),
              const SizedBox(width: CyberdeckSpacing.small),
              Text(
                l10n.brandTitle,
                style: l10n.style(context, theme.textTheme.title),
              ),
            ],
          ),
        ),
        sideFooter: Padding(
          padding: const EdgeInsets.only(bottom: CyberdeckSpacing.regular),
          child: CyberdeckStatusStrip(
            items: [
              CyberdeckReadout(
                label: l10n.readoutBooks,
                value: l10n.code(books.length),
              ),
              CyberdeckReadout(
                label: l10n.readoutBuild,
                value: l10n.digits('0.1'),
              ),
            ],
          ),
        ),
        destinations: [
          CyberdeckDestination(
            icon: LucideIcons.layoutGrid,
            label: l10n.navDeck,
          ),
          CyberdeckDestination(icon: LucideIcons.library, label: l10n.navBooks),
          CyberdeckDestination(icon: LucideIcons.plus, label: l10n.navAdd),
          CyberdeckDestination(
            icon: LucideIcons.settings,
            label: l10n.navSettings,
          ),
        ],
        selectedIndex: _place.index,
        onDestinationSelected: (i) => go(ShelfPlace.values[i]),
        branches: [
          (context) => const OverviewPage(),
          (context) => const BooksPage(),
          (context) => const AddBookPage(),
          (context) => const SettingsPage(),
        ],
      ),
    );
  }
}

/// A Shelf page: its bar and its column (or wide two-column layout) of content.
class ShelfPage extends StatelessWidget {
  /// A page named [title].
  const ShelfPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.readouts = const [],
    this.actions = const [],
    this.onBack,
    this.backLabel,
    this.footer,
    this.maxWidth = 760,
  });

  /// The page's name.
  final String title;

  /// A read-out under it.
  final String? subtitle;

  /// Telemetry readouts for the page's [CyberdeckAppBar].
  final List<CyberdeckReadout> readouts;

  /// Its bar's buttons.
  final List<Widget> actions;

  /// Its back button's action.
  final VoidCallback? onBack;

  /// Screen-reader label for the back button.
  final String? backLabel;

  /// What it holds, down its column.
  final List<Widget> children;

  /// Buttons at its foot.
  final Widget? footer;

  /// Maximum width of the page body (`760` for single-column pages, wider for
  /// canonical two-column and list-detail desk layouts).
  final double maxWidth;

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: CyberdeckAppBar(
      title: title,
      subtitle: subtitle,
      readouts: readouts,
      onBack: onBack,
      backLabel:
          backLabel ?? RawWidgetsLocalizations.of(context).backButtonTooltip,
      actions: actions,
    ),
    maxWidth: maxWidth,
    footer: footer,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _ShelfMaterialFallbackDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _ShelfMaterialFallbackDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_ShelfMaterialFallbackDelegate old) => false;
}

class _ShelfCupertinoFallbackDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _ShelfCupertinoFallbackDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_ShelfCupertinoFallbackDelegate old) => false;
}

class _ShelfWidgetsFallbackDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ShelfWidgetsFallbackDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _ShelfWidgetsLocalizations(
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        ),
      );

  @override
  bool shouldReload(_ShelfWidgetsFallbackDelegate old) => false;
}

class _ShelfWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _ShelfWidgetsLocalizations(this.textDirection);

  @override
  final TextDirection textDirection;
}
