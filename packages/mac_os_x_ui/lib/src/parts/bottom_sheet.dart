import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Shows a sheet at the foot of the screen with [title] over the content that
/// [builder] builds, as on a phone. Returns what the sheet is popped with.
///
/// It is as high as its content, and a higher one scrolls. Dragging it down, a
/// press beside it, Escape or Android's back button closes it, unless
/// [isDismissible] is false.
///
/// With a mouse a question belongs to its window: use [showMacOsXSheet]
/// there.
///
/// ```dart
/// final days = await showMacOsXBottomSheet<MacOsXDateRange>(
///   context: context,
///   title: 'Choose Days',
///   builder: (context) => ChooseDays(range),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showMacOsXBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  bool isDismissible = true,
  MacOsXStyle? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final isDark = MacOsXTheme.of(context).colors.isDark;
  return navigator.push<T>(
    RawBottomSheetRoute<T>(
      semanticLabel: title,
      barrierDismissible: isDismissible,
      enableDrag: isDismissible,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      barrierColor: isDark ? const Color(0x99000000) : const Color(0x6B1E222C),
      onOpenChangeRequested: isDismissible ? null : (request) => request.open,
      builder: (context, details) => themes.wrap(
        _BottomSheet(
          title: title,
          style: style,
          controller: details.scrollController,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

class _BottomSheet extends StatelessWidget {
  const _BottomSheet({
    required this.title,
    required this.style,
    required this.controller,
    required this.child,
  });

  final String title;
  final MacOsXStyle? style;
  final ScrollController controller;
  final Widget child;

  static const BorderRadius _round = BorderRadius.vertical(
    top: Radius.circular(10),
  );
  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .5, down: -4, soft: 5, radius: 10),
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.bottomSheetStyle], const {});
    final own = look.backgroundColor;
    return MacOsXPaint(
      painter: (canvas) =>
          canvas.shadow(0, 0, canvas.size.width, canvas.size.height, _shadow),
      child: ClipRRect(
        borderRadius: _round,
        child: MacOsXStripes(
          colors: own == null ? c.ground : [own],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MacOsXPaint(
                painter: (canvas) {
                  final Size(:width, :height) = canvas.size;
                  canvas
                    ..blend(
                      0,
                      0,
                      width,
                      height,
                      canvas.isDark
                          ? const [
                              Color(0xFF3E4045),
                              Color(0xFF2A2C30),
                              Color(0xFF232529),
                            ]
                          : const [
                              Color(0xFFFFFFFF),
                              Color(0xFFEBEBEB),
                              Color(0xFFD6D6D6),
                            ],
                    )
                    ..rect(
                      0,
                      height - 1,
                      width,
                      1,
                      canvas.either(
                        const Color(0xFF808080),
                        const Color(0xFF08080A),
                      ),
                    );
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 11, 16, 13),
                  child: Semantics(
                    container: true,
                    header: true,
                    child: macOsXLabel(
                      Text(title),
                      style: theme.textTheme.title
                          .copyWith(shadows: macOsXCut(c))
                          .merge(look.textStyle),
                      color: look.foregroundColor ?? c.text,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  controller: controller,
                  padding:
                      look.padding(Directionality.of(context)) ??
                      const EdgeInsets.fromLTRB(12, 12, 12, 12) +
                          EdgeInsets.only(
                            bottom: MediaQuery.paddingOf(context).bottom,
                          ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
