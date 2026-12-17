/// Streamline Chrome: Flutter controls in 1930s-50s streamline chrome.
/// Polished bezels and trim, vitreous enamel panels and cast catalin keys
/// that travel into their bezels when pressed, lit from behind by one warm
/// lamp; by day cream and silver, by the Space night navy and brass. An app
/// imports this library for every widget it draws.
///
/// ```dart
/// import 'package:streamline_ui/streamline_ui.dart';
///
/// void main() => runApp(
///   StreamlineApp(
///     theme: StreamlineThemeData.day(),
///     darkTheme: StreamlineThemeData.night(),
///     home: const Home(),
///   ),
/// );
/// ```
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/app.dart' show StreamlineApp, StreamlineHost, StreamlinePageRoute;
export 'src/icons.dart'
    show StreamlineIcon, StreamlineIconData, StreamlineIcons, streamlineGlyphs;
export 'src/parts/actions.dart';
export 'src/parts/button.dart';
export 'src/parts/card.dart';
export 'src/parts/charts.dart';
export 'src/parts/chat.dart';
export 'src/parts/choices.dart';
export 'src/parts/collections.dart';
export 'src/parts/common.dart' show StreamlineSeat;
export 'src/parts/color_picker.dart';
export 'src/parts/date_fields.dart';
export 'src/parts/dates.dart' hide CalendarFace;
export 'src/parts/display.dart';
export 'src/parts/donut.dart';
export 'src/parts/entries.dart' hide FieldPane, FieldWindow, FocusWithin;
export 'src/parts/field.dart'
    show StreamlineField, StreamlineTextField, streamlineFieldSpacing;
export 'src/parts/fields.dart';
export 'src/parts/gauge.dart';
export 'src/parts/groups.dart';
export 'src/parts/heatmap.dart';
export 'src/parts/inputs.dart';
export 'src/parts/lists.dart';
export 'src/parts/menus.dart' hide DropKey, ListKey;
export 'src/parts/navigation.dart';
export 'src/parts/overlays.dart';
export 'src/parts/panels.dart';
export 'src/parts/pickers.dart' hide ReadingWindow;
export 'src/parts/readout.dart';
export 'src/parts/slider.dart';
export 'src/parts/status.dart' hide toneColors, toneIcon;
export 'src/parts/timeline.dart';
export 'src/parts/toast.dart';
export 'src/theme/colors.dart';
export 'src/theme/effects.dart';
export 'src/theme/fonts.dart';
export 'src/theme/merge.dart';
export 'src/theme/theme.dart';
