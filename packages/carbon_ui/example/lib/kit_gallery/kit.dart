/// What every Carbon gallery page stands on: the app round a page, its
/// screen, its sections and rows.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'theme.dart';

/// The preset the gallery shows.
String kitShownPreset = kitPreset;

/// A theme the gallery shows instead of the preset (a brand's).
CarbonThemeData Function(Brightness brightness)? kitShownTheme;

/// The inks the gallery's Settings offers, each by its name with its
/// swatches; with only Carbon's own, Settings offers no choice.
const List<RawNamedPalette> kitPalettes = [];

/// Preset [id]'s theme by [brightness]: in the package's gallery, Carbon's
/// own.
CarbonThemeData kitPresetTheme(
  String id,
  Brightness brightness, {
  CarbonDensity? density,
}) => CarbonThemeData.of(brightness, density: density);

/// The theme a gallery page wears.
CarbonThemeData kitTheme(Brightness brightness) =>
    kitShownTheme?.call(brightness) ??
    kitPresetTheme(kitShownPreset, brightness);

/// Marks a page as shown inside the gallery's own app, so it builds no app
/// of its own.
class KitGalleryScope extends InheritedWidget {
  /// Marks [child].
  const KitGalleryScope({super.key, required super.child});

  /// Whether [context] is inside the gallery's app.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KitGalleryScope>() != null;

  @override
  bool updateShouldNotify(KitGalleryScope oldWidget) => false;
}

/// An app round [home], in Carbon by [brightness].
Widget kitApp({required Brightness brightness, required Widget home}) =>
    Semantics(
      container: true,
      child: CarbonApp(
        debugShowCheckedModeBanner: false,
        theme: kitTheme(Brightness.light),
        darkTheme: kitTheme(Brightness.dark),
        brightness: brightness,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: home,
      ),
    );

/// A gallery page named [title], its [sections] down it.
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
    return CarbonScreen(
      topBar: CarbonAppBar(
        title: Text(title),
        onBack: route?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in sections.indexed) ...[
                if (i > 0) const SizedBox(height: CarbonSpacing.spacing09),
                s,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A section of a gallery page: its [title] as a section head over
/// [children], in a card when [card].
class KitSection extends StatelessWidget {
  /// A section.
  const KitSection({
    super.key,
    required this.title,
    this.note,
    required this.children,
    this.gap = CarbonSpacing.spacing05,
    this.card = true,
  });

  /// Its title.
  final String title;

  /// A line under the title.
  final String? note;

  /// What it shows.
  final List<Widget> children;

  /// The space between [children].
  final double gap;

  /// Whether they stand in a card.
  final bool card;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          child,
        ],
      ],
    );
    return RawKeylineRegion(
      label: title,
      startAligned: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CarbonSectionHeader(Text(title)),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing04),
              child: Text(note!, style: theme.textTheme.helperText01),
            ),
          if (card) CarbonCard(child: body) else body,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

/// A row of parts that wraps.
class KitRow extends StatelessWidget {
  /// A row.
  const KitRow({super.key, required this.children});

  /// The parts.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: CarbonSpacing.spacing03,
    runSpacing: CarbonSpacing.spacing03,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
