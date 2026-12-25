// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TodosTable extends Todos with TableInfo<$TodosTable, TodoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastEditedAtMeta = const VerificationMeta(
    'lastEditedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastEditedAt = GeneratedColumn<DateTime>(
    'last_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($TodosTable.$converterdueDaten);
  @override
  late final GeneratedColumnWithTypeConverter<Priority, int> priority =
      GeneratedColumn<int>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Priority>($TodosTable.$converterpriority);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    archived,
    createdAt,
    lastEditedAt,
    done,
    dueDate,
    priority,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TodoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_edited_at')) {
      context.handle(
        _lastEditedAtMeta,
        lastEditedAt.isAcceptableOrUnknown(
          data['last_edited_at']!,
          _lastEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastEditedAtMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_edited_at'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      dueDate: $TodosTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
      priority: $TodosTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}priority'],
        )!,
      ),
    );
  }

  @override
  $TodosTable createAlias(String alias) {
    return $TodosTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterdueDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
  static TypeConverter<Priority, int> $converterpriority =
      const PriorityConverter();
}

class TodoRow extends DataClass implements Insertable<TodoRow> {
  final String id;
  final String title;
  final bool archived;
  final DateTime createdAt;
  final DateTime lastEditedAt;
  final bool done;
  final Day? dueDate;
  final Priority priority;
  const TodoRow({
    required this.id,
    required this.title,
    required this.archived,
    required this.createdAt,
    required this.lastEditedAt,
    required this.done,
    this.dueDate,
    required this.priority,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_edited_at'] = Variable<DateTime>(lastEditedAt);
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $TodosTable.$converterdueDaten.toSql(dueDate),
      );
    }
    {
      map['priority'] = Variable<int>(
        $TodosTable.$converterpriority.toSql(priority),
      );
    }
    return map;
  }

  TodosCompanion toCompanion(bool nullToAbsent) {
    return TodosCompanion(
      id: Value(id),
      title: Value(title),
      archived: Value(archived),
      createdAt: Value(createdAt),
      lastEditedAt: Value(lastEditedAt),
      done: Value(done),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      priority: Value(priority),
    );
  }

  factory TodoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastEditedAt: serializer.fromJson<DateTime>(json['lastEditedAt']),
      done: serializer.fromJson<bool>(json['done']),
      dueDate: serializer.fromJson<Day?>(json['dueDate']),
      priority: serializer.fromJson<Priority>(json['priority']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastEditedAt': serializer.toJson<DateTime>(lastEditedAt),
      'done': serializer.toJson<bool>(done),
      'dueDate': serializer.toJson<Day?>(dueDate),
      'priority': serializer.toJson<Priority>(priority),
    };
  }

  TodoRow copyWith({
    String? id,
    String? title,
    bool? archived,
    DateTime? createdAt,
    DateTime? lastEditedAt,
    bool? done,
    Value<Day?> dueDate = const Value.absent(),
    Priority? priority,
  }) => TodoRow(
    id: id ?? this.id,
    title: title ?? this.title,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    lastEditedAt: lastEditedAt ?? this.lastEditedAt,
    done: done ?? this.done,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    priority: priority ?? this.priority,
  );
  TodoRow copyWithCompanion(TodosCompanion data) {
    return TodoRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastEditedAt: data.lastEditedAt.present
          ? data.lastEditedAt.value
          : this.lastEditedAt,
      done: data.done.present ? data.done.value : this.done,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      priority: data.priority.present ? data.priority.value : this.priority,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('done: $done, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    archived,
    createdAt,
    lastEditedAt,
    done,
    dueDate,
    priority,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.lastEditedAt == this.lastEditedAt &&
          other.done == this.done &&
          other.dueDate == this.dueDate &&
          other.priority == this.priority);
}

