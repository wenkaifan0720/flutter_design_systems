/// Gives a control the focus as the mouse presses it. Inside ui_core; not
/// exported.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Gives [node] the focus once everything has heard the press: a text field
/// that had it lets it go as the press lands beside it.
void focusAfterPress(FocusNode node) => scheduleMicrotask(() {
  if (node.context?.mounted ?? false) node.requestFocus();
});
