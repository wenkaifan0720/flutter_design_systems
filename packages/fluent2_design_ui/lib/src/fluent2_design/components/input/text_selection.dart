import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Fluent 2's selection handles: a disc in the brand colour, ringed in the
/// background, on a stem under each end of the selection. On a desktop there
/// are none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: Fluent2TextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class Fluent2TextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(22.0, 24.0),
    handleBuilder: (context, type, lineHeight) {
      final t = context.fluent2Theme;
      return CustomPaint(
        painter: _HandlePainter(t.accent, t.colors.neutralBackground1),
      );
    },
  );

  /// The handles for [platform]: [touch] on Android, iOS and Fuchsia, none on
  /// macOS, Windows and Linux.
  static TextSelectionControls forPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.iOS => touch,
        _ => RawTextSelectionControls.platform(platform),
      };
}

class _HandlePainter extends CustomPainter {
  const _HandlePainter(this.fill, this.ring);

  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 6.0;
    final head = Offset(x, size.height - radius - 3);
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, head.dy), Paint()..color = fill)
      ..drawCircle(head, radius + 2, Paint()..color = ring)
      ..drawCircle(head, radius, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.ring != ring;
}

/// Fluent 2's lens over the text under a drag on Android and iOS: the menu's
/// corners, stroke and shadow, placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: Fluent2TextMagnifier.configuration)
/// ```
class Fluent2TextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const Fluent2TextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// The lens on Android and iOS, none elsewhere: a field's
  /// `magnifierConfiguration`.
  static const TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(magnifierBuilder: _build);

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) => switch (RawPlatformScope.of(context)) {
    TargetPlatform.android || TargetPlatform.iOS => Fluent2TextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
    ),
    _ => null,
  };

  /// Where the drag is, from the configuration's builder.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the lens, from the configuration's builder.
  final MagnifierController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radiusMedium),
          side: BorderSide(
            color: t.isDark
                ? t.colors.neutralStroke2
                : t.colors.transparentStroke,
          ),
        ),
        shadows: t.shadows.shadow16,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
          'magnifierInfo',
          magnifierInfo,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}
