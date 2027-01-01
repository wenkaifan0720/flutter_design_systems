/// The in-memory team workspace used by every Stint study.
library;

import 'package:flutter/widgets.dart';

export 'src/adjust.dart';
export 'src/assistant.dart';
export 'src/assistant_page.dart';
export 'src/assistant_words.dart';
export 'src/attachments.dart';
export 'src/back.dart';
export 'src/before.dart';
export 'src/controller.dart';
export 'src/crew.dart';
export 'src/crew_words.dart';
export 'src/edge_sign.dart';
export 'src/files.dart';
export 'src/fit.dart';
export 'src/focus.dart';
export 'src/fixtures.dart';
export 'src/forms.dart';
export 'src/island.dart';
export 'src/field_and_button.dart';
export 'src/models.dart';
export 'src/one_choice.dart';
export 'src/page_turn.dart' show PageTurn;
export 'src/panes.dart';
export 'src/projects.dart';
export 'src/report.dart';
export 'src/repository.dart';
export 'src/row.dart';
export 'src/set_out.dart';
export 'src/shortcuts.dart';
export 'src/shown_density.dart';
export 'src/side_avatar.dart';
export 'src/side_name.dart';
export 'src/status_bar.dart';
export 'src/steps.dart';
export 'src/style_fonts.dart';
export 'src/tap_targets.dart';
export 'src/task_table.dart';
export 'src/thread.dart';
export 'src/words.dart';

/// A text slot that stays absent when there is nothing to show.
Text? stintText(String? value) => value == null ? null : Text(value);
