import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [face] for a part in error ([error]) and with the keys on it ([focused]).
/// In error alone its focus band takes the danger colour. With the keys too,
/// the danger colour's band holds the edge and the focus colour's
/// ([focusColor], else the face's own) runs just inside it, so the error and
/// the focus both read.
ClaySurfaceDecoration clayErrorRims(
  ClaySurfaceDecoration face,
  ClayColors colors, {
  required bool error,
  required bool focused,
  Color? focusColor,
}) {
  if (!error) {
    return face.copyWith(focus: focused ? 1 : 0, focusColor: focusColor);
  }
  if (!focused) {
    return face.copyWith(focus: 1, focusColor: colors.danger);
  }
  return face.copyWith(
    focus: 1,
    focusColor: focusColor,
    focusInset: face.focusInset < 3 ? 4 : face.focusInset,
    side: BorderSide(color: colors.danger, width: 2),
  );
}
