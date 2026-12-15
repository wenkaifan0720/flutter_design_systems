// Generated from the gallery's manifest: every page of the gallery, in its order.
import 'package:flutter/widgets.dart';

import 'kit_gallery/demos/foundations.dart';
import 'kit_gallery/demos/buttons.dart';
import 'kit_gallery/demos/actions.dart';
import 'kit_gallery/demos/fields.dart';
import 'kit_gallery/demos/entry.dart';
import 'kit_gallery/demos/choices.dart';
import 'kit_gallery/demos/pickers.dart';
import 'kit_gallery/demos/lists.dart';
import 'kit_gallery/demos/frames.dart';
import 'kit_gallery/demos/display.dart';
import 'kit_gallery/demos/collections.dart';
import 'kit_gallery/demos/charts.dart';
import 'kit_gallery/demos/navigation.dart';
import 'kit_gallery/demos/wayfinding.dart';
import 'kit_gallery/demos/overlays.dart';
import 'kit_gallery/demos/popovers.dart';

/// One page of the gallery: its title and the screen it shows, by day or by night.
typedef GalleryPage = ({
  String id,
  String title,
  Widget Function(Brightness) build,
});

/// Every page, in the gallery's order.
const List<GalleryPage> galleryPages = [
  (
    id: 'foundations',
    title: 'Lacquer, type and ornament',
    build: kitFoundationsDemo,
  ),
  (id: 'buttons', title: 'Buttons', build: kitButtonsDemo),
  (id: 'actions', title: 'Groups, toggles and links', build: kitActionsDemo),
  (id: 'fields', title: 'Fields and selects', build: kitFieldsDemo),
  (id: 'entry', title: 'Entry fields', build: kitEntryDemo),
  (
    id: 'choices',
    title: 'Choices, sliders and progress',
    build: kitChoicesDemo,
  ),
  (id: 'pickers', title: 'Dates, times and pickers', build: kitPickersDemo),
  (id: 'lists', title: 'Rows and Deco cards', build: kitListsDemo),
  (id: 'frames', title: 'Frames', build: kitFramesDemo),
  (
    id: 'display',
    title: 'Disclosure, tables and status',
    build: kitDisplayDemo,
  ),
  (
    id: 'collections',
    title: 'Tables, lists and trees',
    build: kitCollectionsDemo,
  ),
  (id: 'charts', title: 'Charts', build: kitChartsDemo),
  (
    id: 'navigation',
    title: 'Bars, tabs and navigation',
    build: kitNavigationDemo,
  ),
  (
    id: 'wayfinding',
    title: 'Breadcrumbs, pages and commands',
    build: kitWayfindingDemo,
  ),
  (id: 'overlays', title: 'Dialogs, sheets and toasts', build: kitOverlaysDemo),
  (
    id: 'popovers',
    title: 'Menus, popovers and tooltips',
    build: kitPopoversDemo,
  ),
];
