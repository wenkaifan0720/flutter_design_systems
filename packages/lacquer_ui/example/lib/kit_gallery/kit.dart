/// What every Lacquer gallery page stands on: the theme a demo shows in,
/// the app round a demo shown on its own, and the page, section and row
/// every demo is laid out with.
library;

import 'package:ui_core/ui_core.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

/// The lacquers the gallery offers: Laque noire and one of an app's own.
const List<RawNamedPalette> kitPalettes = [
  LacquerThemeData.defaultPalette,
  kitOwnPalette,
];

/// A lacquer of an app's own, built as an app builds one: its ground, its
/// brass and its red lacquer, by day and by night.
const RawNamedPalette kitOwnPalette = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
);

/// The lacquer [id]'s theme by [brightness], one of [kitPalettes]; Laque
/// noire for an id the gallery doesn't offer.
LacquerThemeData kitLacquer(String id, Brightness brightness) =>
    LacquerThemeData.fromPalette(
      kitPalettes.firstWhere(
        (p) => p.id == id,
        orElse: () => LacquerThemeData.defaultPalette,
      ),
      brightness,
    );

/// A theme the gallery shows instead of a preset (a brand's), when set.
LacquerThemeData Function(Brightness brightness)? kitShownTheme;

/// The theme a demo shows in.
LacquerThemeData kitTheme(Brightness brightness) =>
    kitShownTheme?.call(brightness) ?? LacquerThemeData.of(brightness);

/// Marks a demo shown inside the gallery's own app, which brings its theme.
class KitGalleryScope extends InheritedWidget {
  /// The scope over [child].
  const KitGalleryScope({super.key, required super.child});

  /// Whether [context] is inside the gallery's app.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KitGalleryScope>() != null;

  @override
  bool updateShouldNotify(KitGalleryScope oldWidget) => false;
}

/// An app round [home], in Lacquer at [brightness].
Widget kitApp({required Brightness brightness, required Widget home}) =>
    Semantics(
      container: true,
      child: LacquerApp(
        debugShowCheckedModeBanner: false,
        theme: kitTheme(brightness),
        darkTheme: kitTheme(brightness),
        brightness: brightness,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: home,
      ),
    );

/// A demo page titled [title] holding [sections].
Widget kitScreen({
  required Brightness brightness,
  required String title,
  List<Widget> sections = const [],
}) => Builder(
  builder: (context) {
    final page = _KitPage(title: title, sections: sections);
    if (KitGalleryScope.of(context)) return page;
    return kitApp(brightness: brightness, home: page);
  },
);

class _KitPage extends StatelessWidget {
  const _KitPage({required this.title, required this.sections});

  final String title;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    return LacquerScreen(
      maxWidth: 720,
      topBar: LacquerAppBar(
        title: Text(title),
        onBack: route?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in sections.indexed) ...[
            if (i > 0) const SizedBox(height: LacquerSpacing.large),
            s,
          ],
        ],
      ),
    );
  }
}

/// A demo's section: its [title] over a beaded rule, a [note] under it,
/// then [children] [gap] apart.
class KitSection extends StatelessWidget {
  /// A section titled [title].
  const KitSection({
    super.key,
    required this.title,
    this.note,
    required this.children,
    this.gap = LacquerSpacing.regular,
    this.maxWidth = double.infinity,
  });

  /// Its head.
  final String title;

  /// A line under the head.
  final String? note;

  /// What it shows.
  final List<Widget> children;

  /// The room between [children].
  final double gap;

  /// The widest its [children] stand (a form's fields, near their words).
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawKeylineRegion(
      label: title,
      startAligned: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LacquerSectionHeader(Text(title)),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: LacquerSpacing.regular),
              child: Text(note!, style: theme.textTheme.secondary),
            ),
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(height: gap),
            if (maxWidth.isFinite)
              Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: child,
                ),
              )
            else
              child,
          ],
        ],
      ),
    );
  }
}

/// Parts side by side, wrapping.
class KitRow extends StatelessWidget {
  /// A row of [children].
  const KitRow({super.key, required this.children});

  /// The parts.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: LacquerSpacing.medium,
    runSpacing: LacquerSpacing.medium,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// A value a demo keeps, so the part answers as it will in an app: [builder]
/// gets the value and a way to set it.
class KitLive<T> extends StatefulWidget {
  /// A demo starting at [initial].
  const KitLive({super.key, required this.initial, required this.builder});

  /// The value it starts at.
  final T initial;

  /// Builds the part from the value and a setter.
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<KitLive<T>> createState() => _KitLiveState<T>();
}

class _KitLiveState<T> extends State<KitLive<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}
