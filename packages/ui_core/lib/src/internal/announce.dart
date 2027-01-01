/// Announcements for a screen reader. Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'desktop_semantics.dart';

/// Tells a screen reader [message].
///
/// Android doesn't support announcements, so the message is put in a hidden
/// live region for a second. Set [ownRegion] to true if the widget has a live
/// region of its own.
void rawAnnounce(
  BuildContext context,
  String message, {
  bool ownRegion = false,
}) {
  if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
    if (ownRegion) RawDesktopSemantics.announced(message);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
    );
    return;
  }
  if (ownRegion || !SemanticsBinding.instance.semanticsEnabled) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
  void say() => _LiveWords.say(overlay, message, direction);
  SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks
      ? SchedulerBinding.instance.addPostFrameCallback((_) => say())
      : say();
}

// The live region over [overlay], while words stand in it.
class _LiveWords {
  _LiveWords._(this.overlay);

  static _LiveWords? _shown;

  static void say(OverlayState overlay, String words, TextDirection direction) {
    if (!overlay.mounted) return;
    var shown = _shown;
    if (shown == null || !identical(shown.overlay, overlay)) {
      shown?._remove();
      shown = _shown = _LiveWords._(overlay);
    }
    shown
      .._words = words
      .._direction = direction;
    if (shown._entry case final entry?) {
      entry.markNeedsBuild();
    } else {
      final it = shown;
      overlay.insert(it._entry = OverlayEntry(builder: it._build));
      // An app that is gone by the next frame never built it, and so takes
      // nothing down.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!overlay.mounted) it._remove();
      });
    }
  }

  final OverlayState overlay;
  OverlayEntry? _entry;
  String _words = '';
  TextDirection _direction = TextDirection.ltr;

  Widget _build(BuildContext context) =>
      _LiveRegion(words: _words, direction: _direction, onOver: _remove);

  // Said, or its app is gone.
  void _remove() {
    if (identical(_shown, this)) _shown = null;
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
  }
}

class _LiveRegion extends StatefulWidget {
  const _LiveRegion({
    required this.words,
    required this.direction,
    required this.onOver,
  });

  final String words;
  final TextDirection direction;
  final VoidCallback onOver;

  @override
  State<_LiveRegion> createState() => _LiveRegionState();
}

class _LiveRegionState extends State<_LiveRegion> {
  Timer? _over;

  void _stand() {
    _over?.cancel();
    _over = Timer(const Duration(seconds: 1), () {
      _over = null;
      widget.onOver();
    });
  }

  @override
  void initState() {
    super.initState();
    _stand();
  }

  @override
  void didUpdateWidget(_LiveRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _stand();
  }

  @override
  void dispose() {
    // Taken down with its app before its time.
    if (_over case final over?) {
      over.cancel();
      widget.onOver();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: Alignment.topLeft,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: widget.words,
        textDirection: widget.direction,
        child: const SizedBox.square(dimension: 1),
      ),
    ),
  );
}
