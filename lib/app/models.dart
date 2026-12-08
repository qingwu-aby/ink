/// 应用层可见的数据模型清单。
///
/// 模型目前仍由 drift 从 `data/db` 的表定义生成；UI/features 通过本 barrel
/// 引用它们，避免直接 `import` `data/db/app_database.dart` 的实现细节。
/// 后续可把纯数据模型迁到 `domain` 层，这里再改成 domain 的再导出。
library;

export '../data/db/app_database.dart'
    show
        AiFinding,
        AppSetting,
        BookPlan,
        Chapter,
        ChapterOutline,
        ChapterOutlineCard,
        ChapterVersion,
        DailyWord,
        Entity,
        EntityFact,
        ExtractionCandidate,
        ExtractionCandidateDraft,
        Foreshadow,
        Mention,
        MentionSpan,
        Paragraph,
        ParagraphHit,
        Plotline,
        PlotlineBeat,
        Project,
        ProjectStats,
        ProjectTombstone,
        Relation,
        ReviewIssue,
        Scene,
        StoryEvent,
        SyncMark,
        Volume,
        VolumeCard;
