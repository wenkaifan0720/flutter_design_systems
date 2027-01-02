import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBesideOrUnder, RawClipRRect;

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'cross.dart';
import 'status.dart';

/// A message in the page that stays, such as a warning.
///
/// For something that just happened, use [showAntMessage].
///
/// ```dart
/// AntAlert(
///   status: AntStatus.warning,
///   title: const Text('Your trial ends on Friday'),
///   description: const Text('Choose a plan to keep the reports.'),
///   action: AntButton(
///     size: AntSize.small,
///     onPressed: openPlans,
///     child: const Text('See the plans'),
///   ),
/// )
/// ```
///
/// {@category Feedback}
class AntAlert extends StatelessWidget {
  /// An alert with [title].
  const AntAlert({
    super.key,
    required this.title,
    this.description,
    this.status = AntStatus.processing,
    this.showIcon = true,
    this.icon,
    this.banner = false,
    this.action,
    this.onClose,
    this.style,
  });

  /// The text.
  final Widget title;

  /// More text below the [title].
  final Widget? description;

  /// The status, which sets the colour and the icon. [AntStatus.processing], in
  /// blue, is for information.
  final AntStatus status;

  /// Whether an icon is shown before the text.
  final bool showIcon;

  /// The icon, instead of that of the [status].
  final Widget? icon;

  /// Whether it is a banner at the top of a page: on a desktop it then has no
  /// border and no round corners.
  final bool banner;

  /// A widget at the end, such as a small button.
  final Widget? action;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// Its style, over [AntThemeData.alertStyle].
  ///
  /// Doesn't use `minimumSize`, and on a phone no `shadows`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).alertStyle,
    ], const {});
    return Semantics(
      container: true,
      liveRegion: status == AntStatus.error,
      child: part.isMobile ? _phone(part) : _wide(part),
    );
  }

  Widget get _sign =>
      icon ??
      AntIcon(switch (status) {
        AntStatus.success => AntIcons.checkCircleFilled,
        AntStatus.warning => AntIcons.exclamationCircleFilled,
        AntStatus.error => AntIcons.closeCircleFilled,
        _ => AntIcons.infoCircleFilled,
      });

  Widget _wide(AntPart part) {
    final c = part.colors;
    final m = part.metrics;
    final type = part.type;
    final tone = antStatusTone(c, status);
    final more = description;
    final ink = part.ink(c.text);
    final line = type.base.fontSize! * type.base.height!;
    // The sign and the cross stand on the first line.
    Widget first(Widget child, double line) => SizedBox(
      height: MediaQuery.textScalerOf(part.context).scale(line),
      child: Center(widthFactor: 1, child: child),
    );
    final strong = type.large.copyWith(height: type.base.height);
    final head = more == null ? line : strong.fontSize! * strong.height!;
    final edge = banner ? 0.0 : 1.0;
    return part.surface(
      AntFace(
        fill: tone?.bg ?? c.fillQuaternary,
        line: banner ? null : tone?.border ?? c.border,
        radius: banner ? 0 : part.corners.lg,
      ),
      child: Padding(
        padding: part.padding(
          more == null
              ? EdgeInsets.symmetric(
                  horizontal: 12 + edge,
                  vertical: m.xs + edge,
                )
              : EdgeInsets.symmetric(
                  horizontal: m.lg + edge,
                  vertical: (m.lg == 24 ? 20 : m.lg) + edge,
                ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showIcon) ...[
              first(
                IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(tone?.base ?? c.textTertiary),
                    size:
                        part.look.iconSize ??
                        (more == null
                            ? type.base.fontSize
                            : type.heading3.fontSize),
                  ),
                  child: _sign,
                ),
                head,
              ),
              SizedBox(width: more == null ? m.xs : m.sm),
            ],
            Expanded(
              child: more == null
                  ? RawBesideOrUnder(
                      spacing: m.xs,
                      underSpacing: m.xs,
                      end: action,
                      child: DefaultTextStyle(
                        style: part.text(type.base, ink),
                        child: title,
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: m.xs,
                      children: [
                        DefaultTextStyle(
                          style: part.text(strong, ink),
                          child: title,
                        ),
                        DefaultTextStyle(
                          style: part.text(type.base, ink),
                          child: more,
                        ),
                      ],
                    ),
            ),
            if (action case final action? when more != null) ...[
              SizedBox(width: m.xs),
              action,
            ],
            if (onClose case final close?) ...[
              first(AntCross(gap: m.xs, onPressed: close), head),
            ],
          ],
        ),
      ),
    );
  }

  // A phone's notice: a bar in stronger colours.
  Widget _phone(AntPart part) {
    final c = part.colors;
    final tone = antStatusTone(c, status);
    final (fill, line, own) = c.isStrong
        ? (tone?.bg ?? c.fillTertiary, tone?.base ?? c.border, c.text)
        : switch (status) {
            AntStatus.neutral => (c.textTertiary, c.textTertiary, c.onSolid),
            AntStatus.processing => (
              const Color(0xFFD0E4FF),
              const Color(0xFFBCD8FF),
              c.primary.base,
            ),
            AntStatus.success => (
              const Color(0xFFD1FFF0),
              const Color(0xFFA8F0D8),
              c.success.base,
            ),
            AntStatus.warning => (
              const Color(0xFFFFF9ED),
              const Color(0xFFFFF3E9),
              const Color(0xFFFF6430),
            ),
            AntStatus.error => (
              c.error.base,
              const Color(0xFFD9281E),
              const Color(0xFFFFFFFF),
            ),
          };
    final ink = part.ink(own);
    final edge = part.rimOr(line);
    final words = part.text(part.type.base.copyWith(height: 22 / 15), ink);
    final more = description;
    return RawClipRRect(
      borderRadius:
          part.look.borderRadius?.resolve(part.direction) ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: part.look.backgroundColor ?? fill,
          border: Border.symmetric(horizontal: edge),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          child: Row(
            children: [
              if (showIcon) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(ink),
                    size: part.look.iconSize ?? 18,
                  ),
                  child: _sign,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: RawBesideOrUnder(
                  spacing: 12,
                  underSpacing: 8,
                  end: action,
                  child: DefaultTextStyle(
                    style: words,
                    child: more == null
                        ? title
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DefaultTextStyle.merge(
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                child: title,
                              ),
                              more,
                            ],
                          ),
                  ),
                ),
              ),
              if (onClose case final close?) ...[
                AntCross(size: 18, gap: 12, color: ink, onPressed: close),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntStatus>('status', status))
      ..add(FlagProperty('banner', value: banner, ifTrue: 'banner'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
