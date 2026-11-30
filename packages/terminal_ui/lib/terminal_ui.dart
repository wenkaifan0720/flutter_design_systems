/// Terminal-style Flutter controls on a monospace character grid.
///
/// Load the bundled fonts with [termLoadFonts] and run your application in
/// [TermApp], or mount [TermHost] in another app's `builder`. The painters
/// and faces the parts are drawn with, for a part of your own, are in
/// `terminal_parts.dart`.
/// [TermThemeData.fromPalette] builds the theme from a palette of your own. [TermPane], [TermButton] and [TermScaffold]
/// share box-drawn frames, inverse selection and keyboard navigation.
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';
export 'package:ui_core/ui_core.dart';

export 'src/terminal.dart';
