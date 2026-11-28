/// What every Cyberdeck gallery page stands on: the app round a page, its
/// screen, its sections and rows.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'theme.dart';

/// The preset the gallery shows.
String kitShownPreset = kitPreset;

/// A theme the gallery shows instead of the preset (a brand's).
CyberdeckThemeData Function(Brightness brightness)? kitShownTheme;

/// The theme a gallery page wears.
CyberdeckThemeData kitTheme(Brightness brightness) =>
    kitShownTheme?.call(brightness) ??
    CyberdeckThemeData.preset(kitShownPreset, brightness);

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

/// An app round [home], in Cyberdeck by [brightness].
Widget kitApp({required Brightness brightness, required Widget home}) =>
    Semantics(
      container: true,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: cyberdeckPageTransitions,
          ),
        ),
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        builder: (context, child) => CyberdeckTheme(
          data: kitTheme(brightness),
          child: CyberdeckToaster(child: child ?? const SizedBox.shrink()),
        ),
        home: home,
      ),
    );

/// A gallery page named [title], its [sections] down it.
/// A page as wide as its screen when [wide] (a sheet of many columns).
Widget kitScreen({
  required Brightness brightness,
  required String title,
  List<Widget> sections = const [],
  bool wide = false,
}) => Builder(
  builder: (context) {
    final page = _KitPage(title: title, sections: sections, wide: wide);
    if (KitGalleryScope.of(context)) return page;
    return kitApp(brightness: brightness, home: page);
  },
);

class _KitPage extends StatelessWidget {
  const _KitPage({
    required this.title,
    required this.sections,
    required this.wide,
  });

  final String title;
  final List<Widget> sections;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    return CyberdeckScreen(
      maxWidth: wide ? double.infinity : CyberdeckScreen.pageWidth,
      topBar: CyberdeckAppBar(
        title: title,
        onBack: route?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? double.infinity : 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: sections,
          ),
        ),
      ),
    );
  }
}

/// A section of a gallery page: a label tab named [title], a [note] under
/// it and [children] down it.
class KitSection extends StatelessWidget {
  /// A section.
  const KitSection({
    super.key,
    required this.title,
    this.note,
    required this.children,
    this.gap = CyberdeckSpacing.regular,
  });

  /// Its title.
  final String title;

  /// A line under the title.
  final String? note;

  /// What it shows.
  final List<Widget> children;

  /// The space between [children].
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return RawKeylineRegion(
      label: title,
      startAligned: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CyberdeckSectionHeader(title: title),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: CyberdeckSpacing.medium),
              child: Text(note!, style: theme.textTheme.secondary),
            ),
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(height: gap),
            child,
          ],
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
    spacing: CyberdeckSpacing.medium,
    runSpacing: CyberdeckSpacing.medium,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// A [WidgetStatesController] holding [states], for a specimen drawn in
/// them (a state sheet's cell). The specimen's own owner disposes it.
class KitHeld extends StatefulWidget {
  /// A specimen built in [states].
  const KitHeld({super.key, required this.states, required this.builder});

  /// The states to hold.
  final Set<WidgetState> states;

  /// Builds the specimen with the controller.
  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  @override
  State<KitHeld> createState() => _KitHeldState();
}

class _KitHeldState extends State<KitHeld> {
  late final WidgetStatesController _states = WidgetStatesController(
    widget.states,
  );

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _states);
}
