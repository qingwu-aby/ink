import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/widgets/common.dart';
import '../../app/models.dart';

import '../../domain/taxonomy.dart';
import '../../providers.dart';
import '../../core/theme/entity_kind_visuals.dart';

// ───────────────────────────── 纯函数（可单测） ─────────────────────────────

/// 一条待确认候选的解析结果。
///
/// LLM 的 payload 是自由 JSON，字段缺失、类型写错、干脆不是 JSON 都可能出现。
/// 解析失败时 [parsed] 为 false，界面把原始 JSON 原样显示出来，作者仍然可以拒绝它，
/// 但不会拿脏数据去建实体。
class CandidatePayload {
  const CandidatePayload({
    required this.kind,
    required this.rawText,
    required this.parsed,
    this.name = '',
    this.entityKindKey = 'character',
    this.aliases = const [],
    this.summary = '',
    this.from = '',
    this.to = '',
    this.relationKind = 'other',
    this.evidence = '',
  });

  /// entity / relation（也保留无法识别的原始 kind，方便展示）
  final String kind;
  final String rawText;
  final bool parsed;

  // entity
  final String name;
  final String entityKindKey;
  final List<String> aliases;
  final String summary;

  // relation
  final String from;
  final String to;
  final String relationKind;

  /// 证据原文：优先 payload 里的 evidence，其次候选行自身的 evidence 字段。
  final String evidence;

  bool get isEntity => kind == 'entity';
  bool get isRelation => kind == 'relation';

  String get title {
    if (isEntity) return name.isEmpty ? '（没有名字的实体）' : name;
    if (isRelation) {
      if (from.isEmpty || to.isEmpty) return '（端点缺失的关系）';
      return '$from → $to';
    }
    return '未知类型候选：$kind';
  }

  String get subtitle => isEntity ? summary : '';

  String get kindLabel {
    if (isEntity) return EntityKind.parse(entityKindKey).label;
    if (isRelation) return relationKind.isEmpty ? '关系' : relationKind;
    return kind;
  }

  /// 解析候选的 payload。失败绝不抛异常。
  static CandidatePayload parse(
    String rawKind,
    String payload, {
    String evidenceFallback = '',
  }) {
    final kind = rawKind.trim().toLowerCase();
    final raw = payload.trim();
    final fallback = CandidatePayload(kind: kind, rawText: raw, parsed: false);

    if (kind != 'entity' && kind != 'relation') return fallback;
    if (raw.isEmpty) return fallback;

    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return fallback;
    }
    final Map<String, dynamic> map;
    if (decoded is Map<String, dynamic>) {
      map = decoded;
    } else if (decoded is Map) {
      map = decoded.map((key, value) => MapEntry('$key', value));
    } else {
      return fallback;
    }

    String text(String key) {
      final value = map[key];
      return value is String ? value.trim() : '';
    }

    final payloadEvidence = text('evidence');
    final evidence =
        payloadEvidence.isNotEmpty ? payloadEvidence : evidenceFallback.trim();

    if (kind == 'entity') {
      final name = text('name');
      if (name.isEmpty) return fallback;
      final kindKey = text('kind').toLowerCase();
      return CandidatePayload(
        kind: kind,
        rawText: raw,
        parsed: true,
        name: name,
        entityKindKey: kindKey.isEmpty ? 'character' : kindKey,
        aliases: _stringList(map['aliases']),
        summary: text('summary'),
        evidence: evidence,
      );
    }

    final from = text('from');
    final to = text('to');
    if (from.isEmpty || to.isEmpty) return fallback;
    final relationKind = text('kind').toLowerCase();
    return CandidatePayload(
      kind: kind,
      rawText: raw,
      parsed: true,
      from: from,
      to: to,
      relationKind: relationKind.isEmpty ? 'other' : relationKind,
      evidence: evidence,
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String && item.trim().isNotEmpty)
        item.trim()
      else if (item is Map)
        '${item['name'] ?? item['text'] ?? ''}'.trim(),
  ].where((item) => item.isNotEmpty).toList();
}

bool _sameName(String a, String b) =>
    a.trim().toLowerCase() == b.trim().toLowerCase();

class _CandidateException implements Exception {
  const _CandidateException(this.message);

  final String message;

