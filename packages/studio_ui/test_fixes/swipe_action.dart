import 'package:flutter/widgets.dart';
import 'package:studio_ui/studio_ui.dart';

StudioSwipeAction delete(VoidCallback onPressed) => StudioSwipeAction(
  label: const Text('Delete'),
  destructive: true,
  onPressed: onPressed,
);

bool destroys(StudioSwipeAction action) => action.destructive;
