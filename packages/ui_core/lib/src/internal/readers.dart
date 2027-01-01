/// Tells widgets that a value they read has changed, where no inherited widget
/// can. Not exported.
library;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

/// Who has read a value. [tell] rebuilds them, as an inherited widget does.
class Readers {
  // Whether the next frame tells them.
  bool _due = false;
  final List<WeakReference<Element>> _readers = [];
  final Expando<bool> _reading = Expando();
  int _pruneAt = 64;

  /// Remembers that [context] has read the value.
  void add(BuildContext context) {
    if (context is! Element || (_reading[context] ?? false)) return;
    _reading[context] = true;
    if (_readers.length >= _pruneAt) {
      _readers.removeWhere(_gone);
      _pruneAt = _readers.length < 32 ? 64 : _readers.length * 2;
    }
    _readers.add(WeakReference(context));
  }

  static bool _gone(WeakReference<Element> reader) =>
      !(reader.target?.mounted ?? false);

  /// Rebuilds all that have read it, in the next frame.
  void tell() {
    _readers.removeWhere(_gone);
    if (_due || _readers.isEmpty) return;
    _due = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) => _tell());
  }

  // Before the frame builds, in a build scope: only there may an element be
  // told that what it depends on has changed. The scope would build what is
  // marked at once, too early for a part that asks which phase the frame is in;
  // left by a throw, it only marks, and the frame builds them with all else.
  void _tell() {
    _due = false;
    final binding = WidgetsBinding.instance;
    final root = binding.rootElement;
    if (root == null) return;
    try {
      binding.buildOwner!.buildScope(root, () {
        _readers.removeWhere(_gone);
        for (final reader in _readers) {
          reader.target?.didChangeDependencies();
        }
        throw const _Marked();
      });
    } on _Marked {
      return;
    }
  }
}

class _Marked implements Exception {
  const _Marked();
}
