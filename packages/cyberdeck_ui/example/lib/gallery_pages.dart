// Generated from the gallery's manifest: every page of the gallery, in its order.
import 'package:flutter/widgets.dart';

import 'kit_gallery/demos/buttons.dart';
import 'kit_gallery/demos/fields.dart';
import 'kit_gallery/demos/choices.dart';
import 'kit_gallery/demos/navigation.dart';
import 'kit_gallery/demos/lists.dart';
import 'kit_gallery/demos/overlays.dart';
import 'kit_gallery/demos/charts.dart';
import 'kit_gallery/demos/inventory.dart';
import 'kit_gallery/demos/foundations.dart';
import 'kit_gallery/demos/states.dart';
import 'kit_gallery/demos/app.dart';

/// One page of the gallery: its title and the screen it shows, by day or by night.
typedef GalleryPage = ({
  String id,
  String title,
  Widget Function(Brightness) build,
});

/// Every page, in the gallery's order.
const List<GalleryPage> galleryPages = [
  (id: 'buttons', title: 'Buttons and actions', build: kitButtonsDemo),
  (
    id: 'fields',
    title: 'Text fields, inputs and pickers',
    build: kitFieldsDemo,
  ),
  (id: 'choices', title: 'Selection and sliders', build: kitChoicesDemo),
  (
    id: 'navigation',
    title: 'Navigation and wayfinding',
    build: kitNavigationDemo,
  ),
  (id: 'lists', title: 'Cards, containers and rows', build: kitListsDemo),
  (id: 'overlays', title: 'Dialogs, sheets and menus', build: kitOverlaysDemo),
  (id: 'charts', title: 'Charts and feedback', build: kitChartsDemo),
  (id: 'inventory', title: 'Component inventory', build: kitInventoryDemo),
  (
    id: 'foundations',
    title: 'Inks, type and the cut',
    build: kitFoundationsDemo,
  ),
  (id: 'states', title: 'State sheet', build: kitStatesDemo),
  (id: 'app', title: 'App frame', build: kitAppDemo),
];
