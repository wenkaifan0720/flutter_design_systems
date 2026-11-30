// slipway's everyday screens (the gallery's sample app), each a whole app by
// day or by night, left to right or right to left: Terminal on the screens
// most apps have.
import 'package:flutter/widgets.dart';

import 'kit_gallery/slipway.dart';

/// slipway's screens, by id.
final List<
  ({
    String id,
    Widget Function(Brightness brightness, TextDirection direction) app,
  })
>
everydayScreens = [
  for (final (id, place) in const [
    ('home', SlipwayPlace.home),
    ('runs', SlipwayPlace.runs),
    ('run', SlipwayPlace.run),
    ('palette', SlipwayPlace.palette),
    ('deploy', SlipwayPlace.deploy),
    ('settings', SlipwayPlace.settings),
    ('diff', SlipwayPlace.diff),
    ('search', SlipwayPlace.search),
    ('confirm', SlipwayPlace.confirm),
    ('desk', SlipwayPlace.desk),
  ])
    (
      id: id,
      app: (Brightness brightness, TextDirection direction) =>
          slipwayApp(brightness, direction: direction, place: place),
    ),
];
