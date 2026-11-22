import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'models/blood_request_model.dart';

/// State controller managing blood requests, voluntary donor profiles,
/// donation offers, 90-day cooldown tracking, and verified donation history.
///
/// Synchronizes with Supabase database tables (`public.blood_requests`,
/// `public.donor_profiles`, `public.donation_offers`, `public.donation_history`)
/// while maintaining instantaneous optimistic UI updates.
class BloodStateController extends ChangeNotifier {
  static final BloodStateController _instance =
      BloodStateController._internal();
  factory BloodStateController() => _instance;

  BloodStateController._internal() {
    if (_isTestEnv) {
      _initSampleData();
    }
    AuthController.instance.addListener(_onAuthChanged);
    if (!_isTestEnv) {
      unawaited(loadFromDatabase());
    }
  }

  /// Hardcoded mock/sample request IDs from early prototype fixtures.
  static const Set<String> mockRequestIds = {
    'REQ-BD-101',
    'REQ-BD-102',
    'REQ-BD-103',
    'REQ-BD-104',
    'REQ-BD-105',
  };

  /// Hardcoded mock/sample donation history IDs.
  static const Set<String> mockHistoryIds = {
    'DON-2026-001',
    'DON-2026-002',
  };

  final List<BloodRequestModel> _requests = [];
  final List<DonationOfferModel> _offers = [];
  final List<DonationHistoryRecord> _donationHistory = [];
  DonorProfileModel? _currentDonorProfile;
  bool _isLoadingFromDb = false;

  List<BloodRequestModel> get requests => List.unmodifiable(_requests);
  List<DonationOfferModel> get offers => List.unmodifiable(_offers);
  List<DonationHistoryRecord> get donationHistory =>
      List.unmodifiable(_donationHistory);
  DonorProfileModel? get currentDonorProfile => _currentDonorProfile;
  bool get hasDonorProfile => _currentDonorProfile != null;
  bool get isLoadingFromDb => _isLoadingFromDb;

  /// Checks whether a donation offer is currently active (in progress).
  ///
  /// An offer is considered no longer active if:
  /// - It was withdrawn or unable to proceed (medically deferred).
  /// - The associated request has blood receipt confirmed (`BloodReceiptConfirmation.bloodReceived`).
  /// - The associated request has been fulfilled (`BloodRequestStatus.fulfilled`).
  /// - A donation certificate/history record has already been issued for it.
  bool isOfferActive(DonationOfferModel offer) {
    if (offer.progress == DonationOfferProgress.withdrawn ||
        offer.progress == DonationOfferProgress.unableToProceed ||
        offer.progress == DonationOfferProgress.donationReportedComplete) {
      return false;
    }

    final req = getRequestById(offer.requestId);
    if (req != null) {
      if (req.receiptConfirmation == BloodReceiptConfirmation.bloodReceived ||
          req.status == BloodRequestStatus.fulfilled ||
          req.status == BloodRequestStatus.cancelled ||
          req.status == BloodRequestStatus.expired) {
        return false;
      }
    }

    // Also check if this donation is already recorded in donation history
    final hasHistory = _donationHistory.any(
      (h) =>
          (h.requestId != null && h.requestId == offer.requestId) ||
          h.id.contains(offer.requestId) ||
          (req != null &&
              h.hospitalName == req.hospitalName &&
              h.recipientName == req.contactName),
    );
    if (hasHistory) {
      return false;
    }

    return true;
  }

  /// Returns only currently active donation offers submitted by the current user
  /// (excluding completed, fulfilled, or cancelled donations).
  List<DonationOfferModel> get activeOffers => _offers
      .where((o) =>
          (o.donorUserId == null ||
              o.donorUserId == _activeUserId ||
              _activeUserId == 'default_user') &&
          isOfferActive(o))
      .toList();

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  String get _activeUserId {
    final customUserId = AuthController.instance.currentUser?.id;
    if (customUserId != null && customUserId.isNotEmpty) {
      return customUserId;
    }
    try {
      final supaUserId = Supabase.instance.client.auth.currentUser?.id;
      if (supaUserId != null && supaUserId.isNotEmpty) {
        return supaUserId;
      }
    } catch (_) {}
    return 'default_user';
  }

