/// Secondary actions and chips on the same control scale as the primary action.
library;

import 'package:ui_core/ui_core.dart' show RawCorner;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'press.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';

/// A textual navigation action, underlined and announced as a link.
///
/// ```dart
/// ComicLink(Text('Read the issue'), onPressed: open)
/// ```
class ComicLink extends StatelessWidget {
  /// Creates a link.
  const ComicLink(
    this.label, {
    super.key,
    this.onPressed,
    this.focusNode,
    this.style,
    this.inSentence = true,
    this.autofocus = false,
  });

  /// Per-state appearance above the quiet-button theme.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// Destination name.
  final Widget label;

  /// Caller-owned focus and sentence underline.
  final FocusNode? focusNode;

  /// Underlines the link when it appears within prose.
  final bool inSentence;

  /// Navigation callback; null is disabled.
  final VoidCallback? onPressed;

  /// {@template comic.autofocus}
  /// Whether the part asks for the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final layers = [style, t.components.textButtonStyle];
    final base = comicStyleOf(layers, const {});
    // A link is words: given a whole column, they start on its edge, as every other line in it does, never centred in
    // their least target.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: _link(t, layers, base),
    );
  }

  Widget _link(ComicThemeData t, List<ComicStyle?> layers, ComicStyleOf base) {
    return ComicPressable(
      look: base,
      autofocus: autofocus,
      semanticLabel: comicWordsOf(label),
      link: true,
      button: false,
      onPressed: onPressed,
      focusNode: focusNode,
      target: true,
      outline: comicPartShapes(t, base, RawCorner.small),
      overlay: base.overlayColor,
      builder: (context, states) {
        final look = comicStyleOf(layers, states);
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) => Container(
            constraints: comicSizeBox(
              look,
              Size(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
            ),
            padding:
                look.padding(Directionality.of(context)) ??
                t.density.padding(
                  const EdgeInsets.symmetric(vertical: ComicSpace.near),
                ),
            decoration: ShapeDecoration(
              color: look.backgroundColor,
              shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                side: look.side == null && look.sideColor == null
                    ? BorderSide.none
                    : comicBorderSide(t, look, t.colors.shadeText),
              ),
            ),
            // The pointer's tint darkens the ground by day, so the link's own ink deepens toward the text's under it
            // and stays plain to read on the tinted page.
            child: ComicStateLerp<Color?>(
              value:
                  look.foregroundColor ??
                  look.textStyle?.color ??
                  (states.hovered || states.pressed
                      ? Color.lerp(t.colors.shadeText, t.colors.text, .3)
                      : t.colors.shadeText),
              lerp: Color.lerp,
              builder: (context, ink, _) => comicText(
                label,
                (look.textStyle ?? t.type.body).copyWith(
                  color: ink,
                  decoration: inSentence
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'inSentence',
          value: inSentence,
          ifFalse: 'inSentence: false',
          defaultValue: true,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}
