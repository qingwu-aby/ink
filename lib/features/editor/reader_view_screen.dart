import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../core/utils/text_utils.dart';
import '../../domain/taxonomy.dart';
import '../../domain/text/smart_typing.dart';
import '../../providers.dart';

/// 只读的「读者视角」排版预览：去掉编辑器和标记，只留读者会看到的样子。
///
/// 不做分页（分页得按屏幕高度算，略过），只做一列窄栏、衬线字、段首缩进，
/// 字号可以微调。正文从数据库流式读取，编辑页改了这里刷新就是新的。
class ReaderViewScreen extends ConsumerStatefulWidget {
  const ReaderViewScreen({
    super.key,
    required this.projectId,
    required this.chapterId,
  });

  final int projectId;
  final int chapterId;

  @override
  ConsumerState<ReaderViewScreen> createState() => _ReaderViewScreenState();
}

class _ReaderViewScreenState extends ConsumerState<ReaderViewScreen> {
  /// 0 是默认字号，加减各一级，范围 -1..2。
  int _fontStep = 0;
  bool _indent = true;

  @override
  Widget build(BuildContext context) {
    final chapter = ref.watch(chapterProvider(widget.chapterId)).value;
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final paper = dark ? const Color(0xFF141210) : const Color(0xFFFBF7F0);
    final ink = dark ? const Color(0xFFE6DFD2) : const Color(0xFF2A2520);
    final subtle = dark ? const Color(0xFF8F8778) : const Color(0xFF8B8272);
    final fontSize = 17.0 + _fontStep * 1.5;
    final paragraphs =
        chapter == null ? const <String>[] : readerParagraphs(chapter.body);
    final status = chapter == null ? null : ChapterStatus.parse(chapter.status);

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: paper,
        foregroundColor: subtle,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          '读者视角',
          style: TextStyle(fontSize: 13, color: subtle, letterSpacing: 3),
        ),
        actions: [
          IconButton(
            tooltip: _indent ? '取消段首缩进' : '加段首缩进',
            onPressed: () => setState(() => _indent = !_indent),
            icon: Icon(
              _indent
                  ? Icons.format_indent_decrease
                  : Icons.format_indent_increase,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: '字号变小',
            onPressed:
                _fontStep <= -1 ? null : () => setState(() => _fontStep--),
            icon: const Icon(Icons.text_decrease, size: 20),
          ),
          IconButton(
            tooltip: '字号变大',
            onPressed:
                _fontStep >= 2 ? null : () => setState(() => _fontStep++),
            icon: const Icon(Icons.text_increase, size: 20),
          ),
        ],
      ),
      body: chapter == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 72),
                  children: [
                    Text(
                      chapter.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Serif.family,
                        fontFamilyFallback: Serif.fallback,
                        fontSize: 25,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      [
                        if (project != null && project.title.trim().isNotEmpty)
                          project.title,
                        '${countWords(chapter.body)} 字',
                        if (status != null) status.label,
                      ].join(' · '),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: subtle,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Divider(color: subtle.withValues(alpha: 0.22), height: 1),
                    const SizedBox(height: 26),
                    if (paragraphs.isEmpty)
                      Text(
                        '这一章还是空的。',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: subtle, fontSize: 14),
                      ),
                    for (final paragraph in paragraphs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          _indent ? '　　$paragraph' : paragraph,
                          style: TextStyle(
                            fontFamily: Serif.family,
                            fontFamilyFallback: Serif.fallback,
                            fontSize: fontSize,
                            height: 2.0,
                            letterSpacing: 0.4,
                            color: ink,
                          ),
                        ),
                      ),
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        '· 本章完 ·',
                        style: TextStyle(
                          fontSize: 12,
                          color: subtle,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
