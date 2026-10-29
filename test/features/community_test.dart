import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/community/data/community_state_controller.dart';
import 'package:arunivo_app/features/community/presentation/screens/article_detail_screen.dart';
import 'package:arunivo_app/features/community/presentation/screens/community_feed_screen.dart';
import 'package:arunivo_app/features/community/presentation/widgets/article_card.dart';
import 'package:arunivo_app/features/community/presentation/widgets/community_share_sheet.dart';
import 'package:arunivo_app/features/community/presentation/widgets/report_comment_sheet.dart';

void main() {
  setUp(() {
    CommunityStateController().resetToDefaults();
  });

  Widget buildCommunityFeedApp() {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: const CommunityFeedScreen(),
    );
  }

  Widget buildArticleDetailApp({
    String articleId = 'art_bp_habits',
    bool initialScrollToComments = false,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: ArticleDetailScreen(
        articleId: articleId,
        initialScrollToComments: initialScrollToComments,
      ),
    );
  }

  group('Arunivo Community Health Editorial Experience Tests', () {
    testWidgets(
      '1. Community feed renders intro, search, topic chips, and articles',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildCommunityFeedApp());
        await tester.pumpAndSettle();

        // Check introduction
        expect(find.text('ARUNIVO COMMUNITY'), findsOneWidget);
        expect(
          find.text('Health knowledge, thoughtfully shared.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Explore health stories and practical information from doctors and the Arunivo team.',
          ),
          findsOneWidget,
        );

        // Check search bar
        expect(find.text('Search articles or health topics'), findsOneWidget);

        // Check topic chips
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Everyday wellness'), findsOneWidget);
        expect(find.text('Nutrition'), findsOneWidget);

        // Check first sample article is displayed
        expect(
          find.text(
            'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
          ),
          findsOneWidget,
        );
        expect(find.text('Dr. Tanvir Hasan'), findsOneWidget);
        expect(find.text('4m read'), findsOneWidget);
        expect(find.text('Read article'), findsWidgets);
      },
    );

    testWidgets(
      '2. Search filters articles and shows empty state when no matches',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildCommunityFeedApp());
        await tester.pumpAndSettle();

        final searchField = find.byType(TextField);
        expect(searchField, findsOneWidget);

        // Enter search query that matches 'Blood Pressure'
        await tester.enterText(searchField, 'Blood Pressure');
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
          ),
          findsOneWidget,
        );
        expect(find.byType(ArticleCard), findsOneWidget);

        // Enter query with zero matches
        await tester.enterText(searchField, 'NonexistentTopic123');
        await tester.pumpAndSettle();

        expect(find.text('No Matching Articles'), findsOneWidget);
        expect(find.text('Reset Filters'), findsOneWidget);

        // Tap Reset Filters
        await tester.tap(find.text('Reset Filters'));
        await tester.pumpAndSettle();

        // All articles restored
        expect(
          find.text(
            'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('3. Topic chips filter articles by topic category', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildCommunityFeedApp());
      await tester.pumpAndSettle();

      // Tap 'Everyday wellness' chip
      await tester.tap(find.text('Everyday wellness'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
        ),
        findsOneWidget,
      );

      // Tap 'All' chip to reset
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '4. Article detail screen renders full body, takeaway, and disclaimer',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildArticleDetailApp(articleId: 'art_bp_habits'),
        );
        await tester.pumpAndSettle();

        // Header title
        expect(find.text('Arunivo Journal'), findsOneWidget);

        // Title & topic
        expect(find.text('CARDIOLOGY'), findsOneWidget);
        expect(
          find.text(
            'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
          ),
          findsOneWidget,
        );

        // Author details (present in author box and in author's comment)
        expect(find.text('Dr. Tanvir Hasan'), findsWidgets);

        // Sections
        expect(
          find.text('1. Maintain Consistent Fluid Intake'),
          findsOneWidget,
        );
        expect(find.text('2. Mindful Dietary Salt Control'), findsOneWidget);

        // Key Takeaway box
        expect(find.text('Key Takeaway'), findsOneWidget);

        // Educational medical disclaimer
        expect(
          find.text(
            'For general health education only. This content is not a substitute for advice from a qualified medical professional.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('5. Like action synchronizes state and count', (
      WidgetTester tester,
    ) async {
      final controller = CommunityStateController();
      final initialLikes = controller
          .getArticleById('art_bp_habits')!
          .likeCount;
      expect(controller.getArticleById('art_bp_habits')!.isLikedByMe, isFalse);

      await tester.pumpWidget(
        buildArticleDetailApp(articleId: 'art_bp_habits'),
      );
      await tester.pumpAndSettle();

      // Find AppBar Like button via tooltip
      final likeButton = find.byTooltip('Like');
      expect(likeButton, findsOneWidget);

      // Tap to like
      await tester.tap(likeButton);
      await tester.pumpAndSettle();

      // Controller and UI updated
      expect(controller.getArticleById('art_bp_habits')!.isLikedByMe, isTrue);
      expect(
        controller.getArticleById('art_bp_habits')!.likeCount,
        initialLikes + 1,
      );

      // Find AppBar Unlike button via tooltip
      final unlikeButton = find.byTooltip('Unlike');
      expect(unlikeButton, findsOneWidget);

      // Tap again to unlike
      await tester.tap(unlikeButton);
      await tester.pumpAndSettle();

      // Count restored
      expect(controller.getArticleById('art_bp_habits')!.isLikedByMe, isFalse);
      expect(
        controller.getArticleById('art_bp_habits')!.likeCount,
        initialLikes,
      );
    });

    testWidgets(
      '6. Comment composer adds new comment and validates empty submission',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildArticleDetailApp(articleId: 'art_bp_habits'),
        );
        await tester.pumpAndSettle();

        // Scroll down to the comment composer
        final postButton = find.text('Post Comment');
        await tester.scrollUntilVisible(
          postButton,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(postButton, findsOneWidget);

        // Tap 'Post Comment' with empty text field
        await tester.tap(postButton);
        await tester.pumpAndSettle();

        // Verify validation message
        expect(
          find.text('Please write a comment before submitting.'),
          findsOneWidget,
        );

        // Enter valid comment text
        final commentField = find.widgetWithText(
          TextField,
          'Share a respectful reflection or general question...',
        );
        expect(commentField, findsOneWidget);

        await tester.enterText(
          commentField,
          'Very helpful article on hydration and blood pressure.',
        );
        await tester.pumpAndSettle();

        // Submit comment
        await tester.tap(postButton);
        await tester.pumpAndSettle();

        // Verify new comment is displayed and count updated from 3 to 4
        expect(find.text('Reader Reflections (4)'), findsOneWidget);
        expect(
          find.text('Very helpful article on hydration and blood pressure.'),
          findsOneWidget,
        );
        expect(find.text('Reader (Demo)'), findsOneWidget);
      },
    );

    testWidgets('7. Share sheet opens with copy options', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildArticleDetailApp(articleId: 'art_bp_habits'),
      );
      await tester.pumpAndSettle();

      // Tap share action in AppBar
      final shareButton = find.byTooltip('Share article');
      expect(shareButton, findsOneWidget);

      await tester.tap(shareButton);
      await tester.pumpAndSettle();

      // Verify Share Sheet opened
      expect(find.byType(CommunityShareSheet), findsOneWidget);
      expect(find.text('Share Health Article'), findsOneWidget);
      expect(find.text('Copy Title & Excerpt'), findsOneWidget);
      expect(find.text('Copy Article Link (Demo)'), findsOneWidget);

      // Tap Copy Title & Excerpt
      await tester.tap(find.text('Copy Title & Excerpt'));
      await tester.pumpAndSettle();

      // Verify sheet dismissed
      expect(find.byType(CommunityShareSheet), findsNothing);
    });

    testWidgets(
      '8. Report comment sheet allows submitting demo moderation report',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildArticleDetailApp(articleId: 'art_bp_habits'),
        );
        await tester.pumpAndSettle();

        // Scroll to comments section
        final reportButtons = find.byTooltip('Report comment');
        await tester.scrollUntilVisible(
          reportButtons.first,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        // Tap report on first comment
        await tester.tap(reportButtons.first);
        await tester.pumpAndSettle();

        // Verify ReportCommentSheet is shown
        expect(find.byType(ReportCommentSheet), findsOneWidget);
        expect(find.text('Report Comment'), findsOneWidget);
        expect(
          find.text('Inaccurate or unverified medical claim'),
          findsOneWidget,
        );

        // Tap submit report
        final submitReportBtn = find.text('Submit Demo Report');
        expect(submitReportBtn, findsOneWidget);

        await tester.tap(submitReportBtn);
        await tester.pumpAndSettle();

        // Verify report was recorded in controller and sheet dismissed
        expect(find.byType(ReportCommentSheet), findsNothing);
        expect(CommunityStateController().reportedComments.length, 1);
      },
    );
  });
}