  SupabaseClient? get _supabaseOrNull {
    if (_isTestEnv) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  void _onAuthChanged() {
    if (!_isTestEnv) {
      unawaited(loadFromDatabase());
    }
  }

  /// Loads requests, offers, donor profile, and donation history from Supabase.
  Future<void> loadFromDatabase() async {
    final client = _supabaseOrNull;
    if (client == null) return;

    _isLoadingFromDb = true;
    notifyListeners();

    try {
      final userId = _activeUserId;

      // 1. Fetch Blood Requests
      final reqRows = await client
          .from('blood_requests')
          .select()
          .order('created_at', ascending: false);

      _requests
        ..clear()
        ..addAll(
          reqRows
              .where((row) => !mockRequestIds.contains(row['id']))
              .map(
                (row) => BloodRequestModel.fromMap(
                  row,
                  currentUserId: userId,
                ),
              ),
        );

      // 2. Fetch Donation Offers
      final offerRows = await client
          .from('donation_offers')
          .select()
          .order('created_at', ascending: false);

      _offers
        ..clear()
        ..addAll(
          offerRows
              .where((row) => !mockRequestIds.contains(row['request_id']))
              .map(DonationOfferModel.fromMap),
        );

      // 3. Fetch Current User's Donor Profile
      final profileRow = await client
          .from('donor_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (profileRow != null) {
        _currentDonorProfile = DonorProfileModel.fromMap(profileRow);
      } else {
        _currentDonorProfile = null;
      }

      // 4. Fetch Donation History (filtered for this user if authenticated)
      var historyQuery = client.from('donation_history').select();
      if (userId != 'default_user') {
        historyQuery = historyQuery.eq('donor_user_id', userId);
      }
      final historyRows =
          await historyQuery.order('donation_date', ascending: false);

      _donationHistory
        ..clear()
        ..addAll(
          historyRows
              .where((row) => !mockHistoryIds.contains(row['id']))
              .map(DonationHistoryRecord.fromMap),
        );
    } catch (e) {
      debugPrint('BloodStateController: database sync error ($e)');
    } finally {
      _isLoadingFromDb = false;
      notifyListeners();
    }
  }

  void _initSampleData() {
    final now = DateTime.now();

    _requests.addAll([
      BloodRequestModel(
        id: 'REQ-BD-101',
        bloodGroup: 'O+',
        componentType: 'Whole Blood',
        patientCondition: 'Emergency Surgery',
        unitsRequested: 2,
        unitsCollected: 1,
        hospitalName: 'Dhaka Medical College Hospital',
        district: 'Dhaka',
        area: 'Bakshibazar',
        requiredDate: now.add(const Duration(hours: 14)),
        requiredTime: '11:00 AM',
        urgency: BloodUrgencyLevel.urgent,
        status: BloodRequestStatus.active,
        receiptConfirmation: BloodReceiptConfirmation.awaitingConfirmation,
        contactName: 'Rafiqul Islam',
        contactPhone: '+880 1711-234567',
        relationshipToPatient: 'Brother',
        coordinationNote:
            'Scheduled for heart surgery tomorrow noon. 1 unit coordinated.',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      BloodRequestModel(
        id: 'REQ-BD-102',
        creatorUserId: 'default_user',
        bloodGroup: 'A+',
        componentType: 'Whole Blood',
        patientCondition: 'Emergency Surgery',
        unitsRequested: 1,
        unitsCollected: 0,
        hospitalName: 'Chattogram Medical College Hospital (CMCH)',
        district: 'Chattogram',
        area: 'Panchlaish',
        requiredDate: now.add(const Duration(days: 1, hours: 2)),
        requiredTime: '03:30 PM',
        urgency: BloodUrgencyLevel.standard,
        status: BloodRequestStatus.active,
        receiptConfirmation: BloodReceiptConfirmation.awaitingConfirmation,
        contactName: 'Nasrin Akhter',
        contactPhone: '+880 1819-876543',
        relationshipToPatient: 'Daughter',
        coordinationNote: 'Post-operative recovery blood backup.',
        createdAt: now.subtract(const Duration(hours: 6)),
        isCreatedByCurrentUser: true,
      ),
      BloodRequestModel(
        id: 'REQ-BD-103',
        bloodGroup: 'B+',
        componentType: 'PRBC (Red Cells)',
        patientCondition: 'Thalassemia / Anemia',
        unitsRequested: 3,
        unitsCollected: 0,
        hospitalName: 'Sylhet MAG Osmani Medical College',
        district: 'Sylhet',
        area: 'Medical Road',
        requiredDate: now.add(const Duration(hours: 20)),
        requiredTime: '06:00 PM',
        urgency: BloodUrgencyLevel.urgent,
        status: BloodRequestStatus.active,
        receiptConfirmation: BloodReceiptConfirmation.awaitingConfirmation,
        contactName: 'Enamul Haque',
        contactPhone: '+880 1712-345678',
        relationshipToPatient: 'Father',
        coordinationNote: 'Emergency thalassemia transfusion required.',
        createdAt: now.subtract(const Duration(hours: 8)),
      ),
      BloodRequestModel(
        id: 'REQ-BD-104',
        bloodGroup: 'AB+',
        componentType: 'Whole Blood',
        patientCondition: 'Emergency Surgery',
        unitsRequested: 1,
        unitsCollected: 0,
        hospitalName: 'Rajshahi Medical College Hospital',
        district: 'Rajshahi',
        area: 'Laxmipur',
        requiredDate: now.add(const Duration(days: 2)),
        requiredTime: '10:00 AM',
        urgency: BloodUrgencyLevel.standard,
        status: BloodRequestStatus.active,
        receiptConfirmation: BloodReceiptConfirmation.awaitingConfirmation,
        contactName: 'Kamal Hossain',
        contactPhone: '+880 1913-456789',
        relationshipToPatient: 'Spouse',
        coordinationNote: 'Orthopedic procedure preparation.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      BloodRequestModel(
        id: 'REQ-BD-105',
        creatorUserId: 'default_user',
        bloodGroup: 'O-',
        componentType: 'Whole Blood',
        patientCondition: 'General Transfusion',
        unitsRequested: 2,
        unitsCollected: 2,
        hospitalName: 'Square Hospital',
        district: 'Dhaka',
        area: 'Panthapath',
        requiredDate: now.subtract(const Duration(days: 1)),
        requiredTime: '02:00 PM',
        urgency: BloodUrgencyLevel.standard,
        status: BloodRequestStatus.fulfilled,
        receiptConfirmation: BloodReceiptConfirmation.bloodReceived,
        contactName: 'Tareq Rahman',
        contactPhone: '+880 1714-567890',
        relationshipToPatient: 'Self',
        coordinationNote: 'Donation completed smoothly.',
        createdAt: now.subtract(const Duration(days: 2)),
        isCreatedByCurrentUser: true,
      ),
    ]);

    _donationHistory.addAll([
      DonationHistoryRecord(
        id: 'DON-2026-001',
        recipientName: 'Rafiqul Islam',
        recipientRelation: 'Father of requester',
        hospitalName: 'Dhaka Medical College Hospital (DMCH)',
        district: 'Dhaka',
        area: 'Bakshibazar',
        bloodGroup: 'O+',
        unitsDonated: 1,
        donationDate: now.subtract(const Duration(days: 12)),
        purpose: 'Emergency Cardiovascular Surgery',
        verifiedByHospital: 'DMCH Transfusion Medicine & Blood Bank',
        certificateNumber: 'ARU-DON-2026-1042',
        isCompleted: true,
        thankYouNote:
            'ধন্যবাদ ভাইয়া, আপনার এক ব্যাগ রক্তে আমার বাবার জরুরি হার্ট অপারেশন সফলভাবে সম্পন্ন হয়েছে। আপনার প্রতি চিরকৃতজ্ঞ।',
      ),
      DonationHistoryRecord(
        id: 'DON-2026-002',
        recipientName: 'Farhana Yasmin',
        recipientRelation: 'Expectant Mother',
        hospitalName: 'Square Hospital',
        district: 'Dhaka',
        area: 'Panthapath',
        bloodGroup: 'O+',
        unitsDonated: 1,
        donationDate: now.subtract(const Duration(days: 95)),
        purpose: 'Emergency Cesarean Delivery',
        verifiedByHospital: 'Square Hospital Blood Bank Authority',
        certificateNumber: 'ARU-DON-2026-0814',
        isCompleted: true,
        thankYouNote:
            'সঠিক সময়ে রক্ত পেয়ে মা ও সন্তান উভয়ই সুস্থ আছে। অশেষ কৃতজ্ঞতা অরুণিভো এবং ডোনার ভাইয়ের প্রতি।',
      ),
    ]);
  }

  // 1. Create Blood Request
  void addBloodRequest(BloodRequestModel request) {
    final enriched = request.copyWith(
      creatorUserId: request.creatorUserId ?? _activeUserId,
      isCreatedByCurrentUser: true,
    );
    _requests.insert(0, enriched);
    notifyListeners();
    unawaited(_persistRequest(enriched, isNewRequest: true));
  }

  // 2. Request Status updater (e.g., approve pending -> active, cancel, fulfill)
  void updateRequestStatus(String requestId, BloodRequestStatus newStatus) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final previousStatus = _requests[index].status;
      final updated = _requests[index].copyWith(status: newStatus);
      _requests[index] = updated;
      notifyListeners();
      final becameActive = previousStatus != BloodRequestStatus.active &&
          newStatus == BloodRequestStatus.active;
      unawaited(_persistRequest(updated, isNewRequest: becameActive));
    }
  }

