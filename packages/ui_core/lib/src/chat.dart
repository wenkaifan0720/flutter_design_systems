/// A chat message, headless: which side it stands on, where it sits in a
/// run of one sender's messages, what became of it, and the sentence a
/// screen reader hears.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'context_menu.dart' show RawContextMenu;
import 'date_field.dart' show RawTimeOfDay;
import 'internal/chat_semantics.dart';
import 'localizations.dart';
import 'pressable.dart' show RawButton;

/// Who sent a [RawChatMessage].
///
/// {@category Data display}
enum RawChatSide {
  /// Someone else: at the reading start.
  incoming,

  /// The app's user: at the reading end.
  outgoing,
}

/// Where a [RawChatMessage] sits in a run of one sender's messages.
///
/// {@category Data display}
enum RawChatRunPosition {
  /// Alone.
  single,

  /// The first of a run.
  first,

  /// Between the first and the last.
  middle,

  /// The last of a run.
  last,
}

/// What became of an outgoing [RawChatMessage].
///
/// {@category Data display}
enum RawChatStatus {
  /// On its way.
  sending,

  /// Sent.
  sent,

  /// Reached the other side.
  delivered,

  /// Read by the other side.
  read,

  /// Not sent: the design system offers a retry.
  failed,
}

/// A [RawChatMessage] as its builder draws it.
///
/// {@category Data display}
@immutable
class RawChatMessageDetails {
  /// A message's details; the message makes them.
  const RawChatMessageDetails({
    required this.side,
    required this.position,
    required this.status,
    required this.statusLabel,
    required this.timeLabel,
    required this.retry,
  });

  /// Who sent it.
  final RawChatSide side;

  /// Where it sits in its run: a bubble rounds the corners it doesn't share
  /// with its neighbours and keeps them close.
  final RawChatRunPosition position;

  /// What became of it; null for an incoming message, or none given.
  final RawChatStatus? status;

  /// [status] in words ("Read"), for the line under the bubble; null with no
  /// status.
  final String? statusLabel;

  /// When it was sent, written on the reader's clock ("9:41 AM"); null
  /// with no time.
  final String? timeLabel;

  /// Sends it again, for a failed message's retry button; null otherwise.
  ///
  /// Given to a [RawButton] as it is (`onPressed: details.retry`), that is
  /// how the message knows the button, and lets a screen reader reach it. Any
  /// other button, or one that does more than call it, is known by its name,
  /// [RawWidgetsLocalizations.retryButtonLabel].
  final VoidCallback? retry;

  /// Whether the app's user sent it.
  bool get isOutgoing => side == RawChatSide.outgoing;

  /// Whether it starts a run: the sender's name and avatar go here.
  bool get opensRun =>
      position == RawChatRunPosition.single ||
      position == RawChatRunPosition.first;

  /// Whether it ends a run: the time and the status go here.
  bool get closesRun =>
      position == RawChatRunPosition.single ||
      position == RawChatRunPosition.last;

  /// Whether it could not be sent.
  bool get isFailed => status == RawChatStatus.failed;

  /// Where it stands across the width: the reading start for an incoming
  /// message, the end for an outgoing one (mirrored right to left).
  AlignmentDirectional get alignment => isOutgoing
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;
}

/// Draws a [RawChatMessage] from its details.
///
/// {@category Data display}
typedef RawChatMessageBuilder = Widget Function(
  BuildContext context,
  RawChatMessageDetails details,
);

