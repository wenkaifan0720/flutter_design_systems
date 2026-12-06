// The gallery, an entry point of its own: `flutter run -t lib/gallery.dart`
// (lib/main.dart is the small app to copy). Shelf, a reading notebook set in
// Sketch: the Overview, Books and
// Settings, moved between by the look's own navigation (the row of places
// at a phone's foot, the rail from 600, the side column from 1024). The
// Overview ends in the index of every part's page. A link opens it as the
// looks' galleries share: `/#/<page>?theme=dark&dir=rtl&text=200`, where
// the page is a part's page by its id (`buttons`, `fields`...) or a screen
// by its name (`overview`, `books`, `settings`), or a scene of one
// (`/#/scene/book`, `delete`, `add`, `addError`, `sort`, `lend`,
// `progress`); `theme=dark` at
// night, `dir=rtl` or `lang=ar` Arabic right to left (`lang=en&dir=rtl`
// English right to left), `text=200` the words at twice the size,
// `density=comfortable|compact` that density, `effects=quiet|plain` those
// effects.
// `?slow=8` runs every animation eight times slower; `?a11y=1` turns the
// semantics on from the start.
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:sketch_ui/sketch_ui.dart';

import 'gallery_pages.dart';
import 'kit_gallery/shelf/shelf.dart';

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
      ShelfScene.values.where((s) => s.name == name).firstOrNull,
      null,
    ),
    [final id, ...] when galleryPages.any((p) => p.id == id) => (
      null,
      null,
      id,
    ),
    [final name, ...] => (
      ShelfPlace.values.where((p) => p.name == name).firstOrNull,
      null,
      null,
    ),
    _ => (null, null, null),
  };
  final text = double.tryParse(query['text'] ?? '');
  timeDilation = double.tryParse(query['slow'] ?? '') ?? 1;
  if (query['a11y'] == '1') WidgetsBinding.instance.ensureSemantics();
  final lang = query['lang'] ?? query['locale'];
  final rtl = query['dir'] == 'rtl' || lang == 'ar';
  runApp(
    ShelfApp(
      initialPlace: place ?? ShelfPlace.overview,
      initialScene: scene,
      initialAppearance: query['theme'] == 'dark'
          ? ShelfAppearance.dark
          : ShelfAppearance.light,
      initialDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      // Arabic right to left unless the link asks for English.
      initialLocale: lang == 'en' ? const Locale('en') : null,
      initialDensity: switch (query['density']) {
        'comfortable' => SketchDensity.comfortable,
        'compact' => SketchDensity.compact,
        'standard' => SketchDensity.standard,
        _ => null,
      },
      initialEffects:
          SketchEffects.presets[query['effects']] ?? SketchEffects.full,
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