class TodosCompanion extends UpdateCompanion<TodoRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastEditedAt;
  final Value<bool> done;
  final Value<Day?> dueDate;
  final Value<Priority> priority;
  final Value<int> rowid;
  const TodosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastEditedAt = const Value.absent(),
    this.done = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TodosCompanion.insert({
    required String id,
    required String title,
    this.archived = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastEditedAt,
    this.done = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       lastEditedAt = Value(lastEditedAt);
  static Insertable<TodoRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastEditedAt,
    Expression<bool>? done,
    Expression<String>? dueDate,
    Expression<int>? priority,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (lastEditedAt != null) 'last_edited_at': lastEditedAt,
      if (done != null) 'done': done,
      if (dueDate != null) 'due_date': dueDate,
      if (priority != null) 'priority': priority,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TodosCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastEditedAt,
    Value<bool>? done,
    Value<Day?>? dueDate,
    Value<Priority>? priority,
    Value<int>? rowid,
  }) {
    return TodosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
      done: done ?? this.done,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastEditedAt.present) {
      map['last_edited_at'] = Variable<DateTime>(lastEditedAt.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $TodosTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    if (priority.present) {
      map['priority'] = Variable<int>(
        $TodosTable.$converterpriority.toSql(priority.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('done: $done, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastEditedAtMeta = const VerificationMeta(
    'lastEditedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastEditedAt = GeneratedColumn<DateTime>(
    'last_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozeMeta = const VerificationMeta('snooze');
  @override
  late final GeneratedColumn<bool> snooze = GeneratedColumn<bool>(
    'snooze',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("snooze" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    archived,
    createdAt,
    lastEditedAt,
    snooze,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_edited_at')) {
      context.handle(
        _lastEditedAtMeta,
        lastEditedAt.isAcceptableOrUnknown(
          data['last_edited_at']!,
          _lastEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastEditedAtMeta);
    }
    if (data.containsKey('snooze')) {
      context.handle(
        _snoozeMeta,
        snooze.isAcceptableOrUnknown(data['snooze']!, _snoozeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_edited_at'],
      )!,
      snooze: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}snooze'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final String title;
  final bool archived;
  final DateTime createdAt;
  final DateTime lastEditedAt;
  final bool snooze;
  const GoalRow({
    required this.id,
    required this.title,
    required this.archived,
    required this.createdAt,
    required this.lastEditedAt,
    required this.snooze,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_edited_at'] = Variable<DateTime>(lastEditedAt);
    map['snooze'] = Variable<bool>(snooze);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      title: Value(title),
      archived: Value(archived),
      createdAt: Value(createdAt),
      lastEditedAt: Value(lastEditedAt),
      snooze: Value(snooze),
    );
  }

  factory GoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastEditedAt: serializer.fromJson<DateTime>(json['lastEditedAt']),
      snooze: serializer.fromJson<bool>(json['snooze']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastEditedAt': serializer.toJson<DateTime>(lastEditedAt),
      'snooze': serializer.toJson<bool>(snooze),
    };
  }

  GoalRow copyWith({
    String? id,
    String? title,
    bool? archived,
    DateTime? createdAt,
    DateTime? lastEditedAt,
    bool? snooze,
  }) => GoalRow(
    id: id ?? this.id,
    title: title ?? this.title,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    lastEditedAt: lastEditedAt ?? this.lastEditedAt,
    snooze: snooze ?? this.snooze,
  );
  GoalRow copyWithCompanion(GoalsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastEditedAt: data.lastEditedAt.present
          ? data.lastEditedAt.value
          : this.lastEditedAt,
      snooze: data.snooze.present ? data.snooze.value : this.snooze,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('snooze: $snooze')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, archived, createdAt, lastEditedAt, snooze);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.lastEditedAt == this.lastEditedAt &&
          other.snooze == this.snooze);
}

class GoalsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastEditedAt;
  final Value<bool> snooze;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastEditedAt = const Value.absent(),
    this.snooze = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String title,
    this.archived = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastEditedAt,
    this.snooze = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       lastEditedAt = Value(lastEditedAt);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastEditedAt,
    Expression<bool>? snooze,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (lastEditedAt != null) 'last_edited_at': lastEditedAt,
      if (snooze != null) 'snooze': snooze,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastEditedAt,
    Value<bool>? snooze,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
      snooze: snooze ?? this.snooze,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastEditedAt.present) {
      map['last_edited_at'] = Variable<DateTime>(lastEditedAt.value);
    }
    if (snooze.present) {
      map['snooze'] = Variable<bool>(snooze.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('snooze: $snooze, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StrategiesTable extends Strategies
    with TableInfo<$StrategiesTable, StrategyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StrategiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastEditedAtMeta = const VerificationMeta(
    'lastEditedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastEditedAt = GeneratedColumn<DateTime>(
    'last_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<StrategyStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('notTried'),
      ).withConverter<StrategyStatus>($StrategiesTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<StrategyOutcome?, String>
  outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<StrategyOutcome?>($StrategiesTable.$converteroutcomen);
  static const VerificationMeta _outcomeDetailMeta = const VerificationMeta(
    'outcomeDetail',
  );
  @override
  late final GeneratedColumn<String> outcomeDetail = GeneratedColumn<String>(
    'outcome_detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Priority, int> priority =
      GeneratedColumn<int>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Priority>($StrategiesTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> checkInDate =
      GeneratedColumn<String>(
        'check_in_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($StrategiesTable.$convertercheckInDaten);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    archived,
    createdAt,
    lastEditedAt,
    goalId,
    status,
    outcome,
    outcomeDetail,
    priority,
    checkInDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'strategies';
  @override
  VerificationContext validateIntegrity(
    Insertable<StrategyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_edited_at')) {
      context.handle(
        _lastEditedAtMeta,
        lastEditedAt.isAcceptableOrUnknown(
          data['last_edited_at']!,
          _lastEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastEditedAtMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('outcome_detail')) {
      context.handle(
        _outcomeDetailMeta,
        outcomeDetail.isAcceptableOrUnknown(
          data['outcome_detail']!,
          _outcomeDetailMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StrategyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StrategyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_edited_at'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      status: $StrategiesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      outcome: $StrategiesTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        ),
      ),
      outcomeDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome_detail'],
      ),
      priority: $StrategiesTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}priority'],
        )!,
      ),
      checkInDate: $StrategiesTable.$convertercheckInDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}check_in_date'],
        ),
      ),
    );
  }

  @override
  $StrategiesTable createAlias(String alias) {
    return $StrategiesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StrategyStatus, String, String> $converterstatus =
      const EnumNameConverter<StrategyStatus>(StrategyStatus.values);
  static JsonTypeConverter2<StrategyOutcome, String, String> $converteroutcome =
      const EnumNameConverter<StrategyOutcome>(StrategyOutcome.values);
  static JsonTypeConverter2<StrategyOutcome?, String?, String?>
  $converteroutcomen = JsonTypeConverter2.asNullable($converteroutcome);
  static TypeConverter<Priority, int> $converterpriority =
      const PriorityConverter();
  static TypeConverter<Day, String> $convertercheckInDate =
      const DayConverter();
  static TypeConverter<Day?, String?> $convertercheckInDaten =
      NullAwareTypeConverter.wrap($convertercheckInDate);
}

class StrategyRow extends DataClass implements Insertable<StrategyRow> {
  final String id;
  final String title;
  final bool archived;
  final DateTime createdAt;
  final DateTime lastEditedAt;
  final String goalId;
  final StrategyStatus status;
  final StrategyOutcome? outcome;
  final String? outcomeDetail;
  final Priority priority;
  final Day? checkInDate;
  const StrategyRow({
    required this.id,
    required this.title,
    required this.archived,
    required this.createdAt,
    required this.lastEditedAt,
    required this.goalId,
    required this.status,
    this.outcome,
    this.outcomeDetail,
    required this.priority,
    this.checkInDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_edited_at'] = Variable<DateTime>(lastEditedAt);
    map['goal_id'] = Variable<String>(goalId);
    {
      map['status'] = Variable<String>(
        $StrategiesTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(
        $StrategiesTable.$converteroutcomen.toSql(outcome),
      );
    }
    if (!nullToAbsent || outcomeDetail != null) {
      map['outcome_detail'] = Variable<String>(outcomeDetail);
    }
    {
      map['priority'] = Variable<int>(
        $StrategiesTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || checkInDate != null) {
      map['check_in_date'] = Variable<String>(
        $StrategiesTable.$convertercheckInDaten.toSql(checkInDate),
      );
    }
    return map;
  }

  StrategiesCompanion toCompanion(bool nullToAbsent) {
    return StrategiesCompanion(
      id: Value(id),
      title: Value(title),
      archived: Value(archived),
      createdAt: Value(createdAt),
      lastEditedAt: Value(lastEditedAt),
      goalId: Value(goalId),
      status: Value(status),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      outcomeDetail: outcomeDetail == null && nullToAbsent
          ? const Value.absent()
          : Value(outcomeDetail),
      priority: Value(priority),
      checkInDate: checkInDate == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInDate),
    );
  }

  factory StrategyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StrategyRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastEditedAt: serializer.fromJson<DateTime>(json['lastEditedAt']),
      goalId: serializer.fromJson<String>(json['goalId']),
      status: $StrategiesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      outcome: $StrategiesTable.$converteroutcomen.fromJson(
        serializer.fromJson<String?>(json['outcome']),
      ),
      outcomeDetail: serializer.fromJson<String?>(json['outcomeDetail']),
      priority: serializer.fromJson<Priority>(json['priority']),
      checkInDate: serializer.fromJson<Day?>(json['checkInDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastEditedAt': serializer.toJson<DateTime>(lastEditedAt),
      'goalId': serializer.toJson<String>(goalId),
      'status': serializer.toJson<String>(
        $StrategiesTable.$converterstatus.toJson(status),
      ),
      'outcome': serializer.toJson<String?>(
        $StrategiesTable.$converteroutcomen.toJson(outcome),
      ),
      'outcomeDetail': serializer.toJson<String?>(outcomeDetail),
      'priority': serializer.toJson<Priority>(priority),
      'checkInDate': serializer.toJson<Day?>(checkInDate),
    };
  }

  StrategyRow copyWith({
    String? id,
    String? title,
    bool? archived,
    DateTime? createdAt,
    DateTime? lastEditedAt,
    String? goalId,
    StrategyStatus? status,
    Value<StrategyOutcome?> outcome = const Value.absent(),
    Value<String?> outcomeDetail = const Value.absent(),
    Priority? priority,
    Value<Day?> checkInDate = const Value.absent(),
  }) => StrategyRow(
    id: id ?? this.id,
    title: title ?? this.title,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    lastEditedAt: lastEditedAt ?? this.lastEditedAt,
    goalId: goalId ?? this.goalId,
    status: status ?? this.status,
    outcome: outcome.present ? outcome.value : this.outcome,
    outcomeDetail: outcomeDetail.present
        ? outcomeDetail.value
        : this.outcomeDetail,
    priority: priority ?? this.priority,
    checkInDate: checkInDate.present ? checkInDate.value : this.checkInDate,
  );
  StrategyRow copyWithCompanion(StrategiesCompanion data) {
    return StrategyRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastEditedAt: data.lastEditedAt.present
          ? data.lastEditedAt.value
          : this.lastEditedAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      status: data.status.present ? data.status.value : this.status,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      outcomeDetail: data.outcomeDetail.present
          ? data.outcomeDetail.value
          : this.outcomeDetail,
      priority: data.priority.present ? data.priority.value : this.priority,
      checkInDate: data.checkInDate.present
          ? data.checkInDate.value
          : this.checkInDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StrategyRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('goalId: $goalId, ')
          ..write('status: $status, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeDetail: $outcomeDetail, ')
          ..write('priority: $priority, ')
          ..write('checkInDate: $checkInDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    archived,
    createdAt,
    lastEditedAt,
    goalId,
    status,
    outcome,
    outcomeDetail,
    priority,
    checkInDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StrategyRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.lastEditedAt == this.lastEditedAt &&
          other.goalId == this.goalId &&
          other.status == this.status &&
          other.outcome == this.outcome &&
          other.outcomeDetail == this.outcomeDetail &&
          other.priority == this.priority &&
          other.checkInDate == this.checkInDate);
}

class StrategiesCompanion extends UpdateCompanion<StrategyRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastEditedAt;
  final Value<String> goalId;
  final Value<StrategyStatus> status;
  final Value<StrategyOutcome?> outcome;
  final Value<String?> outcomeDetail;
  final Value<Priority> priority;
  final Value<Day?> checkInDate;
  final Value<int> rowid;
  const StrategiesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastEditedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.status = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeDetail = const Value.absent(),
    this.priority = const Value.absent(),
    this.checkInDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StrategiesCompanion.insert({
    required String id,
    required String title,
    this.archived = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastEditedAt,
    required String goalId,
    this.status = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeDetail = const Value.absent(),
    this.priority = const Value.absent(),
    this.checkInDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       lastEditedAt = Value(lastEditedAt),
       goalId = Value(goalId);
  static Insertable<StrategyRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastEditedAt,
    Expression<String>? goalId,
    Expression<String>? status,
    Expression<String>? outcome,
    Expression<String>? outcomeDetail,
    Expression<int>? priority,
    Expression<String>? checkInDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (lastEditedAt != null) 'last_edited_at': lastEditedAt,
      if (goalId != null) 'goal_id': goalId,
      if (status != null) 'status': status,
      if (outcome != null) 'outcome': outcome,
      if (outcomeDetail != null) 'outcome_detail': outcomeDetail,
      if (priority != null) 'priority': priority,
      if (checkInDate != null) 'check_in_date': checkInDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StrategiesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastEditedAt,
    Value<String>? goalId,
    Value<StrategyStatus>? status,
    Value<StrategyOutcome?>? outcome,
    Value<String?>? outcomeDetail,
    Value<Priority>? priority,
    Value<Day?>? checkInDate,
    Value<int>? rowid,
  }) {
    return StrategiesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
      goalId: goalId ?? this.goalId,
      status: status ?? this.status,
      outcome: outcome ?? this.outcome,
      outcomeDetail: outcomeDetail ?? this.outcomeDetail,
      priority: priority ?? this.priority,
      checkInDate: checkInDate ?? this.checkInDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastEditedAt.present) {
      map['last_edited_at'] = Variable<DateTime>(lastEditedAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $StrategiesTable.$converterstatus.toSql(status.value),
      );
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $StrategiesTable.$converteroutcomen.toSql(outcome.value),
      );
    }
    if (outcomeDetail.present) {
      map['outcome_detail'] = Variable<String>(outcomeDetail.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(
        $StrategiesTable.$converterpriority.toSql(priority.value),
      );
    }
    if (checkInDate.present) {
      map['check_in_date'] = Variable<String>(
        $StrategiesTable.$convertercheckInDaten.toSql(checkInDate.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StrategiesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastEditedAt: $lastEditedAt, ')
          ..write('goalId: $goalId, ')
          ..write('status: $status, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeDetail: $outcomeDetail, ')
          ..write('priority: $priority, ')
          ..write('checkInDate: $checkInDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftCapturesTable extends DraftCaptures
    with TableInfo<$DraftCapturesTable, DraftCaptureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftCapturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Priority, int> priority =
      GeneratedColumn<int>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Priority>($DraftCapturesTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($DraftCapturesTable.$converterdueDaten);
  @override
  List<GeneratedColumn> get $columns => [id, title, priority, dueDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_capture';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftCaptureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftCaptureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftCaptureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      priority: $DraftCapturesTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}priority'],
        )!,
      ),
      dueDate: $DraftCapturesTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
    );
  }

  @override
  $DraftCapturesTable createAlias(String alias) {
    return $DraftCapturesTable(attachedDatabase, alias);
  }

  static TypeConverter<Priority, int> $converterpriority =
      const PriorityConverter();
  static TypeConverter<Day, String> $converterdueDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
}

class DraftCaptureRow extends DataClass implements Insertable<DraftCaptureRow> {
  final int id;
  final String title;
  final Priority priority;
  final Day? dueDate;
  const DraftCaptureRow({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    {
      map['priority'] = Variable<int>(
        $DraftCapturesTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $DraftCapturesTable.$converterdueDaten.toSql(dueDate),
      );
    }
    return map;
  }

  DraftCapturesCompanion toCompanion(bool nullToAbsent) {
    return DraftCapturesCompanion(
      id: Value(id),
      title: Value(title),
      priority: Value(priority),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
    );
  }

  factory DraftCaptureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftCaptureRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      priority: serializer.fromJson<Priority>(json['priority']),
      dueDate: serializer.fromJson<Day?>(json['dueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'priority': serializer.toJson<Priority>(priority),
      'dueDate': serializer.toJson<Day?>(dueDate),
    };
  }

  DraftCaptureRow copyWith({
    int? id,
    String? title,
    Priority? priority,
    Value<Day?> dueDate = const Value.absent(),
  }) => DraftCaptureRow(
    id: id ?? this.id,
    title: title ?? this.title,
    priority: priority ?? this.priority,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
  );
  DraftCaptureRow copyWithCompanion(DraftCapturesCompanion data) {
    return DraftCaptureRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftCaptureRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, priority, dueDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftCaptureRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.priority == this.priority &&
          other.dueDate == this.dueDate);
}

class DraftCapturesCompanion extends UpdateCompanion<DraftCaptureRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<Priority> priority;
  final Value<Day?> dueDate;
  const DraftCapturesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
  });
  DraftCapturesCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
  });
  static Insertable<DraftCaptureRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? priority,
    Expression<String>? dueDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (priority != null) 'priority': priority,
      if (dueDate != null) 'due_date': dueDate,
    });
  }

  DraftCapturesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<Priority>? priority,
    Value<Day?>? dueDate,
  }) {
    return DraftCapturesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(
        $DraftCapturesTable.$converterpriority.toSql(priority.value),
      );
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $DraftCapturesTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftCapturesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TodosTable todos = $TodosTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $StrategiesTable strategies = $StrategiesTable(this);
  late final $DraftCapturesTable draftCaptures = $DraftCapturesTable(this);
  late final Index strategiesGoalId = Index(
    'strategies_goal_id',
    'CREATE INDEX strategies_goal_id ON strategies (goal_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    todos,
    goals,
    strategies,
    draftCaptures,
    strategiesGoalId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('strategies', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$TodosTableCreateCompanionBuilder = TodosCompanion Function({
  required String id,
  required String title,
  Value<bool> archived,
  required DateTime createdAt,
  required DateTime lastEditedAt,
  Value<bool> done,
  Value<Day?> dueDate,
  Value<Priority> priority,
  Value<int> rowid,
});
typedef $$TodosTableUpdateCompanionBuilder = TodosCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<DateTime> lastEditedAt,
  Value<bool> done,
  Value<Day?> dueDate,
  Value<Priority> priority,
  Value<int> rowid,
});

class $$TodosTableFilterComposer extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Priority, Priority, int> get priority =>
      $composableBuilder(
        column: $table.priority,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$TodosTableOrderingComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TodosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Priority, int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);
}

class $$TodosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodosTable,
          TodoRow,
          $$TodosTableFilterComposer,
          $$TodosTableOrderingComposer,
          $$TodosTableAnnotationComposer,
          $$TodosTableCreateCompanionBuilder,
          $$TodosTableUpdateCompanionBuilder,
          (TodoRow, BaseReferences<_$AppDatabase, $TodosTable, TodoRow>),
          TodoRow,
          PrefetchHooks Function()
        > {
  $$TodosTableTableManager(_$AppDatabase db, $TodosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastEditedAt = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TodosCompanion(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                done: done,
                dueDate: dueDate,
                priority: priority,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastEditedAt,
                Value<bool> done = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TodosCompanion.insert(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                done: done,
                dueDate: dueDate,
                priority: priority,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodosTable, TodoRow>(table),
                  BaseReferences<_$AppDatabase, $TodosTable, TodoRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TodosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodosTable,
      TodoRow,
      $$TodosTableFilterComposer,
      $$TodosTableOrderingComposer,
      $$TodosTableAnnotationComposer,
      $$TodosTableCreateCompanionBuilder,
      $$TodosTableUpdateCompanionBuilder,
      (TodoRow, BaseReferences<_$AppDatabase, $TodosTable, TodoRow>),
      TodoRow,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  required String id,
  required String title,
  Value<bool> archived,
  required DateTime createdAt,
  required DateTime lastEditedAt,
  Value<bool> snooze,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<DateTime> lastEditedAt,
  Value<bool> snooze,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, GoalRow> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StrategiesTable, List<StrategyRow>>
  _strategiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.strategies,
    aliasName: 'goals__id__strategies__goal_id',
  );

  $$StrategiesTableProcessedTableManager get strategiesRefs {
    final manager = $$StrategiesTableTableManager(
      $_db,
      $_db.strategies,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_strategiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get snooze => $composableBuilder(
    column: $table.snooze,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> strategiesRefs(
    Expression<bool> Function($$StrategiesTableFilterComposer f) f,
  ) {
    final $$StrategiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strategies,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrategiesTableFilterComposer(
            $db: $db,
            $table: $db.strategies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get snooze => $composableBuilder(
    column: $table.snooze,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get snooze =>
      $composableBuilder(column: $table.snooze, builder: (column) => column);

  Expression<T> strategiesRefs<T extends Object>(
    Expression<T> Function($$StrategiesTableAnnotationComposer a) f,
  ) {
    final $$StrategiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strategies,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrategiesTableAnnotationComposer(
            $db: $db,
            $table: $db.strategies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          GoalRow,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (GoalRow, $$GoalsTableReferences),
          GoalRow,
          PrefetchHooks Function({bool strategiesRefs})
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastEditedAt = const Value.absent(),
                Value<bool> snooze = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                snooze: snooze,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastEditedAt,
                Value<bool> snooze = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                snooze: snooze,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, GoalRow>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({strategiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (strategiesRefs) db.strategies],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (strategiesRefs)
                    await $_getPrefetchedDataByColumns<
                      GoalRow,
                      $GoalsTable,
                      StrategyRow,
                      $StrategiesTable
                    >(
                      currentTable: table,
                      referencedTable: $$GoalsTableReferences
                          ._strategiesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GoalsTableReferences(db, table, p0).strategiesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      GoalRow,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (GoalRow, $$GoalsTableReferences),
      GoalRow,
      PrefetchHooks Function({bool strategiesRefs})
    >;
typedef $$StrategiesTableCreateCompanionBuilder = StrategiesCompanion Function({
  required String id,
  required String title,
  Value<bool> archived,
  required DateTime createdAt,
  required DateTime lastEditedAt,
  required String goalId,
  Value<StrategyStatus> status,
  Value<StrategyOutcome?> outcome,
  Value<String?> outcomeDetail,
  Value<Priority> priority,
  Value<Day?> checkInDate,
  Value<int> rowid,
});
typedef $$StrategiesTableUpdateCompanionBuilder = StrategiesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<DateTime> lastEditedAt,
  Value<String> goalId,
  Value<StrategyStatus> status,
  Value<StrategyOutcome?> outcome,
  Value<String?> outcomeDetail,
  Value<Priority> priority,
  Value<Day?> checkInDate,
  Value<int> rowid,
});

final class $$StrategiesTableReferences
    extends BaseReferences<_$AppDatabase, $StrategiesTable, StrategyRow> {
  $$StrategiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('strategies__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StrategiesTableFilterComposer
    extends Composer<_$AppDatabase, $StrategiesTable> {
  $$StrategiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StrategyStatus, StrategyStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<StrategyOutcome?, StrategyOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get outcomeDetail => $composableBuilder(
    column: $table.outcomeDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Priority, Priority, int> get priority =>
      $composableBuilder(
        column: $table.priority,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get checkInDate =>
      $composableBuilder(
        column: $table.checkInDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrategiesTableOrderingComposer
    extends Composer<_$AppDatabase, $StrategiesTable> {
  $$StrategiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcomeDetail => $composableBuilder(
    column: $table.outcomeDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkInDate => $composableBuilder(
    column: $table.checkInDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrategiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StrategiesTable> {
  $$StrategiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastEditedAt => $composableBuilder(
    column: $table.lastEditedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StrategyStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StrategyOutcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get outcomeDetail => $composableBuilder(
    column: $table.outcomeDetail,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Priority, int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get checkInDate =>
      $composableBuilder(
        column: $table.checkInDate,
        builder: (column) => column,
      );

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrategiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StrategiesTable,
          StrategyRow,
          $$StrategiesTableFilterComposer,
          $$StrategiesTableOrderingComposer,
          $$StrategiesTableAnnotationComposer,
          $$StrategiesTableCreateCompanionBuilder,
          $$StrategiesTableUpdateCompanionBuilder,
          (StrategyRow, $$StrategiesTableReferences),
          StrategyRow,
          PrefetchHooks Function({bool goalId})
        > {
  $$StrategiesTableTableManager(_$AppDatabase db, $StrategiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StrategiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StrategiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StrategiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastEditedAt = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<StrategyStatus> status = const Value.absent(),
                Value<StrategyOutcome?> outcome = const Value.absent(),
                Value<String?> outcomeDetail = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<Day?> checkInDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StrategiesCompanion(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                goalId: goalId,
                status: status,
                outcome: outcome,
                outcomeDetail: outcomeDetail,
                priority: priority,
                checkInDate: checkInDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastEditedAt,
                required String goalId,
                Value<StrategyStatus> status = const Value.absent(),
                Value<StrategyOutcome?> outcome = const Value.absent(),
                Value<String?> outcomeDetail = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<Day?> checkInDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StrategiesCompanion.insert(
                id: id,
                title: title,
                archived: archived,
                createdAt: createdAt,
                lastEditedAt: lastEditedAt,
                goalId: goalId,
                status: status,
                outcome: outcome,
                outcomeDetail: outcomeDetail,
                priority: priority,
                checkInDate: checkInDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StrategiesTable, StrategyRow>(table),
                  $$StrategiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$StrategiesTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$StrategiesTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StrategiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StrategiesTable,
      StrategyRow,
      $$StrategiesTableFilterComposer,
      $$StrategiesTableOrderingComposer,
      $$StrategiesTableAnnotationComposer,
      $$StrategiesTableCreateCompanionBuilder,
      $$StrategiesTableUpdateCompanionBuilder,
      (StrategyRow, $$StrategiesTableReferences),
      StrategyRow,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$DraftCapturesTableCreateCompanionBuilder =
    DraftCapturesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<Priority> priority,
      Value<Day?> dueDate,
    });
typedef $$DraftCapturesTableUpdateCompanionBuilder =
    DraftCapturesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<Priority> priority,
      Value<Day?> dueDate,
    });

class $$DraftCapturesTableFilterComposer
    extends Composer<_$AppDatabase, $DraftCapturesTable> {
  $$DraftCapturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Priority, Priority, int> get priority =>
      $composableBuilder(
        column: $table.priority,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$DraftCapturesTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftCapturesTable> {
  $$DraftCapturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftCapturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftCapturesTable> {
  $$DraftCapturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Priority, int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);
}

class $$DraftCapturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftCapturesTable,
          DraftCaptureRow,
          $$DraftCapturesTableFilterComposer,
          $$DraftCapturesTableOrderingComposer,
          $$DraftCapturesTableAnnotationComposer,
          $$DraftCapturesTableCreateCompanionBuilder,
          $$DraftCapturesTableUpdateCompanionBuilder,
          (
            DraftCaptureRow,
            BaseReferences<_$AppDatabase, $DraftCapturesTable, DraftCaptureRow>,
          ),
          DraftCaptureRow,
          PrefetchHooks Function()
        > {
  $$DraftCapturesTableTableManager(_$AppDatabase db, $DraftCapturesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftCapturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftCapturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftCapturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
              }) => DraftCapturesCompanion(
                id: id,
                title: title,
                priority: priority,
                dueDate: dueDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
              }) => DraftCapturesCompanion.insert(
                id: id,
                title: title,
                priority: priority,
                dueDate: dueDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftCapturesTable, DraftCaptureRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DraftCapturesTable,
                    DraftCaptureRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftCapturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftCapturesTable,
      DraftCaptureRow,
      $$DraftCapturesTableFilterComposer,
      $$DraftCapturesTableOrderingComposer,
      $$DraftCapturesTableAnnotationComposer,
      $$DraftCapturesTableCreateCompanionBuilder,
      $$DraftCapturesTableUpdateCompanionBuilder,
      (
        DraftCaptureRow,
        BaseReferences<_$AppDatabase, $DraftCapturesTable, DraftCaptureRow>,
      ),
      DraftCaptureRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TodosTableTableManager get todos =>
      $$TodosTableTableManager(_db, _db.todos);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$StrategiesTableTableManager get strategies =>
      $$StrategiesTableTableManager(_db, _db.strategies);
  $$DraftCapturesTableTableManager get draftCaptures =>
      $$DraftCapturesTableTableManager(_db, _db.draftCaptures);
}
