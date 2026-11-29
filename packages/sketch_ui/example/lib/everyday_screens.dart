// Shelf's everyday screens, each the whole app opened on it, by day or by
// night, left to right or right to left (in Arabic, unless a [Locale] says
// otherwise): what ui_core's sweep reads as everyday/<id>, at every width.
import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'kit_gallery/shelf/shelf.dart';

/// An everyday screen's app, by [Brightness] and [TextDirection].
typedef EverydayApp = Widget Function(
  Brightness brightness,
  TextDirection direction, {
  SketchEffects effects,
  Locale? locale,
});

/// Every everyday screen, by id.
final everydayScreens = <({String id, EverydayApp app})>[
  (id: 'overview', app: _at(ShelfPlace.overview)),
  (id: 'books', app: _at(ShelfPlace.books)),
  (id: 'book', app: _at(ShelfPlace.books, ShelfScene.book)),
  (id: 'delete', app: _at(ShelfPlace.books, ShelfScene.delete)),
  (id: 'add', app: _at(ShelfPlace.books, ShelfScene.add)),
  (id: 'add-error', app: _at(ShelfPlace.books, ShelfScene.addError)),
  (id: 'sort', app: _at(ShelfPlace.books, ShelfScene.sort)),
  (id: 'lend', app: _at(ShelfPlace.books, ShelfScene.lend)),
  (id: 'progress', app: _at(ShelfPlace.overview, ShelfScene.progress)),
  (id: 'settings', app: _at(ShelfPlace.settings)),
];

// Shelf opened on [place] (and [scene]): Arabic right to left unless a
// locale is given.
EverydayApp _at(ShelfPlace place, [ShelfScene? scene]) =>
    (brightness, direction, {effects = SketchEffects.full, locale}) => ShelfApp(
      initialPlace: place,
      initialScene: scene,
      initialAppearance: brightness == Brightness.dark
          ? ShelfAppearance.dark
          : ShelfAppearance.light,
      initialDirection: direction,
      initialLocale: locale,
      initialEffects: effects,
    );
