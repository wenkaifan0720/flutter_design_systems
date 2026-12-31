import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCommandShortcut;

import '../shortcuts.dart';
import 'studio.dart';

/// The keys that work on every page of Stint: Search and Save.
class StudioKeys extends StatelessWidget {
  /// Listens for them in [child].
  const StudioKeys({
    super.key,
    required this.host,
    required this.onSearch,
    this.own = const {},
    required this.child,
  });

  /// The state of the look's workspace.
  final GlobalKey<StudioHost> host;

  /// Opens Search.
  final VoidCallback onSearch;

  /// The keys that only this look has.
  final Map<ShortcutActivator, VoidCallback> own;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawCommandShortcut(
    activators: [stintKey(LogicalKeyboardKey.keyK)],
    onOpen: onSearch,
    child: CallbackShortcuts(
      bindings: {
        stintKey(LogicalKeyboardKey.keyS): () => host.currentState?.save(),
        ...own,
      },
      child: child,
    ),
  );
}
