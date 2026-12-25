import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ImageProvider;
import 'package:ui_core/ui_core.dart' show RawChatRunPosition, RawChatStatus;

import 'words.dart' show StintLanguage;

/// Seed content in English, Arabic, Chinese and Spanish. A teammate's own
/// text is shown as entered ([TranslatedText.asEntered]).
typedef TeamText = (String, String, String, String);

extension TranslatedText on TeamText {
  /// Text a teammate typed: the same in every language.
  static TeamText asEntered(String input) => (input, input, input, input);

  String inLanguage(StintLanguage language) => switch (language) {
    StintLanguage.en => $1,
    StintLanguage.ar => $2,
    StintLanguage.zh => $3,
    StintLanguage.es => $4,
  };
  TeamText edit(String input, StintLanguage language) =>
      input == inLanguage(language) ? this : asEntered(input);
}

typedef Person = ({String id, TeamText name});
typedef Project = ({String id, TeamText name});

enum Priority { low, normal, high }

enum Label { planning, review, fieldwork }

enum TaskStatus { all, open, done }

enum TaskSort { due, priority, title }

/// How Tasks shows on a wide window.
enum TaskLayout { list, table }

enum Appearance { system, day, night }

/// The seed colours the Material and Cupertino reference editions offer
/// beside their own; a look's edition offers its look's named palettes
/// instead ([StintPalette]).
enum StintAccent {
  navy('Navy', Color(0xFF1F3A68)),
  green('Green', Color(0xFF2E7D32)),
  gold('Black + gold', Color(0xFFC9A227)),
  purple('Purple', Color(0xFF6D28D9)),
  pastel('Pastel', Color(0xFFF4A7B9));

  const StintAccent(this.label, this.color);

  /// What a menu shows.
  final String label;

  /// The seed colour.
  final Color color;

  /// These seeds as palettes, after the edition's own ([own]).
  static List<StintPalette> palettesAfter(StintPalette own) => [
    own,
    for (final a in values) StintPalette(a.name, a.color, label: a.label),
  ];
}

/// One palette an edition offers a host's menu: one of its look's named
/// presets, the look's own first.
@immutable
class StintPalette {
  const StintPalette(this.id, this.swatch, {this.label});

  /// What an address and a host pass (`accent=mint`): the look's preset id.
  final String id;

  /// The palette's brand colour, for a menu's dot.
  final Color swatch;

  /// The name a menu shows where the id alone won't do ("Black + gold").
  final String? label;

  /// What a menu shows: [label], else the id with a capital ("mint" is
  /// "Mint"), as the looks' own foundations pages name their presets.
  String get name => label ?? '${id[0].toUpperCase()}${id.substring(1)}';

  @override
  bool operator ==(Object other) =>
      other is StintPalette &&
      other.id == id &&
      other.swatch == swatch &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, swatch, name);
}

enum Place { today, tasks, projects, time, settings }

/// The two views of the Projects place: the studio's projects by client, and
/// the people who work on them.
enum ProjectView { projects, team }

/// The two views of the Time place: the week's entries, and what they add up
/// to.
enum TimeView { timesheet, report }

/// The two views of an open task: its fields, and what the team wrote on it.
enum TaskView { details, comments }

enum DataState { loading, ready, error }

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.notes,
    required this.project,
    required this.assignee,
    required this.due,
    required this.estimate,
    required this.priority,
    required this.labels,
    required this.done,
    required this.reminder,
    required this.reminderMinute,
    required this.createdBy,
    required this.created,
    required this.edited,
  });

  final String id;
  final TeamText title, notes;
  final String project, assignee;
  final DateTime due;

  /// Estimated work in minutes.
  final int estimate;
  final Priority priority;
  final Set<Label> labels;
  final bool done, reminder;
  final int reminderMinute;

  /// Who added the task, by ID, and when.
  final String createdBy;
  final DateTime created;

  /// When it was last saved.
  final DateTime edited;

  Task copyWith({
    TeamText? title,
    TeamText? notes,
    String? project,
    String? assignee,
    DateTime? due,
    int? estimate,
    Priority? priority,
    Set<Label>? labels,
    bool? done,
    bool? reminder,
    int? reminderMinute,
    DateTime? edited,
  }) => Task(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    project: project ?? this.project,
    assignee: assignee ?? this.assignee,
    due: due ?? this.due,
    estimate: estimate ?? this.estimate,
    priority: priority ?? this.priority,
    labels: Set.unmodifiable(labels ?? this.labels),
    done: done ?? this.done,
    reminder: reminder ?? this.reminder,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    createdBy: createdBy,
    created: created,
    edited: edited ?? this.edited,
  );
}

