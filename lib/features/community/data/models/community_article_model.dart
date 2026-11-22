import 'package:flutter/foundation.dart';

/// Supported editorial health topics in the Arunivo Community section.
enum CommunityTopic {
  all('All'),
  everydayWellness('Everyday wellness'),
  nutrition('Nutrition'),
  mentalWellbeing('Mental wellbeing'),
  familyHealth('Family health'),
  bloodDonation('Blood donation');

  final String label;
  const CommunityTopic(this.label);
}

/// Author identity model for medical contributors and Arunivo editorial staff.
@immutable
class ArticleAuthorModel {
  final String id;
  final String name;
  final String role;
  final bool isDoctor;
  final String? avatarAsset;

  const ArticleAuthorModel({
    required this.id,
    required this.name,
    required this.role,
    this.isDoctor = false,
    this.avatarAsset,
  });
}

/// Comment presentation model for readers and contributors.
@immutable
class ArticleCommentModel {
  final String id;
  final String authorName;
  final String timestamp;
  final String content;
  final bool isDoctor;

  const ArticleCommentModel({
    required this.id,
    required this.authorName,
    required this.timestamp,
    required this.content,
    this.isDoctor = false,
  });

  ArticleCommentModel copyWith({
    String? id,
    String? authorName,
    String? timestamp,
    String? content,
    bool? isDoctor,
  }) {
    return ArticleCommentModel(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      timestamp: timestamp ?? this.timestamp,
      content: content ?? this.content,
      isDoctor: isDoctor ?? this.isDoctor,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'author_name': authorName,
      'timestamp': timestamp,
      'content': content,
      'is_doctor': isDoctor,
    };
  }

  factory ArticleCommentModel.fromMap(Map<String, dynamic> map) {
    return ArticleCommentModel(
      id: map['id'] as String? ?? 'c_${DateTime.now().millisecondsSinceEpoch}',
      authorName: map['author_name'] as String? ?? 'Reader',
      timestamp: map['timestamp'] as String? ?? 'Just now',
      content: map['content'] as String? ?? '',
      isDoctor: map['is_doctor'] as bool? ?? false,
    );
  }
}

/// Structured editorial section within an article.
@immutable
class ArticleSectionModel {
  final String? heading;
  final String body;
  final List<String>? bulletPoints;

  const ArticleSectionModel({
    this.heading,
    required this.body,
    this.bulletPoints,
  });

  Map<String, dynamic> toMap() {
    return {
      'heading': heading,
      'body': body,
      'bullet_points': bulletPoints,
    };
  }

  factory ArticleSectionModel.fromMap(Map<String, dynamic> map) {
    final rawBullets = map['bullet_points'];
    List<String>? bullets;
    if (rawBullets is List) {
      bullets = rawBullets.map((e) => e.toString()).toList();
    }
    return ArticleSectionModel(
      heading: map['heading'] as String?,
      body: map['body'] as String? ?? '',
      bulletPoints: bullets,
    );
  }
}

/// Immutable community article model representing an editorial post.
@immutable
class CommunityArticleModel {
  final String id;
  final String title;
  final String excerpt;
  final CommunityTopic topic;
  final String topicBadge;
  final ArticleAuthorModel author;
  final String publishedDate;
  final int readingTimeMinutes;
  final String coverImageAsset;
  final Uint8List? coverImageBytes;
  final String intro;
  final List<ArticleSectionModel> sections;
  final String takeaway;
  final int likeCount;
  final bool isLikedByMe;
  final List<ArticleCommentModel> comments;

  const CommunityArticleModel({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.topic,
    required this.topicBadge,
    required this.author,
    required this.publishedDate,
    required this.readingTimeMinutes,
    required this.coverImageAsset,
    this.coverImageBytes,
    required this.intro,
    required this.sections,
    required this.takeaway,
    required this.likeCount,
    this.isLikedByMe = false,
    required this.comments,
  });

  CommunityArticleModel copyWith({
    String? id,
    String? title,
    String? excerpt,
    CommunityTopic? topic,
    String? topicBadge,
    ArticleAuthorModel? author,
    String? publishedDate,
    int? readingTimeMinutes,
    String? coverImageAsset,
    Uint8List? coverImageBytes,
    String? intro,
    List<ArticleSectionModel>? sections,
    String? takeaway,
    int? likeCount,
    bool? isLikedByMe,
    List<ArticleCommentModel>? comments,
  }) {
    return CommunityArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      topic: topic ?? this.topic,
      topicBadge: topicBadge ?? this.topicBadge,
      author: author ?? this.author,
      publishedDate: publishedDate ?? this.publishedDate,
      readingTimeMinutes: readingTimeMinutes ?? this.readingTimeMinutes,
      coverImageAsset: coverImageAsset ?? this.coverImageAsset,
      coverImageBytes: coverImageBytes ?? this.coverImageBytes,
      intro: intro ?? this.intro,
      sections: sections ?? this.sections,
      takeaway: takeaway ?? this.takeaway,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'excerpt': excerpt,
      'topic': topic.name,
      'topic_badge': topicBadge,
      'author_id': author.id,
      'author_name': author.name,
      'author_role': author.role,
      'author_is_doctor': author.isDoctor,
      'author_avatar': author.avatarAsset,
      'published_date': publishedDate,
      'reading_time_minutes': readingTimeMinutes,
      'cover_image_asset': coverImageAsset,
      'intro': intro,
      'sections': sections.map((s) => s.toMap()).toList(),
      'takeaway': takeaway,
      'like_count': likeCount,
      'comments': comments.map((c) => c.toMap()).toList(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory CommunityArticleModel.fromMap(Map<String, dynamic> map) {
    final rawSections = map['sections'] as List<dynamic>? ?? const [];
    final rawComments = map['comments'] as List<dynamic>? ?? const [];

    return CommunityArticleModel(
      id: map['id'] as String? ?? 'art_${DateTime.now().millisecondsSinceEpoch}',
      title: map['title'] as String? ?? '',
      excerpt: map['excerpt'] as String? ?? '',
      topic: CommunityTopic.values.firstWhere(
        (t) => t.name == map['topic'],
        orElse: () => CommunityTopic.everydayWellness,
      ),
      topicBadge: map['topic_badge'] as String? ?? 'General Health',
      author: ArticleAuthorModel(
        id: map['author_id'] as String? ?? 'admin_editorial',
        name: map['author_name'] as String? ?? 'Arunivo Editorial Desk',
        role: map['author_role'] as String? ?? 'Verified Healthcare Editorial',
        isDoctor: map['author_is_doctor'] as bool? ?? true,
        avatarAsset: (map['author_avatar'] as String?)?.trim().isNotEmpty == true
            ? (map['author_avatar'] as String).trim()
            : null,
      ),
      publishedDate: map['published_date'] as String? ?? 'Today',
      readingTimeMinutes: (map['reading_time_minutes'] as num?)?.toInt() ?? 3,
      coverImageAsset: map['cover_image_asset'] as String? ??
          'assets/images/post_bp_habits.jpg',
      intro: map['intro'] as String? ?? '',
      sections: rawSections
          .whereType<Map<String, dynamic>>()
          .map(ArticleSectionModel.fromMap)
          .toList(),
      takeaway: map['takeaway'] as String? ?? '',
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
      comments: rawComments
          .whereType<Map<String, dynamic>>()
          .map(ArticleCommentModel.fromMap)
          .toList(),
    );
  }
}
