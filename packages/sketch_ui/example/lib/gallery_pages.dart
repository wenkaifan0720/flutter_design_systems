// Generated from the gallery's manifest: every page of the gallery, in its order.
import 'package:flutter/widgets.dart';

import 'kit_gallery/demos/buttons.dart';
import 'kit_gallery/demos/fields.dart';
import 'kit_gallery/demos/choices.dart';
import 'kit_gallery/demos/navigation.dart';
import 'kit_gallery/demos/lists.dart';
import 'kit_gallery/demos/overlays.dart';
import 'kit_gallery/demos/feedback.dart';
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
  (id: 'choices', title: 'Selection', build: kitChoicesDemo),
  (id: 'navigation', title: 'Navigation', build: kitNavigationDemo),
  (id: 'lists', title: 'Lists and cards', build: kitListsDemo),
  (id: 'overlays', title: 'Dialogs and sheets', build: kitOverlaysDemo),
  (id: 'feedback', title: 'Feedback', build: kitFeedbackDemo),
  (
    id: 'foundations',
    title: 'Type, colour and the pencil',
    build: kitFoundationsDemo,
  ),
  (id: 'app', title: 'App frame', build: kitAppDemo),
];