/// What an attachment holds: what its thumbnail shows when there is no
/// picture of it.
enum AttachmentKind {
  /// A photo or a drawing.
  picture,

  /// A PDF or another document.
  document;

  /// The kind a file's [name] says it is, by its extension.
  static AttachmentKind of(String name) =>
      _pictures.contains(name.split('.').last.toLowerCase())
      ? picture
      : document;

  static const _pictures = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'heic',
    'heif',
    'avif',
    'bmp',
  };
}

/// A file on a task: a proof, photos from the site. It shows as soon as
/// Maya adds it, and fills in as it uploads.
@immutable
class Attachment {
  const Attachment({
    required this.id,
    required this.task,
    required this.name,
    required this.size,
    required this.person,
    required this.at,
    this.picture,
    this.sent = 1,
  });

  final String id;

  /// The task it is on, by ID.
  final String task;

  /// Its file name, as the teammate who added it named it.
  final TeamText name;

  /// Its size in bytes.
  final int size;

  /// Who added it, by ID, and when.
  final String person;
  final DateTime at;

  /// What its thumbnail and the viewer show. Null for a file the app cannot
  /// show (a PDF, or a HEIC photo, which a browser cannot read): it shows its
  /// fallback, as a picture that fails to load does.
  final ImageProvider? picture;

  /// How much of it has reached the studio, from 0 to 1.
  final double sent;

  /// Whether it is still on its way.
  bool get uploading => sent < 1;

  AttachmentKind get kind => AttachmentKind.of(name.$1);

  /// This attachment with [sent] of it uploaded.
  Attachment sending(double sent) => Attachment(
    id: id,
    task: task,
    name: name,
    size: size,
    person: person,
    at: at,
    picture: picture,
    sent: sent,
  );
}

/// A file Maya picked to attach: its name, its size in bytes and, for a
/// picture the app can show, its bytes.
typedef PickedFile = ({String name, int size, Uint8List? data});

typedef TimeEntry = ({
  String id,
  DateTime date,
  int start,
  int end,
  String project,
  TeamText note,
});

typedef RunningTimer = ({String taskId, DateTime start});

/// What a teammate wrote on a task. [status] says what became of Maya's own;
/// a teammate's has none.
typedef Comment = ({
  String id,
  String task,
  String person,
  TeamText text,
  DateTime at,
  RawChatStatus? status,
});

/// A comment in its thread: where it sits in its author's run, and whether
/// it is the first of its day, under a heading that names the day.
typedef ThreadComment = ({
  Comment comment,
  RawChatRunPosition position,
  bool opensDay,
});

/// The minutes worked in each hour of each day of a week, Monday first, from
/// [firstHour] on.
typedef WorkedHours = ({int firstHour, List<List<int>> minutes});

enum ActivityKind { finished, started, commented, logged }

typedef StudioEvent = ({
  String person,
  ActivityKind kind,
  TeamText subject,
  DateTime at,
  int minutes,
});

DateTime calendarDay(DateTime value) =>
    DateTime(value.year, value.month, value.day);
DateTime addDays(DateTime value, int count) =>
    DateTime(value.year, value.month, value.day + count);
DateTime mondayOf(DateTime day) => addDays(day, 1 - day.weekday);
DateTime atMinute(DateTime date, int minute) =>
    DateTime(date.year, date.month, date.day, minute ~/ 60, minute % 60);
int minuteOfDay(DateTime value) => value.hour * 60 + value.minute;
