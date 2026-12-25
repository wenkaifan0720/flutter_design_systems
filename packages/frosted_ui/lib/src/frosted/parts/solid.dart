import 'package:flutter/widgets.dart';

import '../components/glass.dart';
import '../theme.dart';

/// [wash], the see-through fill of a part that stands straight on the page (a
/// table, a toolbar, a strip of toggles), as it is drawn at [context]: as it
/// is, or laid on the solid glass where glass draws its opaque form
/// ([frostedOpaqueAt]), so nothing behind the part shows through its words.
/// On another glass it stays a wash: that glass is solid under it.
Color frostedWash(BuildContext context, Color wash) =>
    wash.a == 1 || !frostedOpaqueAt(context) || FrostedOnGlass.of(context)
    ? wash
    : Color.alphaBlend(wash, context.frostedTheme.materials.pane.opaque);
