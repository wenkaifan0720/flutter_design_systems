// Folio's everyday screens, each the whole app opened on it, by day or by
// night, left to right or right to left: what ui_core's sweep reads as
// everyday/<id>, at every width.
import 'package:flutter/widgets.dart';

import 'kit_gallery/folio/folio.dart';

/// The screens, by their ids in the look's decisions.
final everydayScreens =
    <
      ({
        String id,
        Widget Function(Brightness brightness, TextDirection direction) app,
      })
    >[
      (id: 'overview', app: (b, d) => _folio(FolioPlace.overview, b, d)),
      (id: 'library', app: (b, d) => _folio(FolioPlace.library, b, d)),
      (id: 'book', app: (b, d) => _folio(null, b, d, scene: FolioScene.book)),
      (id: 'add', app: (b, d) => _folio(null, b, d, scene: FolioScene.add)),
      (
        id: 'add-error',
        app: (b, d) => _folio(null, b, d, scene: FolioScene.addError),
      ),
      (id: 'notes', app: (b, d) => _folio(FolioPlace.notes, b, d)),
      (id: 'settings', app: (b, d) => _folio(FolioPlace.settings, b, d)),
      (
        id: 'delete',
        app: (b, d) => _folio(null, b, d, scene: FolioScene.delete),
      ),
      (id: 'move', app: (b, d) => _folio(null, b, d, scene: FolioScene.move)),
      (
        id: 'progress',
        app: (b, d) => _folio(null, b, d, scene: FolioScene.progress),
      ),
    ];

/// Folio opened on [place] (or [scene]) by [brightness], in [direction].
Widget _folio(
  FolioPlace? place,
  Brightness brightness,
  TextDirection direction, {
  FolioScene? scene,
}) => FolioApp(
  initialPlace: place ?? FolioPlace.library,
  initialScene: scene,
  initialAppearance: brightness == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: direction,
);
