import 'package:flutter/widgets.dart';
import 'package:studio_ui/studio_ui.dart' show studioLoadFonts;
import 'package:stint_studio/stint_studio.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'studio_ui',
  app: (launch, repository) =>
      StintStudio(launch: launch, repository: repository),
  loadFonts: studioLoadFonts,
  // The metal is brushed, but under high contrast.
  measured: (launch, repository) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(highContrast: true),
      child: StintStudio(launch: launch, repository: repository),
    ),
  ),
  fieldGlow: (2, 'the shadow of the key at its end sets in at once'),
  roles: (width) => {
    'the clock': (width < 600 ? 52 : 32, {600}),
    "a page's title, a figure": (24, {600}),
    'what a recorder has': (20, {600}),
    "the name of a thing, a phone's title, a sheet's": (17, {600}),
    'a row, a key, a field, running words': (15, {400, 500, 600}),
    "a figure's unit": (14.4, {600}),
    'under a name, over a field': (14, {400, 500}),
    'what is small': (13, {400, 500, 600, 700}),
    'a legend, the word under a key': (12, {600}),
  },
);
