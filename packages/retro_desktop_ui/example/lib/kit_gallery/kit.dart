/// Shared host for the Retro Desktop gallery's demo screens and catalog specimens.
///
/// Every demo renders inside the environment a Retro Desktop page gets live: a
/// [RetroDesktopApp], themed by the preset the lab applied
/// (theme.dart's [kitPreset]), with the appearance pinned explicitly because
/// the preview host ignores the shell's simulated platform brightness.
///
/// Demos import ONLY the Retro Desktop barrel, this file, Flutter and the packages Retro Desktop
/// depends on.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/retro_desktop_host.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show RetroDesktopColumn;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// A field shown alone, as a filter in a toolbar stands: from 600 wide up at most a field's measure (320), at the
/// start of its column. A form's fields take their column's width; one alone keeps to a field's measure.
Widget kitAlone(Widget field) => Builder(
  builder: (context) => MediaQuery.sizeOf(context).width < 600
      ? field
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: field,
          ),
        ),
);

/// Holds an example's controlled value without changing its initial specimen.
Widget kitValue<T>(T initial, Widget Function(T, ValueChanged<T>) builder) =>
    _KitValue<T>(initial: initial, builder: builder);

class _KitValue<T> extends StatefulWidget {
  const _KitValue({required this.initial, required this.builder});
  final T initial;
  final Widget Function(T, ValueChanged<T>) builder;
  @override
  State<_KitValue<T>> createState() => _KitValueState<T>();
}

class _KitValueState<T> extends State<_KitValue<T>> {
  late T value = widget.initial;
  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

/// Gives an action-only example visible completion feedback in its own theme.
Widget kitAction(String message, Widget Function(VoidCallback) builder) =>
    Builder(
      builder: (context) =>
          builder(() => showRetroDesktopSnackBar(context, message)),
    );

/// Lets a raised preview close and reopen without popping the gallery route.
Widget kitDismissible(String name, Widget Function(VoidCallback) builder) =>
    kitValue(
      true,
      (visible, change) => visible
          ? builder(() => change(false))
          : RetroDesktopButton(
              Text('Show $name'),
              onPressed: () => change(true),
            ),
    );

/// A working popup example, with its menu anchored to the trigger.
Widget kitPopup(String initial, {IconData? icon}) => kitValue(
  initial,
  (value, change) => RetroDesktopMenuAnchor<String>(
    items: const [
      RetroDesktopMenuItem('Documents', 'Documents'),
      RetroDesktopMenuItem('Archive', 'Archive'),
    ],
    onSelected: change,
    builder: (context, open) => RetroDesktopPopupButton(
      Text(value),
      icon: icon == null ? null : Icon(icon),
      onPressed: open,
    ),
  ),
);

/// The sample tabs a chrome demo shows.
const kitTabs = [
  RetroDesktopNavItem(
    label: 'Today',
    short: 'Today',
    icon: Icon(LucideIcons.house),
  ),
  RetroDesktopNavItem(
    label: 'Places',
    short: 'Places',
    icon: Icon(LucideIcons.compass),
  ),
  RetroDesktopNavItem(label: 'You', short: 'You', icon: Icon(LucideIcons.user)),
];

List<RetroDesktopNavItem> _kitPlaces(ValueChanged<int> change) => [
  for (final (index, item) in kitTabs.indexed)
    RetroDesktopNavItem(
      label: item.label,
      short: item.short,
      icon: item.icon,
      key: item.key,
      badgeLabel: item.badgeLabel,
      onPressed: () => change(index),
    ),
];

const _kitBrand = 'Retro Desktop';

/// A demo screen: a window titled [title] on a desktop, with labelled sections,
/// one per variant or state. [footer] pins a widget under the scroll.
/// [maxWindowWidth] centres one ordinary window instead of using the desktop tile grid.
/// [desk] stands the sections straight on the desktop ground, with no window
/// or grey round them: a page that is itself a desk of windows.
Widget kitScreen({
  required Brightness brightness,
  required String title,
  List<Widget> sections = const [],
  Widget? footer,
  bool bare = false,
  bool desk = false,
  double? maxWindowWidth,
}) => _kitApp(
  brightness: brightness,
  home: RetroDesktopScaffold(
    appBar: RetroDesktopAppBar(title: Text(title)),
    footer: footer,
    fullBleed: bare || desk || maxWindowWidth != null,
    body: desk
        ? _KitOnDesk(child: RetroDesktopSections(children: sections))
        : maxWindowWidth != null
        ? _KitBoundedWindow(
            title: title,
            width: maxWindowWidth,
            sections: sections,
          )
        : bare
        ? _KitBare(child: RetroDesktopSections(children: sections))
        : RetroDesktopSections(children: sections),
  ),
);

/// The app's own Material, Cupertino and Widgets words for the gallery's apps: the published example sets Flutter's
/// (`GlobalMaterialLocalizations.delegates`, from material_ui), as an ordinary app does. Without them the
/// look's theme still gives its parts' Material and Cupertino words.
List<LocalizationsDelegate<dynamic>> kitHostWords = const [];

/// The words the gallery's apps load: [words] (a page's own) first, then ui_core's in the app's language, one of 30
/// ([RawWidgetsLocalizations.supportedLocales]), then the app's own ([kitHostWords]).
List<LocalizationsDelegate<dynamic>> kitWords([
  List<LocalizationsDelegate<Object>>? words,
]) => [...?words, RawWidgetsLocalizations.delegate, ...kitHostWords];

/// A screen that is a whole application: [home] draws its own menu bar, so
/// the gallery's sample bar of places stays out. [words] load the look's own
/// words in the app's language; [direction], when given, is the way it reads
/// (else the example's choice, [kitShownDirection]).
///
/// Each of the gallery's nested apps stands in a semantics container of its
/// own: a nested app's modal barrier hides what was painted before it in the
/// same container (material_ui's MaterialApp draws none), which silenced the
/// gallery's side navigation round a page (nested_semantics_test).
Widget kitAppScreen({
  required Brightness brightness,
  required Widget home,
  List<LocalizationsDelegate<Object>>? words,
  TextDirection? direction,
}) => Semantics(
  container: true,
  child: RetroDesktopApp(
    debugShowCheckedModeBanner: false,
    title: 'Retro Desktop',
    localizationsDelegates: kitWords(words),
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    theme: kitTheme(Brightness.light),
    darkTheme: kitTheme(Brightness.dark),
    brightness: brightness,
    builder: (context, child) =>
        _kitDirected(child ?? const SizedBox.shrink(), direction),
    home: home,
  ),
);

/// A screen whose [body] scrolls itself and fills what the bars leave.
Widget kitFilledScreen({
  required Brightness brightness,
  required String title,
  required Widget body,
}) => _kitApp(
  brightness: brightness,
  home: RetroDesktopScaffold(
    scroll: false,
    appBar: RetroDesktopAppBar(title: Text(title)),
    body: body,
  ),
);

// Ordinary examples share one horizontal centre and top inset on every screen.
class _KitBoundedWindow extends StatelessWidget {
  const _KitBoundedWindow({
    required this.title,
    required this.width,
    required this.sections,
  });
  final String title;
  final double width;
  final List<Widget> sections;
  @override
  Widget build(BuildContext context) => Padding(
    padding: RetroDesktopTheme.of(context).desk
        ? const EdgeInsets.all(24)
        : const EdgeInsets.fromLTRB(12, 12, 12, 20),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: RetroDesktopWindowScope(
          active: true,
          compact: true,
          child: RetroDesktopWindow(
            title: Text(title),
            child: RetroDesktopSections(children: sections),
          ),
        ),
      ),
    ),
  );
}

