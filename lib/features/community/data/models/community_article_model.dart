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
}
