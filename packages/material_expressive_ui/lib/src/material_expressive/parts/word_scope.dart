/// Material's and Cupertino's words for an app's own Material and Cupertino
/// widgets under Expressive, until 5.0 ([expressiveWithPlatformWords]), and
/// the field menu 4.0.0 offered ([expressiveContextMenu], now
/// [ExpressiveTextContextMenu]).
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';

import '../internal/platform_words.dart';
import '../components/text_editing.dart';
import '../theme.dart';

/// [child] with Material's and Cupertino's words where the app gives none,
/// in the app's language where Material and Cupertino have it, else in
/// English, keeping the app's locale, delegates and direction; an existing
/// translation always wins. [ExpressiveTheme] mounts it, so an app's own
/// Material and Cupertino widgets under it find words as they did in 4.0.0;
/// Expressive's parts no longer read them.
///
/// In an overlay ([overlay], what a captured theme wraps) the child may be
/// one of the overlay's positioned children (a text magnifier is), which
/// must sit directly in a stack: Localizations adds a render object, so the
/// child gets a pass-through stack of its own under it.
@Deprecated(
  "Removed in material_expressive_ui 5.0, when ExpressiveTheme stops giving Material's and Cupertino's words: give your "
  "own Material or Cupertino widgets flutter_localizations' delegates. This was deprecated in material_expressive_ui "
  '4.1.0.',
)
Widget expressiveWithPlatformWords(
  BuildContext context,
  Widget child, {
  bool overlay = false,
}) {
  final missing = <LocalizationsDelegate<Object?>>[
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null)
      expressiveMaterialWords,
    if (Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null)
      expressiveCupertinoWords,
  ];
  if (missing.isEmpty) return child;
  final placed = overlay
      ? Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: <Widget>[child],
        )
      : child;
  final direction = Directionality.maybeOf(context);
  final localizedChild = direction == null
      ? placed
      : Directionality(textDirection: direction, child: placed);
  final locale = Localizations.maybeLocaleOf(context);
  if (locale == null) {
    return Localizations(
      locale: const Locale('en'),
      delegates: [...missing, DefaultWidgetsLocalizations.delegate],
      child: localizedChild,
    );
  }
  return Localizations.override(
    context: context,
    delegates: missing,
    child: localizedChild,
  );
}

/// A field's context menu: [ExpressiveTextContextMenu].
@Deprecated(
  'Use ExpressiveTextContextMenu.editable. This was deprecated in material_expressive_ui 4.1.0.',
)
Widget expressiveContextMenu(
  BuildContext context,
  EditableTextState editableTextState,
) => ExpressiveTextContextMenu.editable(context, editableTextState);