/// The desktop's own margin round windows set straight on it.
class _KitOnDesk extends StatelessWidget {
  const _KitOnDesk({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(RetroDesktopTheme.of(context).desk ? 24 : 10),
    child: child,
  );
}

/// A window's grey with no window: a window inside a window is never the active
/// one, so the demo that shows an active window can't stand in one.
class _KitBare extends StatelessWidget {
  const _KitBare({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.retroDesktopTheme.colors.platinum,
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

/// The selected preset and optional Customize theme builder.
String kitShownPreset = kitPreset;

/// Optional Customize-panel theme resolver.
RetroDesktopThemeData Function(Brightness)? kitShownTheme;

/// The reading direction the example shows its pages in; null keeps each
/// screen's own (its locale's).
TextDirection? kitShownDirection;

// A screen is an app of its own, and its Localizations sets its locale's
// direction: the example's choice is carried inside it.
Widget _kitDirected(Widget child, [TextDirection? direction]) =>
    switch (direction ?? kitShownDirection) {
      null => child,
      final shown => Directionality(textDirection: shown, child: child),
    };

/// The preset's light and dark themes.
RetroDesktopThemeData kitTheme(Brightness brightness) {
  final shown = kitShownTheme?.call(brightness);
  if (shown != null) return shown;
  return RetroDesktopThemeData.classic(brightness);
}

/// Whether a demo screen carries the sample menu bar (a brand and three
/// sample places). The example app turns it off: its own app bar and side
/// navigation are the chrome there, and a second bar of places that lead
/// nowhere would only confuse.
bool kitShownChrome = true;

Widget _kitApp({required Brightness brightness, required Widget home}) =>
    kitValue(
      0,
      (active, change) => Semantics(
        container: true,
        child: RetroDesktopApp(
          debugShowCheckedModeBanner: false,
          title: 'Retro Desktop',
          localizationsDelegates: kitWords(),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          theme: kitTheme(Brightness.light),
          darkTheme: kitTheme(Brightness.dark),
          brightness: brightness,
          builder: (context, child) => _kitDirected(
            kitShownChrome
                ? RetroDesktopChromeScope(
                    brand: _kitBrand,
                    nav: _kitPlaces(change),
                    active: active,
                    child: child ?? const SizedBox.shrink(),
                  )
                : child ?? const SizedBox.shrink(),
          ),
          home: home,
        ),
      ),
    );

/// One labelled variant band inside a demo screen.
Widget kitSection(String label, {required List<Widget> children}) =>
    RepaintBoundary(
      key: ValueKey('kit-section/$label'),
      child: Semantics(
        // Keep each named component demonstration in its own reading group.
        container: true,
        explicitChildNodes: true,
        child: KitColumn(
          gap: 12,
          children: [RetroDesktopSectionHeader(Text(label)), ...children],
        ),
      ),
    );

/// A piece of the desk under a specimen that stands on one: a window, an alert,
/// the marks. A stage is a window's own grey, which a window can't stand out on.
class KitDesk extends StatelessWidget {
  /// Places [child] on the desktop ground.
  const KitDesk({super.key, required this.child});

  /// The demonstrated component.
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.retroDesktopTheme.colors.desktop,
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );
}

/// Where a catalog specimen sits on its stage (the specimen's `frame` in
/// metadata.yaml names the same band): the bottom or top edge, a band across
/// the middle, or the whole phone.
class KitFrame {
  /// A band against the bottom of the viewport.
  const KitFrame.bottom(double this.height) : _place = _KitPlace.bottom;

  /// A band against the top of the viewport.
  const KitFrame.top(double this.height) : _place = _KitPlace.top;

  /// A vertically centered band.
  const KitFrame.band(double this.height) : _place = _KitPlace.band;

  /// The complete viewport.
  const KitFrame.screen() : height = null, _place = _KitPlace.screen;

  /// The band's height in logical px; null for the whole phone.
  final double? height;
  final _KitPlace _place;
}

enum _KitPlace { bottom, top, band, screen }

/// The stage a catalog specimen renders on: the host themed by [style] (a
/// preset resolved at runtime, so one compile draws every preset) in
/// [brightness], on the page's ground, with [child] placed by [frame]. A
/// specimen builder never names a style: the stage decides it.
Widget kitSpecimenStage({
  required String style,
  required Brightness brightness,
  required KitFrame frame,
  required Widget child,
}) => kitValue(
  0,
  (active, change) => Semantics(
    container: true,
    child: RetroDesktopApp(
      debugShowCheckedModeBanner: false,
      title: 'Retro Desktop',
      localizationsDelegates: kitWords(),
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      theme: RetroDesktopThemeData.classic(),
      darkTheme: RetroDesktopThemeData.classic(Brightness.dark),
      brightness: brightness,
      builder: (context, home) => RetroDesktopChromeScope(
        brand: _kitBrand,
        nav: _kitPlaces(change),
        active: active,
        child: home ?? const SizedBox.shrink(),
      ),
      home: _KitStage(frame: frame, child: child),
    ),
  ),
);

class _KitStage extends StatelessWidget {
  const _KitStage({required this.frame, required this.child});

  final KitFrame frame;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.retroDesktopTheme.colors.platinum,
    child: switch (frame._place) {
      _KitPlace.bottom => Stack(
        fit: StackFit.expand,
        children: [Positioned(left: 0, right: 0, bottom: 0, child: child)],
      ),
      _KitPlace.top => Stack(
        fit: StackFit.expand,
        children: [Positioned(left: 0, right: 0, top: 0, child: child)],
      ),
      // A band sits in the page's own margins, as it would in a body.
      _KitPlace.band => Center(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: child,
        ),
      ),
      _KitPlace.screen => child,
    },
  );
}

/// The gallery's own stack: [children] at the column's width, [gap] apart, on the look's column (the parts library's
/// RetroDesktopColumn), which stands each row on a whole pixel: a part at a fractional offset draws its face on the
/// pixel grid and its words off it.
class KitColumn extends StatelessWidget {
  /// A stack of [children].
  const KitColumn({super.key, this.gap = 0, required this.children});

  /// Space between children.
  final double gap;

  /// The stacked children, top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      RetroDesktopColumn(gap: gap, children: children);
}

/// The gallery's own grid: [columns] equal columns [gap] apart, each row as
/// tall as its tallest child and [runGap] (or [gap]) under the one before.
class KitGrid extends StatelessWidget {
  /// A grid of [children].
  const KitGrid({
    super.key,
    required this.columns,
    this.gap = 8,
    this.runGap,
    required this.children,
  });

  /// How many columns each row has.
  final int columns;

  /// Space between columns.
  final double gap;

  /// Space between rows; [gap] when null.
  final double? runGap;

  /// The children, row by row.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => KitColumn(
    gap: runGap ?? gap,
    children: [
      for (var i = 0; i < children.length; i += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              for (var k = i; k < i + columns; k++)
                Expanded(
                  child: k < children.length
                      ? children[k]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

/// The gallery's own pairing of an [object] and its words: the object at its
/// own size, the words in the rest of the row.
class KitBeside extends StatelessWidget {
  /// [object] beside [child].
  const KitBeside({super.key, required this.object, required this.child});

  /// The object, at its own size.
  final Widget object;

  /// The words, in the rest of the row.
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      object,
      Expanded(child: child),
    ],
  );
}
