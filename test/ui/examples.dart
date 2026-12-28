import 'package:collector/domain/goal.dart';
import 'package:collector/domain/note.dart';
import 'package:collector/domain/project.dart';

final _time = DateTime.utc(2026, 12);

/// A goal with nothing in it, for tests that are about something else.
Goal exampleGoal(
  String id, {
  String? title,
  bool snooze = false,
  bool archived = false,
  int linkedNotes = 0,
}) => Goal(
  id: id,
  title: title ?? id,
  snooze: snooze,
  pinned: false,
  archived: archived,
  createdAt: _time,
  lastEditedAt: _time,
  openStrategies: 0,
  archivedStrategies: 0,
  nextCheckIn: null,
  linkedProjects: 0,
  linkedNotes: linkedNotes,
);

/// A project with nothing in it, for tests that are about something else.
Project exampleProject(
  String id, {
  String? title,
  bool snooze = false,
  bool archived = false,
  int linkedNotes = 0,
}) => Project(
  id: id,
  title: title ?? id,
  goal: null,
  endDate: null,
  snooze: snooze,
  pinned: false,
  archived: archived,
  createdAt: _time,
  lastEditedAt: _time,
  openSubtasks: 0,
  archivedSubtasks: 0,
  nextDueDate: null,
  linkedNotes: linkedNotes,
);

/// A note last edited on [day] of December 2026, in the phone's time zone.
Note exampleNote(
  String id, {
  String title = '',
  String? content,
  LinkedPlace? place,
  bool archived = false,
  int day = 20,
}) => Note(
  id: id,
  title: title,
  content: content ?? id,
  place: place,
  archived: archived,
  createdAt: _time,
  lastEditedAt: DateTime(2026, 12, day, 12).toUtc(),
);

LinkedPlace placeOfGoal(Goal goal) => (
  link: (type: LinkType.goal, id: goal.id),
  title: goal.title,
  archived: goal.archived,
);

LinkedPlace placeOfProject(Project project) => (
  link: (type: LinkType.project, id: project.id),
  title: project.title,
  archived: project.archived,
);
