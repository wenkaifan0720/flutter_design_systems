import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:hologram_ui/hologram_ui.dart';

import 'gallery.dart';

void main() {
  // `?slow=10` slows every animation, to look at a moment mid-way.
  final slow = double.tryParse(Uri.base.queryParameters['slow'] ?? '');
  if (slow != null && slow > 0) timeDilation = slow;
  runApp(const HologramGalleryApp());
}