  // 3. Save Donor Profile
  void saveDonorProfile(DonorProfileModel profile) {
    _currentDonorProfile = profile;
    notifyListeners();
    unawaited(_persistDonorProfile(profile));
  }

  // 3b. Update existing Donor Profile
  void updateDonorProfile({
    String? fullName,
    String? phone,
    String? district,
    String? area,
    String? bloodGroup,
    bool? willingToBeContacted,
    String? lastDonationDate,
    DateTime? lastDonatedAt,
    bool? hasNotDonatedBefore,
    String? preferredArea,
  }) {
    if (_currentDonorProfile != null) {
      _currentDonorProfile = _currentDonorProfile!.copyWith(
        fullName: fullName,
        phone: phone,
        district: district,
        area: area,
        bloodGroup: bloodGroup,
        willingToBeContacted: willingToBeContacted,
        lastDonationDate: lastDonationDate,
        lastDonatedAt: lastDonatedAt,
        hasNotDonatedBefore: hasNotDonatedBefore,
        preferredArea: preferredArea,
      );
      notifyListeners();
      unawaited(_persistDonorProfile(_currentDonorProfile!));
    }
  }

  // 3c. Toggle Willingness to Donate
  void setWillingnessToDonate(bool isWilling) {
    if (_currentDonorProfile != null) {
      _currentDonorProfile = _currentDonorProfile!.copyWith(
        willingToBeContacted: isWilling,
      );
      notifyListeners();
      unawaited(_persistDonorProfile(_currentDonorProfile!));
    }
  }

