// Shelf's ten everyday screens, each the whole app opened on it, by day or by
// night, left to right or right to left: what ui_core's sweep reads as
// everyday/<id>, at every width.
import 'package:flutter/widgets.dart';

import 'kit_gallery/shelf/shelf.dart';

/// Every everyday screen (10 screens), by id.
final everydayScreens =
    <
      ({
        String id,
        Widget Function(Brightness brightness, TextDirection direction) app,
      })
    >[
      (id: 'overview', app: (b, d) => _shelf(ShelfPlace.overview, b, d)),
      (id: 'books', app: (b, d) => _shelf(ShelfPlace.books, b, d)),
      (
        id: 'book',
        app: (b, d) => _shelf(ShelfPlace.books, b, d, scene: ShelfScene.book),
      ),
      (id: 'add', app: (b, d) => _shelf(ShelfPlace.add, b, d)),
      (
        id: 'add-invalid',
        app: (b, d) =>
            _shelf(ShelfPlace.add, b, d, scene: ShelfScene.addInvalid),
      ),
      (id: 'settings', app: (b, d) => _shelf(ShelfPlace.settings, b, d)),
      (
        id: 'delete',
        app: (b, d) => _shelf(ShelfPlace.books, b, d, scene: ShelfScene.delete),
      ),
      (
        id: 'undo',
        app: (b, d) => _shelf(ShelfPlace.books, b, d, scene: ShelfScene.undo),
      ),
      (
        id: 'sort',
        app: (b, d) => _shelf(ShelfPlace.books, b, d, scene: ShelfScene.sort),
      ),
      (
        id: 'empty',
        app: (b, d) => _shelf(ShelfPlace.books, b, d, scene: ShelfScene.empty),
      ),
    ];

Widget _shelf(
  ShelfPlace place,
  Brightness brightness,
  TextDirection direction, {
  ShelfScene? scene,
}) => ShelfApp(
  initialPlace: place,
  initialScene: scene,
  initialBrightness: brightness,
  initialDirection: direction,
);
