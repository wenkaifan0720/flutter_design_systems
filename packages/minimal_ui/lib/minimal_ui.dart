/// Minimal, whole: the theme and its palette, the host that mounts it,
/// the app shell and the component kit — a dense pro-tool grammar of
/// 44 px rows, hairlines instead of containers and mono tabular numbers. An
/// app imports this library for every widget it draws.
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

export 'src/minimal.dart';
