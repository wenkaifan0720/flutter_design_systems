import 'dart:math' show min;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCarouselController;

import 'models.dart';

/// An attachment's picture, filling its frame as [fit] says, or [fallback]
/// for a file the app cannot show and for a picture that fails to load. A
/// look's media frame takes it as its picture; the frame's own label names
/// the file, so the picture itself is not heard.
class AttachmentPicture extends StatelessWidget {
  const AttachmentPicture(
    this.attachment, {
    super.key,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  final Attachment attachment;

  /// What stands in for a picture there is none of.
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final picture = attachment.picture;
    if (picture == null) return fallback;
    return Image(
      image: picture,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// A badge in a line of words, heard as [semanticsLabel]: as a [TextSpan]'s
/// semantics label stands for its text, so a tab that takes its name from
/// its text (`Text.rich`) is called "Comments, 2 unread". Laid out, it is a
/// placeholder like any [WidgetSpan].
class BadgeSpan extends WidgetSpan {
  const BadgeSpan({
    required super.child,
    required this.semanticsLabel,
    super.alignment = PlaceholderAlignment.middle,
  });

  /// What it adds to the words' name, its separator first.
  final String semanticsLabel;

  // The count is words, not a picture: plain text carries it too, so a
  // part that names a tab from its text without the semantics labels still
  // says it.
  @override
  void computeToPlainText(
    StringBuffer buffer, {
    bool includeSemanticsLabels = true,
    bool includePlaceholders = true,
  }) => buffer.write(semanticsLabel);
}

/// How wide a viewer of pictures 4 by 3 may be on this window: up to
/// [widest], [inset] narrower than the window, and narrow enough that the
/// picture and the [chrome] round it (a title over it, keys under it) fit
/// the window's height.
double viewerWidth(
  BuildContext context, {
  double chrome = 260,
  double inset = 48,
  double widest = 720,
}) {
  final size = MediaQuery.sizeOf(context);
  final scale = MediaQuery.textScalerOf(context).scale(1);
  final room = (size.height - chrome * scale) * 4 / 3;
  return min(size.width - inset, room).clamp(240.0, widest);
}

/// The extension of [attachment]'s file, in capitals: what its fallback
/// shows (PDF, HEIC).
String fileType(Attachment attachment) =>
    attachment.name.$1.split('.').last.toUpperCase();

/// A file viewer's keys. Wherever the focus is in [child], the arrows turn
/// [pager] the way the words read (Arrow Right goes on in a left-to-right
/// language and back in a right-to-left one), and Home and End go to the
/// first and the last of the [count] files, as the carousel's own keys do
/// while its slides hold the focus. The viewer takes the focus as it opens,
/// so the keys work at once; Tab still goes to its first key.
class ViewerKeys extends StatelessWidget {
  const ViewerKeys({
    super.key,
    required this.pager,
    required this.count,
    required this.child,
  });

  /// The viewer's carousel.
  final RawCarouselController pager;

  /// How many files it turns through.
  final int count;

  /// The viewer.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    void turn(int by) {
      final to = pager.page + by;
      if (to >= 0 && to < count) pager.animateToPage(to);
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            turn(rtl ? 1 : -1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            turn(rtl ? -1 : 1),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            pager.animateToPage(0),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            pager.animateToPage(count - 1),
      },
      child: Focus(autofocus: true, skipTraversal: true, child: child),
    );
  }
}
