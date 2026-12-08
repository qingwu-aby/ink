// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
      'genre', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _synopsisMeta =
      const VerificationMeta('synopsis');
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
      'synopsis', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _wordGoalMeta =
      const VerificationMeta('wordGoal');
  @override
  late final GeneratedColumn<int> wordGoal = GeneratedColumn<int>(
      'word_goal', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dailyGoalMeta =
      const VerificationMeta('dailyGoal');
  @override
  late final GeneratedColumn<int> dailyGoal = GeneratedColumn<int>(
      'daily_goal', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        syncId,
        title,
        genre,
        synopsis,
        wordGoal,
        dailyGoal,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(Insertable<Project> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
          _genreMeta, genre.isAcceptableOrUnknown(data['genre']!, _genreMeta));
    }
    if (data.containsKey('synopsis')) {
      context.handle(_synopsisMeta,
          synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta));
    }
    if (data.containsKey('word_goal')) {
      context.handle(_wordGoalMeta,
          wordGoal.isAcceptableOrUnknown(data['word_goal']!, _wordGoalMeta));
    }
    if (data.containsKey('daily_goal')) {
      context.handle(_dailyGoalMeta,
          dailyGoal.isAcceptableOrUnknown(data['daily_goal']!, _dailyGoalMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      genre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}genre'])!,
      synopsis: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synopsis'])!,
      wordGoal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_goal'])!,
      dailyGoal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}daily_goal'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final int id;

  /// 跨设备稳定标识：同步时用它认「同一个项目」，本地自增 id 不参与同步
  final String? syncId;
  final String title;
  final String genre;
  final String synopsis;
  final int wordGoal;

  /// 每日码字目标（字），0 = 不设目标
  final int dailyGoal;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 回收站标记：非空 = 已删除但还能恢复（30 天后自动清理）
  final DateTime? deletedAt;
  const Project(
      {required this.id,
      this.syncId,
      required this.title,
      required this.genre,
      required this.synopsis,
      required this.wordGoal,
      required this.dailyGoal,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syncId != null) {
      map['sync_id'] = Variable<String>(syncId);
    }
    map['title'] = Variable<String>(title);
    map['genre'] = Variable<String>(genre);
    map['synopsis'] = Variable<String>(synopsis);
    map['word_goal'] = Variable<int>(wordGoal);
    map['daily_goal'] = Variable<int>(dailyGoal);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      syncId:
          syncId == null && nullToAbsent ? const Value.absent() : Value(syncId),
      title: Value(title),
      genre: Value(genre),
      synopsis: Value(synopsis),
      wordGoal: Value(wordGoal),
      dailyGoal: Value(dailyGoal),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Project.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String?>(json['syncId']),
      title: serializer.fromJson<String>(json['title']),
      genre: serializer.fromJson<String>(json['genre']),
      synopsis: serializer.fromJson<String>(json['synopsis']),
      wordGoal: serializer.fromJson<int>(json['wordGoal']),
      dailyGoal: serializer.fromJson<int>(json['dailyGoal']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String?>(syncId),
      'title': serializer.toJson<String>(title),
      'genre': serializer.toJson<String>(genre),
      'synopsis': serializer.toJson<String>(synopsis),
      'wordGoal': serializer.toJson<int>(wordGoal),
      'dailyGoal': serializer.toJson<int>(dailyGoal),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Project copyWith(
          {int? id,
          Value<String?> syncId = const Value.absent(),
          String? title,
          String? genre,
          String? synopsis,
          int? wordGoal,
          int? dailyGoal,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      Project(
        id: id ?? this.id,
        syncId: syncId.present ? syncId.value : this.syncId,
        title: title ?? this.title,
        genre: genre ?? this.genre,
        synopsis: synopsis ?? this.synopsis,
        wordGoal: wordGoal ?? this.wordGoal,
        dailyGoal: dailyGoal ?? this.dailyGoal,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      title: data.title.present ? data.title.value : this.title,
      genre: data.genre.present ? data.genre.value : this.genre,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      wordGoal: data.wordGoal.present ? data.wordGoal.value : this.wordGoal,
      dailyGoal: data.dailyGoal.present ? data.dailyGoal.value : this.dailyGoal,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('genre: $genre, ')
          ..write('synopsis: $synopsis, ')
          ..write('wordGoal: $wordGoal, ')
          ..write('dailyGoal: $dailyGoal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncId, title, genre, synopsis, wordGoal,
      dailyGoal, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.title == this.title &&
          other.genre == this.genre &&
          other.synopsis == this.synopsis &&
          other.wordGoal == this.wordGoal &&
          other.dailyGoal == this.dailyGoal &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<int> id;
  final Value<String?> syncId;
  final Value<String> title;
  final Value<String> genre;
  final Value<String> synopsis;
  final Value<int> wordGoal;
  final Value<int> dailyGoal;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.title = const Value.absent(),
    this.genre = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.wordGoal = const Value.absent(),
    this.dailyGoal = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    required String title,
    this.genre = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.wordGoal = const Value.absent(),
    this.dailyGoal = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Project> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? title,
    Expression<String>? genre,
    Expression<String>? synopsis,
    Expression<int>? wordGoal,
    Expression<int>? dailyGoal,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (title != null) 'title': title,
      if (genre != null) 'genre': genre,
      if (synopsis != null) 'synopsis': synopsis,
      if (wordGoal != null) 'word_goal': wordGoal,
      if (dailyGoal != null) 'daily_goal': dailyGoal,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  ProjectsCompanion copyWith(
      {Value<int>? id,
      Value<String?>? syncId,
      Value<String>? title,
      Value<String>? genre,
      Value<String>? synopsis,
      Value<int>? wordGoal,
      Value<int>? dailyGoal,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt}) {
    return ProjectsCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      synopsis: synopsis ?? this.synopsis,
      wordGoal: wordGoal ?? this.wordGoal,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (wordGoal.present) {
      map['word_goal'] = Variable<int>(wordGoal.value);
    }
    if (dailyGoal.present) {
      map['daily_goal'] = Variable<int>(dailyGoal.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('genre: $genre, ')
          ..write('synopsis: $synopsis, ')
          ..write('wordGoal: $wordGoal, ')
          ..write('dailyGoal: $dailyGoal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
      'index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('draft'));
  static const VerificationMeta _wordCountMeta =
      const VerificationMeta('wordCount');
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
      'word_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _volumeIdMeta =
      const VerificationMeta('volumeId');
  @override
  late final GeneratedColumn<int> volumeId = GeneratedColumn<int>(
      'volume_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        index,
        title,
        body,
        status,
        wordCount,
        note,
        volumeId,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(Insertable<Chapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
          _indexMeta, index.isAcceptableOrUnknown(data['index']!, _indexMeta));
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('word_count')) {
      context.handle(_wordCountMeta,
          wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('volume_id')) {
      context.handle(_volumeIdMeta,
          volumeId.isAcceptableOrUnknown(data['volume_id']!, _volumeIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      index: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}index'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      wordCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_count'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      volumeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}volume_id']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final int id;
  final int projectId;
  final int index;
  final String title;
  final String body;
  final String status;
  final int wordCount;
  final String note;

  /// 归在哪一卷（总纲里的卷）。空 = 还没分卷。
  ///
  /// 不加外键：卷只是「更粗的分组」，删卷时把这一列清空就行，
  /// 让章节因为删卷而连带消失（或反过来挡住删卷）都不合适。
  final int? volumeId;
  final DateTime updatedAt;
  const Chapter(
      {required this.id,
      required this.projectId,
      required this.index,
      required this.title,
      required this.body,
      required this.status,
      required this.wordCount,
      required this.note,
      this.volumeId,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['index'] = Variable<int>(index);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['status'] = Variable<String>(status);
    map['word_count'] = Variable<int>(wordCount);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || volumeId != null) {
      map['volume_id'] = Variable<int>(volumeId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      projectId: Value(projectId),
      index: Value(index),
      title: Value(title),
      body: Value(body),
      status: Value(status),
      wordCount: Value(wordCount),
      note: Value(note),
      volumeId: volumeId == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeId),
      updatedAt: Value(updatedAt),
    );
  }

  factory Chapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      index: serializer.fromJson<int>(json['index']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      status: serializer.fromJson<String>(json['status']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      note: serializer.fromJson<String>(json['note']),
      volumeId: serializer.fromJson<int?>(json['volumeId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'index': serializer.toJson<int>(index),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'status': serializer.toJson<String>(status),
      'wordCount': serializer.toJson<int>(wordCount),
      'note': serializer.toJson<String>(note),
      'volumeId': serializer.toJson<int?>(volumeId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Chapter copyWith(
          {int? id,
          int? projectId,
          int? index,
          String? title,
          String? body,
          String? status,
          int? wordCount,
          String? note,
          Value<int?> volumeId = const Value.absent(),
          DateTime? updatedAt}) =>
      Chapter(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        index: index ?? this.index,
        title: title ?? this.title,
        body: body ?? this.body,
        status: status ?? this.status,
        wordCount: wordCount ?? this.wordCount,
        note: note ?? this.note,
        volumeId: volumeId.present ? volumeId.value : this.volumeId,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      index: data.index.present ? data.index.value : this.index,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      status: data.status.present ? data.status.value : this.status,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      note: data.note.present ? data.note.value : this.note,
      volumeId: data.volumeId.present ? data.volumeId.value : this.volumeId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('wordCount: $wordCount, ')
          ..write('note: $note, ')
          ..write('volumeId: $volumeId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, index, title, body, status,
      wordCount, note, volumeId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.index == this.index &&
          other.title == this.title &&
          other.body == this.body &&
          other.status == this.status &&
          other.wordCount == this.wordCount &&
          other.note == this.note &&
          other.volumeId == this.volumeId &&
          other.updatedAt == this.updatedAt);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> index;
  final Value<String> title;
  final Value<String> body;
  final Value<String> status;
  final Value<int> wordCount;
  final Value<String> note;
  final Value<int?> volumeId;
  final Value<DateTime> updatedAt;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.index = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.status = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.note = const Value.absent(),
    this.volumeId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int index,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.status = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.note = const Value.absent(),
    this.volumeId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        index = Value(index);
  static Insertable<Chapter> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? index,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? status,
    Expression<int>? wordCount,
    Expression<String>? note,
    Expression<int>? volumeId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (index != null) 'index': index,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (status != null) 'status': status,
      if (wordCount != null) 'word_count': wordCount,
      if (note != null) 'note': note,
      if (volumeId != null) 'volume_id': volumeId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChaptersCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? index,
      Value<String>? title,
      Value<String>? body,
      Value<String>? status,
      Value<int>? wordCount,
      Value<String>? note,
      Value<int?>? volumeId,
      Value<DateTime>? updatedAt}) {
    return ChaptersCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      index: index ?? this.index,
      title: title ?? this.title,
      body: body ?? this.body,
      status: status ?? this.status,
      wordCount: wordCount ?? this.wordCount,
      note: note ?? this.note,
      volumeId: volumeId ?? this.volumeId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (volumeId.present) {
      map['volume_id'] = Variable<int>(volumeId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('wordCount: $wordCount, ')
          ..write('note: $note, ')
          ..write('volumeId: $volumeId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $EntitiesTable extends Entities with TableInfo<$EntitiesTable, Entity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('character'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 60),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _aliasesMeta =
      const VerificationMeta('aliases');
  @override
  late final GeneratedColumn<String> aliases = GeneratedColumn<String>(
      'aliases', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _importanceMeta =
      const VerificationMeta('importance');
  @override
  late final GeneratedColumn<int> importance = GeneratedColumn<int>(
      'importance', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('alive'));
  static const VerificationMeta _deathChapterMeta =
      const VerificationMeta('deathChapter');
  @override
  late final GeneratedColumn<int> deathChapter = GeneratedColumn<int>(
      'death_chapter', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        kind,
        name,
        aliases,
        summary,
        importance,
        status,
        deathChapter,
        tags,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entities';
  @override
  VerificationContext validateIntegrity(Insertable<Entity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('aliases')) {
      context.handle(_aliasesMeta,
          aliases.isAcceptableOrUnknown(data['aliases']!, _aliasesMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('importance')) {
      context.handle(
          _importanceMeta,
          importance.isAcceptableOrUnknown(
              data['importance']!, _importanceMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('death_chapter')) {
      context.handle(
          _deathChapterMeta,
          deathChapter.isAcceptableOrUnknown(
              data['death_chapter']!, _deathChapterMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      aliases: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aliases'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      importance: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}importance'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deathChapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}death_chapter']),
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $EntitiesTable createAlias(String alias) {
    return $EntitiesTable(attachedDatabase, alias);
  }
}

class Entity extends DataClass implements Insertable<Entity> {
  final int id;
  final int projectId;
  final String kind;
  final String name;

  /// JSON 数组字符串，如 ["小沈","砚之"]
  final String aliases;
  final String summary;
  final int importance;
  final String status;

  /// 该角色在哪一章退场（用于死亡后出场校验）
  final int? deathChapter;
  final String tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Entity(
      {required this.id,
      required this.projectId,
      required this.kind,
      required this.name,
      required this.aliases,
      required this.summary,
      required this.importance,
      required this.status,
      this.deathChapter,
      required this.tags,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['aliases'] = Variable<String>(aliases);
    map['summary'] = Variable<String>(summary);
    map['importance'] = Variable<int>(importance);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || deathChapter != null) {
      map['death_chapter'] = Variable<int>(deathChapter);
    }
    map['tags'] = Variable<String>(tags);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EntitiesCompanion toCompanion(bool nullToAbsent) {
    return EntitiesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      kind: Value(kind),
      name: Value(name),
      aliases: Value(aliases),
      summary: Value(summary),
      importance: Value(importance),
      status: Value(status),
      deathChapter: deathChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(deathChapter),
      tags: Value(tags),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Entity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entity(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      aliases: serializer.fromJson<String>(json['aliases']),
      summary: serializer.fromJson<String>(json['summary']),
      importance: serializer.fromJson<int>(json['importance']),
      status: serializer.fromJson<String>(json['status']),
      deathChapter: serializer.fromJson<int?>(json['deathChapter']),
      tags: serializer.fromJson<String>(json['tags']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'aliases': serializer.toJson<String>(aliases),
      'summary': serializer.toJson<String>(summary),
      'importance': serializer.toJson<int>(importance),
      'status': serializer.toJson<String>(status),
      'deathChapter': serializer.toJson<int?>(deathChapter),
      'tags': serializer.toJson<String>(tags),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Entity copyWith(
          {int? id,
          int? projectId,
          String? kind,
          String? name,
          String? aliases,
          String? summary,
          int? importance,
          String? status,
          Value<int?> deathChapter = const Value.absent(),
          String? tags,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Entity(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        kind: kind ?? this.kind,
        name: name ?? this.name,
        aliases: aliases ?? this.aliases,
        summary: summary ?? this.summary,
        importance: importance ?? this.importance,
        status: status ?? this.status,
        deathChapter:
            deathChapter.present ? deathChapter.value : this.deathChapter,
        tags: tags ?? this.tags,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Entity copyWithCompanion(EntitiesCompanion data) {
    return Entity(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      summary: data.summary.present ? data.summary.value : this.summary,
      importance:
          data.importance.present ? data.importance.value : this.importance,
      status: data.status.present ? data.status.value : this.status,
      deathChapter: data.deathChapter.present
          ? data.deathChapter.value
          : this.deathChapter,
      tags: data.tags.present ? data.tags.value : this.tags,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entity(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('summary: $summary, ')
          ..write('importance: $importance, ')
          ..write('status: $status, ')
          ..write('deathChapter: $deathChapter, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, kind, name, aliases, summary,
      importance, status, deathChapter, tags, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entity &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.aliases == this.aliases &&
          other.summary == this.summary &&
          other.importance == this.importance &&
          other.status == this.status &&
          other.deathChapter == this.deathChapter &&
          other.tags == this.tags &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EntitiesCompanion extends UpdateCompanion<Entity> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> aliases;
  final Value<String> summary;
  final Value<int> importance;
  final Value<String> status;
  final Value<int?> deathChapter;
  final Value<String> tags;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const EntitiesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.aliases = const Value.absent(),
    this.summary = const Value.absent(),
    this.importance = const Value.absent(),
    this.status = const Value.absent(),
    this.deathChapter = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EntitiesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    this.kind = const Value.absent(),
    required String name,
    this.aliases = const Value.absent(),
    this.summary = const Value.absent(),
    this.importance = const Value.absent(),
    this.status = const Value.absent(),
    this.deathChapter = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        name = Value(name);
  static Insertable<Entity> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? aliases,
    Expression<String>? summary,
    Expression<int>? importance,
    Expression<String>? status,
    Expression<int>? deathChapter,
    Expression<String>? tags,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (aliases != null) 'aliases': aliases,
      if (summary != null) 'summary': summary,
      if (importance != null) 'importance': importance,
      if (status != null) 'status': status,
      if (deathChapter != null) 'death_chapter': deathChapter,
      if (tags != null) 'tags': tags,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EntitiesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<String>? kind,
      Value<String>? name,
      Value<String>? aliases,
      Value<String>? summary,
      Value<int>? importance,
      Value<String>? status,
      Value<int?>? deathChapter,
      Value<String>? tags,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return EntitiesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      aliases: aliases ?? this.aliases,
      summary: summary ?? this.summary,
      importance: importance ?? this.importance,
      status: status ?? this.status,
      deathChapter: deathChapter ?? this.deathChapter,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(aliases.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (importance.present) {
      map['importance'] = Variable<int>(importance.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deathChapter.present) {
      map['death_chapter'] = Variable<int>(deathChapter.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntitiesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('summary: $summary, ')
          ..write('importance: $importance, ')
          ..write('status: $status, ')
          ..write('deathChapter: $deathChapter, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RelationsTable extends Relations
    with TableInfo<$RelationsTable, Relation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<int> fromId = GeneratedColumn<int>(
      'from_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  @override
  late final GeneratedColumn<int> toId = GeneratedColumn<int>(
      'to_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('other'));
  static const VerificationMeta _strengthMeta =
      const VerificationMeta('strength');
  @override
  late final GeneratedColumn<int> strength = GeneratedColumn<int>(
      'strength', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _validFromMeta =
      const VerificationMeta('validFrom');
  @override
  late final GeneratedColumn<int> validFrom = GeneratedColumn<int>(
      'valid_from', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _validToMeta =
      const VerificationMeta('validTo');
  @override
  late final GeneratedColumn<int> validTo = GeneratedColumn<int>(
      'valid_to', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        fromId,
        toId,
        kind,
        strength,
        note,
        validFrom,
        validTo,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relations';
  @override
  VerificationContext validateIntegrity(Insertable<Relation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('from_id')) {
      context.handle(_fromIdMeta,
          fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta));
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('to_id')) {
      context.handle(
          _toIdMeta, toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta));
    } else if (isInserting) {
      context.missing(_toIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('strength')) {
      context.handle(_strengthMeta,
          strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('valid_from')) {
      context.handle(_validFromMeta,
          validFrom.isAcceptableOrUnknown(data['valid_from']!, _validFromMeta));
    }
    if (data.containsKey('valid_to')) {
      context.handle(_validToMeta,
          validTo.isAcceptableOrUnknown(data['valid_to']!, _validToMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Relation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Relation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      fromId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}from_id'])!,
      toId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}to_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      strength: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}strength'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      validFrom: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}valid_from'])!,
      validTo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}valid_to']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RelationsTable createAlias(String alias) {
    return $RelationsTable(attachedDatabase, alias);
  }
}

class Relation extends DataClass implements Insertable<Relation> {
  final int id;
  final int projectId;
  final int fromId;
  final int toId;
  final String kind;
  final int strength;
  final String note;

  /// 关系生效的章节区间（含首尾）；validTo 为空表示"至今"
  final int validFrom;
  final int? validTo;
  final DateTime updatedAt;
  const Relation(
      {required this.id,
      required this.projectId,
      required this.fromId,
      required this.toId,
      required this.kind,
      required this.strength,
      required this.note,
      required this.validFrom,
      this.validTo,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['from_id'] = Variable<int>(fromId);
    map['to_id'] = Variable<int>(toId);
    map['kind'] = Variable<String>(kind);
    map['strength'] = Variable<int>(strength);
    map['note'] = Variable<String>(note);
    map['valid_from'] = Variable<int>(validFrom);
    if (!nullToAbsent || validTo != null) {
      map['valid_to'] = Variable<int>(validTo);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RelationsCompanion toCompanion(bool nullToAbsent) {
    return RelationsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      fromId: Value(fromId),
      toId: Value(toId),
      kind: Value(kind),
      strength: Value(strength),
      note: Value(note),
      validFrom: Value(validFrom),
      validTo: validTo == null && nullToAbsent
          ? const Value.absent()
          : Value(validTo),
      updatedAt: Value(updatedAt),
    );
  }

  factory Relation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Relation(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      fromId: serializer.fromJson<int>(json['fromId']),
      toId: serializer.fromJson<int>(json['toId']),
      kind: serializer.fromJson<String>(json['kind']),
      strength: serializer.fromJson<int>(json['strength']),
      note: serializer.fromJson<String>(json['note']),
      validFrom: serializer.fromJson<int>(json['validFrom']),
      validTo: serializer.fromJson<int?>(json['validTo']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'fromId': serializer.toJson<int>(fromId),
      'toId': serializer.toJson<int>(toId),
      'kind': serializer.toJson<String>(kind),
      'strength': serializer.toJson<int>(strength),
      'note': serializer.toJson<String>(note),
      'validFrom': serializer.toJson<int>(validFrom),
      'validTo': serializer.toJson<int?>(validTo),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Relation copyWith(
          {int? id,
          int? projectId,
          int? fromId,
          int? toId,
          String? kind,
          int? strength,
          String? note,
          int? validFrom,
          Value<int?> validTo = const Value.absent(),
          DateTime? updatedAt}) =>
      Relation(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        fromId: fromId ?? this.fromId,
        toId: toId ?? this.toId,
        kind: kind ?? this.kind,
        strength: strength ?? this.strength,
        note: note ?? this.note,
        validFrom: validFrom ?? this.validFrom,
        validTo: validTo.present ? validTo.value : this.validTo,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Relation copyWithCompanion(RelationsCompanion data) {
    return Relation(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toId: data.toId.present ? data.toId.value : this.toId,
      kind: data.kind.present ? data.kind.value : this.kind,
      strength: data.strength.present ? data.strength.value : this.strength,
      note: data.note.present ? data.note.value : this.note,
      validFrom: data.validFrom.present ? data.validFrom.value : this.validFrom,
      validTo: data.validTo.present ? data.validTo.value : this.validTo,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Relation(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('kind: $kind, ')
          ..write('strength: $strength, ')
          ..write('note: $note, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, fromId, toId, kind, strength,
      note, validFrom, validTo, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Relation &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.fromId == this.fromId &&
          other.toId == this.toId &&
          other.kind == this.kind &&
          other.strength == this.strength &&
          other.note == this.note &&
          other.validFrom == this.validFrom &&
          other.validTo == this.validTo &&
          other.updatedAt == this.updatedAt);
}

class RelationsCompanion extends UpdateCompanion<Relation> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> fromId;
  final Value<int> toId;
  final Value<String> kind;
  final Value<int> strength;
  final Value<String> note;
  final Value<int> validFrom;
  final Value<int?> validTo;
  final Value<DateTime> updatedAt;
  const RelationsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.fromId = const Value.absent(),
    this.toId = const Value.absent(),
    this.kind = const Value.absent(),
    this.strength = const Value.absent(),
    this.note = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RelationsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int fromId,
    required int toId,
    this.kind = const Value.absent(),
    this.strength = const Value.absent(),
    this.note = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        fromId = Value(fromId),
        toId = Value(toId);
  static Insertable<Relation> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? fromId,
    Expression<int>? toId,
    Expression<String>? kind,
    Expression<int>? strength,
    Expression<String>? note,
    Expression<int>? validFrom,
    Expression<int>? validTo,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (fromId != null) 'from_id': fromId,
      if (toId != null) 'to_id': toId,
      if (kind != null) 'kind': kind,
      if (strength != null) 'strength': strength,
      if (note != null) 'note': note,
      if (validFrom != null) 'valid_from': validFrom,
      if (validTo != null) 'valid_to': validTo,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RelationsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? fromId,
      Value<int>? toId,
      Value<String>? kind,
      Value<int>? strength,
      Value<String>? note,
      Value<int>? validFrom,
      Value<int?>? validTo,
      Value<DateTime>? updatedAt}) {
    return RelationsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      kind: kind ?? this.kind,
      strength: strength ?? this.strength,
      note: note ?? this.note,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (fromId.present) {
      map['from_id'] = Variable<int>(fromId.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<int>(toId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (strength.present) {
      map['strength'] = Variable<int>(strength.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (validFrom.present) {
      map['valid_from'] = Variable<int>(validFrom.value);
    }
    if (validTo.present) {
      map['valid_to'] = Variable<int>(validTo.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('kind: $kind, ')
          ..write('strength: $strength, ')
          ..write('note: $note, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MentionsTable extends Mentions with TableInfo<$MentionsTable, Mention> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MentionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
      'start', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<int> end = GeneratedColumn<int>(
      'end', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _surfaceMeta =
      const VerificationMeta('surface');
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
      'surface', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, chapterId, entityId, start, end, surface];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mentions';
  @override
  VerificationContext validateIntegrity(Insertable<Mention> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
          _startMeta, start.isAcceptableOrUnknown(data['start']!, _startMeta));
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
          _endMeta, end.isAcceptableOrUnknown(data['end']!, _endMeta));
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('surface')) {
      context.handle(_surfaceMeta,
          surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mention map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mention(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entity_id'])!,
      start: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start'])!,
      end: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end'])!,
      surface: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}surface'])!,
    );
  }

  @override
  $MentionsTable createAlias(String alias) {
    return $MentionsTable(attachedDatabase, alias);
  }
}

class Mention extends DataClass implements Insertable<Mention> {
  final int id;
  final int chapterId;
  final int entityId;
  final int start;
  final int end;
  final String surface;
  const Mention(
      {required this.id,
      required this.chapterId,
      required this.entityId,
      required this.start,
      required this.end,
      required this.surface});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chapter_id'] = Variable<int>(chapterId);
    map['entity_id'] = Variable<int>(entityId);
    map['start'] = Variable<int>(start);
    map['end'] = Variable<int>(end);
    map['surface'] = Variable<String>(surface);
    return map;
  }

  MentionsCompanion toCompanion(bool nullToAbsent) {
    return MentionsCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      entityId: Value(entityId),
      start: Value(start),
      end: Value(end),
      surface: Value(surface),
    );
  }

  factory Mention.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mention(
      id: serializer.fromJson<int>(json['id']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      entityId: serializer.fromJson<int>(json['entityId']),
      start: serializer.fromJson<int>(json['start']),
      end: serializer.fromJson<int>(json['end']),
      surface: serializer.fromJson<String>(json['surface']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chapterId': serializer.toJson<int>(chapterId),
      'entityId': serializer.toJson<int>(entityId),
      'start': serializer.toJson<int>(start),
      'end': serializer.toJson<int>(end),
      'surface': serializer.toJson<String>(surface),
    };
  }

  Mention copyWith(
          {int? id,
          int? chapterId,
          int? entityId,
          int? start,
          int? end,
          String? surface}) =>
      Mention(
        id: id ?? this.id,
        chapterId: chapterId ?? this.chapterId,
        entityId: entityId ?? this.entityId,
        start: start ?? this.start,
        end: end ?? this.end,
        surface: surface ?? this.surface,
      );
  Mention copyWithCompanion(MentionsCompanion data) {
    return Mention(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      surface: data.surface.present ? data.surface.value : this.surface,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mention(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('entityId: $entityId, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('surface: $surface')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chapterId, entityId, start, end, surface);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mention &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.entityId == this.entityId &&
          other.start == this.start &&
          other.end == this.end &&
          other.surface == this.surface);
}

class MentionsCompanion extends UpdateCompanion<Mention> {
  final Value<int> id;
  final Value<int> chapterId;
  final Value<int> entityId;
  final Value<int> start;
  final Value<int> end;
  final Value<String> surface;
  const MentionsCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.entityId = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.surface = const Value.absent(),
  });
  MentionsCompanion.insert({
    this.id = const Value.absent(),
    required int chapterId,
    required int entityId,
    required int start,
    required int end,
    this.surface = const Value.absent(),
  })  : chapterId = Value(chapterId),
        entityId = Value(entityId),
        start = Value(start),
        end = Value(end);
  static Insertable<Mention> custom({
    Expression<int>? id,
    Expression<int>? chapterId,
    Expression<int>? entityId,
    Expression<int>? start,
    Expression<int>? end,
    Expression<String>? surface,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (entityId != null) 'entity_id': entityId,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (surface != null) 'surface': surface,
    });
  }

  MentionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? chapterId,
      Value<int>? entityId,
      Value<int>? start,
      Value<int>? end,
      Value<String>? surface}) {
    return MentionsCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      entityId: entityId ?? this.entityId,
      start: start ?? this.start,
      end: end ?? this.end,
      surface: surface ?? this.surface,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<int>(end.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MentionsCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('entityId: $entityId, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('surface: $surface')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, StoryEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
      'detail', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _participantsMeta =
      const VerificationMeta('participants');
  @override
  late final GeneratedColumn<String> participants = GeneratedColumn<String>(
      'participants', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _whenTextMeta =
      const VerificationMeta('whenText');
  @override
  late final GeneratedColumn<String> whenText = GeneratedColumn<String>(
      'when_text', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('plot'));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        chapterId,
        title,
        detail,
        participants,
        whenText,
        kind,
        order,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(Insertable<StoryEvent> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta,
          detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    }
    if (data.containsKey('participants')) {
      context.handle(
          _participantsMeta,
          participants.isAcceptableOrUnknown(
              data['participants']!, _participantsMeta));
    }
    if (data.containsKey('when_text')) {
      context.handle(_whenTextMeta,
          whenText.isAcceptableOrUnknown(data['when_text']!, _whenTextMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoryEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryEvent(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      detail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail'])!,
      participants: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}participants'])!,
      whenText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}when_text'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class StoryEvent extends DataClass implements Insertable<StoryEvent> {
  final int id;
  final int projectId;
  final int? chapterId;
  final String title;
  final String detail;

  /// 参与实体名（JSON 数组，和实体表用名字对齐，同步时不必换 id）
  final String participants;

  /// 故事内时间文本，如「建元七年冬」；排序仍用 order
  final String whenText;

  /// plot = 正传事件，backstory = 前史，world = 时代背景
  final String kind;
  final int order;
  final DateTime? updatedAt;
  const StoryEvent(
      {required this.id,
      required this.projectId,
      this.chapterId,
      required this.title,
      required this.detail,
      required this.participants,
      required this.whenText,
      required this.kind,
      required this.order,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<int>(chapterId);
    }
    map['title'] = Variable<String>(title);
    map['detail'] = Variable<String>(detail);
    map['participants'] = Variable<String>(participants);
    map['when_text'] = Variable<String>(whenText);
    map['kind'] = Variable<String>(kind);
    map['order'] = Variable<int>(order);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      title: Value(title),
      detail: Value(detail),
      participants: Value(participants),
      whenText: Value(whenText),
      kind: Value(kind),
      order: Value(order),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory StoryEvent.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryEvent(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int?>(json['chapterId']),
      title: serializer.fromJson<String>(json['title']),
      detail: serializer.fromJson<String>(json['detail']),
      participants: serializer.fromJson<String>(json['participants']),
      whenText: serializer.fromJson<String>(json['whenText']),
      kind: serializer.fromJson<String>(json['kind']),
      order: serializer.fromJson<int>(json['order']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int?>(chapterId),
      'title': serializer.toJson<String>(title),
      'detail': serializer.toJson<String>(detail),
      'participants': serializer.toJson<String>(participants),
      'whenText': serializer.toJson<String>(whenText),
      'kind': serializer.toJson<String>(kind),
      'order': serializer.toJson<int>(order),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  StoryEvent copyWith(
          {int? id,
          int? projectId,
          Value<int?> chapterId = const Value.absent(),
          String? title,
          String? detail,
          String? participants,
          String? whenText,
          String? kind,
          int? order,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      StoryEvent(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId.present ? chapterId.value : this.chapterId,
        title: title ?? this.title,
        detail: detail ?? this.detail,
        participants: participants ?? this.participants,
        whenText: whenText ?? this.whenText,
        kind: kind ?? this.kind,
        order: order ?? this.order,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  StoryEvent copyWithCompanion(EventsCompanion data) {
    return StoryEvent(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      title: data.title.present ? data.title.value : this.title,
      detail: data.detail.present ? data.detail.value : this.detail,
      participants: data.participants.present
          ? data.participants.value
          : this.participants,
      whenText: data.whenText.present ? data.whenText.value : this.whenText,
      kind: data.kind.present ? data.kind.value : this.kind,
      order: data.order.present ? data.order.value : this.order,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryEvent(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('participants: $participants, ')
          ..write('whenText: $whenText, ')
          ..write('kind: $kind, ')
          ..write('order: $order, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, chapterId, title, detail,
      participants, whenText, kind, order, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryEvent &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.title == this.title &&
          other.detail == this.detail &&
          other.participants == this.participants &&
          other.whenText == this.whenText &&
          other.kind == this.kind &&
          other.order == this.order &&
          other.updatedAt == this.updatedAt);
}

class EventsCompanion extends UpdateCompanion<StoryEvent> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int?> chapterId;
  final Value<String> title;
  final Value<String> detail;
  final Value<String> participants;
  final Value<String> whenText;
  final Value<String> kind;
  final Value<int> order;
  final Value<DateTime?> updatedAt;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.title = const Value.absent(),
    this.detail = const Value.absent(),
    this.participants = const Value.absent(),
    this.whenText = const Value.absent(),
    this.kind = const Value.absent(),
    this.order = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EventsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    this.chapterId = const Value.absent(),
    required String title,
    this.detail = const Value.absent(),
    this.participants = const Value.absent(),
    this.whenText = const Value.absent(),
    this.kind = const Value.absent(),
    this.order = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        title = Value(title);
  static Insertable<StoryEvent> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? title,
    Expression<String>? detail,
    Expression<String>? participants,
    Expression<String>? whenText,
    Expression<String>? kind,
    Expression<int>? order,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (title != null) 'title': title,
      if (detail != null) 'detail': detail,
      if (participants != null) 'participants': participants,
      if (whenText != null) 'when_text': whenText,
      if (kind != null) 'kind': kind,
      if (order != null) 'order': order,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EventsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int?>? chapterId,
      Value<String>? title,
      Value<String>? detail,
      Value<String>? participants,
      Value<String>? whenText,
      Value<String>? kind,
      Value<int>? order,
      Value<DateTime?>? updatedAt}) {
    return EventsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      participants: participants ?? this.participants,
      whenText: whenText ?? this.whenText,
      kind: kind ?? this.kind,
      order: order ?? this.order,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (participants.present) {
      map['participants'] = Variable<String>(participants.value);
    }
    if (whenText.present) {
      map['when_text'] = Variable<String>(whenText.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('participants: $participants, ')
          ..write('whenText: $whenText, ')
          ..write('kind: $kind, ')
          ..write('order: $order, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ForeshadowsTable extends Foreshadows
    with TableInfo<$ForeshadowsTable, Foreshadow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ForeshadowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _hookMeta = const VerificationMeta('hook');
  @override
  late final GeneratedColumn<String> hook = GeneratedColumn<String>(
      'hook', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _plantedChapterMeta =
      const VerificationMeta('plantedChapter');
  @override
  late final GeneratedColumn<int> plantedChapter = GeneratedColumn<int>(
      'planted_chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _resolvedChapterMeta =
      const VerificationMeta('resolvedChapter');
  @override
  late final GeneratedColumn<int> resolvedChapter = GeneratedColumn<int>(
      'resolved_chapter', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        hook,
        plantedChapter,
        resolvedChapter,
        status,
        note,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foreshadows';
  @override
  VerificationContext validateIntegrity(Insertable<Foreshadow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('hook')) {
      context.handle(
          _hookMeta, hook.isAcceptableOrUnknown(data['hook']!, _hookMeta));
    } else if (isInserting) {
      context.missing(_hookMeta);
    }
    if (data.containsKey('planted_chapter')) {
      context.handle(
          _plantedChapterMeta,
          plantedChapter.isAcceptableOrUnknown(
              data['planted_chapter']!, _plantedChapterMeta));
    }
    if (data.containsKey('resolved_chapter')) {
      context.handle(
          _resolvedChapterMeta,
          resolvedChapter.isAcceptableOrUnknown(
              data['resolved_chapter']!, _resolvedChapterMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Foreshadow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Foreshadow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      hook: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hook'])!,
      plantedChapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}planted_chapter'])!,
      resolvedChapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}resolved_chapter']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $ForeshadowsTable createAlias(String alias) {
    return $ForeshadowsTable(attachedDatabase, alias);
  }
}

class Foreshadow extends DataClass implements Insertable<Foreshadow> {
  final int id;
  final int projectId;
  final String hook;
  final int plantedChapter;
  final int? resolvedChapter;

  /// open = 还悬着，resolved = 已回收，abandoned = 放弃这条线（不再提醒）
  final String status;
  final String note;
  final DateTime? updatedAt;
  const Foreshadow(
      {required this.id,
      required this.projectId,
      required this.hook,
      required this.plantedChapter,
      this.resolvedChapter,
      required this.status,
      required this.note,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['hook'] = Variable<String>(hook);
    map['planted_chapter'] = Variable<int>(plantedChapter);
    if (!nullToAbsent || resolvedChapter != null) {
      map['resolved_chapter'] = Variable<int>(resolvedChapter);
    }
    map['status'] = Variable<String>(status);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ForeshadowsCompanion toCompanion(bool nullToAbsent) {
    return ForeshadowsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      hook: Value(hook),
      plantedChapter: Value(plantedChapter),
      resolvedChapter: resolvedChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedChapter),
      status: Value(status),
      note: Value(note),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Foreshadow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Foreshadow(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      hook: serializer.fromJson<String>(json['hook']),
      plantedChapter: serializer.fromJson<int>(json['plantedChapter']),
      resolvedChapter: serializer.fromJson<int?>(json['resolvedChapter']),
      status: serializer.fromJson<String>(json['status']),
      note: serializer.fromJson<String>(json['note']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'hook': serializer.toJson<String>(hook),
      'plantedChapter': serializer.toJson<int>(plantedChapter),
      'resolvedChapter': serializer.toJson<int?>(resolvedChapter),
      'status': serializer.toJson<String>(status),
      'note': serializer.toJson<String>(note),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Foreshadow copyWith(
          {int? id,
          int? projectId,
          String? hook,
          int? plantedChapter,
          Value<int?> resolvedChapter = const Value.absent(),
          String? status,
          String? note,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      Foreshadow(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        hook: hook ?? this.hook,
        plantedChapter: plantedChapter ?? this.plantedChapter,
        resolvedChapter: resolvedChapter.present
            ? resolvedChapter.value
            : this.resolvedChapter,
        status: status ?? this.status,
        note: note ?? this.note,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  Foreshadow copyWithCompanion(ForeshadowsCompanion data) {
    return Foreshadow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      hook: data.hook.present ? data.hook.value : this.hook,
      plantedChapter: data.plantedChapter.present
          ? data.plantedChapter.value
          : this.plantedChapter,
      resolvedChapter: data.resolvedChapter.present
          ? data.resolvedChapter.value
          : this.resolvedChapter,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Foreshadow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('hook: $hook, ')
          ..write('plantedChapter: $plantedChapter, ')
          ..write('resolvedChapter: $resolvedChapter, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, hook, plantedChapter,
      resolvedChapter, status, note, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Foreshadow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.hook == this.hook &&
          other.plantedChapter == this.plantedChapter &&
          other.resolvedChapter == this.resolvedChapter &&
          other.status == this.status &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class ForeshadowsCompanion extends UpdateCompanion<Foreshadow> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> hook;
  final Value<int> plantedChapter;
  final Value<int?> resolvedChapter;
  final Value<String> status;
  final Value<String> note;
  final Value<DateTime?> updatedAt;
  const ForeshadowsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.hook = const Value.absent(),
    this.plantedChapter = const Value.absent(),
    this.resolvedChapter = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ForeshadowsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required String hook,
    this.plantedChapter = const Value.absent(),
    this.resolvedChapter = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        hook = Value(hook);
  static Insertable<Foreshadow> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? hook,
    Expression<int>? plantedChapter,
    Expression<int>? resolvedChapter,
    Expression<String>? status,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (hook != null) 'hook': hook,
      if (plantedChapter != null) 'planted_chapter': plantedChapter,
      if (resolvedChapter != null) 'resolved_chapter': resolvedChapter,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ForeshadowsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<String>? hook,
      Value<int>? plantedChapter,
      Value<int?>? resolvedChapter,
      Value<String>? status,
      Value<String>? note,
      Value<DateTime?>? updatedAt}) {
    return ForeshadowsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      hook: hook ?? this.hook,
      plantedChapter: plantedChapter ?? this.plantedChapter,
      resolvedChapter: resolvedChapter ?? this.resolvedChapter,
      status: status ?? this.status,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (hook.present) {
      map['hook'] = Variable<String>(hook.value);
    }
    if (plantedChapter.present) {
      map['planted_chapter'] = Variable<int>(plantedChapter.value);
    }
    if (resolvedChapter.present) {
      map['resolved_chapter'] = Variable<int>(resolvedChapter.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ForeshadowsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('hook: $hook, ')
          ..write('plantedChapter: $plantedChapter, ')
          ..write('resolvedChapter: $resolvedChapter, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ParagraphsTable extends Paragraphs
    with TableInfo<$ParagraphsTable, Paragraph> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParagraphsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
      'index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
      'start', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<int> end = GeneratedColumn<int>(
      'end', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, chapterId, projectId, index, start, end, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paragraphs';
  @override
  VerificationContext validateIntegrity(Insertable<Paragraph> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
          _indexMeta, index.isAcceptableOrUnknown(data['index']!, _indexMeta));
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
          _startMeta, start.isAcceptableOrUnknown(data['start']!, _startMeta));
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
          _endMeta, end.isAcceptableOrUnknown(data['end']!, _endMeta));
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paragraph map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paragraph(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      index: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}index'])!,
      start: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start'])!,
      end: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
    );
  }

  @override
  $ParagraphsTable createAlias(String alias) {
    return $ParagraphsTable(attachedDatabase, alias);
  }
}

class Paragraph extends DataClass implements Insertable<Paragraph> {
  final int id;
  final int chapterId;
  final int projectId;

  /// 章内段落序号（从 0 开始）
  final int index;

  /// 在章节正文中的字符区间，用来回跳和高亮
  final int start;
  final int end;

  /// 段落文本。不能叫 text —— 那是 drift Table 上的方法名，会冲突
  final String content;
  const Paragraph(
      {required this.id,
      required this.chapterId,
      required this.projectId,
      required this.index,
      required this.start,
      required this.end,
      required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chapter_id'] = Variable<int>(chapterId);
    map['project_id'] = Variable<int>(projectId);
    map['index'] = Variable<int>(index);
    map['start'] = Variable<int>(start);
    map['end'] = Variable<int>(end);
    map['content'] = Variable<String>(content);
    return map;
  }

  ParagraphsCompanion toCompanion(bool nullToAbsent) {
    return ParagraphsCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      projectId: Value(projectId),
      index: Value(index),
      start: Value(start),
      end: Value(end),
      content: Value(content),
    );
  }

  factory Paragraph.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paragraph(
      id: serializer.fromJson<int>(json['id']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      projectId: serializer.fromJson<int>(json['projectId']),
      index: serializer.fromJson<int>(json['index']),
      start: serializer.fromJson<int>(json['start']),
      end: serializer.fromJson<int>(json['end']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chapterId': serializer.toJson<int>(chapterId),
      'projectId': serializer.toJson<int>(projectId),
      'index': serializer.toJson<int>(index),
      'start': serializer.toJson<int>(start),
      'end': serializer.toJson<int>(end),
      'content': serializer.toJson<String>(content),
    };
  }

  Paragraph copyWith(
          {int? id,
          int? chapterId,
          int? projectId,
          int? index,
          int? start,
          int? end,
          String? content}) =>
      Paragraph(
        id: id ?? this.id,
        chapterId: chapterId ?? this.chapterId,
        projectId: projectId ?? this.projectId,
        index: index ?? this.index,
        start: start ?? this.start,
        end: end ?? this.end,
        content: content ?? this.content,
      );
  Paragraph copyWithCompanion(ParagraphsCompanion data) {
    return Paragraph(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      index: data.index.present ? data.index.value : this.index,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paragraph(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, chapterId, projectId, index, start, end, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paragraph &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.projectId == this.projectId &&
          other.index == this.index &&
          other.start == this.start &&
          other.end == this.end &&
          other.content == this.content);
}

class ParagraphsCompanion extends UpdateCompanion<Paragraph> {
  final Value<int> id;
  final Value<int> chapterId;
  final Value<int> projectId;
  final Value<int> index;
  final Value<int> start;
  final Value<int> end;
  final Value<String> content;
  const ParagraphsCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.index = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.content = const Value.absent(),
  });
  ParagraphsCompanion.insert({
    this.id = const Value.absent(),
    required int chapterId,
    required int projectId,
    required int index,
    required int start,
    required int end,
    required String content,
  })  : chapterId = Value(chapterId),
        projectId = Value(projectId),
        index = Value(index),
        start = Value(start),
        end = Value(end),
        content = Value(content);
  static Insertable<Paragraph> custom({
    Expression<int>? id,
    Expression<int>? chapterId,
    Expression<int>? projectId,
    Expression<int>? index,
    Expression<int>? start,
    Expression<int>? end,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (projectId != null) 'project_id': projectId,
      if (index != null) 'index': index,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (content != null) 'content': content,
    });
  }

  ParagraphsCompanion copyWith(
      {Value<int>? id,
      Value<int>? chapterId,
      Value<int>? projectId,
      Value<int>? index,
      Value<int>? start,
      Value<int>? end,
      Value<String>? content}) {
    return ParagraphsCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      projectId: projectId ?? this.projectId,
      index: index ?? this.index,
      start: start ?? this.start,
      end: end ?? this.end,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<int>(end.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParagraphsCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class $ProjectTombstonesTable extends ProjectTombstones
    with TableInfo<$ProjectTombstonesTable, ProjectTombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [syncId, title, deviceId, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_tombstones';
  @override
  VerificationContext validateIntegrity(Insertable<ProjectTombstone> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  ProjectTombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectTombstone(
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at'])!,
    );
  }

  @override
  $ProjectTombstonesTable createAlias(String alias) {
    return $ProjectTombstonesTable(attachedDatabase, alias);
  }
}

class ProjectTombstone extends DataClass
    implements Insertable<ProjectTombstone> {
  final String syncId;
  final String title;

  /// 哪台设备删的，翻仓库历史时能对上人（设备）
  final String deviceId;
  final DateTime deletedAt;
  const ProjectTombstone(
      {required this.syncId,
      required this.title,
      required this.deviceId,
      required this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['title'] = Variable<String>(title);
    map['device_id'] = Variable<String>(deviceId);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  ProjectTombstonesCompanion toCompanion(bool nullToAbsent) {
    return ProjectTombstonesCompanion(
      syncId: Value(syncId),
      title: Value(title),
      deviceId: Value(deviceId),
      deletedAt: Value(deletedAt),
    );
  }

  factory ProjectTombstone.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectTombstone(
      syncId: serializer.fromJson<String>(json['syncId']),
      title: serializer.fromJson<String>(json['title']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'title': serializer.toJson<String>(title),
      'deviceId': serializer.toJson<String>(deviceId),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  ProjectTombstone copyWith(
          {String? syncId,
          String? title,
          String? deviceId,
          DateTime? deletedAt}) =>
      ProjectTombstone(
        syncId: syncId ?? this.syncId,
        title: title ?? this.title,
        deviceId: deviceId ?? this.deviceId,
        deletedAt: deletedAt ?? this.deletedAt,
      );
  ProjectTombstone copyWithCompanion(ProjectTombstonesCompanion data) {
    return ProjectTombstone(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      title: data.title.present ? data.title.value : this.title,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectTombstone(')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('deviceId: $deviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syncId, title, deviceId, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectTombstone &&
          other.syncId == this.syncId &&
          other.title == this.title &&
          other.deviceId == this.deviceId &&
          other.deletedAt == this.deletedAt);
}

class ProjectTombstonesCompanion extends UpdateCompanion<ProjectTombstone> {
  final Value<String> syncId;
  final Value<String> title;
  final Value<String> deviceId;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const ProjectTombstonesCompanion({
    this.syncId = const Value.absent(),
    this.title = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectTombstonesCompanion.insert({
    required String syncId,
    this.title = const Value.absent(),
    this.deviceId = const Value.absent(),
    required DateTime deletedAt,
    this.rowid = const Value.absent(),
  })  : syncId = Value(syncId),
        deletedAt = Value(deletedAt);
  static Insertable<ProjectTombstone> custom({
    Expression<String>? syncId,
    Expression<String>? title,
    Expression<String>? deviceId,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (title != null) 'title': title,
      if (deviceId != null) 'device_id': deviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectTombstonesCompanion copyWith(
      {Value<String>? syncId,
      Value<String>? title,
      Value<String>? deviceId,
      Value<DateTime>? deletedAt,
      Value<int>? rowid}) {
    return ProjectTombstonesCompanion(
      syncId: syncId ?? this.syncId,
      title: title ?? this.title,
      deviceId: deviceId ?? this.deviceId,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectTombstonesCompanion(')
          ..write('syncId: $syncId, ')
          ..write('title: $title, ')
          ..write('deviceId: $deviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMarksTable extends SyncMarks
    with TableInfo<$SyncMarksTable, SyncMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _remoteUpdatedAtMeta =
      const VerificationMeta('remoteUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> remoteUpdatedAt =
      GeneratedColumn<DateTime>('remote_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [syncId, localUpdatedAt, remoteUpdatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_marks';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMark> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    if (data.containsKey('remote_updated_at')) {
      context.handle(
          _remoteUpdatedAtMeta,
          remoteUpdatedAt.isAcceptableOrUnknown(
              data['remote_updated_at']!, _remoteUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_remoteUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  SyncMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMark(
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
      remoteUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}remote_updated_at'])!,
    );
  }

  @override
  $SyncMarksTable createAlias(String alias) {
    return $SyncMarksTable(attachedDatabase, alias);
  }
}

class SyncMark extends DataClass implements Insertable<SyncMark> {
  final String syncId;
  final DateTime localUpdatedAt;
  final DateTime remoteUpdatedAt;
  const SyncMark(
      {required this.syncId,
      required this.localUpdatedAt,
      required this.remoteUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    map['remote_updated_at'] = Variable<DateTime>(remoteUpdatedAt);
    return map;
  }

  SyncMarksCompanion toCompanion(bool nullToAbsent) {
    return SyncMarksCompanion(
      syncId: Value(syncId),
      localUpdatedAt: Value(localUpdatedAt),
      remoteUpdatedAt: Value(remoteUpdatedAt),
    );
  }

  factory SyncMark.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMark(
      syncId: serializer.fromJson<String>(json['syncId']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
      remoteUpdatedAt: serializer.fromJson<DateTime>(json['remoteUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
      'remoteUpdatedAt': serializer.toJson<DateTime>(remoteUpdatedAt),
    };
  }

  SyncMark copyWith(
          {String? syncId,
          DateTime? localUpdatedAt,
          DateTime? remoteUpdatedAt}) =>
      SyncMark(
        syncId: syncId ?? this.syncId,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
        remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      );
  SyncMark copyWithCompanion(SyncMarksCompanion data) {
    return SyncMark(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      remoteUpdatedAt: data.remoteUpdatedAt.present
          ? data.remoteUpdatedAt.value
          : this.remoteUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMark(')
          ..write('syncId: $syncId, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syncId, localUpdatedAt, remoteUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMark &&
          other.syncId == this.syncId &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.remoteUpdatedAt == this.remoteUpdatedAt);
}

class SyncMarksCompanion extends UpdateCompanion<SyncMark> {
  final Value<String> syncId;
  final Value<DateTime> localUpdatedAt;
  final Value<DateTime> remoteUpdatedAt;
  final Value<int> rowid;
  const SyncMarksCompanion({
    this.syncId = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.remoteUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMarksCompanion.insert({
    required String syncId,
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
    this.rowid = const Value.absent(),
  })  : syncId = Value(syncId),
        localUpdatedAt = Value(localUpdatedAt),
        remoteUpdatedAt = Value(remoteUpdatedAt);
  static Insertable<SyncMark> custom({
    Expression<String>? syncId,
    Expression<DateTime>? localUpdatedAt,
    Expression<DateTime>? remoteUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (remoteUpdatedAt != null) 'remote_updated_at': remoteUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMarksCompanion copyWith(
      {Value<String>? syncId,
      Value<DateTime>? localUpdatedAt,
      Value<DateTime>? remoteUpdatedAt,
      Value<int>? rowid}) {
    return SyncMarksCompanion(
      syncId: syncId ?? this.syncId,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (remoteUpdatedAt.present) {
      map['remote_updated_at'] = Variable<DateTime>(remoteUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMarksCompanion(')
          ..write('syncId: $syncId, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) => AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  AppSetting copyWithCompanion(SettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScenesTable extends Scenes with TableInfo<$ScenesTable, Scene> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScenesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
      'index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
      'goal', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _conflictMeta =
      const VerificationMeta('conflict');
  @override
  late final GeneratedColumn<String> conflict = GeneratedColumn<String>(
      'conflict', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _outcomeMeta =
      const VerificationMeta('outcome');
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
      'outcome', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _povMeta = const VerificationMeta('pov');
  @override
  late final GeneratedColumn<String> pov = GeneratedColumn<String>(
      'pov', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('planned'));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        chapterId,
        index,
        title,
        goal,
        conflict,
        outcome,
        pov,
        status,
        note,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scenes';
  @override
  VerificationContext validateIntegrity(Insertable<Scene> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
          _indexMeta, index.isAcceptableOrUnknown(data['index']!, _indexMeta));
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('goal')) {
      context.handle(
          _goalMeta, goal.isAcceptableOrUnknown(data['goal']!, _goalMeta));
    }
    if (data.containsKey('conflict')) {
      context.handle(_conflictMeta,
          conflict.isAcceptableOrUnknown(data['conflict']!, _conflictMeta));
    }
    if (data.containsKey('outcome')) {
      context.handle(_outcomeMeta,
          outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta));
    }
    if (data.containsKey('pov')) {
      context.handle(
          _povMeta, pov.isAcceptableOrUnknown(data['pov']!, _povMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Scene map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Scene(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      index: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}index'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      goal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal'])!,
      conflict: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}conflict'])!,
      outcome: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}outcome'])!,
      pov: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pov'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $ScenesTable createAlias(String alias) {
    return $ScenesTable(attachedDatabase, alias);
  }
}

class Scene extends DataClass implements Insertable<Scene> {
  final int id;
  final int projectId;
  final int chapterId;

  /// 本章内的场景序号（从 0 开始）
  final int index;
  final String title;

  /// 场景三要素：目标 / 冲突 / 结果。没填也能用，只是提醒牌
  final String goal;
  final String conflict;
  final String outcome;

  /// 视角人物名（留给以后做 POV 统计）
  final String pov;

  /// planned = 待写，written = 正文已覆盖，done = 定稿
  final String status;
  final String note;
  final DateTime? updatedAt;
  const Scene(
      {required this.id,
      required this.projectId,
      required this.chapterId,
      required this.index,
      required this.title,
      required this.goal,
      required this.conflict,
      required this.outcome,
      required this.pov,
      required this.status,
      required this.note,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['index'] = Variable<int>(index);
    map['title'] = Variable<String>(title);
    map['goal'] = Variable<String>(goal);
    map['conflict'] = Variable<String>(conflict);
    map['outcome'] = Variable<String>(outcome);
    map['pov'] = Variable<String>(pov);
    map['status'] = Variable<String>(status);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ScenesCompanion toCompanion(bool nullToAbsent) {
    return ScenesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      index: Value(index),
      title: Value(title),
      goal: Value(goal),
      conflict: Value(conflict),
      outcome: Value(outcome),
      pov: Value(pov),
      status: Value(status),
      note: Value(note),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Scene.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Scene(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      index: serializer.fromJson<int>(json['index']),
      title: serializer.fromJson<String>(json['title']),
      goal: serializer.fromJson<String>(json['goal']),
      conflict: serializer.fromJson<String>(json['conflict']),
      outcome: serializer.fromJson<String>(json['outcome']),
      pov: serializer.fromJson<String>(json['pov']),
      status: serializer.fromJson<String>(json['status']),
      note: serializer.fromJson<String>(json['note']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'index': serializer.toJson<int>(index),
      'title': serializer.toJson<String>(title),
      'goal': serializer.toJson<String>(goal),
      'conflict': serializer.toJson<String>(conflict),
      'outcome': serializer.toJson<String>(outcome),
      'pov': serializer.toJson<String>(pov),
      'status': serializer.toJson<String>(status),
      'note': serializer.toJson<String>(note),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Scene copyWith(
          {int? id,
          int? projectId,
          int? chapterId,
          int? index,
          String? title,
          String? goal,
          String? conflict,
          String? outcome,
          String? pov,
          String? status,
          String? note,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      Scene(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        index: index ?? this.index,
        title: title ?? this.title,
        goal: goal ?? this.goal,
        conflict: conflict ?? this.conflict,
        outcome: outcome ?? this.outcome,
        pov: pov ?? this.pov,
        status: status ?? this.status,
        note: note ?? this.note,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  Scene copyWithCompanion(ScenesCompanion data) {
    return Scene(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      index: data.index.present ? data.index.value : this.index,
      title: data.title.present ? data.title.value : this.title,
      goal: data.goal.present ? data.goal.value : this.goal,
      conflict: data.conflict.present ? data.conflict.value : this.conflict,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      pov: data.pov.present ? data.pov.value : this.pov,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Scene(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('goal: $goal, ')
          ..write('conflict: $conflict, ')
          ..write('outcome: $outcome, ')
          ..write('pov: $pov, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, chapterId, index, title, goal,
      conflict, outcome, pov, status, note, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Scene &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.index == this.index &&
          other.title == this.title &&
          other.goal == this.goal &&
          other.conflict == this.conflict &&
          other.outcome == this.outcome &&
          other.pov == this.pov &&
          other.status == this.status &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class ScenesCompanion extends UpdateCompanion<Scene> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<int> index;
  final Value<String> title;
  final Value<String> goal;
  final Value<String> conflict;
  final Value<String> outcome;
  final Value<String> pov;
  final Value<String> status;
  final Value<String> note;
  final Value<DateTime?> updatedAt;
  const ScenesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.index = const Value.absent(),
    this.title = const Value.absent(),
    this.goal = const Value.absent(),
    this.conflict = const Value.absent(),
    this.outcome = const Value.absent(),
    this.pov = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ScenesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int chapterId,
    required int index,
    this.title = const Value.absent(),
    this.goal = const Value.absent(),
    this.conflict = const Value.absent(),
    this.outcome = const Value.absent(),
    this.pov = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        chapterId = Value(chapterId),
        index = Value(index);
  static Insertable<Scene> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<int>? index,
    Expression<String>? title,
    Expression<String>? goal,
    Expression<String>? conflict,
    Expression<String>? outcome,
    Expression<String>? pov,
    Expression<String>? status,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (index != null) 'index': index,
      if (title != null) 'title': title,
      if (goal != null) 'goal': goal,
      if (conflict != null) 'conflict': conflict,
      if (outcome != null) 'outcome': outcome,
      if (pov != null) 'pov': pov,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ScenesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<int>? index,
      Value<String>? title,
      Value<String>? goal,
      Value<String>? conflict,
      Value<String>? outcome,
      Value<String>? pov,
      Value<String>? status,
      Value<String>? note,
      Value<DateTime?>? updatedAt}) {
    return ScenesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      index: index ?? this.index,
      title: title ?? this.title,
      goal: goal ?? this.goal,
      conflict: conflict ?? this.conflict,
      outcome: outcome ?? this.outcome,
      pov: pov ?? this.pov,
      status: status ?? this.status,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (conflict.present) {
      map['conflict'] = Variable<String>(conflict.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (pov.present) {
      map['pov'] = Variable<String>(pov.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScenesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('goal: $goal, ')
          ..write('conflict: $conflict, ')
          ..write('outcome: $outcome, ')
          ..write('pov: $pov, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChapterVersionsTable extends ChapterVersions
    with TableInfo<$ChapterVersionsTable, ChapterVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wordCountMeta =
      const VerificationMeta('wordCount');
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
      'word_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, projectId, chapterId, body, wordCount, source, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_versions';
  @override
  VerificationContext validateIntegrity(Insertable<ChapterVersion> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(_wordCountMeta,
          wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterVersion(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      wordCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_count'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ChapterVersionsTable createAlias(String alias) {
    return $ChapterVersionsTable(attachedDatabase, alias);
  }
}

class ChapterVersion extends DataClass implements Insertable<ChapterVersion> {
  final int id;
  final int projectId;
  final int chapterId;
  final String body;
  final int wordCount;

  /// manual = 用户手动存点，auto = 自动快照（定时/改动阈值触发）
  final String source;
  final DateTime createdAt;
  const ChapterVersion(
      {required this.id,
      required this.projectId,
      required this.chapterId,
      required this.body,
      required this.wordCount,
      required this.source,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['body'] = Variable<String>(body);
    map['word_count'] = Variable<int>(wordCount);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChapterVersionsCompanion toCompanion(bool nullToAbsent) {
    return ChapterVersionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      body: Value(body),
      wordCount: Value(wordCount),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory ChapterVersion.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterVersion(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      body: serializer.fromJson<String>(json['body']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'body': serializer.toJson<String>(body),
      'wordCount': serializer.toJson<int>(wordCount),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChapterVersion copyWith(
          {int? id,
          int? projectId,
          int? chapterId,
          String? body,
          int? wordCount,
          String? source,
          DateTime? createdAt}) =>
      ChapterVersion(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        body: body ?? this.body,
        wordCount: wordCount ?? this.wordCount,
        source: source ?? this.source,
        createdAt: createdAt ?? this.createdAt,
      );
  ChapterVersion copyWithCompanion(ChapterVersionsCompanion data) {
    return ChapterVersion(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      body: data.body.present ? data.body.value : this.body,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterVersion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('body: $body, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projectId, chapterId, body, wordCount, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterVersion &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.body == this.body &&
          other.wordCount == this.wordCount &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class ChapterVersionsCompanion extends UpdateCompanion<ChapterVersion> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<String> body;
  final Value<int> wordCount;
  final Value<String> source;
  final Value<DateTime> createdAt;
  const ChapterVersionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.body = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChapterVersionsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int chapterId,
    required String body,
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : projectId = Value(projectId),
        chapterId = Value(chapterId),
        body = Value(body);
  static Insertable<ChapterVersion> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? body,
    Expression<int>? wordCount,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (body != null) 'body': body,
      if (wordCount != null) 'word_count': wordCount,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChapterVersionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<String>? body,
      Value<int>? wordCount,
      Value<String>? source,
      Value<DateTime>? createdAt}) {
    return ChapterVersionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      body: body ?? this.body,
      wordCount: wordCount ?? this.wordCount,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterVersionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('body: $body, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReviewIssuesTable extends ReviewIssues
    with TableInfo<$ReviewIssuesTable, ReviewIssue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewIssuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
      'detail', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _severityMeta =
      const VerificationMeta('severity');
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
      'severity', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('warning'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _fingerprintMeta =
      const VerificationMeta('fingerprint');
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
      'fingerprint', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        chapterId,
        title,
        detail,
        severity,
        status,
        fingerprint,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_issues';
  @override
  VerificationContext validateIntegrity(Insertable<ReviewIssue> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta,
          detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    }
    if (data.containsKey('severity')) {
      context.handle(_severityMeta,
          severity.isAcceptableOrUnknown(data['severity']!, _severityMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
          _fingerprintMeta,
          fingerprint.isAcceptableOrUnknown(
              data['fingerprint']!, _fingerprintMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewIssue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewIssue(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      detail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail'])!,
      severity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}severity'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      fingerprint: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fingerprint'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $ReviewIssuesTable createAlias(String alias) {
    return $ReviewIssuesTable(attachedDatabase, alias);
  }
}

class ReviewIssue extends DataClass implements Insertable<ReviewIssue> {
  final int id;
  final int projectId;
  final int chapterId;

  /// 规则名 / 检查项标题
  final String title;
  final String detail;

  /// error / warning / hint，和 LintLevel 对齐
  final String severity;

  /// open = 待处理，fixed = 已修，ignored = 不理
  final String status;

  /// 去重指纹：同一章同一处问题重复审校时更新而不是再插一条
  final String fingerprint;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const ReviewIssue(
      {required this.id,
      required this.projectId,
      required this.chapterId,
      required this.title,
      required this.detail,
      required this.severity,
      required this.status,
      required this.fingerprint,
      required this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['title'] = Variable<String>(title);
    map['detail'] = Variable<String>(detail);
    map['severity'] = Variable<String>(severity);
    map['status'] = Variable<String>(status);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ReviewIssuesCompanion toCompanion(bool nullToAbsent) {
    return ReviewIssuesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      title: Value(title),
      detail: Value(detail),
      severity: Value(severity),
      status: Value(status),
      fingerprint: Value(fingerprint),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ReviewIssue.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewIssue(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      title: serializer.fromJson<String>(json['title']),
      detail: serializer.fromJson<String>(json['detail']),
      severity: serializer.fromJson<String>(json['severity']),
      status: serializer.fromJson<String>(json['status']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'title': serializer.toJson<String>(title),
      'detail': serializer.toJson<String>(detail),
      'severity': serializer.toJson<String>(severity),
      'status': serializer.toJson<String>(status),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ReviewIssue copyWith(
          {int? id,
          int? projectId,
          int? chapterId,
          String? title,
          String? detail,
          String? severity,
          String? status,
          String? fingerprint,
          DateTime? createdAt,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      ReviewIssue(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        title: title ?? this.title,
        detail: detail ?? this.detail,
        severity: severity ?? this.severity,
        status: status ?? this.status,
        fingerprint: fingerprint ?? this.fingerprint,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  ReviewIssue copyWithCompanion(ReviewIssuesCompanion data) {
    return ReviewIssue(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      title: data.title.present ? data.title.value : this.title,
      detail: data.detail.present ? data.detail.value : this.detail,
      severity: data.severity.present ? data.severity.value : this.severity,
      status: data.status.present ? data.status.value : this.status,
      fingerprint:
          data.fingerprint.present ? data.fingerprint.value : this.fingerprint,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewIssue(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, chapterId, title, detail,
      severity, status, fingerprint, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewIssue &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.title == this.title &&
          other.detail == this.detail &&
          other.severity == this.severity &&
          other.status == this.status &&
          other.fingerprint == this.fingerprint &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ReviewIssuesCompanion extends UpdateCompanion<ReviewIssue> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<String> title;
  final Value<String> detail;
  final Value<String> severity;
  final Value<String> status;
  final Value<String> fingerprint;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const ReviewIssuesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.title = const Value.absent(),
    this.detail = const Value.absent(),
    this.severity = const Value.absent(),
    this.status = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReviewIssuesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int chapterId,
    required String title,
    this.detail = const Value.absent(),
    this.severity = const Value.absent(),
    this.status = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        chapterId = Value(chapterId),
        title = Value(title);
  static Insertable<ReviewIssue> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? title,
    Expression<String>? detail,
    Expression<String>? severity,
    Expression<String>? status,
    Expression<String>? fingerprint,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (title != null) 'title': title,
      if (detail != null) 'detail': detail,
      if (severity != null) 'severity': severity,
      if (status != null) 'status': status,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReviewIssuesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<String>? title,
      Value<String>? detail,
      Value<String>? severity,
      Value<String>? status,
      Value<String>? fingerprint,
      Value<DateTime>? createdAt,
      Value<DateTime?>? updatedAt}) {
    return ReviewIssuesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      fingerprint: fingerprint ?? this.fingerprint,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewIssuesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ExtractionCandidatesTable extends ExtractionCandidates
    with TableInfo<$ExtractionCandidatesTable, ExtractionCandidate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtractionCandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _evidenceMeta =
      const VerificationMeta('evidence');
  @override
  late final GeneratedColumn<String> evidence = GeneratedColumn<String>(
      'evidence', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, projectId, chapterId, kind, payload, status, evidence, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extraction_candidates';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExtractionCandidate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('evidence')) {
      context.handle(_evidenceMeta,
          evidence.isAcceptableOrUnknown(data['evidence']!, _evidenceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtractionCandidate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtractionCandidate(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      evidence: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}evidence'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ExtractionCandidatesTable createAlias(String alias) {
    return $ExtractionCandidatesTable(attachedDatabase, alias);
  }
}

class ExtractionCandidate extends DataClass
    implements Insertable<ExtractionCandidate> {
  final int id;
  final int projectId;
  final int chapterId;

  /// entity / relation
  final String kind;
  final String payload;

  /// pending / accepted / rejected
  final String status;

  /// 证据原文（AI 给出的那半句）
  final String evidence;
  final DateTime createdAt;
  const ExtractionCandidate(
      {required this.id,
      required this.projectId,
      required this.chapterId,
      required this.kind,
      required this.payload,
      required this.status,
      required this.evidence,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['status'] = Variable<String>(status);
    map['evidence'] = Variable<String>(evidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExtractionCandidatesCompanion toCompanion(bool nullToAbsent) {
    return ExtractionCandidatesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      kind: Value(kind),
      payload: Value(payload),
      status: Value(status),
      evidence: Value(evidence),
      createdAt: Value(createdAt),
    );
  }

  factory ExtractionCandidate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtractionCandidate(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      status: serializer.fromJson<String>(json['status']),
      evidence: serializer.fromJson<String>(json['evidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'status': serializer.toJson<String>(status),
      'evidence': serializer.toJson<String>(evidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExtractionCandidate copyWith(
          {int? id,
          int? projectId,
          int? chapterId,
          String? kind,
          String? payload,
          String? status,
          String? evidence,
          DateTime? createdAt}) =>
      ExtractionCandidate(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        kind: kind ?? this.kind,
        payload: payload ?? this.payload,
        status: status ?? this.status,
        evidence: evidence ?? this.evidence,
        createdAt: createdAt ?? this.createdAt,
      );
  ExtractionCandidate copyWithCompanion(ExtractionCandidatesCompanion data) {
    return ExtractionCandidate(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      status: data.status.present ? data.status.value : this.status,
      evidence: data.evidence.present ? data.evidence.value : this.evidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionCandidate(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('evidence: $evidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, projectId, chapterId, kind, payload, status, evidence, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtractionCandidate &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.status == this.status &&
          other.evidence == this.evidence &&
          other.createdAt == this.createdAt);
}

class ExtractionCandidatesCompanion
    extends UpdateCompanion<ExtractionCandidate> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<String> kind;
  final Value<String> payload;
  final Value<String> status;
  final Value<String> evidence;
  final Value<DateTime> createdAt;
  const ExtractionCandidatesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.status = const Value.absent(),
    this.evidence = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExtractionCandidatesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int chapterId,
    required String kind,
    required String payload,
    this.status = const Value.absent(),
    this.evidence = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : projectId = Value(projectId),
        chapterId = Value(chapterId),
        kind = Value(kind),
        payload = Value(payload);
  static Insertable<ExtractionCandidate> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<String>? status,
    Expression<String>? evidence,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (status != null) 'status': status,
      if (evidence != null) 'evidence': evidence,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExtractionCandidatesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<String>? kind,
      Value<String>? payload,
      Value<String>? status,
      Value<String>? evidence,
      Value<DateTime>? createdAt}) {
    return ExtractionCandidatesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      evidence: evidence ?? this.evidence,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (evidence.present) {
      map['evidence'] = Variable<String>(evidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionCandidatesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('evidence: $evidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DailyWordsTable extends DailyWords
    with TableInfo<$DailyWordsTable, DailyWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<int> words = GeneratedColumn<int>(
      'words', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, projectId, day, words, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_words';
  @override
  VerificationContext validateIntegrity(Insertable<DailyWord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('words')) {
      context.handle(
          _wordsMeta, words.isAcceptableOrUnknown(data['words']!, _wordsMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {projectId, day},
      ];
  @override
  DailyWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyWord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      words: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}words'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $DailyWordsTable createAlias(String alias) {
    return $DailyWordsTable(attachedDatabase, alias);
  }
}

class DailyWord extends DataClass implements Insertable<DailyWord> {
  final int id;
  final int projectId;

  /// 天，格式 yyyy-MM-dd（本地时区）
  final String day;

  /// 当天净增字数（新增为正，删减为负）
  final int words;
  final DateTime? updatedAt;
  const DailyWord(
      {required this.id,
      required this.projectId,
      required this.day,
      required this.words,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['day'] = Variable<String>(day);
    map['words'] = Variable<int>(words);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  DailyWordsCompanion toCompanion(bool nullToAbsent) {
    return DailyWordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      day: Value(day),
      words: Value(words),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory DailyWord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyWord(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      day: serializer.fromJson<String>(json['day']),
      words: serializer.fromJson<int>(json['words']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'day': serializer.toJson<String>(day),
      'words': serializer.toJson<int>(words),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  DailyWord copyWith(
          {int? id,
          int? projectId,
          String? day,
          int? words,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      DailyWord(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        day: day ?? this.day,
        words: words ?? this.words,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  DailyWord copyWithCompanion(DailyWordsCompanion data) {
    return DailyWord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      day: data.day.present ? data.day.value : this.day,
      words: data.words.present ? data.words.value : this.words,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyWord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('day: $day, ')
          ..write('words: $words, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, day, words, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyWord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.day == this.day &&
          other.words == this.words &&
          other.updatedAt == this.updatedAt);
}

class DailyWordsCompanion extends UpdateCompanion<DailyWord> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> day;
  final Value<int> words;
  final Value<DateTime?> updatedAt;
  const DailyWordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.day = const Value.absent(),
    this.words = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DailyWordsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required String day,
    this.words = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        day = Value(day);
  static Insertable<DailyWord> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? day,
    Expression<int>? words,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (day != null) 'day': day,
      if (words != null) 'words': words,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DailyWordsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<String>? day,
      Value<int>? words,
      Value<DateTime?>? updatedAt}) {
    return DailyWordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      day: day ?? this.day,
      words: words ?? this.words,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (words.present) {
      map['words'] = Variable<int>(words.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyWordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('day: $day, ')
          ..write('words: $words, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PlotlinesTable extends Plotlines
    with TableInfo<$PlotlinesTable, Plotline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlotlinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
      'sort', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, projectId, title, color, sort, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plotlines';
  @override
  VerificationContext validateIntegrity(Insertable<Plotline> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('sort')) {
      context.handle(
          _sortMeta, sort.isAcceptableOrUnknown(data['sort']!, _sortMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Plotline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plotline(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color'])!,
      sort: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $PlotlinesTable createAlias(String alias) {
    return $PlotlinesTable(attachedDatabase, alias);
  }
}

class Plotline extends DataClass implements Insertable<Plotline> {
  final int id;
  final int projectId;
  final String title;
  final String color;
  final int sort;
  final DateTime? updatedAt;
  const Plotline(
      {required this.id,
      required this.projectId,
      required this.title,
      required this.color,
      required this.sort,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['title'] = Variable<String>(title);
    map['color'] = Variable<String>(color);
    map['sort'] = Variable<int>(sort);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  PlotlinesCompanion toCompanion(bool nullToAbsent) {
    return PlotlinesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      title: Value(title),
      color: Value(color),
      sort: Value(sort),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Plotline.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plotline(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      color: serializer.fromJson<String>(json['color']),
      sort: serializer.fromJson<int>(json['sort']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'title': serializer.toJson<String>(title),
      'color': serializer.toJson<String>(color),
      'sort': serializer.toJson<int>(sort),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Plotline copyWith(
          {int? id,
          int? projectId,
          String? title,
          String? color,
          int? sort,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      Plotline(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        title: title ?? this.title,
        color: color ?? this.color,
        sort: sort ?? this.sort,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  Plotline copyWithCompanion(PlotlinesCompanion data) {
    return Plotline(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      color: data.color.present ? data.color.value : this.color,
      sort: data.sort.present ? data.sort.value : this.sort,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plotline(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, title, color, sort, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plotline &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.color == this.color &&
          other.sort == this.sort &&
          other.updatedAt == this.updatedAt);
}

class PlotlinesCompanion extends UpdateCompanion<Plotline> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> title;
  final Value<String> color;
  final Value<int> sort;
  final Value<DateTime?> updatedAt;
  const PlotlinesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlotlinesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required String title,
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        title = Value(title);
  static Insertable<Plotline> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? title,
    Expression<String>? color,
    Expression<int>? sort,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (color != null) 'color': color,
      if (sort != null) 'sort': sort,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlotlinesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<String>? title,
      Value<String>? color,
      Value<int>? sort,
      Value<DateTime?>? updatedAt}) {
    return PlotlinesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlotlinesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PlotlineBeatsTable extends PlotlineBeats
    with TableInfo<$PlotlineBeatsTable, PlotlineBeat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlotlineBeatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _plotlineIdMeta =
      const VerificationMeta('plotlineId');
  @override
  late final GeneratedColumn<int> plotlineId = GeneratedColumn<int>(
      'plotline_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('beat'));
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
      'sort', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, plotlineId, projectId, chapterId, label, kind, sort, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plotline_beats';
  @override
  VerificationContext validateIntegrity(Insertable<PlotlineBeat> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plotline_id')) {
      context.handle(
          _plotlineIdMeta,
          plotlineId.isAcceptableOrUnknown(
              data['plotline_id']!, _plotlineIdMeta));
    } else if (isInserting) {
      context.missing(_plotlineIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('sort')) {
      context.handle(
          _sortMeta, sort.isAcceptableOrUnknown(data['sort']!, _sortMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlotlineBeat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlotlineBeat(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      plotlineId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}plotline_id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      sort: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $PlotlineBeatsTable createAlias(String alias) {
    return $PlotlineBeatsTable(attachedDatabase, alias);
  }
}

class PlotlineBeat extends DataClass implements Insertable<PlotlineBeat> {
  final int id;
  final int plotlineId;
  final int projectId;
  final int chapterId;
  final String label;

  /// beat = 推进，twist = 反转，reveal = 揭露，resolved = 收束
  final String kind;
  final int sort;
  final DateTime? updatedAt;
  const PlotlineBeat(
      {required this.id,
      required this.plotlineId,
      required this.projectId,
      required this.chapterId,
      required this.label,
      required this.kind,
      required this.sort,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plotline_id'] = Variable<int>(plotlineId);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['label'] = Variable<String>(label);
    map['kind'] = Variable<String>(kind);
    map['sort'] = Variable<int>(sort);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  PlotlineBeatsCompanion toCompanion(bool nullToAbsent) {
    return PlotlineBeatsCompanion(
      id: Value(id),
      plotlineId: Value(plotlineId),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      label: Value(label),
      kind: Value(kind),
      sort: Value(sort),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory PlotlineBeat.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlotlineBeat(
      id: serializer.fromJson<int>(json['id']),
      plotlineId: serializer.fromJson<int>(json['plotlineId']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      label: serializer.fromJson<String>(json['label']),
      kind: serializer.fromJson<String>(json['kind']),
      sort: serializer.fromJson<int>(json['sort']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'plotlineId': serializer.toJson<int>(plotlineId),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'label': serializer.toJson<String>(label),
      'kind': serializer.toJson<String>(kind),
      'sort': serializer.toJson<int>(sort),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  PlotlineBeat copyWith(
          {int? id,
          int? plotlineId,
          int? projectId,
          int? chapterId,
          String? label,
          String? kind,
          int? sort,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      PlotlineBeat(
        id: id ?? this.id,
        plotlineId: plotlineId ?? this.plotlineId,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        label: label ?? this.label,
        kind: kind ?? this.kind,
        sort: sort ?? this.sort,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  PlotlineBeat copyWithCompanion(PlotlineBeatsCompanion data) {
    return PlotlineBeat(
      id: data.id.present ? data.id.value : this.id,
      plotlineId:
          data.plotlineId.present ? data.plotlineId.value : this.plotlineId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      label: data.label.present ? data.label.value : this.label,
      kind: data.kind.present ? data.kind.value : this.kind,
      sort: data.sort.present ? data.sort.value : this.sort,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlotlineBeat(')
          ..write('id: $id, ')
          ..write('plotlineId: $plotlineId, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('sort: $sort, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, plotlineId, projectId, chapterId, label, kind, sort, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlotlineBeat &&
          other.id == this.id &&
          other.plotlineId == this.plotlineId &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.label == this.label &&
          other.kind == this.kind &&
          other.sort == this.sort &&
          other.updatedAt == this.updatedAt);
}

class PlotlineBeatsCompanion extends UpdateCompanion<PlotlineBeat> {
  final Value<int> id;
  final Value<int> plotlineId;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<String> label;
  final Value<String> kind;
  final Value<int> sort;
  final Value<DateTime?> updatedAt;
  const PlotlineBeatsCompanion({
    this.id = const Value.absent(),
    this.plotlineId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.sort = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlotlineBeatsCompanion.insert({
    this.id = const Value.absent(),
    required int plotlineId,
    required int projectId,
    required int chapterId,
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.sort = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : plotlineId = Value(plotlineId),
        projectId = Value(projectId),
        chapterId = Value(chapterId);
  static Insertable<PlotlineBeat> custom({
    Expression<int>? id,
    Expression<int>? plotlineId,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? label,
    Expression<String>? kind,
    Expression<int>? sort,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plotlineId != null) 'plotline_id': plotlineId,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (label != null) 'label': label,
      if (kind != null) 'kind': kind,
      if (sort != null) 'sort': sort,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlotlineBeatsCompanion copyWith(
      {Value<int>? id,
      Value<int>? plotlineId,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<String>? label,
      Value<String>? kind,
      Value<int>? sort,
      Value<DateTime?>? updatedAt}) {
    return PlotlineBeatsCompanion(
      id: id ?? this.id,
      plotlineId: plotlineId ?? this.plotlineId,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      sort: sort ?? this.sort,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (plotlineId.present) {
      map['plotline_id'] = Variable<int>(plotlineId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlotlineBeatsCompanion(')
          ..write('id: $id, ')
          ..write('plotlineId: $plotlineId, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('sort: $sort, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $EntityFactsTable extends EntityFacts
    with TableInfo<$EntityFactsTable, EntityFact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityFactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _factKeyMeta =
      const VerificationMeta('factKey');
  @override
  late final GeneratedColumn<String> factKey = GeneratedColumn<String>(
      'fact_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueTextMeta =
      const VerificationMeta('valueText');
  @override
  late final GeneratedColumn<String> valueText = GeneratedColumn<String>(
      'value_text', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _numericValueMeta =
      const VerificationMeta('numericValue');
  @override
  late final GeneratedColumn<double> numericValue = GeneratedColumn<double>(
      'numeric_value', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _sinceChapterMeta =
      const VerificationMeta('sinceChapter');
  @override
  late final GeneratedColumn<int> sinceChapter = GeneratedColumn<int>(
      'since_chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        entityId,
        factKey,
        valueText,
        numericValue,
        sinceChapter,
        note,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_facts';
  @override
  VerificationContext validateIntegrity(Insertable<EntityFact> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('fact_key')) {
      context.handle(_factKeyMeta,
          factKey.isAcceptableOrUnknown(data['fact_key']!, _factKeyMeta));
    } else if (isInserting) {
      context.missing(_factKeyMeta);
    }
    if (data.containsKey('value_text')) {
      context.handle(_valueTextMeta,
          valueText.isAcceptableOrUnknown(data['value_text']!, _valueTextMeta));
    }
    if (data.containsKey('numeric_value')) {
      context.handle(
          _numericValueMeta,
          numericValue.isAcceptableOrUnknown(
              data['numeric_value']!, _numericValueMeta));
    }
    if (data.containsKey('since_chapter')) {
      context.handle(
          _sinceChapterMeta,
          sinceChapter.isAcceptableOrUnknown(
              data['since_chapter']!, _sinceChapterMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntityFact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityFact(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entity_id'])!,
      factKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact_key'])!,
      valueText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_text'])!,
      numericValue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}numeric_value']),
      sinceChapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}since_chapter'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $EntityFactsTable createAlias(String alias) {
    return $EntityFactsTable(attachedDatabase, alias);
  }
}

class EntityFact extends DataClass implements Insertable<EntityFact> {
  final int id;
  final int projectId;
  final int entityId;

  /// 事实名，如「修为等级」「年龄」「悬赏金」
  final String factKey;
  final String valueText;

  /// 可比较的数值（没有数值的事实留空，只做展示）
  final double? numericValue;

  /// 该取值从第几章开始生效
  final int sinceChapter;
  final String note;
  final DateTime? updatedAt;
  const EntityFact(
      {required this.id,
      required this.projectId,
      required this.entityId,
      required this.factKey,
      required this.valueText,
      this.numericValue,
      required this.sinceChapter,
      required this.note,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['entity_id'] = Variable<int>(entityId);
    map['fact_key'] = Variable<String>(factKey);
    map['value_text'] = Variable<String>(valueText);
    if (!nullToAbsent || numericValue != null) {
      map['numeric_value'] = Variable<double>(numericValue);
    }
    map['since_chapter'] = Variable<int>(sinceChapter);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  EntityFactsCompanion toCompanion(bool nullToAbsent) {
    return EntityFactsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      entityId: Value(entityId),
      factKey: Value(factKey),
      valueText: Value(valueText),
      numericValue: numericValue == null && nullToAbsent
          ? const Value.absent()
          : Value(numericValue),
      sinceChapter: Value(sinceChapter),
      note: Value(note),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory EntityFact.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityFact(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      entityId: serializer.fromJson<int>(json['entityId']),
      factKey: serializer.fromJson<String>(json['factKey']),
      valueText: serializer.fromJson<String>(json['valueText']),
      numericValue: serializer.fromJson<double?>(json['numericValue']),
      sinceChapter: serializer.fromJson<int>(json['sinceChapter']),
      note: serializer.fromJson<String>(json['note']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'entityId': serializer.toJson<int>(entityId),
      'factKey': serializer.toJson<String>(factKey),
      'valueText': serializer.toJson<String>(valueText),
      'numericValue': serializer.toJson<double?>(numericValue),
      'sinceChapter': serializer.toJson<int>(sinceChapter),
      'note': serializer.toJson<String>(note),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  EntityFact copyWith(
          {int? id,
          int? projectId,
          int? entityId,
          String? factKey,
          String? valueText,
          Value<double?> numericValue = const Value.absent(),
          int? sinceChapter,
          String? note,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      EntityFact(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        entityId: entityId ?? this.entityId,
        factKey: factKey ?? this.factKey,
        valueText: valueText ?? this.valueText,
        numericValue:
            numericValue.present ? numericValue.value : this.numericValue,
        sinceChapter: sinceChapter ?? this.sinceChapter,
        note: note ?? this.note,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  EntityFact copyWithCompanion(EntityFactsCompanion data) {
    return EntityFact(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      factKey: data.factKey.present ? data.factKey.value : this.factKey,
      valueText: data.valueText.present ? data.valueText.value : this.valueText,
      numericValue: data.numericValue.present
          ? data.numericValue.value
          : this.numericValue,
      sinceChapter: data.sinceChapter.present
          ? data.sinceChapter.value
          : this.sinceChapter,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityFact(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityId: $entityId, ')
          ..write('factKey: $factKey, ')
          ..write('valueText: $valueText, ')
          ..write('numericValue: $numericValue, ')
          ..write('sinceChapter: $sinceChapter, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, entityId, factKey, valueText,
      numericValue, sinceChapter, note, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityFact &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.entityId == this.entityId &&
          other.factKey == this.factKey &&
          other.valueText == this.valueText &&
          other.numericValue == this.numericValue &&
          other.sinceChapter == this.sinceChapter &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class EntityFactsCompanion extends UpdateCompanion<EntityFact> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> entityId;
  final Value<String> factKey;
  final Value<String> valueText;
  final Value<double?> numericValue;
  final Value<int> sinceChapter;
  final Value<String> note;
  final Value<DateTime?> updatedAt;
  const EntityFactsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.entityId = const Value.absent(),
    this.factKey = const Value.absent(),
    this.valueText = const Value.absent(),
    this.numericValue = const Value.absent(),
    this.sinceChapter = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EntityFactsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int entityId,
    required String factKey,
    this.valueText = const Value.absent(),
    this.numericValue = const Value.absent(),
    this.sinceChapter = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        entityId = Value(entityId),
        factKey = Value(factKey);
  static Insertable<EntityFact> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? entityId,
    Expression<String>? factKey,
    Expression<String>? valueText,
    Expression<double>? numericValue,
    Expression<int>? sinceChapter,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (entityId != null) 'entity_id': entityId,
      if (factKey != null) 'fact_key': factKey,
      if (valueText != null) 'value_text': valueText,
      if (numericValue != null) 'numeric_value': numericValue,
      if (sinceChapter != null) 'since_chapter': sinceChapter,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EntityFactsCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? entityId,
      Value<String>? factKey,
      Value<String>? valueText,
      Value<double?>? numericValue,
      Value<int>? sinceChapter,
      Value<String>? note,
      Value<DateTime?>? updatedAt}) {
    return EntityFactsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      entityId: entityId ?? this.entityId,
      factKey: factKey ?? this.factKey,
      valueText: valueText ?? this.valueText,
      numericValue: numericValue ?? this.numericValue,
      sinceChapter: sinceChapter ?? this.sinceChapter,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (factKey.present) {
      map['fact_key'] = Variable<String>(factKey.value);
    }
    if (valueText.present) {
      map['value_text'] = Variable<String>(valueText.value);
    }
    if (numericValue.present) {
      map['numeric_value'] = Variable<double>(numericValue.value);
    }
    if (sinceChapter.present) {
      map['since_chapter'] = Variable<int>(sinceChapter.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityFactsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('entityId: $entityId, ')
          ..write('factKey: $factKey, ')
          ..write('valueText: $valueText, ')
          ..write('numericValue: $numericValue, ')
          ..write('sinceChapter: $sinceChapter, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChapterOutlinesTable extends ChapterOutlines
    with TableInfo<$ChapterOutlinesTable, ChapterOutline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterOutlinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
      'goal', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _conflictMeta =
      const VerificationMeta('conflict');
  @override
  late final GeneratedColumn<String> conflict = GeneratedColumn<String>(
      'conflict', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _hookMeta = const VerificationMeta('hook');
  @override
  late final GeneratedColumn<String> hook = GeneratedColumn<String>(
      'hook', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _payoffMeta = const VerificationMeta('payoff');
  @override
  late final GeneratedColumn<String> payoff = GeneratedColumn<String>(
      'payoff', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _povMeta = const VerificationMeta('pov');
  @override
  late final GeneratedColumn<String> pov = GeneratedColumn<String>(
      'pov', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _wordBudgetMeta =
      const VerificationMeta('wordBudget');
  @override
  late final GeneratedColumn<int> wordBudget = GeneratedColumn<int>(
      'word_budget', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        chapterId,
        goal,
        conflict,
        hook,
        payoff,
        pov,
        wordBudget,
        summary,
        note,
        source,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_outlines';
  @override
  VerificationContext validateIntegrity(Insertable<ChapterOutline> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
          _goalMeta, goal.isAcceptableOrUnknown(data['goal']!, _goalMeta));
    }
    if (data.containsKey('conflict')) {
      context.handle(_conflictMeta,
          conflict.isAcceptableOrUnknown(data['conflict']!, _conflictMeta));
    }
    if (data.containsKey('hook')) {
      context.handle(
          _hookMeta, hook.isAcceptableOrUnknown(data['hook']!, _hookMeta));
    }
    if (data.containsKey('payoff')) {
      context.handle(_payoffMeta,
          payoff.isAcceptableOrUnknown(data['payoff']!, _payoffMeta));
    }
    if (data.containsKey('pov')) {
      context.handle(
          _povMeta, pov.isAcceptableOrUnknown(data['pov']!, _povMeta));
    }
    if (data.containsKey('word_budget')) {
      context.handle(
          _wordBudgetMeta,
          wordBudget.isAcceptableOrUnknown(
              data['word_budget']!, _wordBudgetMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {chapterId},
      ];
  @override
  ChapterOutline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterOutline(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      goal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal'])!,
      conflict: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}conflict'])!,
      hook: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hook'])!,
      payoff: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payoff'])!,
      pov: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pov'])!,
      wordBudget: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_budget'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $ChapterOutlinesTable createAlias(String alias) {
    return $ChapterOutlinesTable(attachedDatabase, alias);
  }
}

class ChapterOutline extends DataClass implements Insertable<ChapterOutline> {
  final int id;
  final int projectId;
  final int chapterId;

  /// 本章目标：读者合上这章时应该知道/看到什么
  final String goal;

  /// 核心冲突：谁挡着谁，为什么这章必须发生
  final String conflict;

  /// 章末钩子：断章处留的悬念
  final String hook;

  /// 兑现/回收：本章埋下或收掉的伏笔
  final String payoff;

  /// 视角人物（多线叙事时用来防串线）
  final String pov;

  /// 字数预算，0 = 不定
  final int wordBudget;

  /// 一行概要：可以是作者手写，也可以从正文确定性回填（不调 AI）
  final String summary;

  /// 自由笔记：原文大纲里没归类的句子放这里，导入时不丢信息
  final String note;

  /// manual = 手写，import = 文档导入，digest = 从正文回填
  final String source;
  final DateTime? updatedAt;
  const ChapterOutline(
      {required this.id,
      required this.projectId,
      required this.chapterId,
      required this.goal,
      required this.conflict,
      required this.hook,
      required this.payoff,
      required this.pov,
      required this.wordBudget,
      required this.summary,
      required this.note,
      required this.source,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['goal'] = Variable<String>(goal);
    map['conflict'] = Variable<String>(conflict);
    map['hook'] = Variable<String>(hook);
    map['payoff'] = Variable<String>(payoff);
    map['pov'] = Variable<String>(pov);
    map['word_budget'] = Variable<int>(wordBudget);
    map['summary'] = Variable<String>(summary);
    map['note'] = Variable<String>(note);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ChapterOutlinesCompanion toCompanion(bool nullToAbsent) {
    return ChapterOutlinesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      chapterId: Value(chapterId),
      goal: Value(goal),
      conflict: Value(conflict),
      hook: Value(hook),
      payoff: Value(payoff),
      pov: Value(pov),
      wordBudget: Value(wordBudget),
      summary: Value(summary),
      note: Value(note),
      source: Value(source),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ChapterOutline.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterOutline(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      goal: serializer.fromJson<String>(json['goal']),
      conflict: serializer.fromJson<String>(json['conflict']),
      hook: serializer.fromJson<String>(json['hook']),
      payoff: serializer.fromJson<String>(json['payoff']),
      pov: serializer.fromJson<String>(json['pov']),
      wordBudget: serializer.fromJson<int>(json['wordBudget']),
      summary: serializer.fromJson<String>(json['summary']),
      note: serializer.fromJson<String>(json['note']),
      source: serializer.fromJson<String>(json['source']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'chapterId': serializer.toJson<int>(chapterId),
      'goal': serializer.toJson<String>(goal),
      'conflict': serializer.toJson<String>(conflict),
      'hook': serializer.toJson<String>(hook),
      'payoff': serializer.toJson<String>(payoff),
      'pov': serializer.toJson<String>(pov),
      'wordBudget': serializer.toJson<int>(wordBudget),
      'summary': serializer.toJson<String>(summary),
      'note': serializer.toJson<String>(note),
      'source': serializer.toJson<String>(source),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ChapterOutline copyWith(
          {int? id,
          int? projectId,
          int? chapterId,
          String? goal,
          String? conflict,
          String? hook,
          String? payoff,
          String? pov,
          int? wordBudget,
          String? summary,
          String? note,
          String? source,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      ChapterOutline(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        chapterId: chapterId ?? this.chapterId,
        goal: goal ?? this.goal,
        conflict: conflict ?? this.conflict,
        hook: hook ?? this.hook,
        payoff: payoff ?? this.payoff,
        pov: pov ?? this.pov,
        wordBudget: wordBudget ?? this.wordBudget,
        summary: summary ?? this.summary,
        note: note ?? this.note,
        source: source ?? this.source,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  ChapterOutline copyWithCompanion(ChapterOutlinesCompanion data) {
    return ChapterOutline(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      goal: data.goal.present ? data.goal.value : this.goal,
      conflict: data.conflict.present ? data.conflict.value : this.conflict,
      hook: data.hook.present ? data.hook.value : this.hook,
      payoff: data.payoff.present ? data.payoff.value : this.payoff,
      pov: data.pov.present ? data.pov.value : this.pov,
      wordBudget:
          data.wordBudget.present ? data.wordBudget.value : this.wordBudget,
      summary: data.summary.present ? data.summary.value : this.summary,
      note: data.note.present ? data.note.value : this.note,
      source: data.source.present ? data.source.value : this.source,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterOutline(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('goal: $goal, ')
          ..write('conflict: $conflict, ')
          ..write('hook: $hook, ')
          ..write('payoff: $payoff, ')
          ..write('pov: $pov, ')
          ..write('wordBudget: $wordBudget, ')
          ..write('summary: $summary, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, chapterId, goal, conflict,
      hook, payoff, pov, wordBudget, summary, note, source, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterOutline &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.chapterId == this.chapterId &&
          other.goal == this.goal &&
          other.conflict == this.conflict &&
          other.hook == this.hook &&
          other.payoff == this.payoff &&
          other.pov == this.pov &&
          other.wordBudget == this.wordBudget &&
          other.summary == this.summary &&
          other.note == this.note &&
          other.source == this.source &&
          other.updatedAt == this.updatedAt);
}

class ChapterOutlinesCompanion extends UpdateCompanion<ChapterOutline> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> chapterId;
  final Value<String> goal;
  final Value<String> conflict;
  final Value<String> hook;
  final Value<String> payoff;
  final Value<String> pov;
  final Value<int> wordBudget;
  final Value<String> summary;
  final Value<String> note;
  final Value<String> source;
  final Value<DateTime?> updatedAt;
  const ChapterOutlinesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.goal = const Value.absent(),
    this.conflict = const Value.absent(),
    this.hook = const Value.absent(),
    this.payoff = const Value.absent(),
    this.pov = const Value.absent(),
    this.wordBudget = const Value.absent(),
    this.summary = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChapterOutlinesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int chapterId,
    this.goal = const Value.absent(),
    this.conflict = const Value.absent(),
    this.hook = const Value.absent(),
    this.payoff = const Value.absent(),
    this.pov = const Value.absent(),
    this.wordBudget = const Value.absent(),
    this.summary = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        chapterId = Value(chapterId);
  static Insertable<ChapterOutline> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? chapterId,
    Expression<String>? goal,
    Expression<String>? conflict,
    Expression<String>? hook,
    Expression<String>? payoff,
    Expression<String>? pov,
    Expression<int>? wordBudget,
    Expression<String>? summary,
    Expression<String>? note,
    Expression<String>? source,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (goal != null) 'goal': goal,
      if (conflict != null) 'conflict': conflict,
      if (hook != null) 'hook': hook,
      if (payoff != null) 'payoff': payoff,
      if (pov != null) 'pov': pov,
      if (wordBudget != null) 'word_budget': wordBudget,
      if (summary != null) 'summary': summary,
      if (note != null) 'note': note,
      if (source != null) 'source': source,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChapterOutlinesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? chapterId,
      Value<String>? goal,
      Value<String>? conflict,
      Value<String>? hook,
      Value<String>? payoff,
      Value<String>? pov,
      Value<int>? wordBudget,
      Value<String>? summary,
      Value<String>? note,
      Value<String>? source,
      Value<DateTime?>? updatedAt}) {
    return ChapterOutlinesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      chapterId: chapterId ?? this.chapterId,
      goal: goal ?? this.goal,
      conflict: conflict ?? this.conflict,
      hook: hook ?? this.hook,
      payoff: payoff ?? this.payoff,
      pov: pov ?? this.pov,
      wordBudget: wordBudget ?? this.wordBudget,
      summary: summary ?? this.summary,
      note: note ?? this.note,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (conflict.present) {
      map['conflict'] = Variable<String>(conflict.value);
    }
    if (hook.present) {
      map['hook'] = Variable<String>(hook.value);
    }
    if (payoff.present) {
      map['payoff'] = Variable<String>(payoff.value);
    }
    if (pov.present) {
      map['pov'] = Variable<String>(pov.value);
    }
    if (wordBudget.present) {
      map['word_budget'] = Variable<int>(wordBudget.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterOutlinesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('goal: $goal, ')
          ..write('conflict: $conflict, ')
          ..write('hook: $hook, ')
          ..write('payoff: $payoff, ')
          ..write('pov: $pov, ')
          ..write('wordBudget: $wordBudget, ')
          ..write('summary: $summary, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $VolumesTable extends Volumes with TableInfo<$VolumesTable, Volume> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VolumesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
      'index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
      'goal', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('planned'));
  static const VerificationMeta _wordBudgetMeta =
      const VerificationMeta('wordBudget');
  @override
  late final GeneratedColumn<int> wordBudget = GeneratedColumn<int>(
      'word_budget', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _expectedChaptersMinMeta =
      const VerificationMeta('expectedChaptersMin');
  @override
  late final GeneratedColumn<int> expectedChaptersMin = GeneratedColumn<int>(
      'expected_chapters_min', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _expectedChaptersMaxMeta =
      const VerificationMeta('expectedChaptersMax');
  @override
  late final GeneratedColumn<int> expectedChaptersMax = GeneratedColumn<int>(
      'expected_chapters_max', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _realmSpanMeta =
      const VerificationMeta('realmSpan');
  @override
  late final GeneratedColumn<String> realmSpan = GeneratedColumn<String>(
      'realm_span', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        index,
        title,
        goal,
        summary,
        status,
        wordBudget,
        expectedChaptersMin,
        expectedChaptersMax,
        realmSpan,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'volumes';
  @override
  VerificationContext validateIntegrity(Insertable<Volume> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
          _indexMeta, index.isAcceptableOrUnknown(data['index']!, _indexMeta));
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('goal')) {
      context.handle(
          _goalMeta, goal.isAcceptableOrUnknown(data['goal']!, _goalMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('word_budget')) {
      context.handle(
          _wordBudgetMeta,
          wordBudget.isAcceptableOrUnknown(
              data['word_budget']!, _wordBudgetMeta));
    }
    if (data.containsKey('expected_chapters_min')) {
      context.handle(
          _expectedChaptersMinMeta,
          expectedChaptersMin.isAcceptableOrUnknown(
              data['expected_chapters_min']!, _expectedChaptersMinMeta));
    }
    if (data.containsKey('expected_chapters_max')) {
      context.handle(
          _expectedChaptersMaxMeta,
          expectedChaptersMax.isAcceptableOrUnknown(
              data['expected_chapters_max']!, _expectedChaptersMaxMeta));
    }
    if (data.containsKey('realm_span')) {
      context.handle(_realmSpanMeta,
          realmSpan.isAcceptableOrUnknown(data['realm_span']!, _realmSpanMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {projectId, index},
      ];
  @override
  Volume map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Volume(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      index: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}index'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      goal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      wordBudget: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_budget'])!,
      expectedChaptersMin: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}expected_chapters_min'])!,
      expectedChaptersMax: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}expected_chapters_max'])!,
      realmSpan: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}realm_span'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $VolumesTable createAlias(String alias) {
    return $VolumesTable(attachedDatabase, alias);
  }
}

class Volume extends DataClass implements Insertable<Volume> {
  final int id;
  final int projectId;

  /// 卷序（从 1 开始）
  final int index;
  final String title;

  /// 这一卷要完成什么（主角从 A 到 B、拿到什么、失去什么）
  final String goal;

  /// 卷概要：可以是手写，也可以从本卷各章概要汇总回填
  final String summary;

  /// planned = 只排了，writing = 在写，done = 写完
  final String status;

  /// 本卷字数预算，0 = 不定
  final int wordBudget;

  /// 预期章数区间（0 = 没定）。网文一卷通常 25–30 章，写偏了能一眼看出来。
  final int expectedChaptersMin;
  final int expectedChaptersMax;

  /// 境界跃迁，例：蕴灵 → 铭印。自由文本，不建枚举（每个作者的体系都不一样）。
  final String realmSpan;
  final DateTime? updatedAt;
  const Volume(
      {required this.id,
      required this.projectId,
      required this.index,
      required this.title,
      required this.goal,
      required this.summary,
      required this.status,
      required this.wordBudget,
      required this.expectedChaptersMin,
      required this.expectedChaptersMax,
      required this.realmSpan,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['index'] = Variable<int>(index);
    map['title'] = Variable<String>(title);
    map['goal'] = Variable<String>(goal);
    map['summary'] = Variable<String>(summary);
    map['status'] = Variable<String>(status);
    map['word_budget'] = Variable<int>(wordBudget);
    map['expected_chapters_min'] = Variable<int>(expectedChaptersMin);
    map['expected_chapters_max'] = Variable<int>(expectedChaptersMax);
    map['realm_span'] = Variable<String>(realmSpan);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  VolumesCompanion toCompanion(bool nullToAbsent) {
    return VolumesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      index: Value(index),
      title: Value(title),
      goal: Value(goal),
      summary: Value(summary),
      status: Value(status),
      wordBudget: Value(wordBudget),
      expectedChaptersMin: Value(expectedChaptersMin),
      expectedChaptersMax: Value(expectedChaptersMax),
      realmSpan: Value(realmSpan),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Volume.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Volume(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      index: serializer.fromJson<int>(json['index']),
      title: serializer.fromJson<String>(json['title']),
      goal: serializer.fromJson<String>(json['goal']),
      summary: serializer.fromJson<String>(json['summary']),
      status: serializer.fromJson<String>(json['status']),
      wordBudget: serializer.fromJson<int>(json['wordBudget']),
      expectedChaptersMin:
          serializer.fromJson<int>(json['expectedChaptersMin']),
      expectedChaptersMax:
          serializer.fromJson<int>(json['expectedChaptersMax']),
      realmSpan: serializer.fromJson<String>(json['realmSpan']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'index': serializer.toJson<int>(index),
      'title': serializer.toJson<String>(title),
      'goal': serializer.toJson<String>(goal),
      'summary': serializer.toJson<String>(summary),
      'status': serializer.toJson<String>(status),
      'wordBudget': serializer.toJson<int>(wordBudget),
      'expectedChaptersMin': serializer.toJson<int>(expectedChaptersMin),
      'expectedChaptersMax': serializer.toJson<int>(expectedChaptersMax),
      'realmSpan': serializer.toJson<String>(realmSpan),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Volume copyWith(
          {int? id,
          int? projectId,
          int? index,
          String? title,
          String? goal,
          String? summary,
          String? status,
          int? wordBudget,
          int? expectedChaptersMin,
          int? expectedChaptersMax,
          String? realmSpan,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      Volume(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        index: index ?? this.index,
        title: title ?? this.title,
        goal: goal ?? this.goal,
        summary: summary ?? this.summary,
        status: status ?? this.status,
        wordBudget: wordBudget ?? this.wordBudget,
        expectedChaptersMin: expectedChaptersMin ?? this.expectedChaptersMin,
        expectedChaptersMax: expectedChaptersMax ?? this.expectedChaptersMax,
        realmSpan: realmSpan ?? this.realmSpan,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  Volume copyWithCompanion(VolumesCompanion data) {
    return Volume(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      index: data.index.present ? data.index.value : this.index,
      title: data.title.present ? data.title.value : this.title,
      goal: data.goal.present ? data.goal.value : this.goal,
      summary: data.summary.present ? data.summary.value : this.summary,
      status: data.status.present ? data.status.value : this.status,
      wordBudget:
          data.wordBudget.present ? data.wordBudget.value : this.wordBudget,
      expectedChaptersMin: data.expectedChaptersMin.present
          ? data.expectedChaptersMin.value
          : this.expectedChaptersMin,
      expectedChaptersMax: data.expectedChaptersMax.present
          ? data.expectedChaptersMax.value
          : this.expectedChaptersMax,
      realmSpan: data.realmSpan.present ? data.realmSpan.value : this.realmSpan,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Volume(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('goal: $goal, ')
          ..write('summary: $summary, ')
          ..write('status: $status, ')
          ..write('wordBudget: $wordBudget, ')
          ..write('expectedChaptersMin: $expectedChaptersMin, ')
          ..write('expectedChaptersMax: $expectedChaptersMax, ')
          ..write('realmSpan: $realmSpan, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      projectId,
      index,
      title,
      goal,
      summary,
      status,
      wordBudget,
      expectedChaptersMin,
      expectedChaptersMax,
      realmSpan,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Volume &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.index == this.index &&
          other.title == this.title &&
          other.goal == this.goal &&
          other.summary == this.summary &&
          other.status == this.status &&
          other.wordBudget == this.wordBudget &&
          other.expectedChaptersMin == this.expectedChaptersMin &&
          other.expectedChaptersMax == this.expectedChaptersMax &&
          other.realmSpan == this.realmSpan &&
          other.updatedAt == this.updatedAt);
}

class VolumesCompanion extends UpdateCompanion<Volume> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> index;
  final Value<String> title;
  final Value<String> goal;
  final Value<String> summary;
  final Value<String> status;
  final Value<int> wordBudget;
  final Value<int> expectedChaptersMin;
  final Value<int> expectedChaptersMax;
  final Value<String> realmSpan;
  final Value<DateTime?> updatedAt;
  const VolumesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.index = const Value.absent(),
    this.title = const Value.absent(),
    this.goal = const Value.absent(),
    this.summary = const Value.absent(),
    this.status = const Value.absent(),
    this.wordBudget = const Value.absent(),
    this.expectedChaptersMin = const Value.absent(),
    this.expectedChaptersMax = const Value.absent(),
    this.realmSpan = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  VolumesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int index,
    this.title = const Value.absent(),
    this.goal = const Value.absent(),
    this.summary = const Value.absent(),
    this.status = const Value.absent(),
    this.wordBudget = const Value.absent(),
    this.expectedChaptersMin = const Value.absent(),
    this.expectedChaptersMax = const Value.absent(),
    this.realmSpan = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : projectId = Value(projectId),
        index = Value(index);
  static Insertable<Volume> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? index,
    Expression<String>? title,
    Expression<String>? goal,
    Expression<String>? summary,
    Expression<String>? status,
    Expression<int>? wordBudget,
    Expression<int>? expectedChaptersMin,
    Expression<int>? expectedChaptersMax,
    Expression<String>? realmSpan,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (index != null) 'index': index,
      if (title != null) 'title': title,
      if (goal != null) 'goal': goal,
      if (summary != null) 'summary': summary,
      if (status != null) 'status': status,
      if (wordBudget != null) 'word_budget': wordBudget,
      if (expectedChaptersMin != null)
        'expected_chapters_min': expectedChaptersMin,
      if (expectedChaptersMax != null)
        'expected_chapters_max': expectedChaptersMax,
      if (realmSpan != null) 'realm_span': realmSpan,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  VolumesCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<int>? index,
      Value<String>? title,
      Value<String>? goal,
      Value<String>? summary,
      Value<String>? status,
      Value<int>? wordBudget,
      Value<int>? expectedChaptersMin,
      Value<int>? expectedChaptersMax,
      Value<String>? realmSpan,
      Value<DateTime?>? updatedAt}) {
    return VolumesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      index: index ?? this.index,
      title: title ?? this.title,
      goal: goal ?? this.goal,
      summary: summary ?? this.summary,
      status: status ?? this.status,
      wordBudget: wordBudget ?? this.wordBudget,
      expectedChaptersMin: expectedChaptersMin ?? this.expectedChaptersMin,
      expectedChaptersMax: expectedChaptersMax ?? this.expectedChaptersMax,
      realmSpan: realmSpan ?? this.realmSpan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (wordBudget.present) {
      map['word_budget'] = Variable<int>(wordBudget.value);
    }
    if (expectedChaptersMin.present) {
      map['expected_chapters_min'] = Variable<int>(expectedChaptersMin.value);
    }
    if (expectedChaptersMax.present) {
      map['expected_chapters_max'] = Variable<int>(expectedChaptersMax.value);
    }
    if (realmSpan.present) {
      map['realm_span'] = Variable<String>(realmSpan.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VolumesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('index: $index, ')
          ..write('title: $title, ')
          ..write('goal: $goal, ')
          ..write('summary: $summary, ')
          ..write('status: $status, ')
          ..write('wordBudget: $wordBudget, ')
          ..write('expectedChaptersMin: $expectedChaptersMin, ')
          ..write('expectedChaptersMax: $expectedChaptersMax, ')
          ..write('realmSpan: $realmSpan, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookPlansTable extends BookPlans
    with TableInfo<$BookPlansTable, BookPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _projectIdMeta =
      const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
      'project_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _loglineMeta =
      const VerificationMeta('logline');
  @override
  late final GeneratedColumn<String> logline = GeneratedColumn<String>(
      'logline', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
      'theme', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _premiseMeta =
      const VerificationMeta('premise');
  @override
  late final GeneratedColumn<String> premise = GeneratedColumn<String>(
      'premise', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _mainArcMeta =
      const VerificationMeta('mainArc');
  @override
  late final GeneratedColumn<String> mainArc = GeneratedColumn<String>(
      'main_arc', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _endingMeta = const VerificationMeta('ending');
  @override
  late final GeneratedColumn<String> ending = GeneratedColumn<String>(
      'ending', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _toneMeta = const VerificationMeta('tone');
  @override
  late final GeneratedColumn<String> tone = GeneratedColumn<String>(
      'tone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        projectId,
        logline,
        theme,
        premise,
        mainArc,
        ending,
        tone,
        notes,
        source,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_plans';
  @override
  VerificationContext validateIntegrity(Insertable<BookPlan> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta,
          projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('logline')) {
      context.handle(_loglineMeta,
          logline.isAcceptableOrUnknown(data['logline']!, _loglineMeta));
    }
    if (data.containsKey('theme')) {
      context.handle(
          _themeMeta, theme.isAcceptableOrUnknown(data['theme']!, _themeMeta));
    }
    if (data.containsKey('premise')) {
      context.handle(_premiseMeta,
          premise.isAcceptableOrUnknown(data['premise']!, _premiseMeta));
    }
    if (data.containsKey('main_arc')) {
      context.handle(_mainArcMeta,
          mainArc.isAcceptableOrUnknown(data['main_arc']!, _mainArcMeta));
    }
    if (data.containsKey('ending')) {
      context.handle(_endingMeta,
          ending.isAcceptableOrUnknown(data['ending']!, _endingMeta));
    }
    if (data.containsKey('tone')) {
      context.handle(
          _toneMeta, tone.isAcceptableOrUnknown(data['tone']!, _toneMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {projectId},
      ];
  @override
  BookPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookPlan(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}project_id'])!,
      logline: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logline'])!,
      theme: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme'])!,
      premise: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}premise'])!,
      mainArc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}main_arc'])!,
      ending: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ending'])!,
      tone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tone'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $BookPlansTable createAlias(String alias) {
    return $BookPlansTable(attachedDatabase, alias);
  }
}

class BookPlan extends DataClass implements Insertable<BookPlan> {
  final int id;
  final int projectId;

  /// 一句话故事：这本书到底讲什么（卖给编辑的那句）
  final String logline;

  /// 主题：想说的道理，读者合上书之后剩下的那句
  final String theme;

  /// 设定底色：世界观/时代/规则里最容易写崩的那一条
  final String premise;

  /// 主线：主角从哪儿走到哪儿，中间最大的那根弦
  final String mainArc;

  /// 结局：终点是什么，用来判断每一章是不是在往那儿走
  final String ending;

  /// 基调：爽、虐、悬、暖……给全书定个口味
  final String tone;

  /// 其他约束：篇幅、读者、参考书、忌讳
  final String notes;

  /// manual = 作者手写；digest = 从正文/卷概要汇总生成
  final String source;
  final DateTime? updatedAt;
  const BookPlan(
      {required this.id,
      required this.projectId,
      required this.logline,
      required this.theme,
      required this.premise,
      required this.mainArc,
      required this.ending,
      required this.tone,
      required this.notes,
      required this.source,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['logline'] = Variable<String>(logline);
    map['theme'] = Variable<String>(theme);
    map['premise'] = Variable<String>(premise);
    map['main_arc'] = Variable<String>(mainArc);
    map['ending'] = Variable<String>(ending);
    map['tone'] = Variable<String>(tone);
    map['notes'] = Variable<String>(notes);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  BookPlansCompanion toCompanion(bool nullToAbsent) {
    return BookPlansCompanion(
      id: Value(id),
      projectId: Value(projectId),
      logline: Value(logline),
      theme: Value(theme),
      premise: Value(premise),
      mainArc: Value(mainArc),
      ending: Value(ending),
      tone: Value(tone),
      notes: Value(notes),
      source: Value(source),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory BookPlan.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookPlan(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      logline: serializer.fromJson<String>(json['logline']),
      theme: serializer.fromJson<String>(json['theme']),
      premise: serializer.fromJson<String>(json['premise']),
      mainArc: serializer.fromJson<String>(json['mainArc']),
      ending: serializer.fromJson<String>(json['ending']),
      tone: serializer.fromJson<String>(json['tone']),
      notes: serializer.fromJson<String>(json['notes']),
      source: serializer.fromJson<String>(json['source']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'logline': serializer.toJson<String>(logline),
      'theme': serializer.toJson<String>(theme),
      'premise': serializer.toJson<String>(premise),
      'mainArc': serializer.toJson<String>(mainArc),
      'ending': serializer.toJson<String>(ending),
      'tone': serializer.toJson<String>(tone),
      'notes': serializer.toJson<String>(notes),
      'source': serializer.toJson<String>(source),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  BookPlan copyWith(
          {int? id,
          int? projectId,
          String? logline,
          String? theme,
          String? premise,
          String? mainArc,
          String? ending,
          String? tone,
          String? notes,
          String? source,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      BookPlan(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        logline: logline ?? this.logline,
        theme: theme ?? this.theme,
        premise: premise ?? this.premise,
        mainArc: mainArc ?? this.mainArc,
        ending: ending ?? this.ending,
        tone: tone ?? this.tone,
        notes: notes ?? this.notes,
        source: source ?? this.source,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  BookPlan copyWithCompanion(BookPlansCompanion data) {
    return BookPlan(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      logline: data.logline.present ? data.logline.value : this.logline,
      theme: data.theme.present ? data.theme.value : this.theme,
      premise: data.premise.present ? data.premise.value : this.premise,
      mainArc: data.mainArc.present ? data.mainArc.value : this.mainArc,
      ending: data.ending.present ? data.ending.value : this.ending,
      tone: data.tone.present ? data.tone.value : this.tone,
      notes: data.notes.present ? data.notes.value : this.notes,
      source: data.source.present ? data.source.value : this.source,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookPlan(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('logline: $logline, ')
          ..write('theme: $theme, ')
          ..write('premise: $premise, ')
          ..write('mainArc: $mainArc, ')
          ..write('ending: $ending, ')
          ..write('tone: $tone, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, logline, theme, premise,
      mainArc, ending, tone, notes, source, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookPlan &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.logline == this.logline &&
          other.theme == this.theme &&
          other.premise == this.premise &&
          other.mainArc == this.mainArc &&
          other.ending == this.ending &&
          other.tone == this.tone &&
          other.notes == this.notes &&
          other.source == this.source &&
          other.updatedAt == this.updatedAt);
}

class BookPlansCompanion extends UpdateCompanion<BookPlan> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> logline;
  final Value<String> theme;
  final Value<String> premise;
  final Value<String> mainArc;
  final Value<String> ending;
  final Value<String> tone;
  final Value<String> notes;
  final Value<String> source;
  final Value<DateTime?> updatedAt;
  const BookPlansCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.logline = const Value.absent(),
    this.theme = const Value.absent(),
    this.premise = const Value.absent(),
    this.mainArc = const Value.absent(),
    this.ending = const Value.absent(),
    this.tone = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookPlansCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    this.logline = const Value.absent(),
    this.theme = const Value.absent(),
    this.premise = const Value.absent(),
    this.mainArc = const Value.absent(),
    this.ending = const Value.absent(),
    this.tone = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : projectId = Value(projectId);
  static Insertable<BookPlan> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? logline,
    Expression<String>? theme,
    Expression<String>? premise,
    Expression<String>? mainArc,
    Expression<String>? ending,
    Expression<String>? tone,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (logline != null) 'logline': logline,
      if (theme != null) 'theme': theme,
      if (premise != null) 'premise': premise,
      if (mainArc != null) 'main_arc': mainArc,
      if (ending != null) 'ending': ending,
      if (tone != null) 'tone': tone,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookPlansCompanion copyWith(
      {Value<int>? id,
      Value<int>? projectId,
      Value<String>? logline,
      Value<String>? theme,
      Value<String>? premise,
      Value<String>? mainArc,
      Value<String>? ending,
      Value<String>? tone,
      Value<String>? notes,
      Value<String>? source,
      Value<DateTime?>? updatedAt}) {
    return BookPlansCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      logline: logline ?? this.logline,
      theme: theme ?? this.theme,
      premise: premise ?? this.premise,
      mainArc: mainArc ?? this.mainArc,
      ending: ending ?? this.ending,
      tone: tone ?? this.tone,
      notes: notes ?? this.notes,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (logline.present) {
      map['logline'] = Variable<String>(logline.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (premise.present) {
      map['premise'] = Variable<String>(premise.value);
    }
    if (mainArc.present) {
      map['main_arc'] = Variable<String>(mainArc.value);
    }
    if (ending.present) {
      map['ending'] = Variable<String>(ending.value);
    }
    if (tone.present) {
      map['tone'] = Variable<String>(tone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookPlansCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('logline: $logline, ')
          ..write('theme: $theme, ')
          ..write('premise: $premise, ')
          ..write('mainArc: $mainArc, ')
          ..write('ending: $ending, ')
          ..write('tone: $tone, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $EntitiesTable entities = $EntitiesTable(this);
  late final $RelationsTable relations = $RelationsTable(this);
  late final $MentionsTable mentions = $MentionsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $ForeshadowsTable foreshadows = $ForeshadowsTable(this);
  late final $ParagraphsTable paragraphs = $ParagraphsTable(this);
  late final $ProjectTombstonesTable projectTombstones =
      $ProjectTombstonesTable(this);
  late final $SyncMarksTable syncMarks = $SyncMarksTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ScenesTable scenes = $ScenesTable(this);
  late final $ChapterVersionsTable chapterVersions =
      $ChapterVersionsTable(this);
  late final $ReviewIssuesTable reviewIssues = $ReviewIssuesTable(this);
  late final $ExtractionCandidatesTable extractionCandidates =
      $ExtractionCandidatesTable(this);
  late final $DailyWordsTable dailyWords = $DailyWordsTable(this);
  late final $PlotlinesTable plotlines = $PlotlinesTable(this);
  late final $PlotlineBeatsTable plotlineBeats = $PlotlineBeatsTable(this);
  late final $EntityFactsTable entityFacts = $EntityFactsTable(this);
  late final $ChapterOutlinesTable chapterOutlines =
      $ChapterOutlinesTable(this);
  late final $VolumesTable volumes = $VolumesTable(this);
  late final $BookPlansTable bookPlans = $BookPlansTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        projects,
        chapters,
        entities,
        relations,
        mentions,
        events,
        foreshadows,
        paragraphs,
        projectTombstones,
        syncMarks,
        settings,
        scenes,
        chapterVersions,
        reviewIssues,
        extractionCandidates,
        dailyWords,
        plotlines,
        plotlineBeats,
        entityFacts,
        chapterOutlines,
        volumes,
        bookPlans
      ];
}

typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  required String title,
  Value<String> genre,
  Value<String> synopsis,
  Value<int> wordGoal,
  Value<int> dailyGoal,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  Value<String?> syncId,
  Value<String> title,
  Value<String> genre,
  Value<String> synopsis,
  Value<int> wordGoal,
  Value<int> dailyGoal,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
});

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get synopsis => $composableBuilder(
      column: $table.synopsis, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordGoal => $composableBuilder(
      column: $table.wordGoal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyGoal => $composableBuilder(
      column: $table.dailyGoal, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get synopsis => $composableBuilder(
      column: $table.synopsis, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordGoal => $composableBuilder(
      column: $table.wordGoal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyGoal => $composableBuilder(
      column: $table.dailyGoal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<int> get wordGoal =>
      $composableBuilder(column: $table.wordGoal, builder: (column) => column);

  GeneratedColumn<int> get dailyGoal =>
      $composableBuilder(column: $table.dailyGoal, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ProjectsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProjectsTable,
    Project,
    $$ProjectsTableFilterComposer,
    $$ProjectsTableOrderingComposer,
    $$ProjectsTableAnnotationComposer,
    $$ProjectsTableCreateCompanionBuilder,
    $$ProjectsTableUpdateCompanionBuilder,
    (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
    Project,
    PrefetchHooks Function()> {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> genre = const Value.absent(),
            Value<String> synopsis = const Value.absent(),
            Value<int> wordGoal = const Value.absent(),
            Value<int> dailyGoal = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              ProjectsCompanion(
            id: id,
            syncId: syncId,
            title: title,
            genre: genre,
            synopsis: synopsis,
            wordGoal: wordGoal,
            dailyGoal: dailyGoal,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> syncId = const Value.absent(),
            required String title,
            Value<String> genre = const Value.absent(),
            Value<String> synopsis = const Value.absent(),
            Value<int> wordGoal = const Value.absent(),
            Value<int> dailyGoal = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              ProjectsCompanion.insert(
            id: id,
            syncId: syncId,
            title: title,
            genre: genre,
            synopsis: synopsis,
            wordGoal: wordGoal,
            dailyGoal: dailyGoal,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProjectsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProjectsTable,
    Project,
    $$ProjectsTableFilterComposer,
    $$ProjectsTableOrderingComposer,
    $$ProjectsTableAnnotationComposer,
    $$ProjectsTableCreateCompanionBuilder,
    $$ProjectsTableUpdateCompanionBuilder,
    (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
    Project,
    PrefetchHooks Function()>;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  required int projectId,
  required int index,
  Value<String> title,
  Value<String> body,
  Value<String> status,
  Value<int> wordCount,
  Value<String> note,
  Value<int?> volumeId,
  Value<DateTime> updatedAt,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> index,
  Value<String> title,
  Value<String> body,
  Value<String> status,
  Value<int> wordCount,
  Value<String> note,
  Value<int?> volumeId,
  Value<DateTime> updatedAt,
});

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get volumeId => $composableBuilder(
      column: $table.volumeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get volumeId => $composableBuilder(
      column: $table.volumeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get volumeId =>
      $composableBuilder(column: $table.volumeId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ChaptersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, BaseReferences<_$AppDatabase, $ChaptersTable, Chapter>),
    Chapter,
    PrefetchHooks Function()> {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> index = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> wordCount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int?> volumeId = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ChaptersCompanion(
            id: id,
            projectId: projectId,
            index: index,
            title: title,
            body: body,
            status: status,
            wordCount: wordCount,
            note: note,
            volumeId: volumeId,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int index,
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> wordCount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int?> volumeId = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ChaptersCompanion.insert(
            id: id,
            projectId: projectId,
            index: index,
            title: title,
            body: body,
            status: status,
            wordCount: wordCount,
            note: note,
            volumeId: volumeId,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChaptersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, BaseReferences<_$AppDatabase, $ChaptersTable, Chapter>),
    Chapter,
    PrefetchHooks Function()>;
typedef $$EntitiesTableCreateCompanionBuilder = EntitiesCompanion Function({
  Value<int> id,
  required int projectId,
  Value<String> kind,
  required String name,
  Value<String> aliases,
  Value<String> summary,
  Value<int> importance,
  Value<String> status,
  Value<int?> deathChapter,
  Value<String> tags,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$EntitiesTableUpdateCompanionBuilder = EntitiesCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<String> kind,
  Value<String> name,
  Value<String> aliases,
  Value<String> summary,
  Value<int> importance,
  Value<String> status,
  Value<int?> deathChapter,
  Value<String> tags,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$EntitiesTableFilterComposer
    extends Composer<_$AppDatabase, $EntitiesTable> {
  $$EntitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aliases => $composableBuilder(
      column: $table.aliases, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deathChapter => $composableBuilder(
      column: $table.deathChapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$EntitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntitiesTable> {
  $$EntitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aliases => $composableBuilder(
      column: $table.aliases, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deathChapter => $composableBuilder(
      column: $table.deathChapter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$EntitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntitiesTable> {
  $$EntitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get aliases =>
      $composableBuilder(column: $table.aliases, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get deathChapter => $composableBuilder(
      column: $table.deathChapter, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EntitiesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EntitiesTable,
    Entity,
    $$EntitiesTableFilterComposer,
    $$EntitiesTableOrderingComposer,
    $$EntitiesTableAnnotationComposer,
    $$EntitiesTableCreateCompanionBuilder,
    $$EntitiesTableUpdateCompanionBuilder,
    (Entity, BaseReferences<_$AppDatabase, $EntitiesTable, Entity>),
    Entity,
    PrefetchHooks Function()> {
  $$EntitiesTableTableManager(_$AppDatabase db, $EntitiesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> aliases = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<int> importance = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> deathChapter = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              EntitiesCompanion(
            id: id,
            projectId: projectId,
            kind: kind,
            name: name,
            aliases: aliases,
            summary: summary,
            importance: importance,
            status: status,
            deathChapter: deathChapter,
            tags: tags,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            Value<String> kind = const Value.absent(),
            required String name,
            Value<String> aliases = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<int> importance = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> deathChapter = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              EntitiesCompanion.insert(
            id: id,
            projectId: projectId,
            kind: kind,
            name: name,
            aliases: aliases,
            summary: summary,
            importance: importance,
            status: status,
            deathChapter: deathChapter,
            tags: tags,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EntitiesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EntitiesTable,
    Entity,
    $$EntitiesTableFilterComposer,
    $$EntitiesTableOrderingComposer,
    $$EntitiesTableAnnotationComposer,
    $$EntitiesTableCreateCompanionBuilder,
    $$EntitiesTableUpdateCompanionBuilder,
    (Entity, BaseReferences<_$AppDatabase, $EntitiesTable, Entity>),
    Entity,
    PrefetchHooks Function()>;
typedef $$RelationsTableCreateCompanionBuilder = RelationsCompanion Function({
  Value<int> id,
  required int projectId,
  required int fromId,
  required int toId,
  Value<String> kind,
  Value<int> strength,
  Value<String> note,
  Value<int> validFrom,
  Value<int?> validTo,
  Value<DateTime> updatedAt,
});
typedef $$RelationsTableUpdateCompanionBuilder = RelationsCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> fromId,
  Value<int> toId,
  Value<String> kind,
  Value<int> strength,
  Value<String> note,
  Value<int> validFrom,
  Value<int?> validTo,
  Value<DateTime> updatedAt,
});

class $$RelationsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fromId => $composableBuilder(
      column: $table.fromId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get toId => $composableBuilder(
      column: $table.toId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get strength => $composableBuilder(
      column: $table.strength, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get validFrom => $composableBuilder(
      column: $table.validFrom, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get validTo => $composableBuilder(
      column: $table.validTo, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RelationsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fromId => $composableBuilder(
      column: $table.fromId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get toId => $composableBuilder(
      column: $table.toId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get strength => $composableBuilder(
      column: $table.strength, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get validFrom => $composableBuilder(
      column: $table.validFrom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get validTo => $composableBuilder(
      column: $table.validTo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RelationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get fromId =>
      $composableBuilder(column: $table.fromId, builder: (column) => column);

  GeneratedColumn<int> get toId =>
      $composableBuilder(column: $table.toId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get validFrom =>
      $composableBuilder(column: $table.validFrom, builder: (column) => column);

  GeneratedColumn<int> get validTo =>
      $composableBuilder(column: $table.validTo, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RelationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RelationsTable,
    Relation,
    $$RelationsTableFilterComposer,
    $$RelationsTableOrderingComposer,
    $$RelationsTableAnnotationComposer,
    $$RelationsTableCreateCompanionBuilder,
    $$RelationsTableUpdateCompanionBuilder,
    (Relation, BaseReferences<_$AppDatabase, $RelationsTable, Relation>),
    Relation,
    PrefetchHooks Function()> {
  $$RelationsTableTableManager(_$AppDatabase db, $RelationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> fromId = const Value.absent(),
            Value<int> toId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> strength = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int> validFrom = const Value.absent(),
            Value<int?> validTo = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              RelationsCompanion(
            id: id,
            projectId: projectId,
            fromId: fromId,
            toId: toId,
            kind: kind,
            strength: strength,
            note: note,
            validFrom: validFrom,
            validTo: validTo,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int fromId,
            required int toId,
            Value<String> kind = const Value.absent(),
            Value<int> strength = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int> validFrom = const Value.absent(),
            Value<int?> validTo = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              RelationsCompanion.insert(
            id: id,
            projectId: projectId,
            fromId: fromId,
            toId: toId,
            kind: kind,
            strength: strength,
            note: note,
            validFrom: validFrom,
            validTo: validTo,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RelationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RelationsTable,
    Relation,
    $$RelationsTableFilterComposer,
    $$RelationsTableOrderingComposer,
    $$RelationsTableAnnotationComposer,
    $$RelationsTableCreateCompanionBuilder,
    $$RelationsTableUpdateCompanionBuilder,
    (Relation, BaseReferences<_$AppDatabase, $RelationsTable, Relation>),
    Relation,
    PrefetchHooks Function()>;
typedef $$MentionsTableCreateCompanionBuilder = MentionsCompanion Function({
  Value<int> id,
  required int chapterId,
  required int entityId,
  required int start,
  required int end,
  Value<String> surface,
});
typedef $$MentionsTableUpdateCompanionBuilder = MentionsCompanion Function({
  Value<int> id,
  Value<int> chapterId,
  Value<int> entityId,
  Value<int> start,
  Value<int> end,
  Value<String> surface,
});

class $$MentionsTableFilterComposer
    extends Composer<_$AppDatabase, $MentionsTable> {
  $$MentionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get surface => $composableBuilder(
      column: $table.surface, builder: (column) => ColumnFilters(column));
}

class $$MentionsTableOrderingComposer
    extends Composer<_$AppDatabase, $MentionsTable> {
  $$MentionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surface => $composableBuilder(
      column: $table.surface, builder: (column) => ColumnOrderings(column));
}

class $$MentionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MentionsTable> {
  $$MentionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);
}

class $$MentionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MentionsTable,
    Mention,
    $$MentionsTableFilterComposer,
    $$MentionsTableOrderingComposer,
    $$MentionsTableAnnotationComposer,
    $$MentionsTableCreateCompanionBuilder,
    $$MentionsTableUpdateCompanionBuilder,
    (Mention, BaseReferences<_$AppDatabase, $MentionsTable, Mention>),
    Mention,
    PrefetchHooks Function()> {
  $$MentionsTableTableManager(_$AppDatabase db, $MentionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MentionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MentionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MentionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<int> entityId = const Value.absent(),
            Value<int> start = const Value.absent(),
            Value<int> end = const Value.absent(),
            Value<String> surface = const Value.absent(),
          }) =>
              MentionsCompanion(
            id: id,
            chapterId: chapterId,
            entityId: entityId,
            start: start,
            end: end,
            surface: surface,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int chapterId,
            required int entityId,
            required int start,
            required int end,
            Value<String> surface = const Value.absent(),
          }) =>
              MentionsCompanion.insert(
            id: id,
            chapterId: chapterId,
            entityId: entityId,
            start: start,
            end: end,
            surface: surface,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MentionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MentionsTable,
    Mention,
    $$MentionsTableFilterComposer,
    $$MentionsTableOrderingComposer,
    $$MentionsTableAnnotationComposer,
    $$MentionsTableCreateCompanionBuilder,
    $$MentionsTableUpdateCompanionBuilder,
    (Mention, BaseReferences<_$AppDatabase, $MentionsTable, Mention>),
    Mention,
    PrefetchHooks Function()>;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  required int projectId,
  Value<int?> chapterId,
  required String title,
  Value<String> detail,
  Value<String> participants,
  Value<String> whenText,
  Value<String> kind,
  Value<int> order,
  Value<DateTime?> updatedAt,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int?> chapterId,
  Value<String> title,
  Value<String> detail,
  Value<String> participants,
  Value<String> whenText,
  Value<String> kind,
  Value<int> order,
  Value<DateTime?> updatedAt,
});

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get participants => $composableBuilder(
      column: $table.participants, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get whenText => $composableBuilder(
      column: $table.whenText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get participants => $composableBuilder(
      column: $table.participants,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get whenText => $composableBuilder(
      column: $table.whenText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get participants => $composableBuilder(
      column: $table.participants, builder: (column) => column);

  GeneratedColumn<String> get whenText =>
      $composableBuilder(column: $table.whenText, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EventsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EventsTable,
    StoryEvent,
    $$EventsTableFilterComposer,
    $$EventsTableOrderingComposer,
    $$EventsTableAnnotationComposer,
    $$EventsTableCreateCompanionBuilder,
    $$EventsTableUpdateCompanionBuilder,
    (StoryEvent, BaseReferences<_$AppDatabase, $EventsTable, StoryEvent>),
    StoryEvent,
    PrefetchHooks Function()> {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int?> chapterId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> detail = const Value.absent(),
            Value<String> participants = const Value.absent(),
            Value<String> whenText = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              EventsCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            title: title,
            detail: detail,
            participants: participants,
            whenText: whenText,
            kind: kind,
            order: order,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            Value<int?> chapterId = const Value.absent(),
            required String title,
            Value<String> detail = const Value.absent(),
            Value<String> participants = const Value.absent(),
            Value<String> whenText = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              EventsCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            title: title,
            detail: detail,
            participants: participants,
            whenText: whenText,
            kind: kind,
            order: order,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EventsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EventsTable,
    StoryEvent,
    $$EventsTableFilterComposer,
    $$EventsTableOrderingComposer,
    $$EventsTableAnnotationComposer,
    $$EventsTableCreateCompanionBuilder,
    $$EventsTableUpdateCompanionBuilder,
    (StoryEvent, BaseReferences<_$AppDatabase, $EventsTable, StoryEvent>),
    StoryEvent,
    PrefetchHooks Function()>;
typedef $$ForeshadowsTableCreateCompanionBuilder = ForeshadowsCompanion
    Function({
  Value<int> id,
  required int projectId,
  required String hook,
  Value<int> plantedChapter,
  Value<int?> resolvedChapter,
  Value<String> status,
  Value<String> note,
  Value<DateTime?> updatedAt,
});
typedef $$ForeshadowsTableUpdateCompanionBuilder = ForeshadowsCompanion
    Function({
  Value<int> id,
  Value<int> projectId,
  Value<String> hook,
  Value<int> plantedChapter,
  Value<int?> resolvedChapter,
  Value<String> status,
  Value<String> note,
  Value<DateTime?> updatedAt,
});

class $$ForeshadowsTableFilterComposer
    extends Composer<_$AppDatabase, $ForeshadowsTable> {
  $$ForeshadowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hook => $composableBuilder(
      column: $table.hook, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plantedChapter => $composableBuilder(
      column: $table.plantedChapter,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get resolvedChapter => $composableBuilder(
      column: $table.resolvedChapter,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ForeshadowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ForeshadowsTable> {
  $$ForeshadowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hook => $composableBuilder(
      column: $table.hook, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plantedChapter => $composableBuilder(
      column: $table.plantedChapter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get resolvedChapter => $composableBuilder(
      column: $table.resolvedChapter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ForeshadowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ForeshadowsTable> {
  $$ForeshadowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get hook =>
      $composableBuilder(column: $table.hook, builder: (column) => column);

  GeneratedColumn<int> get plantedChapter => $composableBuilder(
      column: $table.plantedChapter, builder: (column) => column);

  GeneratedColumn<int> get resolvedChapter => $composableBuilder(
      column: $table.resolvedChapter, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ForeshadowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ForeshadowsTable,
    Foreshadow,
    $$ForeshadowsTableFilterComposer,
    $$ForeshadowsTableOrderingComposer,
    $$ForeshadowsTableAnnotationComposer,
    $$ForeshadowsTableCreateCompanionBuilder,
    $$ForeshadowsTableUpdateCompanionBuilder,
    (Foreshadow, BaseReferences<_$AppDatabase, $ForeshadowsTable, Foreshadow>),
    Foreshadow,
    PrefetchHooks Function()> {
  $$ForeshadowsTableTableManager(_$AppDatabase db, $ForeshadowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ForeshadowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ForeshadowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ForeshadowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<String> hook = const Value.absent(),
            Value<int> plantedChapter = const Value.absent(),
            Value<int?> resolvedChapter = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ForeshadowsCompanion(
            id: id,
            projectId: projectId,
            hook: hook,
            plantedChapter: plantedChapter,
            resolvedChapter: resolvedChapter,
            status: status,
            note: note,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required String hook,
            Value<int> plantedChapter = const Value.absent(),
            Value<int?> resolvedChapter = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ForeshadowsCompanion.insert(
            id: id,
            projectId: projectId,
            hook: hook,
            plantedChapter: plantedChapter,
            resolvedChapter: resolvedChapter,
            status: status,
            note: note,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ForeshadowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ForeshadowsTable,
    Foreshadow,
    $$ForeshadowsTableFilterComposer,
    $$ForeshadowsTableOrderingComposer,
    $$ForeshadowsTableAnnotationComposer,
    $$ForeshadowsTableCreateCompanionBuilder,
    $$ForeshadowsTableUpdateCompanionBuilder,
    (Foreshadow, BaseReferences<_$AppDatabase, $ForeshadowsTable, Foreshadow>),
    Foreshadow,
    PrefetchHooks Function()>;
typedef $$ParagraphsTableCreateCompanionBuilder = ParagraphsCompanion Function({
  Value<int> id,
  required int chapterId,
  required int projectId,
  required int index,
  required int start,
  required int end,
  required String content,
});
typedef $$ParagraphsTableUpdateCompanionBuilder = ParagraphsCompanion Function({
  Value<int> id,
  Value<int> chapterId,
  Value<int> projectId,
  Value<int> index,
  Value<int> start,
  Value<int> end,
  Value<String> content,
});

class $$ParagraphsTableFilterComposer
    extends Composer<_$AppDatabase, $ParagraphsTable> {
  $$ParagraphsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));
}

class $$ParagraphsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParagraphsTable> {
  $$ParagraphsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));
}

class $$ParagraphsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParagraphsTable> {
  $$ParagraphsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$ParagraphsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ParagraphsTable,
    Paragraph,
    $$ParagraphsTableFilterComposer,
    $$ParagraphsTableOrderingComposer,
    $$ParagraphsTableAnnotationComposer,
    $$ParagraphsTableCreateCompanionBuilder,
    $$ParagraphsTableUpdateCompanionBuilder,
    (Paragraph, BaseReferences<_$AppDatabase, $ParagraphsTable, Paragraph>),
    Paragraph,
    PrefetchHooks Function()> {
  $$ParagraphsTableTableManager(_$AppDatabase db, $ParagraphsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParagraphsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParagraphsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParagraphsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> index = const Value.absent(),
            Value<int> start = const Value.absent(),
            Value<int> end = const Value.absent(),
            Value<String> content = const Value.absent(),
          }) =>
              ParagraphsCompanion(
            id: id,
            chapterId: chapterId,
            projectId: projectId,
            index: index,
            start: start,
            end: end,
            content: content,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int chapterId,
            required int projectId,
            required int index,
            required int start,
            required int end,
            required String content,
          }) =>
              ParagraphsCompanion.insert(
            id: id,
            chapterId: chapterId,
            projectId: projectId,
            index: index,
            start: start,
            end: end,
            content: content,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ParagraphsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ParagraphsTable,
    Paragraph,
    $$ParagraphsTableFilterComposer,
    $$ParagraphsTableOrderingComposer,
    $$ParagraphsTableAnnotationComposer,
    $$ParagraphsTableCreateCompanionBuilder,
    $$ParagraphsTableUpdateCompanionBuilder,
    (Paragraph, BaseReferences<_$AppDatabase, $ParagraphsTable, Paragraph>),
    Paragraph,
    PrefetchHooks Function()>;
typedef $$ProjectTombstonesTableCreateCompanionBuilder
    = ProjectTombstonesCompanion Function({
  required String syncId,
  Value<String> title,
  Value<String> deviceId,
  required DateTime deletedAt,
  Value<int> rowid,
});
typedef $$ProjectTombstonesTableUpdateCompanionBuilder
    = ProjectTombstonesCompanion Function({
  Value<String> syncId,
  Value<String> title,
  Value<String> deviceId,
  Value<DateTime> deletedAt,
  Value<int> rowid,
});

class $$ProjectTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectTombstonesTable> {
  $$ProjectTombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ProjectTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectTombstonesTable> {
  $$ProjectTombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProjectTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectTombstonesTable> {
  $$ProjectTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ProjectTombstonesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProjectTombstonesTable,
    ProjectTombstone,
    $$ProjectTombstonesTableFilterComposer,
    $$ProjectTombstonesTableOrderingComposer,
    $$ProjectTombstonesTableAnnotationComposer,
    $$ProjectTombstonesTableCreateCompanionBuilder,
    $$ProjectTombstonesTableUpdateCompanionBuilder,
    (
      ProjectTombstone,
      BaseReferences<_$AppDatabase, $ProjectTombstonesTable, ProjectTombstone>
    ),
    ProjectTombstone,
    PrefetchHooks Function()> {
  $$ProjectTombstonesTableTableManager(
      _$AppDatabase db, $ProjectTombstonesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectTombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectTombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectTombstonesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> syncId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<DateTime> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProjectTombstonesCompanion(
            syncId: syncId,
            title: title,
            deviceId: deviceId,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String syncId,
            Value<String> title = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            required DateTime deletedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ProjectTombstonesCompanion.insert(
            syncId: syncId,
            title: title,
            deviceId: deviceId,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProjectTombstonesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProjectTombstonesTable,
    ProjectTombstone,
    $$ProjectTombstonesTableFilterComposer,
    $$ProjectTombstonesTableOrderingComposer,
    $$ProjectTombstonesTableAnnotationComposer,
    $$ProjectTombstonesTableCreateCompanionBuilder,
    $$ProjectTombstonesTableUpdateCompanionBuilder,
    (
      ProjectTombstone,
      BaseReferences<_$AppDatabase, $ProjectTombstonesTable, ProjectTombstone>
    ),
    ProjectTombstone,
    PrefetchHooks Function()>;
typedef $$SyncMarksTableCreateCompanionBuilder = SyncMarksCompanion Function({
  required String syncId,
  required DateTime localUpdatedAt,
  required DateTime remoteUpdatedAt,
  Value<int> rowid,
});
typedef $$SyncMarksTableUpdateCompanionBuilder = SyncMarksCompanion Function({
  Value<String> syncId,
  Value<DateTime> localUpdatedAt,
  Value<DateTime> remoteUpdatedAt,
  Value<int> rowid,
});

class $$SyncMarksTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMarksTable> {
  $$SyncMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get remoteUpdatedAt => $composableBuilder(
      column: $table.remoteUpdatedAt,
      builder: (column) => ColumnFilters(column));
}

class $$SyncMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMarksTable> {
  $$SyncMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get remoteUpdatedAt => $composableBuilder(
      column: $table.remoteUpdatedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMarksTable> {
  $$SyncMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get remoteUpdatedAt => $composableBuilder(
      column: $table.remoteUpdatedAt, builder: (column) => column);
}

class $$SyncMarksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMarksTable,
    SyncMark,
    $$SyncMarksTableFilterComposer,
    $$SyncMarksTableOrderingComposer,
    $$SyncMarksTableAnnotationComposer,
    $$SyncMarksTableCreateCompanionBuilder,
    $$SyncMarksTableUpdateCompanionBuilder,
    (SyncMark, BaseReferences<_$AppDatabase, $SyncMarksTable, SyncMark>),
    SyncMark,
    PrefetchHooks Function()> {
  $$SyncMarksTableTableManager(_$AppDatabase db, $SyncMarksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> syncId = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<DateTime> remoteUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMarksCompanion(
            syncId: syncId,
            localUpdatedAt: localUpdatedAt,
            remoteUpdatedAt: remoteUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String syncId,
            required DateTime localUpdatedAt,
            required DateTime remoteUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMarksCompanion.insert(
            syncId: syncId,
            localUpdatedAt: localUpdatedAt,
            remoteUpdatedAt: remoteUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMarksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMarksTable,
    SyncMark,
    $$SyncMarksTableFilterComposer,
    $$SyncMarksTableOrderingComposer,
    $$SyncMarksTableAnnotationComposer,
    $$SyncMarksTableCreateCompanionBuilder,
    $$SyncMarksTableUpdateCompanionBuilder,
    (SyncMark, BaseReferences<_$AppDatabase, $SyncMarksTable, SyncMark>),
    SyncMark,
    PrefetchHooks Function()>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  Value<String> value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTable,
    AppSetting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $SettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTable,
    AppSetting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $SettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()>;
typedef $$ScenesTableCreateCompanionBuilder = ScenesCompanion Function({
  Value<int> id,
  required int projectId,
  required int chapterId,
  required int index,
  Value<String> title,
  Value<String> goal,
  Value<String> conflict,
  Value<String> outcome,
  Value<String> pov,
  Value<String> status,
  Value<String> note,
  Value<DateTime?> updatedAt,
});
typedef $$ScenesTableUpdateCompanionBuilder = ScenesCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> chapterId,
  Value<int> index,
  Value<String> title,
  Value<String> goal,
  Value<String> conflict,
  Value<String> outcome,
  Value<String> pov,
  Value<String> status,
  Value<String> note,
  Value<DateTime?> updatedAt,
});

class $$ScenesTableFilterComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get conflict => $composableBuilder(
      column: $table.conflict, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outcome => $composableBuilder(
      column: $table.outcome, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pov => $composableBuilder(
      column: $table.pov, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ScenesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get conflict => $composableBuilder(
      column: $table.conflict, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outcome => $composableBuilder(
      column: $table.outcome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pov => $composableBuilder(
      column: $table.pov, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ScenesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get conflict =>
      $composableBuilder(column: $table.conflict, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get pov =>
      $composableBuilder(column: $table.pov, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ScenesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ScenesTable,
    Scene,
    $$ScenesTableFilterComposer,
    $$ScenesTableOrderingComposer,
    $$ScenesTableAnnotationComposer,
    $$ScenesTableCreateCompanionBuilder,
    $$ScenesTableUpdateCompanionBuilder,
    (Scene, BaseReferences<_$AppDatabase, $ScenesTable, Scene>),
    Scene,
    PrefetchHooks Function()> {
  $$ScenesTableTableManager(_$AppDatabase db, $ScenesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScenesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScenesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScenesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<int> index = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> goal = const Value.absent(),
            Value<String> conflict = const Value.absent(),
            Value<String> outcome = const Value.absent(),
            Value<String> pov = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ScenesCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            index: index,
            title: title,
            goal: goal,
            conflict: conflict,
            outcome: outcome,
            pov: pov,
            status: status,
            note: note,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int chapterId,
            required int index,
            Value<String> title = const Value.absent(),
            Value<String> goal = const Value.absent(),
            Value<String> conflict = const Value.absent(),
            Value<String> outcome = const Value.absent(),
            Value<String> pov = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ScenesCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            index: index,
            title: title,
            goal: goal,
            conflict: conflict,
            outcome: outcome,
            pov: pov,
            status: status,
            note: note,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ScenesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ScenesTable,
    Scene,
    $$ScenesTableFilterComposer,
    $$ScenesTableOrderingComposer,
    $$ScenesTableAnnotationComposer,
    $$ScenesTableCreateCompanionBuilder,
    $$ScenesTableUpdateCompanionBuilder,
    (Scene, BaseReferences<_$AppDatabase, $ScenesTable, Scene>),
    Scene,
    PrefetchHooks Function()>;
typedef $$ChapterVersionsTableCreateCompanionBuilder = ChapterVersionsCompanion
    Function({
  Value<int> id,
  required int projectId,
  required int chapterId,
  required String body,
  Value<int> wordCount,
  Value<String> source,
  Value<DateTime> createdAt,
});
typedef $$ChapterVersionsTableUpdateCompanionBuilder = ChapterVersionsCompanion
    Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> chapterId,
  Value<String> body,
  Value<int> wordCount,
  Value<String> source,
  Value<DateTime> createdAt,
});

class $$ChapterVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterVersionsTable> {
  $$ChapterVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ChapterVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterVersionsTable> {
  $$ChapterVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ChapterVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterVersionsTable> {
  $$ChapterVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChapterVersionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChapterVersionsTable,
    ChapterVersion,
    $$ChapterVersionsTableFilterComposer,
    $$ChapterVersionsTableOrderingComposer,
    $$ChapterVersionsTableAnnotationComposer,
    $$ChapterVersionsTableCreateCompanionBuilder,
    $$ChapterVersionsTableUpdateCompanionBuilder,
    (
      ChapterVersion,
      BaseReferences<_$AppDatabase, $ChapterVersionsTable, ChapterVersion>
    ),
    ChapterVersion,
    PrefetchHooks Function()> {
  $$ChapterVersionsTableTableManager(
      _$AppDatabase db, $ChapterVersionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChapterVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> wordCount = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ChapterVersionsCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            body: body,
            wordCount: wordCount,
            source: source,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int chapterId,
            required String body,
            Value<int> wordCount = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ChapterVersionsCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            body: body,
            wordCount: wordCount,
            source: source,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChapterVersionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChapterVersionsTable,
    ChapterVersion,
    $$ChapterVersionsTableFilterComposer,
    $$ChapterVersionsTableOrderingComposer,
    $$ChapterVersionsTableAnnotationComposer,
    $$ChapterVersionsTableCreateCompanionBuilder,
    $$ChapterVersionsTableUpdateCompanionBuilder,
    (
      ChapterVersion,
      BaseReferences<_$AppDatabase, $ChapterVersionsTable, ChapterVersion>
    ),
    ChapterVersion,
    PrefetchHooks Function()>;
typedef $$ReviewIssuesTableCreateCompanionBuilder = ReviewIssuesCompanion
    Function({
  Value<int> id,
  required int projectId,
  required int chapterId,
  required String title,
  Value<String> detail,
  Value<String> severity,
  Value<String> status,
  Value<String> fingerprint,
  Value<DateTime> createdAt,
  Value<DateTime?> updatedAt,
});
typedef $$ReviewIssuesTableUpdateCompanionBuilder = ReviewIssuesCompanion
    Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> chapterId,
  Value<String> title,
  Value<String> detail,
  Value<String> severity,
  Value<String> status,
  Value<String> fingerprint,
  Value<DateTime> createdAt,
  Value<DateTime?> updatedAt,
});

class $$ReviewIssuesTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ReviewIssuesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReviewIssuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReviewIssuesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReviewIssuesTable,
    ReviewIssue,
    $$ReviewIssuesTableFilterComposer,
    $$ReviewIssuesTableOrderingComposer,
    $$ReviewIssuesTableAnnotationComposer,
    $$ReviewIssuesTableCreateCompanionBuilder,
    $$ReviewIssuesTableUpdateCompanionBuilder,
    (
      ReviewIssue,
      BaseReferences<_$AppDatabase, $ReviewIssuesTable, ReviewIssue>
    ),
    ReviewIssue,
    PrefetchHooks Function()> {
  $$ReviewIssuesTableTableManager(_$AppDatabase db, $ReviewIssuesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewIssuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewIssuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewIssuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> detail = const Value.absent(),
            Value<String> severity = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> fingerprint = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ReviewIssuesCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            title: title,
            detail: detail,
            severity: severity,
            status: status,
            fingerprint: fingerprint,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int chapterId,
            required String title,
            Value<String> detail = const Value.absent(),
            Value<String> severity = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> fingerprint = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ReviewIssuesCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            title: title,
            detail: detail,
            severity: severity,
            status: status,
            fingerprint: fingerprint,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReviewIssuesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReviewIssuesTable,
    ReviewIssue,
    $$ReviewIssuesTableFilterComposer,
    $$ReviewIssuesTableOrderingComposer,
    $$ReviewIssuesTableAnnotationComposer,
    $$ReviewIssuesTableCreateCompanionBuilder,
    $$ReviewIssuesTableUpdateCompanionBuilder,
    (
      ReviewIssue,
      BaseReferences<_$AppDatabase, $ReviewIssuesTable, ReviewIssue>
    ),
    ReviewIssue,
    PrefetchHooks Function()>;
typedef $$ExtractionCandidatesTableCreateCompanionBuilder
    = ExtractionCandidatesCompanion Function({
  Value<int> id,
  required int projectId,
  required int chapterId,
  required String kind,
  required String payload,
  Value<String> status,
  Value<String> evidence,
  Value<DateTime> createdAt,
});
typedef $$ExtractionCandidatesTableUpdateCompanionBuilder
    = ExtractionCandidatesCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> chapterId,
  Value<String> kind,
  Value<String> payload,
  Value<String> status,
  Value<String> evidence,
  Value<DateTime> createdAt,
});

class $$ExtractionCandidatesTableFilterComposer
    extends Composer<_$AppDatabase, $ExtractionCandidatesTable> {
  $$ExtractionCandidatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get evidence => $composableBuilder(
      column: $table.evidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ExtractionCandidatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtractionCandidatesTable> {
  $$ExtractionCandidatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get evidence => $composableBuilder(
      column: $table.evidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ExtractionCandidatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtractionCandidatesTable> {
  $$ExtractionCandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get evidence =>
      $composableBuilder(column: $table.evidence, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExtractionCandidatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExtractionCandidatesTable,
    ExtractionCandidate,
    $$ExtractionCandidatesTableFilterComposer,
    $$ExtractionCandidatesTableOrderingComposer,
    $$ExtractionCandidatesTableAnnotationComposer,
    $$ExtractionCandidatesTableCreateCompanionBuilder,
    $$ExtractionCandidatesTableUpdateCompanionBuilder,
    (
      ExtractionCandidate,
      BaseReferences<_$AppDatabase, $ExtractionCandidatesTable,
          ExtractionCandidate>
    ),
    ExtractionCandidate,
    PrefetchHooks Function()> {
  $$ExtractionCandidatesTableTableManager(
      _$AppDatabase db, $ExtractionCandidatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtractionCandidatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtractionCandidatesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtractionCandidatesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> evidence = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ExtractionCandidatesCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            kind: kind,
            payload: payload,
            status: status,
            evidence: evidence,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int chapterId,
            required String kind,
            required String payload,
            Value<String> status = const Value.absent(),
            Value<String> evidence = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ExtractionCandidatesCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            kind: kind,
            payload: payload,
            status: status,
            evidence: evidence,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExtractionCandidatesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ExtractionCandidatesTable,
        ExtractionCandidate,
        $$ExtractionCandidatesTableFilterComposer,
        $$ExtractionCandidatesTableOrderingComposer,
        $$ExtractionCandidatesTableAnnotationComposer,
        $$ExtractionCandidatesTableCreateCompanionBuilder,
        $$ExtractionCandidatesTableUpdateCompanionBuilder,
        (
          ExtractionCandidate,
          BaseReferences<_$AppDatabase, $ExtractionCandidatesTable,
              ExtractionCandidate>
        ),
        ExtractionCandidate,
        PrefetchHooks Function()>;
typedef $$DailyWordsTableCreateCompanionBuilder = DailyWordsCompanion Function({
  Value<int> id,
  required int projectId,
  required String day,
  Value<int> words,
  Value<DateTime?> updatedAt,
});
typedef $$DailyWordsTableUpdateCompanionBuilder = DailyWordsCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<String> day,
  Value<int> words,
  Value<DateTime?> updatedAt,
});

class $$DailyWordsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyWordsTable> {
  $$DailyWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get words => $composableBuilder(
      column: $table.words, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$DailyWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyWordsTable> {
  $$DailyWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get words => $composableBuilder(
      column: $table.words, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$DailyWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyWordsTable> {
  $$DailyWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get words =>
      $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyWordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyWordsTable,
    DailyWord,
    $$DailyWordsTableFilterComposer,
    $$DailyWordsTableOrderingComposer,
    $$DailyWordsTableAnnotationComposer,
    $$DailyWordsTableCreateCompanionBuilder,
    $$DailyWordsTableUpdateCompanionBuilder,
    (DailyWord, BaseReferences<_$AppDatabase, $DailyWordsTable, DailyWord>),
    DailyWord,
    PrefetchHooks Function()> {
  $$DailyWordsTableTableManager(_$AppDatabase db, $DailyWordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<int> words = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              DailyWordsCompanion(
            id: id,
            projectId: projectId,
            day: day,
            words: words,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required String day,
            Value<int> words = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              DailyWordsCompanion.insert(
            id: id,
            projectId: projectId,
            day: day,
            words: words,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyWordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyWordsTable,
    DailyWord,
    $$DailyWordsTableFilterComposer,
    $$DailyWordsTableOrderingComposer,
    $$DailyWordsTableAnnotationComposer,
    $$DailyWordsTableCreateCompanionBuilder,
    $$DailyWordsTableUpdateCompanionBuilder,
    (DailyWord, BaseReferences<_$AppDatabase, $DailyWordsTable, DailyWord>),
    DailyWord,
    PrefetchHooks Function()>;
typedef $$PlotlinesTableCreateCompanionBuilder = PlotlinesCompanion Function({
  Value<int> id,
  required int projectId,
  required String title,
  Value<String> color,
  Value<int> sort,
  Value<DateTime?> updatedAt,
});
typedef $$PlotlinesTableUpdateCompanionBuilder = PlotlinesCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<String> title,
  Value<String> color,
  Value<int> sort,
  Value<DateTime?> updatedAt,
});

class $$PlotlinesTableFilterComposer
    extends Composer<_$AppDatabase, $PlotlinesTable> {
  $$PlotlinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PlotlinesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlotlinesTable> {
  $$PlotlinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PlotlinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlotlinesTable> {
  $$PlotlinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlotlinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlotlinesTable,
    Plotline,
    $$PlotlinesTableFilterComposer,
    $$PlotlinesTableOrderingComposer,
    $$PlotlinesTableAnnotationComposer,
    $$PlotlinesTableCreateCompanionBuilder,
    $$PlotlinesTableUpdateCompanionBuilder,
    (Plotline, BaseReferences<_$AppDatabase, $PlotlinesTable, Plotline>),
    Plotline,
    PrefetchHooks Function()> {
  $$PlotlinesTableTableManager(_$AppDatabase db, $PlotlinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlotlinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlotlinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlotlinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> color = const Value.absent(),
            Value<int> sort = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              PlotlinesCompanion(
            id: id,
            projectId: projectId,
            title: title,
            color: color,
            sort: sort,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required String title,
            Value<String> color = const Value.absent(),
            Value<int> sort = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              PlotlinesCompanion.insert(
            id: id,
            projectId: projectId,
            title: title,
            color: color,
            sort: sort,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlotlinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlotlinesTable,
    Plotline,
    $$PlotlinesTableFilterComposer,
    $$PlotlinesTableOrderingComposer,
    $$PlotlinesTableAnnotationComposer,
    $$PlotlinesTableCreateCompanionBuilder,
    $$PlotlinesTableUpdateCompanionBuilder,
    (Plotline, BaseReferences<_$AppDatabase, $PlotlinesTable, Plotline>),
    Plotline,
    PrefetchHooks Function()>;
typedef $$PlotlineBeatsTableCreateCompanionBuilder = PlotlineBeatsCompanion
    Function({
  Value<int> id,
  required int plotlineId,
  required int projectId,
  required int chapterId,
  Value<String> label,
  Value<String> kind,
  Value<int> sort,
  Value<DateTime?> updatedAt,
});
typedef $$PlotlineBeatsTableUpdateCompanionBuilder = PlotlineBeatsCompanion
    Function({
  Value<int> id,
  Value<int> plotlineId,
  Value<int> projectId,
  Value<int> chapterId,
  Value<String> label,
  Value<String> kind,
  Value<int> sort,
  Value<DateTime?> updatedAt,
});

class $$PlotlineBeatsTableFilterComposer
    extends Composer<_$AppDatabase, $PlotlineBeatsTable> {
  $$PlotlineBeatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plotlineId => $composableBuilder(
      column: $table.plotlineId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PlotlineBeatsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlotlineBeatsTable> {
  $$PlotlineBeatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plotlineId => $composableBuilder(
      column: $table.plotlineId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PlotlineBeatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlotlineBeatsTable> {
  $$PlotlineBeatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get plotlineId => $composableBuilder(
      column: $table.plotlineId, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlotlineBeatsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlotlineBeatsTable,
    PlotlineBeat,
    $$PlotlineBeatsTableFilterComposer,
    $$PlotlineBeatsTableOrderingComposer,
    $$PlotlineBeatsTableAnnotationComposer,
    $$PlotlineBeatsTableCreateCompanionBuilder,
    $$PlotlineBeatsTableUpdateCompanionBuilder,
    (
      PlotlineBeat,
      BaseReferences<_$AppDatabase, $PlotlineBeatsTable, PlotlineBeat>
    ),
    PlotlineBeat,
    PrefetchHooks Function()> {
  $$PlotlineBeatsTableTableManager(_$AppDatabase db, $PlotlineBeatsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlotlineBeatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlotlineBeatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlotlineBeatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> plotlineId = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> sort = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              PlotlineBeatsCompanion(
            id: id,
            plotlineId: plotlineId,
            projectId: projectId,
            chapterId: chapterId,
            label: label,
            kind: kind,
            sort: sort,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int plotlineId,
            required int projectId,
            required int chapterId,
            Value<String> label = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> sort = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              PlotlineBeatsCompanion.insert(
            id: id,
            plotlineId: plotlineId,
            projectId: projectId,
            chapterId: chapterId,
            label: label,
            kind: kind,
            sort: sort,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlotlineBeatsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlotlineBeatsTable,
    PlotlineBeat,
    $$PlotlineBeatsTableFilterComposer,
    $$PlotlineBeatsTableOrderingComposer,
    $$PlotlineBeatsTableAnnotationComposer,
    $$PlotlineBeatsTableCreateCompanionBuilder,
    $$PlotlineBeatsTableUpdateCompanionBuilder,
    (
      PlotlineBeat,
      BaseReferences<_$AppDatabase, $PlotlineBeatsTable, PlotlineBeat>
    ),
    PlotlineBeat,
    PrefetchHooks Function()>;
typedef $$EntityFactsTableCreateCompanionBuilder = EntityFactsCompanion
    Function({
  Value<int> id,
  required int projectId,
  required int entityId,
  required String factKey,
  Value<String> valueText,
  Value<double?> numericValue,
  Value<int> sinceChapter,
  Value<String> note,
  Value<DateTime?> updatedAt,
});
typedef $$EntityFactsTableUpdateCompanionBuilder = EntityFactsCompanion
    Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> entityId,
  Value<String> factKey,
  Value<String> valueText,
  Value<double?> numericValue,
  Value<int> sinceChapter,
  Value<String> note,
  Value<DateTime?> updatedAt,
});

class $$EntityFactsTableFilterComposer
    extends Composer<_$AppDatabase, $EntityFactsTable> {
  $$EntityFactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get factKey => $composableBuilder(
      column: $table.factKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueText => $composableBuilder(
      column: $table.valueText, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get numericValue => $composableBuilder(
      column: $table.numericValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sinceChapter => $composableBuilder(
      column: $table.sinceChapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$EntityFactsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityFactsTable> {
  $$EntityFactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get factKey => $composableBuilder(
      column: $table.factKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueText => $composableBuilder(
      column: $table.valueText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get numericValue => $composableBuilder(
      column: $table.numericValue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sinceChapter => $composableBuilder(
      column: $table.sinceChapter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$EntityFactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityFactsTable> {
  $$EntityFactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get factKey =>
      $composableBuilder(column: $table.factKey, builder: (column) => column);

  GeneratedColumn<String> get valueText =>
      $composableBuilder(column: $table.valueText, builder: (column) => column);

  GeneratedColumn<double> get numericValue => $composableBuilder(
      column: $table.numericValue, builder: (column) => column);

  GeneratedColumn<int> get sinceChapter => $composableBuilder(
      column: $table.sinceChapter, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EntityFactsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EntityFactsTable,
    EntityFact,
    $$EntityFactsTableFilterComposer,
    $$EntityFactsTableOrderingComposer,
    $$EntityFactsTableAnnotationComposer,
    $$EntityFactsTableCreateCompanionBuilder,
    $$EntityFactsTableUpdateCompanionBuilder,
    (EntityFact, BaseReferences<_$AppDatabase, $EntityFactsTable, EntityFact>),
    EntityFact,
    PrefetchHooks Function()> {
  $$EntityFactsTableTableManager(_$AppDatabase db, $EntityFactsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityFactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityFactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityFactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> entityId = const Value.absent(),
            Value<String> factKey = const Value.absent(),
            Value<String> valueText = const Value.absent(),
            Value<double?> numericValue = const Value.absent(),
            Value<int> sinceChapter = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              EntityFactsCompanion(
            id: id,
            projectId: projectId,
            entityId: entityId,
            factKey: factKey,
            valueText: valueText,
            numericValue: numericValue,
            sinceChapter: sinceChapter,
            note: note,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int entityId,
            required String factKey,
            Value<String> valueText = const Value.absent(),
            Value<double?> numericValue = const Value.absent(),
            Value<int> sinceChapter = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              EntityFactsCompanion.insert(
            id: id,
            projectId: projectId,
            entityId: entityId,
            factKey: factKey,
            valueText: valueText,
            numericValue: numericValue,
            sinceChapter: sinceChapter,
            note: note,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EntityFactsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EntityFactsTable,
    EntityFact,
    $$EntityFactsTableFilterComposer,
    $$EntityFactsTableOrderingComposer,
    $$EntityFactsTableAnnotationComposer,
    $$EntityFactsTableCreateCompanionBuilder,
    $$EntityFactsTableUpdateCompanionBuilder,
    (EntityFact, BaseReferences<_$AppDatabase, $EntityFactsTable, EntityFact>),
    EntityFact,
    PrefetchHooks Function()>;
typedef $$ChapterOutlinesTableCreateCompanionBuilder = ChapterOutlinesCompanion
    Function({
  Value<int> id,
  required int projectId,
  required int chapterId,
  Value<String> goal,
  Value<String> conflict,
  Value<String> hook,
  Value<String> payoff,
  Value<String> pov,
  Value<int> wordBudget,
  Value<String> summary,
  Value<String> note,
  Value<String> source,
  Value<DateTime?> updatedAt,
});
typedef $$ChapterOutlinesTableUpdateCompanionBuilder = ChapterOutlinesCompanion
    Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> chapterId,
  Value<String> goal,
  Value<String> conflict,
  Value<String> hook,
  Value<String> payoff,
  Value<String> pov,
  Value<int> wordBudget,
  Value<String> summary,
  Value<String> note,
  Value<String> source,
  Value<DateTime?> updatedAt,
});

class $$ChapterOutlinesTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterOutlinesTable> {
  $$ChapterOutlinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get conflict => $composableBuilder(
      column: $table.conflict, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hook => $composableBuilder(
      column: $table.hook, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payoff => $composableBuilder(
      column: $table.payoff, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pov => $composableBuilder(
      column: $table.pov, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ChapterOutlinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterOutlinesTable> {
  $$ChapterOutlinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterId => $composableBuilder(
      column: $table.chapterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get conflict => $composableBuilder(
      column: $table.conflict, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hook => $composableBuilder(
      column: $table.hook, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payoff => $composableBuilder(
      column: $table.payoff, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pov => $composableBuilder(
      column: $table.pov, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ChapterOutlinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterOutlinesTable> {
  $$ChapterOutlinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get conflict =>
      $composableBuilder(column: $table.conflict, builder: (column) => column);

  GeneratedColumn<String> get hook =>
      $composableBuilder(column: $table.hook, builder: (column) => column);

  GeneratedColumn<String> get payoff =>
      $composableBuilder(column: $table.payoff, builder: (column) => column);

  GeneratedColumn<String> get pov =>
      $composableBuilder(column: $table.pov, builder: (column) => column);

  GeneratedColumn<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ChapterOutlinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChapterOutlinesTable,
    ChapterOutline,
    $$ChapterOutlinesTableFilterComposer,
    $$ChapterOutlinesTableOrderingComposer,
    $$ChapterOutlinesTableAnnotationComposer,
    $$ChapterOutlinesTableCreateCompanionBuilder,
    $$ChapterOutlinesTableUpdateCompanionBuilder,
    (
      ChapterOutline,
      BaseReferences<_$AppDatabase, $ChapterOutlinesTable, ChapterOutline>
    ),
    ChapterOutline,
    PrefetchHooks Function()> {
  $$ChapterOutlinesTableTableManager(
      _$AppDatabase db, $ChapterOutlinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterOutlinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterOutlinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChapterOutlinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> goal = const Value.absent(),
            Value<String> conflict = const Value.absent(),
            Value<String> hook = const Value.absent(),
            Value<String> payoff = const Value.absent(),
            Value<String> pov = const Value.absent(),
            Value<int> wordBudget = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ChapterOutlinesCompanion(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            goal: goal,
            conflict: conflict,
            hook: hook,
            payoff: payoff,
            pov: pov,
            wordBudget: wordBudget,
            summary: summary,
            note: note,
            source: source,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int chapterId,
            Value<String> goal = const Value.absent(),
            Value<String> conflict = const Value.absent(),
            Value<String> hook = const Value.absent(),
            Value<String> payoff = const Value.absent(),
            Value<String> pov = const Value.absent(),
            Value<int> wordBudget = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              ChapterOutlinesCompanion.insert(
            id: id,
            projectId: projectId,
            chapterId: chapterId,
            goal: goal,
            conflict: conflict,
            hook: hook,
            payoff: payoff,
            pov: pov,
            wordBudget: wordBudget,
            summary: summary,
            note: note,
            source: source,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChapterOutlinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChapterOutlinesTable,
    ChapterOutline,
    $$ChapterOutlinesTableFilterComposer,
    $$ChapterOutlinesTableOrderingComposer,
    $$ChapterOutlinesTableAnnotationComposer,
    $$ChapterOutlinesTableCreateCompanionBuilder,
    $$ChapterOutlinesTableUpdateCompanionBuilder,
    (
      ChapterOutline,
      BaseReferences<_$AppDatabase, $ChapterOutlinesTable, ChapterOutline>
    ),
    ChapterOutline,
    PrefetchHooks Function()>;
typedef $$VolumesTableCreateCompanionBuilder = VolumesCompanion Function({
  Value<int> id,
  required int projectId,
  required int index,
  Value<String> title,
  Value<String> goal,
  Value<String> summary,
  Value<String> status,
  Value<int> wordBudget,
  Value<int> expectedChaptersMin,
  Value<int> expectedChaptersMax,
  Value<String> realmSpan,
  Value<DateTime?> updatedAt,
});
typedef $$VolumesTableUpdateCompanionBuilder = VolumesCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<int> index,
  Value<String> title,
  Value<String> goal,
  Value<String> summary,
  Value<String> status,
  Value<int> wordBudget,
  Value<int> expectedChaptersMin,
  Value<int> expectedChaptersMax,
  Value<String> realmSpan,
  Value<DateTime?> updatedAt,
});

class $$VolumesTableFilterComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expectedChaptersMin => $composableBuilder(
      column: $table.expectedChaptersMin,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expectedChaptersMax => $composableBuilder(
      column: $table.expectedChaptersMax,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get realmSpan => $composableBuilder(
      column: $table.realmSpan, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$VolumesTableOrderingComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get index => $composableBuilder(
      column: $table.index, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goal => $composableBuilder(
      column: $table.goal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expectedChaptersMin => $composableBuilder(
      column: $table.expectedChaptersMin,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expectedChaptersMax => $composableBuilder(
      column: $table.expectedChaptersMax,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get realmSpan => $composableBuilder(
      column: $table.realmSpan, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$VolumesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get wordBudget => $composableBuilder(
      column: $table.wordBudget, builder: (column) => column);

  GeneratedColumn<int> get expectedChaptersMin => $composableBuilder(
      column: $table.expectedChaptersMin, builder: (column) => column);

  GeneratedColumn<int> get expectedChaptersMax => $composableBuilder(
      column: $table.expectedChaptersMax, builder: (column) => column);

  GeneratedColumn<String> get realmSpan =>
      $composableBuilder(column: $table.realmSpan, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VolumesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VolumesTable,
    Volume,
    $$VolumesTableFilterComposer,
    $$VolumesTableOrderingComposer,
    $$VolumesTableAnnotationComposer,
    $$VolumesTableCreateCompanionBuilder,
    $$VolumesTableUpdateCompanionBuilder,
    (Volume, BaseReferences<_$AppDatabase, $VolumesTable, Volume>),
    Volume,
    PrefetchHooks Function()> {
  $$VolumesTableTableManager(_$AppDatabase db, $VolumesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VolumesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VolumesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VolumesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<int> index = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> goal = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> wordBudget = const Value.absent(),
            Value<int> expectedChaptersMin = const Value.absent(),
            Value<int> expectedChaptersMax = const Value.absent(),
            Value<String> realmSpan = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              VolumesCompanion(
            id: id,
            projectId: projectId,
            index: index,
            title: title,
            goal: goal,
            summary: summary,
            status: status,
            wordBudget: wordBudget,
            expectedChaptersMin: expectedChaptersMin,
            expectedChaptersMax: expectedChaptersMax,
            realmSpan: realmSpan,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            required int index,
            Value<String> title = const Value.absent(),
            Value<String> goal = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> wordBudget = const Value.absent(),
            Value<int> expectedChaptersMin = const Value.absent(),
            Value<int> expectedChaptersMax = const Value.absent(),
            Value<String> realmSpan = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              VolumesCompanion.insert(
            id: id,
            projectId: projectId,
            index: index,
            title: title,
            goal: goal,
            summary: summary,
            status: status,
            wordBudget: wordBudget,
            expectedChaptersMin: expectedChaptersMin,
            expectedChaptersMax: expectedChaptersMax,
            realmSpan: realmSpan,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VolumesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VolumesTable,
    Volume,
    $$VolumesTableFilterComposer,
    $$VolumesTableOrderingComposer,
    $$VolumesTableAnnotationComposer,
    $$VolumesTableCreateCompanionBuilder,
    $$VolumesTableUpdateCompanionBuilder,
    (Volume, BaseReferences<_$AppDatabase, $VolumesTable, Volume>),
    Volume,
    PrefetchHooks Function()>;
typedef $$BookPlansTableCreateCompanionBuilder = BookPlansCompanion Function({
  Value<int> id,
  required int projectId,
  Value<String> logline,
  Value<String> theme,
  Value<String> premise,
  Value<String> mainArc,
  Value<String> ending,
  Value<String> tone,
  Value<String> notes,
  Value<String> source,
  Value<DateTime?> updatedAt,
});
typedef $$BookPlansTableUpdateCompanionBuilder = BookPlansCompanion Function({
  Value<int> id,
  Value<int> projectId,
  Value<String> logline,
  Value<String> theme,
  Value<String> premise,
  Value<String> mainArc,
  Value<String> ending,
  Value<String> tone,
  Value<String> notes,
  Value<String> source,
  Value<DateTime?> updatedAt,
});

class $$BookPlansTableFilterComposer
    extends Composer<_$AppDatabase, $BookPlansTable> {
  $$BookPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logline => $composableBuilder(
      column: $table.logline, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get premise => $composableBuilder(
      column: $table.premise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mainArc => $composableBuilder(
      column: $table.mainArc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ending => $composableBuilder(
      column: $table.ending, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tone => $composableBuilder(
      column: $table.tone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$BookPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $BookPlansTable> {
  $$BookPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get projectId => $composableBuilder(
      column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logline => $composableBuilder(
      column: $table.logline, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get premise => $composableBuilder(
      column: $table.premise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mainArc => $composableBuilder(
      column: $table.mainArc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ending => $composableBuilder(
      column: $table.ending, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tone => $composableBuilder(
      column: $table.tone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BookPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookPlansTable> {
  $$BookPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get logline =>
      $composableBuilder(column: $table.logline, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get premise =>
      $composableBuilder(column: $table.premise, builder: (column) => column);

  GeneratedColumn<String> get mainArc =>
      $composableBuilder(column: $table.mainArc, builder: (column) => column);

  GeneratedColumn<String> get ending =>
      $composableBuilder(column: $table.ending, builder: (column) => column);

  GeneratedColumn<String> get tone =>
      $composableBuilder(column: $table.tone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookPlansTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookPlansTable,
    BookPlan,
    $$BookPlansTableFilterComposer,
    $$BookPlansTableOrderingComposer,
    $$BookPlansTableAnnotationComposer,
    $$BookPlansTableCreateCompanionBuilder,
    $$BookPlansTableUpdateCompanionBuilder,
    (BookPlan, BaseReferences<_$AppDatabase, $BookPlansTable, BookPlan>),
    BookPlan,
    PrefetchHooks Function()> {
  $$BookPlansTableTableManager(_$AppDatabase db, $BookPlansTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> projectId = const Value.absent(),
            Value<String> logline = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> premise = const Value.absent(),
            Value<String> mainArc = const Value.absent(),
            Value<String> ending = const Value.absent(),
            Value<String> tone = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              BookPlansCompanion(
            id: id,
            projectId: projectId,
            logline: logline,
            theme: theme,
            premise: premise,
            mainArc: mainArc,
            ending: ending,
            tone: tone,
            notes: notes,
            source: source,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int projectId,
            Value<String> logline = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> premise = const Value.absent(),
            Value<String> mainArc = const Value.absent(),
            Value<String> ending = const Value.absent(),
            Value<String> tone = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              BookPlansCompanion.insert(
            id: id,
            projectId: projectId,
            logline: logline,
            theme: theme,
            premise: premise,
            mainArc: mainArc,
            ending: ending,
            tone: tone,
            notes: notes,
            source: source,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BookPlansTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookPlansTable,
    BookPlan,
    $$BookPlansTableFilterComposer,
    $$BookPlansTableOrderingComposer,
    $$BookPlansTableAnnotationComposer,
    $$BookPlansTableCreateCompanionBuilder,
    $$BookPlansTableUpdateCompanionBuilder,
    (BookPlan, BaseReferences<_$AppDatabase, $BookPlansTable, BookPlan>),
    BookPlan,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$EntitiesTableTableManager get entities =>
      $$EntitiesTableTableManager(_db, _db.entities);
  $$RelationsTableTableManager get relations =>
      $$RelationsTableTableManager(_db, _db.relations);
  $$MentionsTableTableManager get mentions =>
      $$MentionsTableTableManager(_db, _db.mentions);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$ForeshadowsTableTableManager get foreshadows =>
      $$ForeshadowsTableTableManager(_db, _db.foreshadows);
  $$ParagraphsTableTableManager get paragraphs =>
      $$ParagraphsTableTableManager(_db, _db.paragraphs);
  $$ProjectTombstonesTableTableManager get projectTombstones =>
      $$ProjectTombstonesTableTableManager(_db, _db.projectTombstones);
  $$SyncMarksTableTableManager get syncMarks =>
      $$SyncMarksTableTableManager(_db, _db.syncMarks);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ScenesTableTableManager get scenes =>
      $$ScenesTableTableManager(_db, _db.scenes);
  $$ChapterVersionsTableTableManager get chapterVersions =>
      $$ChapterVersionsTableTableManager(_db, _db.chapterVersions);
  $$ReviewIssuesTableTableManager get reviewIssues =>
      $$ReviewIssuesTableTableManager(_db, _db.reviewIssues);
  $$ExtractionCandidatesTableTableManager get extractionCandidates =>
      $$ExtractionCandidatesTableTableManager(_db, _db.extractionCandidates);
  $$DailyWordsTableTableManager get dailyWords =>
      $$DailyWordsTableTableManager(_db, _db.dailyWords);
  $$PlotlinesTableTableManager get plotlines =>
      $$PlotlinesTableTableManager(_db, _db.plotlines);
  $$PlotlineBeatsTableTableManager get plotlineBeats =>
      $$PlotlineBeatsTableTableManager(_db, _db.plotlineBeats);
  $$EntityFactsTableTableManager get entityFacts =>
      $$EntityFactsTableTableManager(_db, _db.entityFacts);
  $$ChapterOutlinesTableTableManager get chapterOutlines =>
      $$ChapterOutlinesTableTableManager(_db, _db.chapterOutlines);
  $$VolumesTableTableManager get volumes =>
      $$VolumesTableTableManager(_db, _db.volumes);
  $$BookPlansTableTableManager get bookPlans =>
      $$BookPlansTableTableManager(_db, _db.bookPlans);
}