  @override
  String toString() => message;
}

// ───────────────────────────── 界面 ─────────────────────────────

/// 待确认候选页：AI 从正文里抽出的实体与关系，作者逐条接受或拒绝。
class CandidatesScreen extends ConsumerStatefulWidget {
  const CandidatesScreen({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends ConsumerState<CandidatesScreen> {
  /// 正在处理中的候选 id，避免连点重复建实体。
  final _pending = <int>{};
  bool _bulkRunning = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(pendingCandidatesProvider(widget.projectId));
    final chapters = ref.watch(chaptersProvider(widget.projectId)).value ??
        const <Chapter>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('待确认候选'),
        actions: [
          if (_bulkRunning)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => Center(child: Text('$error')),
        data: (candidates) {
          if (candidates.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: '没有待确认的候选',
              description: '从「导入旧稿」开启 AI 抽取后，它读出来的人物与关系会先停在这里，'
                  '等你逐条确认，不会直接写进图谱。',
            );
          }
          return _buildList(context, candidates, chapters);
        },
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<ExtractionCandidate> candidates,
    List<Chapter> chapters,
  ) {
    final chapterById = {for (final chapter in chapters) chapter.id: chapter};
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        _HeaderCard(
          count: candidates.length,
          busy: _bulkRunning,
          onAcceptAll: () => _runAll(accept: true),
          onRejectAll: () => _runAll(accept: false),
        ),
        const SizedBox(height: 12),
        for (final candidate in candidates)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CandidateTile(
              candidate: candidate,
              payload: CandidatePayload.parse(
                candidate.kind,
                candidate.payload,
                evidenceFallback: candidate.evidence,
              ),
              chapter: chapterById[candidate.chapterId],
              busy: _bulkRunning || _pending.contains(candidate.id),
              onAccept: () => _act(candidate, accept: true),
              onReject: () => _act(candidate, accept: false),
            ),
          ),
      ],
    );
  }

  Future<void> _act(ExtractionCandidate candidate,
      {required bool accept}) async {
    if (_pending.contains(candidate.id) || _bulkRunning) return;
    setState(() => _pending.add(candidate.id));
    try {
      if (accept) {
        await _acceptOne(candidate);
      } else {
        await ref
            .read(entitiesRepositoryProvider)
            .setCandidateStatus(candidate.id, 'rejected');
        if (!mounted) return;
        _toast('已拒绝这条候选');
      }
    } catch (error) {
      if (!mounted) return;
      _toast('$error');
    } finally {
      if (mounted) setState(() => _pending.remove(candidate.id));
    }
  }

  Future<void> _runAll({required bool accept}) async {
    if (_bulkRunning) return;
    final candidates =
        ref.read(pendingCandidatesProvider(widget.projectId)).value ??
            const <ExtractionCandidate>[];
    if (candidates.isEmpty) return;

    setState(() => _bulkRunning = true);
    var done = 0;
    final failures = <String>[];
    for (final candidate in candidates) {
      try {
        if (accept) {
          await _acceptOne(candidate, silent: true);
        } else {
          await ref
              .read(entitiesRepositoryProvider)
              .setCandidateStatus(candidate.id, 'rejected');
        }
        done++;
      } catch (error) {
        failures.add(error is _CandidateException ? error.message : '$error');
      }
    }
    if (!mounted) return;
    setState(() => _bulkRunning = false);

    final action = accept ? '接受' : '拒绝';
    if (failures.isEmpty) {
      _toast('已$action $done 条候选');
    } else {
      _toast('已$action $done 条，${failures.length} 条没成功：${failures.first}');
    }
  }

  /// 接受一条候选：实体去重后建档，关系需要两端都已存在。
  Future<void> _acceptOne(ExtractionCandidate candidate,
      {bool silent = false}) async {
    final payload = CandidatePayload.parse(
      candidate.kind,
      candidate.payload,
      evidenceFallback: candidate.evidence,
    );
    if (!payload.parsed) {
      throw const _CandidateException('这条候选的数据不完整，没法自动建档，先拒绝或者留着看看');
    }

    if (payload.isEntity) {
      final name = payload.name.trim();
      final entities = await ref
          .read(entitiesRepositoryProvider)
          .entitiesOf(widget.projectId);
      final exists = entities.any((entity) => _sameName(entity.name, name));
      if (exists) {
        await ref
            .read(entitiesRepositoryProvider)
            .setCandidateStatus(candidate.id, 'accepted');
        if (!silent) _toast('「$name」已经在档案里，跳过建档（候选已标记为接受）');
        return;
      }
      await ref.read(entitiesRepositoryProvider).createEntity(
            projectId: widget.projectId,
            name: name,
            kind: payload.entityKindKey,
            aliases: payload.aliases,
            summary: payload.summary,
          );
      await ref
          .read(entitiesRepositoryProvider)
          .setCandidateStatus(candidate.id, 'accepted');
      if (!silent) _toast('已建档：$name');
      return;
    }

    if (payload.isRelation) {
      final entities = await ref
          .read(entitiesRepositoryProvider)
          .entitiesOf(widget.projectId);
      Entity? find(String name) {
        for (final entity in entities) {
          if (_sameName(entity.name, name)) return entity;
        }
        return null;
      }

      final from = find(payload.from);
      final to = find(payload.to);
      if (from == null || to == null) {
        final missing = from == null ? payload.from : payload.to;
        throw _CandidateException('找不到实体「$missing」，先去实体档案里建好，再回来接受这条关系');
      }
      if (from.id == to.id) {
        throw const _CandidateException('这条关系的两端是同一个实体，跳过');
      }
      await ref.read(entitiesRepositoryProvider).upsertRelation(
            projectId: widget.projectId,
            fromId: from.id,
            toId: to.id,
            kind: payload.relationKind,
            note: payload.evidence,
          );
      await ref
          .read(entitiesRepositoryProvider)
          .setCandidateStatus(candidate.id, 'accepted');
      if (!silent) _toast('已建关系：${payload.from} → ${payload.to}');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.count,
    required this.busy,
    required this.onAcceptAll,
    required this.onRejectAll,
  });

  final int count;
  final bool busy;
  final VoidCallback onAcceptAll;
  final VoidCallback onRejectAll;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 34,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                  fontFamily: Serif.family,
                  fontFamilyFallback: Serif.fallback,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('条待确认', style: context.texts.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '实体接受后会直接建档；关系要求两端的实体都已经存在。'
            '同名实体不会重复创建，会直接跳过。',
            style: context.texts.bodySmall?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onRejectAll,
                  child: const Text('全部拒绝'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : onAcceptAll,
                  child: const Text('全部接受'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.candidate,
    required this.payload,
    required this.chapter,
    required this.busy,
    required this.onAccept,
    required this.onReject,
  });

  final ExtractionCandidate candidate;
  final CandidatePayload payload;
  final Chapter? chapter;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = payload.isEntity
        ? EntityKind.parse(payload.entityKindKey).color(brightness)
        : Mo.indigo;
    final chapterLabel = chapter == null
        ? '来源章节未知'
        : '第 ${chapter!.index} 章 · ${chapter!.title}';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                payload.isEntity ? Icons.person_outline : Icons.share_outlined,
                size: 17,
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  payload.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              TagPill(label: payload.kindLabel, color: color),
            ],
          ),
          if (payload.subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(payload.subtitle,
                style: context.texts.bodySmall?.copyWith(height: 1.6)),
          ],
          if (payload.evidence.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '「${payload.evidence}」',
              style: context.texts.bodySmall?.copyWith(
                height: 1.6,
                fontStyle: FontStyle.italic,
                color: context.muted,
              ),
            ),
          ],
          if (!payload.parsed) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.sunken,
                borderRadius: BorderRadius.circular(Radii.xs),
              ),
              child: Text(
                payload.rawText.isEmpty ? '（空 payload）' : payload.rawText,
                style: context.texts.labelSmall?.copyWith(height: 1.5),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '这段 JSON 解析不出来，不能自动建档，只能拒绝。',
              style: context.texts.labelSmall?.copyWith(color: Mo.vermilion),
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  chapterLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall,
                ),
              ),
              TextButton(
                onPressed: busy ? null : onReject,
                child: const Text('拒绝'),
              ),
              const SizedBox(width: 4),
              FilledButton(
                onPressed: busy || !payload.parsed ? null : onAccept,
                child: const Text('接受'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
