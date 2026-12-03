// Generated from the gallery's manifest: every page of the gallery, in its order.
import 'package:flutter/widgets.dart';

import 'kit_gallery/demos/buttons.dart';
import 'kit_gallery/demos/fields.dart';
import 'kit_gallery/demos/actions.dart';
import 'kit_gallery/demos/entry.dart';
import 'kit_gallery/demos/pickers.dart';
import 'kit_gallery/demos/choices.dart';
import 'kit_gallery/demos/navigation.dart';
import 'kit_gallery/demos/wayfinding.dart';
import 'kit_gallery/demos/lists.dart';
import 'kit_gallery/demos/overlays.dart';
import 'kit_gallery/demos/popovers.dart';
import 'kit_gallery/demos/feedback.dart';
import 'kit_gallery/demos/collections.dart';
import 'kit_gallery/demos/display.dart';
import 'kit_gallery/demos/charts.dart';
import 'kit_gallery/demos/foundations.dart';
import 'kit_gallery/demos/app.dart';

/// One page of the gallery: its title and the screen it shows, by day or by night.
typedef GalleryPage = ({
  String id,
  String title,
  Widget Function(Brightness) build,
});

/// Every page, in the gallery's order.
const List<GalleryPage> galleryPages = [
  (id: 'buttons', title: 'Buttons', build: kitButtonsDemo),
  (id: 'fields', title: 'Text fields', build: kitFieldsDemo),
  (id: 'actions', title: 'Button groups and links', build: kitActionsDemo),
  (id: 'entry', title: 'Search, select and numbers', build: kitEntryDemo),
  (id: 'pickers', title: 'Date, time and rating', build: kitPickersDemo),
  (id: 'choices', title: 'Selection', build: kitChoicesDemo),
  (id: 'navigation', title: 'Navigation', build: kitNavigationDemo),
  (
    id: 'wayfinding',
    title: 'Breadcrumbs, pagination and steps',
    build: kitWayfindingDemo,
  ),
  (id: 'lists', title: 'Lists and cards', build: kitListsDemo),
  (id: 'overlays', title: 'Dialogs and sheets', build: kitOverlaysDemo),
  (id: 'popovers', title: 'Menus and tooltips', build: kitPopoversDemo),
  (id: 'feedback', title: 'Feedback', build: kitFeedbackDemo),
  (
    id: 'collections',
    title: 'Accordion, table and tree',
    build: kitCollectionsDemo,
  ),
  (id: 'display', title: 'Avatars, meters and status', build: kitDisplayDemo),
  (id: 'charts', title: 'Charts', build: kitChartsDemo),
  (
    id: 'foundations',
    title: 'Type, colour and layers',
    build: kitFoundationsDemo,
  ),
  (id: 'app', title: 'App frame', build: kitAppDemo),
];
