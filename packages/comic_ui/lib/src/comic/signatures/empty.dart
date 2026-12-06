import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../parts/style_guard.dart';

import '../heads.dart';
import '../theme.dart';
import '../parts/content.dart';
import '../knobs.dart' show ComicSpace;

/// A section with nothing in it yet: a drawing of your own if you like, a lettered title, a line, a way forward.
///
/// ```dart
/// ComicEmptyState(title: Text('All caught up'), body: Text('No new messages.'))
/// ```
class ComicEmptyState extends StatelessWidget {
  /// Creates a [ComicEmptyState].
  const ComicEmptyState({
    super.key,
    this.style,
    required this.title,
    this.body,
    this.art,
    this.action,
  });

  /// This empty state's style, over [ComicComponentThemes.emptyStateStyle]: padding, foreground and textStyle (the title and the body).
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The primary heading.
  final Widget title;

  /// The main content of the page or section.
  final Widget? body;

  /// An `Icon` or a `ComicThought`, for what is missing.
  final Widget? art;

  /// The optional action beside this content.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.emptyStateStyle], const {});
    final said = comicWordsOf(title);
    return comicSized(
      look,
      Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              vertical: ComicSpace.gap,
              horizontal: ComicSpace.near,
            ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (art != null) ...[
              art!,
              const SizedBox(height: ComicSpace.close),
            ],
            // A Text title is lettered in Comic's display face; any other widget stands as given.
            if (said == null)
              DefaultTextStyle.merge(
                style: comicWordsStyle(t.type.title, look),
                textAlign: TextAlign.center,
                child: title,
              )
            else
              Semantics(
                label: said,
                excludeSemantics: true,
                child: ComicLetters(
                  said,
                  style:
                      look.textStyle?.copyWith(color: look.foregroundColor) ??
                      (look.foregroundColor == null
                          ? null
                          : TextStyle(color: look.foregroundColor)),
                  textAlign: TextAlign.center,
                ),
              ),
            if (body != null) ...[
              const SizedBox(height: ComicSpace.close),
              comicText(
                body!,
                comicWordsStyle(t.type.small, look),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: ComicSpace.gap),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body, defaultValue: null));
  }
}
