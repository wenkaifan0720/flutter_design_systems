import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../styled.dart';
import '../theme.dart';
import 'corners.dart';
import 'menu_lead.dart';
import 'relief.dart';
import 'windows.dart';

/// The panel of an open menu around its rows.
class Fluent2MenuSurface extends StatelessWidget {
  /// A panel with [items].
  const Fluent2MenuSurface({
    required this.info,
    required this.items,
    super.key,
  });

  /// The room for the menu and its animation.
  final RawPopoverInfo info;

  /// The rows, in order.
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([t.menuTheme], const {});
    return FadeTransition(
      // The overlay's spring can pass 1: held to 0..1 for the fade.
      opacity: info.animation.drive(
        Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: Fluent2ChromeMetrics.menuMinWidth,
          maxWidth: math.min(
            Fluent2ChromeMetrics.menuMaxWidth,
            info.maxSize.width,
          ),
          maxHeight: info.maxSize.height,
        ),
        child: IntrinsicWidth(
          child: fluent2MenuPlate(
            t,
            look,
            fill: look.backgroundColor ?? t.colors.neutralBackground1,
            side: fluent2Border(
              t,
              look,
              fluent2FloatingLine(t, t.shadows.shadow16),
            ),
            radius: BorderRadius.circular(t.radiusMedium),
            shape: look.outline(t, RawCorner.small),
            shadows: t.shadows.shadow16,
            // Fluent's 4 round the rows, inside the 1 px stroke, as the
            // menu's own.
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.all(
                  Fluent2ChromeMetrics.menuPadding +
                      Fluent2ChromeMetrics.hairline,
                ),
            child: SingleChildScrollView(
              child: Fluent2MenuLead(
                keys: fluent2KeysLed(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawPopoverInfo>('info', info));
  }
}