  // 3d. Add a donation history record
  void addDonationHistory(
    DonationHistoryRecord record, {
    String? requestId,
  }) {
    _donationHistory.insert(0, record);
    notifyListeners();
    unawaited(_persistHistory(record, requestId: requestId));
  }

  // 4. Submit Donation Offer for specific request
  void submitDonationOffer({
    required String requestId,
    required String donorName,
    required String donorBloodGroup,
    required String donorPhone,
    String? preferredArrivalTime,
    String? coordinationMessage,
  }) {
    final now = DateTime.now();
    final newOffer = DonationOfferModel(
      id: 'OFFER-${now.millisecondsSinceEpoch}-${now.microsecond % 1000}',
      requestId: requestId,
      donorUserId: _activeUserId,
      donorName: donorName,
      donorBloodGroup: donorBloodGroup,
      donorPhone: donorPhone,
      preferredArrivalTime: preferredArrivalTime,
      coordinationMessage: coordinationMessage,
      progress: DonationOfferProgress.offerSent,
      createdAt: now,
      timeline: [
        TimelineEvent(
          title: 'Offer Sent',
          description:
              'Availability offered to requester. Awaiting coordination confirmation.',
          actorLabel: 'Reported by donor',
          timestamp: now,
          isCompleted: true,
          isCurrent: true,
        ),
      ],
    );

    _offers.insert(0, newOffer);
    notifyListeners();
    unawaited(_persistOffer(newOffer, isNewOffer: true));
  }

