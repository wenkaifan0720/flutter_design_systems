// The gallery: run it with `flutter run -t lib/gallery.dart`. Folio, a reading log set in Lacquer: the look's Overview, then the Library, Notes and Settings, moved between by the
// look's own navigation (the places at a phone's foot, the rail from 600, the side column from 1024). The Overview ends
// in the index of every part's page. A link opens it as the looks' galleries share: `/#/<page>?theme=light&dir=rtl&text=200`,
// where the page is a part's page by its id (`buttons`, `fields`, `choices`...) or a screen by its name (`overview`,
// `library`, `notes`, `settings`), or a scene (`/#/scene/book`, `add`, `addError`, `delete`, `move`, `progress`); Lacquer is
// night first, so `theme=light` is the day; `palette=jade` one of the six lacquers; `lang=ar` (or `dir=rtl`) Arabic right to
// left, `dir=rtl&lang=en` English right to left; `text=200`
// the words at twice the size; `frame=ribbed|chevron|pearl` the large surfaces' border and `trim=restrained|rich` the
// small parts' (the border prototype). `?slow=8` runs every animation eight times slower; `?a11y=1` turns the semantics on
// from the start. The index ends in the Inventory: every component the looks share, live in Lacquer or absent with its
// reason (`/#/inventory`).
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:lacquer_ui/lacquer_parts.dart'
    show LacquerInventory, RawInventory, RawInventoryGallery;
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'gallery_pages.dart';
import 'kit_gallery/folio/folio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame: on the web the words never flash in a fallback face.
  await lacquerLoadFonts();
  final hash = Uri.base.fragment.startsWith('/')
      ? Uri.parse(Uri.base.fragment)
      : null;
  final query = {...Uri.base.queryParameters, ...?hash?.queryParameters};
  final segments =
      hash?.pathSegments.where((s) => s.isNotEmpty).toList() ??
      const <String>[];
  final (place, scene, part) = switch (segments) {
    ['scene', final name, ...] => (
      null,
      FolioScene.values.where((s) => s.name == name).firstOrNull,
      null,
    ),
    ['inventory', ...] => (null, null, 'inventory'),
    [final id, ...] when galleryPages.any((p) => p.id == id) => (
      null,
      null,
      id,
    ),
    [final name, ...] => (
      FolioPlace.values.where((p) => p.name == name).firstOrNull,
      null,
      null,
    ),
    _ => (null, null, null),
  };
  final text = double.tryParse(query['text'] ?? '');
  timeDilation = double.tryParse(query['slow'] ?? '') ?? 1;
  if (query['a11y'] == '1') WidgetsBinding.instance.ensureSemantics();
  final palette = query['palette'];
  // Arabic unless English is asked for: `lang=ar`, or `dir=rtl` alone.
  final lang = query['lang'] ?? (query['dir'] == 'rtl' ? 'ar' : 'en');
  final arabic = lang == 'ar';
  final frame = LacquerFrame.values
      .where((f) => f.name == query['frame'])
      .firstOrNull;
  final trim = LacquerTrim.values
      .where((t) => t.name == query['trim'])
      .firstOrNull;
  // `effects=quiet` or `effects=plain` starts from that preset; `frame=`
  // and `trim=` then set those layers.
  final ornament =
      (LacquerOrnament.presets[query['effects']] ?? LacquerOrnament.full)
          .copyWith(frame: frame, trim: trim);
  runApp(
    FolioApp(
      initialPlace: place ?? FolioPlace.overview,
      initialScene: scene,
      initialAppearance: query['theme'] == 'light'
          ? FolioAppearance.light
          : FolioAppearance.dark,
      initialDirection: arabic || query['dir'] == 'rtl'
          ? TextDirection.rtl
          : TextDirection.ltr,
      initialLocale: Locale(arabic ? 'ar' : 'en'),
      // Flutter's words from material_ui (no flutter_localizations), ui_core's
      // in the same language.
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        RawWidgetsLocalizations.delegate,
      ],
      initialPalette: LacquerThemeData.presets.contains(palette)
          ? palette!
          : LacquerThemeData.presets.first,
      initialOrnament: ornament,
      // `text=200` is a percentage, `text=2` a factor.
      textScale: text == null ? null : (text > 5 ? text / 100 : text),
      parts: [
        for (final page in galleryPages) (title: page.title, build: page.build),
        (title: 'Inventory', build: (_) => const _InventoryPage()),
      ],
      initialPart: part == 'inventory'
          ? galleryPages.length
          : switch (galleryPages.indexWhere((p) => p.id == part)) {
              -1 => null,
              final i => i,
            },
    ),
  );
}

// Every row of the looks' shared inventory, group by group: Lacquer's live
// part under its name, or the reason Lacquer leaves it out.
class _InventoryPage extends StatelessWidget {
  const _InventoryPage();

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final route = ModalRoute.of(context);
    return LacquerScreen(
      scroll: false,
      topBar: LacquerAppBar(
        title: 'Inventory',
        onBack: route?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: RawInventoryGallery(
        inventory: LacquerInventory.registry,
        padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.regular),
        groupBuilder: (context, group, present, total) => Padding(
          padding: const EdgeInsets.only(top: LacquerSpacing.large),
          child: LacquerSectionHeader(
            group,
            trailing: Text(
              '$present of $total',
              style: theme.textTheme.secondary,
            ),
          ),
        ),
        rowBuilder: (context, row, entry, specimen) => Padding(
          padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.regular),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                row.name,
                style: theme.textTheme.label.copyWith(
                  color: theme.colors.inkMuted,
                ),
              ),
              const SizedBox(height: LacquerSpacing.small),
              if (specimen != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: specimen,
                )
              else
                Text(
                  entry?.absentReason == null
                      ? 'Missing'
                      : RawInventory.absentLabel(entry!.absentReason!),
                  style: theme.textTheme.secondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
