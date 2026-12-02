/// Neumorphism: one porcelain material, cast and pressed, and one mineral pigment that means live.
///
/// Components, pressable and surface primitives are public for app and kit composition.
/// Raw painting and pigment-gradient helpers remain on the package's parts library.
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

export 'src/neumorphism.dart';