  // 5. Update Offer Progress
  void updateOfferProgress(
    String offerId,
    DonationOfferProgress newProgress,
    String note, {
    String? customActor,
  }) {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) return;

    final offer = _offers[index];
    final updatedTimeline = List<TimelineEvent>.from(offer.timeline);

    String title;
    String actor = customActor ?? 'Reported by donor';

    switch (newProgress) {
      case DonationOfferProgress.offerSent:
        title = 'Offer Sent';
        break;
      case DonationOfferProgress.coordinationConfirmed:
        title = 'Coordination Confirmed';
        actor = customActor ?? 'Coordinated with requester';
        break;
      case DonationOfferProgress.onTheWay:
        title = 'On the Way';
        break;
      case DonationOfferProgress.arrivedAtHospital:
        title = 'Arrived at Hospital';
        break;
      case DonationOfferProgress.donationStarted:
        title = 'Donation Started';
        break;
      case DonationOfferProgress.donationReportedComplete:
        title = 'Donation Reported Complete';
        break;
      case DonationOfferProgress.unableToProceed:
        title = 'Unable to Proceed';
        break;
      case DonationOfferProgress.withdrawn:
        title = 'Offer Withdrawn';
        break;
    }

    updatedTimeline.add(
      TimelineEvent(
        title: title,
        description: note,
        actorLabel: actor,
        timestamp: DateTime.now(),
        isCompleted: true,
        isCurrent: true,
      ),
    );

    final updatedOffer = offer.copyWith(
      progress: newProgress,
      timeline: updatedTimeline,
    );
    _offers[index] = updatedOffer;
    notifyListeners();
    unawaited(_persistOffer(updatedOffer));

