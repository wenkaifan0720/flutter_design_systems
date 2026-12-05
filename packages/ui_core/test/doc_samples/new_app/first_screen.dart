// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The design's colours, in one place every part reads.
@immutable
class NotesThemeData {
  const NotesThemeData({
    this.accent = const Color(0xFF2563EB),
    this.accentPressed = const Color(0xFF1D4ED8),
    this.onAccent = const Color(0xFFFFFFFF),
    this.page = const Color(0xFFF8FAFC),
    this.foreground = const Color(0xFF0F172A),
    this.muted = const Color(0xFFCBD5E1),
  });

  final Color accent;
  final Color accentPressed;
  final Color onAccent;
  final Color page;
  final Color foreground;
  final Color muted;
}

/// Puts [data] over its subtree, as Material's Theme does.
class NotesTheme extends InheritedWidget {
  const NotesTheme({super.key, required this.data, required super.child});

  final NotesThemeData data;

  static NotesThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NotesTheme>()?.data ??
      const NotesThemeData();

  @override
  bool updateShouldNotify(NotesTheme oldWidget) => data != oldWidget.data;
}

/// The design's button. RawButton keeps the press, the keys, focus, hover
/// and what a screen reader hears; its builder paints each set of states.
class NotesButton extends StatelessWidget {
  const NotesButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = NotesTheme.of(context);
    // At least the tap target the platform's input needs (40 for a finger,
    // 24 for a pointer), the visible box centred in it.
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        builder: (context, states, child) {
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final disabled = states.contains(WidgetState.disabled);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: disabled
                  ? theme.muted
                  : pressed
                  ? theme.accentPressed
                  : theme.accent,
              borderRadius: BorderRadius.circular(8),
              border: focused
                  ? Border.all(color: theme.foreground, width: 2)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              // The box's own height: 40 under a finger or a pointer.
              child: RawControlBox(
                minHeight: 40,
                child: Text(label, style: TextStyle(color: theme.onAccent)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The first screen: the design's page and a button that opens a note.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NotesTheme.of(context).page,
      child: Center(
        child: NotesButton(
          label: 'Open note',
          onPressed: () => Navigator.of(context).push(
            RawPageRoute<void>(
              transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
              builder: (context) => const NoteScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page the button opens.
class NoteScreen extends StatelessWidget {
  const NoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NotesTheme.of(context);
    return ColoredBox(
      color: theme.page,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text(
                'A note',
                style: TextStyle(fontSize: 24, color: theme.foreground),
              ),
              NotesButton(
                label: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
