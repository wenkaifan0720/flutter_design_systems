// The gallery: run it with `flutter run -t lib/gallery.dart`. Folio, a reading log set in Lacquer: the look's Overview, then the Library, Notes and Settings, moved between by the
// look's own navigation (the places at a phone's foot, the rail from 600, the side column from 1024). The Overview ends
// in the index of every part's page. A link opens it as the looks' galleries share: `/#/<page>?theme=light&dir=rtl&text=200`,
// where the page is a part's page by its id (`buttons`, `fields`, `choices`...) or a screen by its name (`overview`,
// `library`, `notes`, `settings`), or a scene (`/#/scene/book`, `add`, `addError`, `delete`, `move`, `progress`); Lacquer is
// night first, so `theme=light` is the day; `palette=indigo` a lacquer of the app's own; `lang=ar` (or `dir=rtl`) Arabic right to
// left, `dir=rtl&lang=en` English right to left; `text=200`
// the words at twice the size; `frame=ribbed|chevron|pearl|diamondChain|cloudScroll` the large surfaces' border,
// `pitch=dense` its band's pitch, `mount=palmette|mitredCap` its corners, `structure=splitRail` its strings, and
// `trim=restrained|rich` the small parts' (the border prototype). `?slow=8` runs every animation eight times slower; `?a11y=1` turns the semantics on
// from the start.
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:lacquer_ui/lacquer_ui.dart';

import 'gallery_pages.dart';
import 'kit_gallery/folio/folio.dart';
import 'kit_gallery/kit.dart' show kitPalettes;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
  final frame = LacquerFrame.all
      .where((f) => f.name == query['frame'])
      .firstOrNull;
  final trim = LacquerTrim.presets[query['trim']];
  final pitch = LacquerPitch.values
      .where((p) => p.name == query['pitch'])
      .firstOrNull;
  final mount = LacquerMount.all
      .where((m) => m.name == query['mount'])
      .firstOrNull;
  final structure = LacquerStructure.all
      .where((s) => s.name == query['structure'])
      .firstOrNull;
  // `effects=quiet` or `effects=plain` starts from that preset; `frame=`
  // and `trim=` then set those layers.
  final ornament =
      (LacquerOrnament.presets[query['effects']] ?? LacquerOrnament.full)
          .copyWith(
            frame: frame,
            trim: trim,
            pitch: pitch,
            mount: mount,
            structure: structure,
          );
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
      initialPalette: kitPalettes.any((p) => p.id == palette)
          ? palette!
          : kitPalettes.first.id,
      initialOrnament: ornament,
      // `text=200` is a percentage, `text=2` a factor.
      textScale: text == null ? null : (text > 5 ? text / 100 : text),
      parts: [
        for (final page in galleryPages) (title: page.title, build: page.build),
      ],
      initialPart: switch (galleryPages.indexWhere((p) => p.id == part)) {
        -1 => null,
        final i => i,
      },
    ),
  );
}
