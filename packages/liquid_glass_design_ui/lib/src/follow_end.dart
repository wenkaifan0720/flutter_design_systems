import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart' show markPage;
import 'button.dart';
import 'sizes.dart';

/// Keeps a list at its newest row while rows come in at its end, and leaves it alone once its reader looks elsewhere; a round key of glass over
/// its foot then goes back to the newest: a conversation, a log, an answer being written.
///
/// ```dart
/// GlassFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// The reader lets go with a finger, the wheel, a key or the scroll bar. With [keepInView], the key of the question last asked, a long answer
/// goes on under it but doesn't push it out of the view, so that it is read from its start; the round key then leads on to its end. With a
/// [newCount] the key is a capsule that says how many rows came since. It stands clear of a bar or a [GlassComposer] at the foot of a [GlassPage], and of the keyboard. With Reduce Motion the list stands at
/// its end at once. Needs a [GlassScope] above it, as all glass does.
class GlassFollowEnd extends StatefulWidget {
  /// Follows the end of [child], which scrolls on [controller].
  const GlassFollowEnd({
    super.key,
    required this.controller,
    required this.child,
    this.newCount = 0,
    this.keepInView,
    this.onFollowingChanged,
    this.semanticLabel,
    this.newLabel,
    this.alignment = Alignment.bottomCenter,
    this.margin,
    this.brightness,
  });

  /// What [child] scrolls on.
  final ScrollController controller;

  /// Any scroll view that runs down, its newest row last.
  final Widget child;

  /// How many rows came since the reader let go of the end ([onFollowingChanged]); with 0 the key is round.
  final int newCount;

  /// The key of a row that new rows don't push out of the view, such as the last question of a chat; null: the end is always followed.
  final GlobalKey? keepInView;

  /// Told when the list lets go of its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// What a screen reader calls the key; "Go to the newest", in the app's language, when null.
  final String? semanticLabel;

  /// The words for a count of new rows; "3 new", in the app's language, when null.
  final String Function(int count)? newLabel;

  /// Where the key stands over the list; at [AlignmentDirectional.bottomEnd] it leaves the middle of the rows free.
  final AlignmentGeometry alignment;

  /// How far the key keeps from the list's edges; when null 12 clear of whatever covers them, a bar or the keyboard.
  final EdgeInsetsGeometry? margin;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassFollowEnd> createState() => _GlassFollowEndState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('controller', controller))
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(DiagnosticsProperty('keepInView', keepInView, defaultValue: null))
      ..add(ObjectFlagProperty.has('onFollowingChanged', onFollowingChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(DiagnosticsProperty('margin', margin, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }
}

class _GlassFollowEndState extends State<GlassFollowEnd> {
  // What the capsule says: its last count still while it goes.
  late int _count = widget.newCount;

  // A talk of a few words gives under a finger too.
  @override
  void initState() {
    super.initState();
    markPage(widget.controller, true);
  }

  @override
  void didUpdateWidget(GlassFollowEnd old) {
    super.didUpdateWidget(old);
    if (widget.newCount > 0) _count = widget.newCount;
    if (old.controller != widget.controller) {
      markPage(old.controller, false);
      markPage(widget.controller, true);
    }
  }

  @override
  void dispose() {
    markPage(widget.controller, false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newCount = widget.newCount,
        brightness = widget.brightness,
        words = RawWidgetsLocalizations.of(context),
        name = widget.semanticLabel ?? words.followEndLabel,
        count = _count == 0
            ? ''
            : (widget.newLabel ?? words.newCountLabel)(_count),
        mac = GlassSizes.isDesktopOf(context);
    // A talk that is all in sight and gives under a finger has no end to go to.
    bool away(RawFollowEndDetails details) =>
        !details.isFollowing &&
        !widget.controller.positions.every(
          (it) => it.hasContentDimensions && it.maxScrollExtent <= 0,
        );
    return RawFollowEnd(
      controller: widget.controller,
      keepInView: widget.keepInView,
      alignment: widget.alignment,
      onFollowingChanged: widget.onFollowingChanged,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding:
                  widget.margin ??
                  MediaQuery.paddingOf(context) + const EdgeInsets.all(12),
              child: Align(
                alignment: details.alignment,
                child: Stack(
                  alignment: details.alignment,
                  children: [
                    GlassButton.round(
                      shown: away(details) && newCount == 0,
                      diameter: mac ? 28 : 36,
                      brightness: brightness,
                      semanticLabel: name,
                      onPressed: details.toEnd,
                      icon: const _Down(),
                    ),
                    GlassButton(
                      shown: away(details) && newCount > 0,
                      brightness: brightness,
                      semanticLabel: '$count, $name',
                      onPressed: details.toEnd,
                      icon: const _Down(),
                      child: Text(count),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      child: widget.child,
    );
  }
}

// An arrow down in the ink and the size of the key's icons, larger with the text as they are.
class _Down extends StatelessWidget {
  const _Down();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context), size = theme.size ?? 20;
    return CustomPaint(
      size: Size.square(
        theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size)
            : size,
      ),
      painter: _DownPainter(theme.color ?? const Color(0xFF000000)),
    );
  }
}

class _DownPainter extends CustomPainter {
  const _DownPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        x = size.width / 2,
        top = size.height / 2 - .36 * s,
        foot = size.height / 2 + .36 * s;
    canvas.drawPath(
      Path()
        ..moveTo(x, top)
        ..lineTo(x, foot)
        ..moveTo(x - .3 * s, foot - .3 * s)
        ..lineTo(x, foot)
        ..lineTo(x + .3 * s, foot - .3 * s),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = .1 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_DownPainter old) => old.color != color;
}
