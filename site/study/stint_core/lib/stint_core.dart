/// The in-memory team workspace used by every Stint study.
library;

import 'package:flutter/widgets.dart';

export 'src/attachments.dart';
export 'src/controller.dart';
export 'src/files.dart';
export 'src/fit.dart';
export 'src/focus.dart';
export 'src/fixtures.dart';
export 'src/forms.dart';
export 'src/models.dart';
export 'src/panes.dart';
export 'src/projects.dart';
export 'src/report.dart';
export 'src/repository.dart';
export 'src/row.dart';
export 'src/shortcuts.dart';
export 'src/side_avatar.dart';
export 'src/side_name.dart';
export 'src/steps.dart';
export 'src/tap_targets.dart';
export 'src/task_table.dart';
export 'src/thread.dart';
export 'src/words.dart';

/// A text slot that stays absent when there is nothing to show.
Text? stintText(String? value) => value == null ? null : Text(value);