    // Dispatch live tracking push notification to requester when donor updates stage
    if (customActor != 'Confirmed by requester' &&
        (newProgress == DonationOfferProgress.onTheWay ||
            newProgress == DonationOfferProgress.arrivedAtHospital ||
            newProgress == DonationOfferProgress.donationStarted ||
            newProgress == DonationOfferProgress.donationReportedComplete)) {
      final req = getRequestById(offer.requestId);
      unawaited(
        _triggerBloodNotification({
          'action': 'offer_progress_updated',
          'offer_id': offer.id,
          'request_id': offer.requestId,
          'progress': newProgress.name,
          'donor_name': offer.donorName,
          'donor_blood_group': offer.donorBloodGroup,
          if (req != null) ...{
            'creator_user_id': req.creatorUserId,
            'hospital_name': req.hospitalName,
          },
        }),
      );
    }
  }

  // 5b. Requester accepts an incoming offer (Two-Way Handshake unlock)
  void acceptOffer(String offerId) {
    final offerIndex = _offers.indexWhere((o) => o.id == offerId);
    if (offerIndex == -1) return;
    final offer = _offers[offerIndex];

    // If the parent request was pending review, promote to active
    final reqIndex = _requests.indexWhere((r) => r.id == offer.requestId);
    if (reqIndex != -1 &&
        _requests[reqIndex].status == BloodRequestStatus.pendingReview) {
      updateRequestStatus(offer.requestId, BloodRequestStatus.active);
    }

    updateOfferProgress(
      offerId,
      DonationOfferProgress.coordinationConfirmed,
      'Requester accepted the donor offer. Mutual contact coordination unlocked.',
      customActor: 'Accepted by requester',
    );

    final req = getRequestById(offer.requestId);
    unawaited(
      _triggerBloodNotification({
        'action': 'offer_accepted',
        'offer_id': offer.id,
        'request_id': offer.requestId,
        'donor_user_id': offer.donorUserId,
        if (req != null) ...{
          'contact_name': req.contactName,
          'hospital_name': req.hospitalName,
        },
      }),
    );
  }

  // 5c. Donor reports medical deferral at hospital screening
  void markMedicallyDeferred(String offerId, {String? reason}) {
    updateOfferProgress(
      offerId,
      DonationOfferProgress.unableToProceed,
      reason ??
          'Donor medically deferred by hospital staff during pre-donation screening (e.g., Hemoglobin/BP check). Request remains active for other donors.',
      customActor: 'Hospital Screening',
    );
  }

  // 5d. Anti-Scam Shield: Report Fraud / Financial Demand
  void reportOfferFraud(String offerId, String reason) {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) return;

    final offer = _offers[index];
    final updatedTimeline = List<TimelineEvent>.from(offer.timeline)
      ..add(
        TimelineEvent(
          title: 'Offer Withdrawn',
          description:
              'Coordination terminated and reported for safety review: $reason',
          actorLabel: 'Arunivo Safety Shield',
          timestamp: DateTime.now(),
          isCompleted: true,
          isCurrent: true,
        ),
      );

    final updatedOffer = offer.copyWith(
      progress: DonationOfferProgress.withdrawn,
      isFlaggedFraud: true,
      fraudReportReason: reason,
      timeline: updatedTimeline,
    );
    _offers[index] = updatedOffer;
    notifyListeners();
    unawaited(_persistOffer(updatedOffer));
  }

  // 6. Withdraw Offer
  void withdrawOffer(String offerId, {String? reason}) {
    updateOfferProgress(
      offerId,
      DonationOfferProgress.withdrawn,
      reason ?? 'Donor indicated they are unable to continue with this offer.',
    );
  }

  // 7. Requester confirms receipt -> Auto-updates units, triggers 90-day cooldown & issues Certificate!
  void updateReceiptConfirmation(
    String requestId,
    BloodReceiptConfirmation confirmation, {
    String? note,
    int? unitsCollected,
    bool? markFulfilled,
    String? thankYouMessage,
  }) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;

    final current = _requests[index];
    final newUnits = unitsCollected ??
        (confirmation == BloodReceiptConfirmation.bloodReceived
            ? current.unitsCollected + 1
            : current.unitsCollected);

    var newStatus = current.status;
    if (markFulfilled == true ||
        (confirmation == BloodReceiptConfirmation.bloodReceived &&
            newUnits >= current.unitsRequested)) {
      newStatus = BloodRequestStatus.fulfilled;
    }

    final updatedRequest = current.copyWith(
      receiptConfirmation: confirmation,
      receiptNote: note,
      unitsCollected: newUnits,
      status: newStatus,
    );
    _requests[index] = updatedRequest;

    // When blood is confirmed received, automatically issue Digital Certificate & start 90-day Cooldown
    if (confirmation == BloodReceiptConfirmation.bloodReceived) {
      final now = DateTime.now();
      final activeOffer = getOfferForRequest(requestId);

      // Ensure offer is marked complete if not already
      if (activeOffer != null &&
          activeOffer.progress !=
              DonationOfferProgress.donationReportedComplete) {
        updateOfferProgress(
          activeOffer.id,
          DonationOfferProgress.donationReportedComplete,
          'Confirmed completed by requester upon blood receipt.',
          customActor: 'Confirmed by requester',
        );
      }

      final donorId = activeOffer?.donorUserId;

      // Generate Verified Donation History Record & Certificate if not already generated for this request
      final certId = 'DON-${now.year}-${requestId.hashCode.abs() % 9000 + 1000}';
      final alreadyRecorded = _donationHistory.any((h) => h.id == certId);
      if (!alreadyRecorded) {
        final certNumber =
            'ARU-DON-${now.year}-${(now.millisecondsSinceEpoch % 9000 + 1000)}';
        final record = DonationHistoryRecord(
          id: certId,
          requestId: requestId,
          recipientName: current.contactName,
          recipientRelation: current.relationshipToPatient ?? 'Patient',
          hospitalName: current.hospitalName,
          district: current.district,
          area: current.area,
          bloodGroup: activeOffer?.donorBloodGroup ?? current.bloodGroup,
          unitsDonated: 1,
          donationDate: now,
          purpose:
              '${current.patientCondition} (${current.componentType})',
          verifiedByHospital: '${current.hospitalName} Blood Bank',
          certificateNumber: certNumber,
          isCompleted: true,
          thankYouNote: (thankYouMessage != null &&
                  thankYouMessage.trim().isNotEmpty)
              ? thankYouMessage.trim()
              : 'ধন্যবাদ! সঠিক সময়ে আপনার স্বেচ্ছায় রক্তদানের জন্য রোগী ও পরিবারের পক্ষ থেকে আন্তরিক কৃতজ্ঞতা।',
        );
        _donationHistory.insert(0, record);
        unawaited(
          _persistHistory(
            record,
            requestId: requestId,
            donorUserId: (donorId != null &&
                    donorId.isNotEmpty &&
                    donorId != 'default_user')
                ? donorId
                : _activeUserId,
          ),
        );
      }

      // Trigger 90-Day Recovery Cooldown on Donor Profile:
      // Only apply cooldown to the local profile IF the current user is the actual donor!
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final formattedToday =
          '${now.day} ${months[now.month - 1]} ${now.year}';

      if (donorId == null || donorId == _activeUserId || _isTestEnv) {
        if (_currentDonorProfile != null) {
          _currentDonorProfile = _currentDonorProfile!.copyWith(
            lastDonationDate: formattedToday,
            lastDonatedAt: now,
            hasNotDonatedBefore: false,
          );
          unawaited(_persistDonorProfile(_currentDonorProfile!));
        }
      }

      // Also ensure the donor profile in Supabase is updated by donorUserId
      if (donorId != null &&
          donorId.isNotEmpty &&
          donorId != 'default_user' &&
          donorId != _activeUserId) {
        unawaited(_updateSpecificDonorCooldown(donorId, now, formattedToday));
      }

      // Dispatch Push Notification to Donor that Digital Certificate is ready
      unawaited(
        _triggerBloodNotification({
          'action': 'receipt_confirmed',
          'request_id': requestId,
          'offer_id': activeOffer?.id,
          'donor_user_id': donorId,
          'hospital_name': current.hospitalName,
        }),
      );
    }

    notifyListeners();
    unawaited(_persistRequest(updatedRequest));
  }

  // Check if current user specifically submitted an offer for this request
  DonationOfferModel? getUserOfferForRequest(String requestId) {
    try {
      return _offers.firstWhere(
        (o) => o.requestId == requestId && o.donorUserId == _activeUserId,
      );
    } catch (_) {
      try {
        return _offers.firstWhere((o) => o.requestId == requestId);
      } catch (_) {
        return null;
      }
    }
  }

  // Check if any offer exists for a request (prioritizing coordinated/completed offers over pending or withdrawn)
  DonationOfferModel? getOfferForRequest(String requestId) {
    final matching = _offers.where((o) => o.requestId == requestId).toList();
    if (matching.isEmpty) return null;

    // 1. Prioritize offers that have been accepted/coordinated or completed
    for (final offer in matching) {
      if (offer.progress != DonationOfferProgress.offerSent &&
          offer.progress != DonationOfferProgress.withdrawn &&
          offer.progress != DonationOfferProgress.unableToProceed) {
        return offer;
      }
    }

    // 2. Next prioritize pending offers (offerSent)
    for (final offer in matching) {
      if (offer.progress == DonationOfferProgress.offerSent) {
        return offer;
      }
    }

    // 3. Fallback to any offer (e.g. withdrawn / unableToProceed)
    return matching.first;
  }

  // Get request by ID
  BloodRequestModel? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  // Get all offers for a request
  List<DonationOfferModel> getOffersForRequest(String requestId) {
    return _offers.where((o) => o.requestId == requestId).toList();
  }

  // Reset to sample initial state (used in widget tests)
  void resetDemoState() {
    _requests.clear();
    _offers.clear();
    _donationHistory.clear();
    _currentDonorProfile = null;
    _initSampleData();
    notifyListeners();
  }

  // ============================================================
  // SUPABASE PERSISTENCE HELPERS
  // ============================================================
  Future<void> _persistRequest(
    BloodRequestModel request, {
    bool isNewRequest = false,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('blood_requests').upsert(request.toMap());
      if (isNewRequest &&
          request.urgency == BloodUrgencyLevel.urgent &&
          request.status == BloodRequestStatus.active) {
        unawaited(
          _triggerBloodNotification({
            'action': 'urgent_request_created',
            'request_id': request.id,
            'creator_user_id': request.creatorUserId,
            'blood_group': request.bloodGroup,
            'component_type': request.componentType,
            'patient_condition': request.patientCondition,
            'units_requested': request.unitsRequested,
            'hospital_name': request.hospitalName,
            'district': request.district,
            'area': request.area,
            'required_date': request.requiredDate.toIso8601String(),
            'required_time': request.requiredTime,
            'urgency': request.urgency.name,
            'status': request.status.name,
          }),
        );
      }
    } catch (e) {
      debugPrint('BloodStateController: failed to persist request ($e)');
    }
  }

  Future<void> _updateSpecificDonorCooldown(
    String userId,
    DateTime now,
    String formattedDate,
  ) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('donor_profiles').update({
        'last_donation_date': formattedDate,
        'last_donated_at': now.toIso8601String(),
        'has_not_donated_before': false,
        'updated_at': now.toIso8601String(),
      }).eq('user_id', userId);
    } catch (e) {
      debugPrint('BloodStateController: failed to update specific donor cooldown ($e)');
    }
  }

  Future<void> _persistDonorProfile(DonorProfileModel profile) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client
          .from('donor_profiles')
          .upsert(profile.toMap(userId: _activeUserId), onConflict: 'user_id');
    } catch (e) {
      debugPrint('BloodStateController: failed to persist donor profile ($e)');
    }
  }

  Future<void> _persistOffer(
    DonationOfferModel offer, {
    bool isNewOffer = false,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('donation_offers').upsert(offer.toMap());
      if (isNewOffer) {
        final req = getRequestById(offer.requestId);
        unawaited(
          _triggerBloodNotification({
            'action': 'offer_submitted',
            'offer_id': offer.id,
            'request_id': offer.requestId,
            'donor_user_id': offer.donorUserId,
            'donor_name': offer.donorName,
            'donor_blood_group': offer.donorBloodGroup,
            'preferred_arrival_time': offer.preferredArrivalTime,
            'coordination_message': offer.coordinationMessage,
            if (req != null) ...{
              'creator_user_id': req.creatorUserId,
              'hospital_name': req.hospitalName,
              'district': req.district,
              'area': req.area,
              'patient_condition': req.patientCondition,
            },
          }),
        );
      }
    } catch (e) {
      debugPrint('BloodStateController: failed to persist offer ($e)');
    }
  }

  Future<void> _triggerBloodNotification(Map<String, dynamic> payload) async {
    if (_isTestEnv) return;
    try {
      final uri =
          Uri.parse('${SupabaseConfig.url}/functions/v1/blood-notification');
      await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'apikey': SupabaseConfig.publishableKey,
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      debugPrint('BloodStateController: notification dispatch error ($e)');
    }
  }

  Future<void> _persistHistory(
    DonationHistoryRecord record, {
    String? requestId,
    String? donorUserId,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('donation_history').upsert(
            record.toMap(
              donorUserId: donorUserId ?? _activeUserId,
              requestId: requestId,
            ),
          );
    } catch (e) {
      debugPrint(
        'BloodStateController: failed to persist donation history ($e)',
      );
    }
  }
}
