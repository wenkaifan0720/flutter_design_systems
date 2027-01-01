import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/phone.dart';
import 'support/stint.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  // The bar goes with the page that is covered; its own frame hides it.
  barSlides: false,
  // A new task is on a sheet: a finger pulls it down by its head.
  leaveNew: (tester) async {
    await tester.timedDragFrom(tester.getCenter(find.text(const StintWords().newTask).last), const Offset(0, 500), const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
  },
  // Not a project's talk: it opens at its end, its words under the glass of the bar, as in Messages.
  pages: const ['today', 'tasks', 'detail', 'comments', 'projects', 'time', 'report', 'assistant', 'settings'],
  app: stintPlain,
  loadFonts: loadFaces,
);