/// One chat message: [builder] draws the bubble, its sender, time and
/// status from the [RawChatMessageDetails]; the message says it as one
/// sentence.
///
/// ## Runs
///
/// Consecutive messages of one sender close in time form a run, its
/// bubbles close together with their shared corners tight, the sender's
/// name over the first and the time under the last. [runPositionsOf] works
/// out each message's [RawChatRunPosition] from a list of messages, and
/// [breaksOf] where a time heading ("Today 9:41") goes between them.
///
/// ## Screen reader
///
/// One node: the sender ([sender], or "You" for an outgoing message), the
/// message ([text]), the time and the status in words ("You, See you at
/// six, 9:41 AM, Read"); [semanticLabel] says it in other words. Nothing else
/// the builder paints is read, but for a failed message's retry button: the
/// [RawButton] whose `onPressed` is [RawChatMessageDetails.retry], or a button
/// named [RawWidgetsLocalizations.retryButtonLabel], keeps its own node inside
/// the message's, so a screen reader finds and presses it on every platform,
/// the web too, and it says when it has the focus.
///
/// A failed message with [onRetry] whose builder draws no such button offers
/// "Try again" ([RawWidgetsLocalizations.retryButtonLabel]) itself: as an
/// action of its node, or on the web, which has none, as a button along its
/// foot. Inside a [MergeSemantics] it is an action too, which the web leaves
/// out.
///
/// ## Menu
///
/// A [RawContextMenu] round the message gives its commands (copy, reply,
/// delete, retry) to a long press, a right click, Shift+F10 and a screen
/// reader's "Show menu".
///
/// No Material part matches: the runs follow Fluent UI's chat
/// (`ChatItem.attached`: top, middle, bottom), the statuses the messaging
/// apps' (sending, sent, delivered, read, not sent).
///
/// ```dart
/// RawChatMessage(
///   side: RawChatSide.outgoing,
///   text: 'See you at six',
///   status: RawChatStatus.read,
///   builder: (context, details) => const Text('See you at six'),
/// )
/// ```
///
/// {@category Data display}
class RawChatMessage extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const RawChatMessage({
    super.key,
    required this.side,
    required this.text,
    required this.builder,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
  });

  /// Who sent it.
  final RawChatSide side;

  /// The message as a screen reader says it: its text, or a description of
  /// what it holds ("Photo").
  final String text;

  /// Draws the message.
  final RawChatMessageBuilder builder;

  /// Where it sits in its run ([runPositionsOf]).
  final RawChatRunPosition position;

  /// Who sent an incoming message ("Ana"); null: not said. An outgoing
  /// message is the app user's: "You".
  final String? sender;

  /// When it was sent; null: not said.
  final DateTime? time;

  /// What became of an outgoing message; null: not said. An incoming
  /// message has none.
  final RawChatStatus? status;

  /// Sends a failed message again; null: no retry.
  final VoidCallback? onRetry;

  /// Whether [time] is written on a 24-hour clock; null: the platform's
  /// setting (`MediaQuery.alwaysUse24HourFormatOf`).
  final bool? alwaysUse24HourFormat;

  /// The whole sentence a screen reader hears, in place of the one made from
  /// the sender, [text], the time and the status; null: that one.
  final String? semanticLabel;

  /// Each message's place in its run, for [messages] in the order they
  /// were sent: a run is one sender's messages ([senderOf]), each sent
  /// within [within] (five minutes by default) of the one before, not
  /// broken by a time heading ([breaksOf] with [breakAfter]).
  static List<RawChatRunPosition> runPositionsOf<T>(
    List<T> messages, {
    required Object? Function(T message) senderOf,
    required DateTime Function(T message) timeOf,
    Duration within = const Duration(minutes: 5),
    Duration breakAfter = const Duration(hours: 1),
  }) {
    final breaks = breaksOf(messages, timeOf: timeOf, after: breakAfter);
    bool joins(int i) =>
        i > 0 &&
        i < messages.length &&
        !breaks[i] &&
        senderOf(messages[i]) == senderOf(messages[i - 1]) &&
        timeOf(messages[i]).difference(timeOf(messages[i - 1])) <= within;
    return [
      for (var i = 0; i < messages.length; i++)
        switch ((joins(i), joins(i + 1))) {
          (false, false) => RawChatRunPosition.single,
          (false, true) => RawChatRunPosition.first,
          (true, true) => RawChatRunPosition.middle,
          (true, false) => RawChatRunPosition.last,
        },
    ];
  }

  /// Whether a time heading goes before each of [messages], in the order
  /// they were sent: before the first, before the first of a new day, and
  /// after a silence of [after] (an hour by default).
  static List<bool> breaksOf<T>(
    List<T> messages, {
    required DateTime Function(T message) timeOf,
    Duration after = const Duration(hours: 1),
  }) => [
    for (var i = 0; i < messages.length; i++)
      i == 0 ||
          !_sameDay(timeOf(messages[i]), timeOf(messages[i - 1])) ||
          timeOf(messages[i]).difference(timeOf(messages[i - 1])) >= after,
  ];

  static bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final outgoing = side == RawChatSide.outgoing;
    final state = outgoing ? status : null;
    final statusLabel = switch (state) {
      RawChatStatus.sending => l.chatMessageSendingLabel,
      RawChatStatus.sent => l.chatMessageSentLabel,
      RawChatStatus.delivered => l.chatMessageDeliveredLabel,
      RawChatStatus.read => l.chatMessageReadLabel,
      RawChatStatus.failed => l.chatMessageFailedLabel,
      null => null,
    };
    final at = time;
    final timeLabel = at == null
        ? null
        : l.formatTimeOfDay(
            RawTimeOfDay.fromDateTime(at.toLocal()),
            alwaysUse24HourFormat:
                alwaysUse24HourFormat ??
                MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
                false,
          );
    final retry = state == RawChatStatus.failed ? onRetry : null;
    final details = RawChatMessageDetails(
      side: side,
      position: position,
      status: state,
      statusLabel: statusLabel,
      timeLabel: timeLabel,
      retry: retry,
    );
    final who = outgoing ? l.chatMessageFromYouLabel : sender;
    return ChatMessageSemantics(
      label:
          semanticLabel ??
          [?who, text, ?timeLabel, ?statusLabel].join(l.listSeparator),
      retryLabel: l.retryButtonLabel,
      retry: retry,
      child: ChatRetryScope(
        retry: retry,
        // A builder of its own, so the scope is round what it looks up.
        child: Builder(builder: (context) => builder(context, details)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(ObjectFlagProperty<RawChatMessageBuilder>.has('builder', builder))
      ..add(
        EnumProperty<RawChatRunPosition>(
          'position',
          position,
          defaultValue: RawChatRunPosition.single,
        ),
      )
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour clock',
          ifFalse: '12-hour clock',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
