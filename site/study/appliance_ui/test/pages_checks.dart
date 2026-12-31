import 'package:appliance_ui/appliance_ui.dart' show applianceLoadFonts;
import 'package:flutter/widgets.dart';
import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/pages.dart';

// The picture is what is measured.
const _soft = "the rim of a key without a use fades over 2 px outside of it";

void main() => checkPages(
  design: 'appliance_ui',
  app: (launch, repository) =>
      StintAppliance(launch: launch, repository: repository),
  loadFonts: applianceLoadFonts,
  // The housing has a grain, which goes under high contrast.
  measured: (launch, repository) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(highContrast: true),
      child: StintAppliance(launch: launch, repository: repository),
    ),
  ),
  fieldInset: const {
    402: (-1, _soft),
    834: (-1, _soft),
    1440: (-1, _soft),
    1920: (-1, _soft),
  },
  sizesUnless: const {
    '"Print attendance sheets':
        'the tick is drawn by hand and reaches out of its box',
  },
  roles: (width) {
    final phone = width < 600;
    return {
      'the clock': (phone ? 60 : 76, {600}),
      'a figure': (30, {600}),
      'the clock at the foot of the side': (26, {600}),
      "a page's title, a sheet's": (22, {600}),
      "the name of a thing, a phone's title": (17, {600}),
      'a row, a key, a field, running words': (16, {400, 500, 600}),
      'under a name, over a field': (14, {400, 500, 600}),
      'a legend': (12, {400, 500, 600}),
    };
  },
);
