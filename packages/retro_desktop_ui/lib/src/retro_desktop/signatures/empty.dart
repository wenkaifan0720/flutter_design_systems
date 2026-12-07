import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens.dart';
import '../parts/words.dart';
import '../component_themes.dart' show RetroDesktopStyle;
import '../parts/face.dart' show retroDesktopPartStyled;

/// A window with nothing in it yet: an optional drawing, a title in the system typeface and a line.
///
/// ```dart
/// RetroDesktopEmpty(title: Text('Nothing here yet'), body: Text('Notes you file here show up in this window.'))
/// ```
class RetroDesktopEmpty extends StatelessWidget {
  /// Creates a [RetroDesktopEmpty].
  const RetroDesktopEmpty({
    super.key,
    this.style,
    required this.title,
    required this.body,
    this.art,
  });

  /// The heading displayed above the content.
  final Widget title;

  /// The main content shown beneath the heading.
  final Widget body;

  /// A drawing of what's missing: a `RetroDesktopSystemMark` will do.
  final Widget? art;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            art!,
            const SizedBox(height: RetroDesktopSpacing.s8),
          ],
          RetroDesktopSlotText(
            title,
            textAlign: TextAlign.center,
            style: t.textTheme.small,
          ),
          const SizedBox(height: RetroDesktopSpacing.s4),
          RetroDesktopSlotText(
            body,
            textAlign: TextAlign.center,
            style: t.textTheme.note,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(StringProperty('body', retroDesktopPlainText(body)));
  }
}
