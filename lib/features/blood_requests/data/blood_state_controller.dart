import 'package:flutter/material.dart';

import 'models/blood_request_model.dart';

/// In-memory presentation state managing blood requests, donor profile, and offers.
///
/// Designed cleanly for prototype demonstration. All data remains local in-memory
/// and may reset on application restart.
class BloodStateController extends ChangeNotifier {
  // Singleton pattern for seamless prototype data sharing across screens
  static final BloodStateController _instance =
      BloodStateController._internal();
  factory BloodStateController() => _instance;

  BloodStateController._internal() {
    _initSampleData();
  }

  final List<BloodRequestModel> _requests = [];
  final List<DonationOfferModel> _offers = [];
  final List<DonationHistoryRecord> _donationHistory = [];
  DonorProfileModel? _currentDonorProfile;

  List<BloodRequestModel> get requests => List.unmodifiable(_requests);
  List<DonationOfferModel> get offers => List.unmodifiable(_offers);
  List<DonationHistoryRecord> get donationHistory =>
      List.unmodifiable(_donationHistory);
  DonorProfileModel? get currentDonorProfile => _currentDonorProfile;
  bool get hasDonorProfile => _currentDonorProfile != null;

  void _initSampleData() {
    final now = DateTime.now();

    _requests.addAll([
      BloodRequestModel(
        id: 'REQ-BD-101',
        bloodGroup: 'O+',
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
        bloodGroup: 'A+',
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
        bloodGroup: 'O-',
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

    // Sample verified donation history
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

  // 1. Create Blood Request (starts as Pending Review)
  void addBloodRequest(BloodRequestModel request) {
    _requests.insert(0, request);
    notifyListeners();
  }

  // 2. Demo-only Request Status toggler
  void updateRequestStatus(String requestId, BloodRequestStatus newStatus) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  // 3. Save Donor Profile
  void saveDonorProfile(DonorProfileModel profile) {
    _currentDonorProfile = profile;
    notifyListeners();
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
        preferredArea: preferredArea,
      );
      notifyListeners();
    }
  }

  // 3c. Toggle Willingness to Donate
  void setWillingnessToDonate(bool isWilling) {
    if (_currentDonorProfile != null) {
      _currentDonorProfile = _currentDonorProfile!.copyWith(
        willingToBeContacted: isWilling,
      );
      notifyListeners();
    }
  }

  // 3d. Add a donation history record
  void addDonationHistory(DonationHistoryRecord record) {
    _donationHistory.insert(0, record);
    notifyListeners();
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
      id: 'OFFER-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      requestId: requestId,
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
          description: 'Availability offered to requester. Awaiting coordination confirmation.',
          actorLabel: 'Reported by donor',
          timestamp: now,
          isCompleted: true,
          isCurrent: true,
        ),
      ],
    );

    _offers.add(newOffer);
    notifyListeners();
  }

  // 5. Update Offer Progress
  void updateOfferProgress(
    String offerId,
    DonationOfferProgress newProgress,
    String note,
  ) {
    final index = _offers.indexWhere((o) => o.id == offerId);
    if (index == -1) return;

    final offer = _offers[index];
    final updatedTimeline = List<TimelineEvent>.from(offer.timeline);

    String title;
    String actor = 'Reported by donor';

    switch (newProgress) {
      case DonationOfferProgress.offerSent:
        title = 'Offer Sent';
        break;
      case DonationOfferProgress.coordinationConfirmed:
        title = 'Coordination Confirmed';
        actor = 'Coordinated with requester';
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

    _offers[index] = offer.copyWith(
      progress: newProgress,
      timeline: updatedTimeline,
    );
    notifyListeners();
  }

  // 6. Withdraw Offer
  void withdrawOffer(String offerId, {String? reason}) {
    updateOfferProgress(
      offerId,
      DonationOfferProgress.withdrawn,
      reason ?? 'Donor indicated they are unable to continue with this offer.',
    );
  }

  // 7. Requester confirms receipt
  void updateReceiptConfirmation(
    String requestId,
    BloodReceiptConfirmation confirmation, {
    String? note,
    int? unitsCollected,
    bool? markFulfilled,
  }) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final current = _requests[index];
      var newStatus = current.status;
      if (markFulfilled == true) {
        newStatus = BloodRequestStatus.fulfilled;
      }
      _requests[index] = current.copyWith(
        receiptConfirmation: confirmation,
        receiptNote: note,
        unitsCollected: unitsCollected ?? current.unitsCollected,
        status: newStatus,
      );
      notifyListeners();
    }
  }

  // Check if current user already offered for a request
  DonationOfferModel? getOfferForRequest(String requestId) {
    try {
      return _offers.firstWhere((o) => o.requestId == requestId);
    } catch (_) {
      return null;
    }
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

  // Reset to sample initial state
  void resetDemoState() {
    _requests.clear();
    _offers.clear();
    _donationHistory.clear();
    _currentDonorProfile = null;
    _initSampleData();
    notifyListeners();
  }
}
