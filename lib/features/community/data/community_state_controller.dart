import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../appointments/data/appointments_state_controller.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'models/community_article_model.dart';

/// State controller for the Arunivo Community section synchronized with `public.community_posts`.
class CommunityStateController extends ChangeNotifier {
  static final CommunityStateController _instance =
      CommunityStateController._internal();

  factory CommunityStateController() => _instance;

  CommunityStateController._internal() {
    _articles = _isTestEnv ? List.from(_kInitialSampleArticles) : [];
    if (!_isTestEnv) {
      unawaited(loadFromDatabase());
    }
  }

  late List<CommunityArticleModel> _articles;
  final List<Map<String, String>> _reportedComments = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<CommunityArticleModel> get articles => List.unmodifiable(_articles);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Map<String, String>> get reportedComments =>
      List.unmodifiable(_reportedComments);

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  SupabaseClient? get _supabaseOrNull {
    if (_isTestEnv) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Synchronizes community health posts from `public.community_posts`.
  Future<void> loadFromDatabase() async {
    final client = _supabaseOrNull;
    if (client == null) return;

    try {
      final rows = await client
          .from('community_posts')
          .select()
          .order('created_at', ascending: false);

      final dbPosts = rows.map(CommunityArticleModel.fromMap).toList();
      _articles = dbPosts;
      notifyListeners();
    } catch (e) {
      debugPrint('CommunityStateController: database sync error ($e)');
    }
  }

  /// Retrieves an article by its unique ID.
  CommunityArticleModel? getArticleById(String id) {
    try {
      return _articles.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Filters articles by text search and topic selection.
  List<CommunityArticleModel> getFilteredArticles({
    String query = '',
    CommunityTopic topic = CommunityTopic.all,
  }) {
    final cleanQuery = query.trim().toLowerCase();

    return _articles.where((article) {
      // 1. Topic filter
      if (topic != CommunityTopic.all && article.topic != topic) {
        return false;
      }

      // 2. Text query filter
      if (cleanQuery.isNotEmpty) {
        final matchesTitle = article.title.toLowerCase().contains(cleanQuery);
        final matchesExcerpt = article.excerpt.toLowerCase().contains(
          cleanQuery,
        );
        final matchesAuthor = article.author.name.toLowerCase().contains(
          cleanQuery,
        );
        final matchesBadge = article.topicBadge.toLowerCase().contains(
          cleanQuery,
        );

        if (!matchesTitle &&
            !matchesExcerpt &&
            !matchesAuthor &&
            !matchesBadge) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Toggles the like state for an article and updates counts synchronously.
  void toggleLike(String articleId) {
    final index = _articles.indexWhere((a) => a.id == articleId);
    if (index == -1) return;

    final article = _articles[index];
    final willLike = !article.isLikedByMe;
    final newCount = willLike
        ? article.likeCount + 1
        : (article.likeCount > 0 ? article.likeCount - 1 : 0);

    _articles[index] = article.copyWith(
      isLikedByMe: willLike,
      likeCount: newCount,
    );
    notifyListeners();
    unawaited(_persistArticle(_articles[index]));
  }

  /// Adds a new community post / article to the top of the feed and persists to Supabase.
  /// Enforces that unverified doctors cannot publish in live mode.
  void addArticle(CommunityArticleModel article) {
    if (!_isTestEnv) {
      final user = AuthController.instance.currentUser;
      if (user != null &&
          user.isDoctor &&
          !AppointmentsStateController().doctorProfile.isVerified) {
        debugPrint(
          'CommunityStateController: blocked post from unverified doctor (${user.id})',
        );
        return;
      }
    }
    _articles.insert(0, article);
    notifyListeners();
    unawaited(_persistArticle(article));
  }

  /// Adds a new reader comment to an article and persists to Supabase.
  void addComment(String articleId, String text) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final index = _articles.indexWhere((a) => a.id == articleId);
    if (index == -1) return;

    final article = _articles[index];
    final currentUser = AuthController.instance.currentUser;
    final commentAuthor =
        (currentUser != null && currentUser.fullName.trim().isNotEmpty)
            ? currentUser.fullName.trim()
            : 'Arunivo Member';
    final newComment = ArticleCommentModel(
      id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
      authorName: commentAuthor,
      timestamp: 'Just now',
      content: cleanText,
      isDoctor: currentUser?.isDoctor ?? false,
    );

    final updatedComments = List<ArticleCommentModel>.from(article.comments)
      ..insert(0, newComment);

    _articles[index] = article.copyWith(comments: updatedComments);
    notifyListeners();
    unawaited(_persistArticle(_articles[index]));
  }

  Future<void> _persistArticle(CommunityArticleModel article) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('community_posts').upsert(article.toMap());
    } catch (e) {
      debugPrint('CommunityStateController: failed to persist post ($e)');
    }
  }

  /// Submits a demo moderation report for a comment.
  void reportComment({
    required String articleId,
    required String commentId,
    required String reason,
  }) {
    _reportedComments.add({
      'articleId': articleId,
      'commentId': commentId,
      'reason': reason,
      'timestamp': DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  /// State-preview simulation helpers (for development and widget testing).
  void simulateLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void simulateError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void resetToDefaults() {
    _articles = List.from(_kInitialSampleArticles);
    _reportedComments.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}

/// Curated, authentic, non-prescriptive health editorial sample fixtures.
final List<CommunityArticleModel> _kInitialSampleArticles = [
  const CommunityArticleModel(
    id: 'art_bp_habits',
    title: 'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
    excerpt: 'Simple hydration adjustments, low-sodium dietary habits, and routine evening monitoring can significantly stabilize blood pressure across seasonal shifts in Bangladesh.',
    topic: CommunityTopic.everydayWellness,
    topicBadge: 'Cardiology',
    author: ArticleAuthorModel(
      id: 'auth_dr_tanvir',
      name: 'Dr. Tanvir Hasan',
      role: 'Consultant Cardiologist • Sample Contributor',
      isDoctor: true,
      avatarAsset: 'assets/images/doctor_tanvir.jpg',
    ),
    publishedDate: 'Oct 27, 2026',
    readingTimeMinutes: 4,
    coverImageAsset: 'assets/images/post_bp_habits.jpg',
    intro: 'Seasonal temperature fluctuations often place subtle cardiovascular strain on individuals managing borderline or established hypertension. In Bangladesh, shifts between warm humid afternoons and cooler evenings can alter vascular resistance and hydration status.',
    sections: [
      ArticleSectionModel(
        heading: '1. Maintain Consistent Fluid Intake',
        body: 'During transitional weather, thirst cues can become less noticeable. Dehydration prompts blood vessels to constrict slightly, leading to unexpected systolic spikes.',
        bulletPoints: [
          'Aim for 2 to 2.5 liters of clean water distributed across daytime hours.',
          'Moderate high-sugar cold beverages and concentrated tea intake.',
          'Include light coconut water or mild lemon water when spending extended time outdoors.',
        ],
      ),
      ArticleSectionModel(
        heading: '2. Mindful Dietary Salt Control',
        body: 'Traditional comfort snacks and pickled condiments (achar) often contain high concentrations of sodium that counteract lifestyle blood pressure control.',
        bulletPoints: [
          'Taste dishes before adding tabletop salt during meals.',
          'Replace extra salt with fragrant herbs, garlic, and fresh coriander.',
          'Favor home-cooked vegetable curries over processed packaged snacks.',
        ],
      ),
      ArticleSectionModel(
        heading: '3. Standardized Home Blood Pressure Checks',
        body: 'Avoid measuring blood pressure immediately after rushing or climbing stairs. Rest quietly in a seated position for five minutes before taking a reading.',
      ),
    ],
    takeaway: 'Consistency in small everyday habits—steady hydration, mindful sodium moderation, and resting before readings—creates long-term cardiovascular stability.',
    likeCount: 42,
    isLikedByMe: false,
    comments: [
      ArticleCommentModel(
        id: 'c_bp_1',
        authorName: 'Karimul Islam',
        timestamp: '3 hours ago',
        content: 'The advice about resting 5 minutes before checking blood pressure made a noticeable difference in my daily log readings.',
      ),
      ArticleCommentModel(
        id: 'c_bp_2',
        authorName: 'Dr. Tanvir Hasan',
        timestamp: '2 hours ago',
        content: 'Glad this helped, Karimul. Ensuring proper arm cuff placement at heart level is equally essential for accuracy.',
        isDoctor: true,
      ),
      ArticleCommentModel(
        id: 'c_bp_3',
        authorName: 'Nusrat Jahan Chowdhury',
        timestamp: 'Yesterday',
        content: 'Thank you for highlighting seasonal weather shifts. Hydration in humid afternoons is indeed tricky to balance.',
      ),
    ],
  ),

  const CommunityArticleModel(
    id: 'art_blood_prep',
    title: 'Essential Pre-Donation Guidelines for Voluntary Blood Donors',
    excerpt: 'Adequate hydration, restorative sleep, and a balanced iron-rich meal 2-3 hours before donating ensure donor comfort and prompt recovery.',
    topic: CommunityTopic.bloodDonation,
    topicBadge: 'Donor Health',
    author: ArticleAuthorModel(
      id: 'auth_arunivo_donor_care',
      name: 'Arunivo Donor Care',
      role: 'Voluntary Network Guide • Arunivo Editorial',
      isDoctor: false,
      avatarAsset: null,
    ),
    publishedDate: 'Oct 26, 2026',
    readingTimeMinutes: 3,
    coverImageAsset: 'assets/images/post_blood_donation.jpg',
    intro: 'Voluntary blood donation is one of the most impactful acts of community solidarity. Preparing your body beforehand prevents post-donation lightheadedness and ensures a seamless experience for both donor and recipient.',
    sections: [
      ArticleSectionModel(
        heading: 'Prioritize Hydration Before Arriving',
        body: 'Blood volume is largely composed of water. Drinking 500ml of clean drinking water or oral rehydration fluids 30 to 60 minutes prior to donation helps maintain blood volume and ease venipuncture.',
      ),
      ArticleSectionModel(
        heading: 'Never Donate on an Empty Stomach',
        body: 'Fasting before blood donation is a common misconception. Eating a balanced meal containing complex carbohydrates and iron 2 to 3 hours prior provides steady blood glucose.',
        bulletPoints: [
          'Good meal options: Rice with lentils (daal), leafy greens, or boiled eggs.',
          'Avoid greasy or heavily fried snacks right before donation.',
          'Get at least 6 to 7 hours of undisturbed sleep the night before.',
        ],
      ),
      ArticleSectionModel(
        heading: 'Post-Donation Rest Routine',
        body: 'Remain seated in the recovery area for at least 10 to 15 minutes while enjoying juice or light refreshments. Avoid lifting heavy items with the donation arm for the rest of the day.',
      ),
    ],
    takeaway: 'Proper fluid intake, a nutritious pre-donation meal, and 15 minutes of calm rest protect donor health and support the voluntary blood supply.',
    likeCount: 58,
    isLikedByMe: false,
    comments: [
      ArticleCommentModel(
        id: 'c_bl_1',
        authorName: 'Mahmudul R.',
        timestamp: '5 hours ago',
        content: 'I used to feel dizzy after donating until I started having a full meal 2 hours beforehand as advised here.',
      ),
      ArticleCommentModel(
        id: 'c_bl_2',
        authorName: 'Tanzeem Ahmed',
        timestamp: '1 day ago',
        content: 'Great reminder for all voluntary donors in our community blood network!',
      ),
    ],
  ),

  const CommunityArticleModel(
    id: 'art_nutrition_greens',
    title: 'Balanced Traditional Meals: Incorporating Local Greens and Lentils',
    excerpt: 'Exploring accessible seasonal greens, lentils, and fresh fish to build nutritious, high-protein daily meals without expensive supplements.',
    topic: CommunityTopic.nutrition,
    topicBadge: 'Nutrition',
    author: ArticleAuthorModel(
      id: 'auth_dr_nusrat',
      name: 'Dr. Nusrat Jahan',
      role: 'Internal Medicine Specialist • Sample Contributor',
      isDoctor: true,
      avatarAsset: 'assets/images/doctor_nusrat.jpg',
    ),
    publishedDate: 'Oct 25, 2026',
    readingTimeMinutes: 5,
    coverImageAsset: 'assets/images/post_nutrition.jpg',
    intro: 'A nutritionally complete diet does not require exotic imported superfoods. Traditional ingredients found abundantly in Bangladesh bazaars—such as seasonal shak (greens), local lentils, and freshwater fish—provide an optimal micronutrient profile when prepared thoughtfully.',
    sections: [
      ArticleSectionModel(
        heading: '1. The Power of Seasonal Greens (Shak)',
        body: 'Locally accessible greens like Lal Shak, Pui Shak, and Palong Shak are exceptionally rich in vitamin A, iron, dietary fiber, and protective antioxidants.',
        bulletPoints: [
          'Pair leafy greens with a squeeze of fresh lime juice; vitamin C enhances non-heme iron absorption significantly.',
          'Avoid excessive over-boiling or heavy frying to retain heat-sensitive vitamins.',
          'Incorporate at least one cup of greens into your daily midday meal.',
        ],
      ),
      ArticleSectionModel(
        heading: '2. Combining Lentils for Complete Protein',
        body: 'Mixing different types of lentils (such as Masoor, Moong, and Chholar Daal) alongside rice delivers complementary amino acid profiles, serving as a dependable, budget-friendly protein source for the whole family.',
      ),
      ArticleSectionModel(
        heading: '3. Cooking Oil Moderation',
        body: 'While mustard and soybean oils provide essential fatty acids, moderation is key. Using measured spoonfuls rather than pouring directly from the bottle prevents surplus caloric intake.',
      ),
    ],
    takeaway: 'Local seasonal greens, diverse lentils, and mindful oil usage form the foundation of accessible, nutrient-dense nutrition for Bangladeshi households.',
    likeCount: 36,
    isLikedByMe: false,
    comments: [
      ArticleCommentModel(
        id: 'c_nut_1',
        authorName: 'Farhana Akhter',
        timestamp: '4 hours ago',
        content: 'Adding lime juice to lal shak is such a simple yet effective tip for iron absorption. Very practical guidance.',
      ),
    ],
  ),

  const CommunityArticleModel(
    id: 'art_sleep_clarity',
    title: 'Restful Sleep & Mental Clarity: Practical Evening Decompression',
    excerpt: 'How screen boundaries, mindful evening routines, and consistent sleep windows protect cognitive focus and reduce everyday stress.',
    topic: CommunityTopic.mentalWellbeing,
    topicBadge: 'Mental Health',
    author: ArticleAuthorModel(
      id: 'auth_dr_kamrul',
      name: 'Dr. Kamrul Ahsan',
      role: 'Neurologist • Sample Contributor',
      isDoctor: true,
      avatarAsset: 'assets/images/doctor_kamrul.jpg',
    ),
    publishedDate: 'Oct 24, 2026',
    readingTimeMinutes: 4,
    coverImageAsset: 'assets/images/post_sleep.jpg',
    intro: 'Chronic digital connectivity and irregular sleeping hours frequently interfere with natural melatonin secretion. Establishing a consistent wind-down routine allows neural networks to consolidate memory and clear cognitive fatigue.',
    sections: [
      ArticleSectionModel(
        heading: 'The 45-Minute Digital Curfew',
        body: 'Blue light emissions from mobile screens mimic daytime sunlight, signalling the pineal gland to delay sleep-inducing hormone production.',
        bulletPoints: [
          'Charge mobile devices away from the bed to prevent midnight browsing.',
          'Switch overhead lights to warm ambient lighting after 9:00 PM.',
          'Replace screen time with light reading, journaling, or quiet conversation.',
        ],
      ),
      ArticleSectionModel(
        heading: 'Consistent Sleep & Wake Anchors',
        body: 'Going to sleep and waking up within a 30-minute window every day reinforces circadian rhythms, resulting in deeper, more restorative REM cycles and sharper daytime attention.',
      ),
    ],
    takeaway: 'Protecting the 45 minutes before sleep from digital stimulation is the most reliable way to restore daytime clarity and mental wellbeing.',
    likeCount: 51,
    isLikedByMe: false,
    comments: [
      ArticleCommentModel(
        id: 'c_slp_1',
        authorName: 'Shahriar Kabir',
        timestamp: '6 hours ago',
        content: 'Keeping the phone across the room made an immediate difference. I fall asleep in 15 minutes now.',
      ),
    ],
  ),

  const CommunityArticleModel(
    id: 'art_family_hydration',
    title: 'Safe Hydration & Electrolyte Care During Warm Weather Spells',
    excerpt: 'Recognizing early dehydration warning signs in children and elderly family members, with safe oral hydration practices.',
    topic: CommunityTopic.familyHealth,
    topicBadge: 'Family Health',
    author: ArticleAuthorModel(
      id: 'auth_dr_meherun',
      name: 'Dr. Meherun Nisa',
      role: 'Pediatrician • Sample Contributor',
      isDoctor: true,
      avatarAsset: 'assets/images/doctor_meherun.jpg',
    ),
    publishedDate: 'Oct 23, 2026',
    readingTimeMinutes: 3,
    coverImageAsset: 'assets/images/post_hydration.jpg',
    intro: 'During prolonged warm weather periods in Bangladesh, young children and senior family members are especially vulnerable to rapid fluid loss through sweat. Early vigilance prevents heat exhaustion and electrolyte imbalance.',
    sections: [
      ArticleSectionModel(
        heading: 'Recognizing Early Dehydration Signs',
        body: 'Children may not articulate thirst clearly. Watch for dry lips, decreased playful energy, sunken eyes, or reduced urination frequency.',
        bulletPoints: [
          'Offer small sips of water frequently rather than forcing large quantities all at once.',
          'Prepare oral rehydration salts (ORS) strictly according to package measurements using clean, boiled water.',
          'Never add extra sugar or condensed milk to standard ORS solutions.',
        ],
      ),
      ArticleSectionModel(
        heading: 'Care for Senior Family Members',
        body: 'Elderly relatives often experience diminished thirst sensation. Encourage scheduled fluid intake throughout the morning and afternoon.',
      ),
    ],
    takeaway: 'Frequent small sips of clean water and correctly prepared oral fluids protect vulnerable family members during warm weather.',
    likeCount: 29,
    isLikedByMe: false,
    comments: [
      ArticleCommentModel(
        id: 'c_hyd_1',
        authorName: 'Nasima Begum',
        timestamp: '1 day ago',
        content: 'Crucial advice about preparing ORS with exact water measurements. Many people make it too concentrated without realizing.',
      ),
    ],
  ),
];
