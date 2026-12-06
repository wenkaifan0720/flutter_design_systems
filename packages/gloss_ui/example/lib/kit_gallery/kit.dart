/// The Gloss gallery's frame: the theme every demo shows in, the app round
/// a demo shown on its own, and the page, section and row every demo is
/// laid out with.
library;

import 'package:ui_core/ui_core.dart';
import 'package:gloss_ui/gloss_ui.dart';

import 'theme.dart';

/// The preset the gallery shows; its picker changes it.
String kitShownPreset = kitPreset;

/// A theme the gallery shows instead of a preset (a brand's), when set.
GlossThemeData Function(Brightness brightness)? kitShownTheme;

/// The theme a demo shows in.
GlossThemeData kitTheme(Brightness brightness) =>
    kitShownTheme?.call(brightness) ?? GlossThemeData.jade(brightness);

/// Gloss's own palette as a palette choice names it: jade's gel and page by
/// day and by night, for [GlossPaletteSwatch].
final RawNamedPalette kitJade = RawNamedPalette(
  id: 'jade',
  label: 'Jade',
  swatches: [
    GlossThemeData.light().colors.jade,
    GlossThemeData.light().colors.page,
  ],
  darkSwatches: [
    GlossThemeData.dark().colors.jade,
    GlossThemeData.dark().colors.page,
  ],
);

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

/// An app round [home], in Gloss at [brightness]: a [GlossApp], as an app
/// on gloss_ui is.
Widget kitApp({required Brightness brightness, required Widget home}) =>
    GlossApp(
      debugShowCheckedModeBanner: false,
      theme: kitTheme(Brightness.light),
      darkTheme: kitTheme(Brightness.dark),
      brightness: brightness,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: home,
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
    final width = MediaQuery.sizeOf(context).width;
    final margin = GlossSpacing.pageMargin(width);
    final route = ModalRoute.of(context);
    return GlossScreen(
      scroll: false,
      fullBleed: true,
      topBar: GlossTopBar(
        title: Text(title),
        onBack: route?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          margin,
          GlossSpacing.large,
          margin,
          GlossSpacing.huge,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in sections.indexed) ...[
                    if (i > 0) const SizedBox(height: GlossSpacing.extraLarge),
                    s,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A demo's section: a letterpressed [title], a [note] under it, then
/// [children] [gap] apart.
class KitSection extends StatelessWidget {
  /// A section titled [title].
  const KitSection({
    super.key,
    required this.title,
    this.note,
    required this.children,
    this.gap = GlossSpacing.regular,
    this.maxWidth = double.infinity,
  });

  /// The widest its [children] stand (a form's fields, near their words).
  final double maxWidth;

  /// Its head.
  final String title;

  /// A line under the head.
  final String? note;

  /// What it shows.
  final List<Widget> children;

  /// The room between [children].
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return RawKeylineRegion(
      label: title,
      startAligned: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A demo section's head stands on the content's edge: the parts
          // under it are loose, not rows in a well (a well's own head is
          // inset to its rows' words).
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: GlossSpacing.small,
            ),
            child: Semantics(
              header: true,
              // A section's head outranks the labels in it: the label size,
              // heavier, in full ink, pressed into the page.
              child: Text(
                title,
                style: glossLetterpress(
                  theme.textTheme.label.copyWith(
                    color: theme.colors.text,
                    fontWeight: FontWeight.w600,
                    fontVariations: glossWeightAxis(FontWeight.w600),
                  ),
                  theme.colors,
                ),
              ),
            ),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                bottom: GlossSpacing.regular,
              ),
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
    spacing: GlossSpacing.regular,
    runSpacing: GlossSpacing.regular,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
