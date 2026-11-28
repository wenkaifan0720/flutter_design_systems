// The gallery: run it with `flutter run -t lib/gallery.dart`. Shelf, a
// reading list set in Cyberdeck: the look's Overview, then Books, Add book
// and Settings, moved between by the look's own navigation (the bar at a
// phone's foot, the rail from 600, the side column from 1024). The
// Overview ends in the index of every part's page. A link opens it as the
// looks' galleries share: `/#/<page>?theme=dark&dir=rtl&lang=ar&text=200`,
// where the page is a part's page by its id (`buttons`, `fields`, `states`...)
// or a screen by its name (`overview`, `books`, `add`, `settings`), or a
// scene of one (`/#/scene/book`, `delete`, `undo`, `addInvalid`);
// `theme=dark` at night and `theme=light` by day (else the device's),
// `dir=rtl` or `lang=ar` Arabic right to left, `text=200` the words at twice
// the size, `palette=ice` a palette. `?slow=8` runs every animation eight
// times slower; `?a11y=1` turns the semantics on from the start.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:material_ui/material_ui.dart';

import 'gallery_pages.dart';
import 'kit_gallery/shelf/shelf.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame: on the web the words never flash in
  // a fallback face.
  await cyberdeckLoadFonts();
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
  final palette = query['palette'];
  final lang = query['lang'] ?? query['locale'];
  final rtl = query['dir'] == 'rtl' || lang == 'ar';
  runApp(
    ShelfApp(
      initialPlace: place ?? ShelfPlace.overview,
      initialScene: scene,
      initialBrightness: switch (query['theme']) {
        'dark' => Brightness.dark,
        'light' => Brightness.light,
        _ => null,
      },
      initialPalette:
          palette != null && CyberdeckThemeData.presets.contains(palette)
          ? palette
          : null,
      initialDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      initialLocale: rtl ? const Locale('ar') : const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        RawWidgetsLocalizations.delegate,
        ShelfLocalizations.delegate,
      ],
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
