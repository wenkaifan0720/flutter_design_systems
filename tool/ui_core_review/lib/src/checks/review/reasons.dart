part of '../../review.dart';

/// Whether [reason] is a to-do rather than a reason: empty, or "TODO",
/// "not built yet" and the like.
bool isToDoReason(String reason) =>
    reason.trim().isEmpty ||
    RegExp(
      r'\b(todo|tbd|wip|fixme|coming soon)\b|\bnot (yet )?(built|done|implemented|ready|ported)\b|\bnot \w+ yet\b',
      caseSensitive: false,
    ).hasMatch(reason);
