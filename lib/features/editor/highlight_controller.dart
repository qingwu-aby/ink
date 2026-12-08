import 'package:flutter/material.dart';

import '../../core/theme/entity_kind_visuals.dart';
import '../../app/models.dart';
import '../../domain/taxonomy.dart';
import '../../domain/text/entity_matcher.dart';
import 'smart_typing.dart';

/// 正文高亮控制器：把实体别名染成类型色，同时支持中文输入法组字区间。
class EntityHighlightController extends TextEditingController {
  EntityHighlightController({
    required this.matcher,
    required this.entityById,
    required bool dark,
  }) : _dark = dark;

  EntityMatcher matcher;
  Map<int, Entity> entityById;
  bool _dark;

  /// 专注模式下给「光标所在段落」铺一层很淡的底色，帮作者盯住当前这一行。
  bool highlightParagraph = false;

  void setParagraphHighlight(bool enabled) {
    if (highlightParagraph == enabled) return;
    highlightParagraph = enabled;
    notifyListeners();
  }

  String? _cacheText;
  List<MentionSpan> _cacheSpans = const [];

  void update(
      {EntityMatcher? matcher, Map<int, Entity>? entityById, bool? dark}) {
    if (matcher != null) this.matcher = matcher;
    if (entityById != null) this.entityById = entityById;
    if (dark != null) _dark = dark;
    _cacheText = null;
    notifyListeners();
  }

  List<MentionSpan> get spans {
    if (_cacheText == text) return _cacheSpans;
    _cacheText = text;
    _cacheSpans = matcher.scan(text);
    return _cacheSpans;
  }

  /// 某个光标偏移落在一个实体提及里时，返回对应的实体。
  Entity? entityAt(int offset) {
    for (final span in spans) {
      if (offset >= span.start && offset <= span.end) {
        return entityById[span.entityId];
      }
    }
    return null;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final raw = text;
    if (raw.isEmpty) {
      return TextSpan(text: '', style: style);
    }

    final mentionSpans = spans;
    final composing = (withComposing &&
            value.composing.isValid &&
            !value.composing.isCollapsed)
        ? value.composing
        : null;

    // 专注模式：光标所在段落淡淡铺底，视线不用来回找。
    final paragraph =
        (highlightParagraph && value.selection.isCollapsed && raw.isNotEmpty)
            ? paragraphBoundsAt(
                raw, value.selection.baseOffset.clamp(0, raw.length))
            : null;

    final cuts = <int>{0, raw.length};
    for (final span in mentionSpans) {
      cuts.add(span.start);
      cuts.add(span.end);
    }
    if (paragraph != null) {
      cuts.add(paragraph.start);
      cuts.add(paragraph.end);
    }
    if (composing != null) {
      cuts.add(composing.start.clamp(0, raw.length));
      cuts.add(composing.end.clamp(0, raw.length));
    }
    final points = cuts.toList()..sort();

    final children = <TextSpan>[];
    // 提及区间按起点有序且互不重叠：游标一路右推，每个分段不再全表扫描。
    var spanCursor = 0;
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      if (end <= start) continue;

      while (spanCursor < mentionSpans.length &&
          mentionSpans[spanCursor].end <= start) {
        spanCursor++;
      }
      Entity? entity;
      if (spanCursor < mentionSpans.length) {
        final span = mentionSpans[spanCursor];
        if (span.start <= start && span.end >= end) {
          entity = entityById[span.entityId];
        }
      }

      TextStyle? segmentStyle;
      if (entity != null) {
        final kind = EntityKind.parse(entity.kind);
        final color = kind.color(_dark ? Brightness.dark : Brightness.light);
        segmentStyle = TextStyle(
          color: color,
          backgroundColor: color.withValues(alpha: _dark ? 0.18 : 0.09),
          fontWeight: FontWeight.w500,
        );
      }

      final inComposing =
          composing != null && start >= composing.start && end <= composing.end;
      if (inComposing) {
        segmentStyle = (segmentStyle ?? const TextStyle()).copyWith(
            decoration: TextDecoration.underline, decorationColor: null);
      }

      if (paragraph != null &&
          start >= paragraph.start &&
          end <= paragraph.end) {
        segmentStyle = (segmentStyle ?? const TextStyle()).copyWith(
          backgroundColor: segmentStyle?.backgroundColor ??
              (_dark ? const Color(0x14FFFFFF) : const Color(0x0A000000)),
        );
      }

      children
          .add(TextSpan(text: raw.substring(start, end), style: segmentStyle));
    }

    return TextSpan(style: style, children: children);
  }
}
