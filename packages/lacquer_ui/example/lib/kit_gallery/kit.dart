/// What every Lacquer gallery page stands on: the theme a demo shows in,
/// the app round a demo shown on its own, and the page, section and row
/// every demo is laid out with.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'theme.dart';

/// The preset the gallery shows; its picker changes it.
String kitShownPreset = kitPreset;

/// A theme the gallery shows instead of a preset (a brand's), when set.
LacquerThemeData Function(Brightness brightness)? kitShownTheme;

/// The theme a demo shows in.
LacquerThemeData kitTheme(Brightness brightness) =>
    kitShownTheme?.call(brightness) ??
    LacquerThemeData.preset(kitShownPreset, brightness);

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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: lacquerPageTransitions,
          ),
        ),
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        builder: (context, child) => LacquerTheme(
          data: kitTheme(brightness),
          child: LacquerToaster(child: child ?? const SizedBox.shrink()),
        ),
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
        title: title,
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
          LacquerSectionHeader(title),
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
