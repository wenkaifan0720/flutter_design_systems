/// Keeps the last picture of what is gone, and the shaders that it is drawn with.
library;

import 'dart:ui' show FragmentShader;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Disposes [shader] once nothing that it has drawn is on the screen.
///
/// The list of a combobox or a tag input, and a column of a board, close as their last picture: their rows and cards
/// are disposed before. On the web that picture still reads the numbers of its shaders, and draws wrong without them.
/// So a render object with a shader of its own calls this in its `dispose`, in place of [FragmentShader.dispose].
void rawDisposeShader(FragmentShader shader) => RawLastPicture._shown.isEmpty
    ? shader.dispose()
    : RawLastPicture._waiting.add(shader);

/// The picture of something that is gone. Not exported.
class RawLastPicture {
  static final Set<RawLastPicture> _shown = Set.identity();
  static final List<FragmentShader> _waiting = [];

  final LayerHandle<OffsetLayer> _handle = LayerHandle();

  /// The picture; null when it isn't shown any more.
  OffsetLayer? get layer => _handle.layer;
  set layer(OffsetLayer? value) {
    _handle.layer = value;
    if (value != null) {
      _shown.add(this);
    } else if (_shown.remove(this) && _shown.isEmpty && _waiting.isNotEmpty) {
      // The frame that is drawn now is the first without it.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (_shown.isNotEmpty) return;
        for (final shader in _waiting) {
          shader.dispose();
        }
        _waiting.clear();
      }, debugLabel: 'RawLastPicture.gone');
    }
  }
}
