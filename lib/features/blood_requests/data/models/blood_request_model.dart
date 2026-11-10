/// Request lifecycle state
enum BloodRequestStatus {
  pendingReview,
  active,
  fulfilled,
  expired,
  cancelled,
  rejected,
}

/// Reported urgency (requester-stated, not clinical verification)
enum BloodUrgencyLevel { standard, urgent }

/// Progress of an individual donation offer
enum DonationOfferProgress {
  offerSent,
  coordinationConfirmed,
  onTheWay,
  arrivedAtHospital,
  donationStarted,
  donationReportedComplete,
  unableToProceed,
  withdrawn,
}

/// Requester's receipt confirmation state
enum BloodReceiptConfirmation {
  awaitingConfirmation,
  bloodReceived,
  notReceivedNeedsFollowUp,
}

/// Helper for ABO/Rh compatibility, phone masking, and 90-day cooldown math.
class BloodCompatibilityHelper {
  static const List<String> allBloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> componentTypes = [
    'Whole Blood',
    'PRBC (Red Cells)',
    'Platelets (SDP/RDP)',
    'Plasma (FFP)',
  ];

  static const List<String> commonConditions = [
    'Emergency Surgery',
    'Dengue / Platelet Drop',
    'Maternal / C-Section',
    'Thalassemia / Anemia',
    'Accident / Trauma',
    'General Transfusion',
  ];

  /// Returns the list of donor blood groups that can donate directly to [recipientGroup].
  static List<String> compatibleDonorGroupsFor(String recipientGroup) {
    switch (recipientGroup.toUpperCase().trim()) {
      case 'O-':
        return const ['O-'];
      case 'O+':
        return const ['O+', 'O-'];
      case 'A-':
        return const ['A-', 'O-'];
      case 'A+':
        return const ['A+', 'A-', 'O+', 'O-'];
      case 'B-':
        return const ['B-', 'O-'];
      case 'B+':
        return const ['B+', 'B-', 'O+', 'O-'];
      case 'AB-':
        return const ['AB-', 'A-', 'B-', 'O-'];
      case 'AB+':
        return const ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'];
      default:
        return [recipientGroup];
    }
  }

  /// Checks whether [donorGroup] can directly donate red cells/whole blood to [recipientGroup].
  static bool isDirectMatch({
    required String donorGroup,
    required String recipientGroup,
  }) {
    return compatibleDonorGroupsFor(recipientGroup)
        .contains(donorGroup.toUpperCase().trim());
  }

  /// Masks a Bangladesh phone number until Two-Way Handshake is confirmed.
  /// Example: `+880 1711-234567` -> `+880 17••-••••67`
  static String maskPhoneNumber(String phone) {
    final trimmed = phone.trim();
    if (trimmed.length < 7) return '••••••••••';
    final prefix = trimmed.substring(0, trimmed.length > 7 ? 7 : 3);
    final suffix = trimmed.substring(trimmed.length - 2);
    return '$prefix••-••••$suffix';
  }

  /// Parses flexible date strings (`15/1/2026`, `15 Jan 2026`, ISO-8601) into DateTime.
  static DateTime? tryParseFlexibleDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final text = raw.trim();
    if (text.toLowerCase().contains('first') ||
        text.toLowerCase().contains('over 6 months') ||
        text.toLowerCase().contains('not specified')) {
      return null;
    }
    final iso = DateTime.tryParse(text);
    if (iso != null) return iso;

    // Try dd/M/yyyy
    final slashParts = text.split('/');
    if (slashParts.length == 3) {
      final d = int.tryParse(slashParts[0]);
      final m = int.tryParse(slashParts[1]);
      final y = int.tryParse(slashParts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }

    // Try dd MMM yyyy
    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final spaceParts = text.split(RegExp(r'\s+'));
    if (spaceParts.length == 3) {
      final d = int.tryParse(spaceParts[0]);
      final m = months[spaceParts[1].toLowerCase()];
      final y = int.tryParse(spaceParts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return null;
  }
}

/// Model for a blood request
class BloodRequestModel {
  final String id;
  final String? creatorUserId;
  final String bloodGroup;
  final String componentType;
  final String patientCondition;
  final int unitsRequested;
  final int unitsCollected;
  final String hospitalName;
  final String district;
  final String area;
  final DateTime requiredDate;
  final String requiredTime;
  final BloodUrgencyLevel urgency;
  final BloodRequestStatus status;
  final BloodReceiptConfirmation receiptConfirmation;
  final String contactName;
  final String contactPhone;
  final String? relationshipToPatient;
  final String? coordinationNote;
  final DateTime createdAt;
  final bool isCreatedByCurrentUser;
  final String? receiptNote;

  const BloodRequestModel({
    required this.id,
    this.creatorUserId,
    required this.bloodGroup,
    this.componentType = 'Whole Blood',
    this.patientCondition = 'General Transfusion',
    required this.unitsRequested,
    this.unitsCollected = 0,
    required this.hospitalName,
    required this.district,
    required this.area,
    required this.requiredDate,
    required this.requiredTime,
    required this.urgency,
    required this.status,
    this.receiptConfirmation = BloodReceiptConfirmation.awaitingConfirmation,
    required this.contactName,
    required this.contactPhone,
    this.relationshipToPatient,
    this.coordinationNote,
    required this.createdAt,
    this.isCreatedByCurrentUser = false,
    this.receiptNote,
  });

  /// Whether the request's required date has already passed.
  bool get isPastDue {
    if (status == BloodRequestStatus.fulfilled ||
        status == BloodRequestStatus.cancelled ||
        status == BloodRequestStatus.expired) {
      return false;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reqDate =
        DateTime(requiredDate.year, requiredDate.month, requiredDate.day);
    return reqDate.isBefore(today);
  }

  BloodRequestModel copyWith({
    String? id,
    String? creatorUserId,
    String? bloodGroup,
    String? componentType,
    String? patientCondition,
    int? unitsRequested,
    int? unitsCollected,
    String? hospitalName,
    String? district,
    String? area,
    DateTime? requiredDate,
    String? requiredTime,
    BloodUrgencyLevel? urgency,
    BloodRequestStatus? status,
    BloodReceiptConfirmation? receiptConfirmation,
    String? contactName,
    String? contactPhone,
    String? relationshipToPatient,
    String? coordinationNote,
    DateTime? createdAt,
    bool? isCreatedByCurrentUser,
    String? receiptNote,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      creatorUserId: creatorUserId ?? this.creatorUserId,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      componentType: componentType ?? this.componentType,
      patientCondition: patientCondition ?? this.patientCondition,
      unitsRequested: unitsRequested ?? this.unitsRequested,
      unitsCollected: unitsCollected ?? this.unitsCollected,
      hospitalName: hospitalName ?? this.hospitalName,
      district: district ?? this.district,
      area: area ?? this.area,
      requiredDate: requiredDate ?? this.requiredDate,
      requiredTime: requiredTime ?? this.requiredTime,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      receiptConfirmation: receiptConfirmation ?? this.receiptConfirmation,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      relationshipToPatient:
          relationshipToPatient ?? this.relationshipToPatient,
      coordinationNote: coordinationNote ?? this.coordinationNote,
      createdAt: createdAt ?? this.createdAt,
      isCreatedByCurrentUser:
          isCreatedByCurrentUser ?? this.isCreatedByCurrentUser,
      receiptNote: receiptNote ?? this.receiptNote,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'creator_user_id': creatorUserId,
      'blood_group': bloodGroup,
      'component_type': componentType,
      'patient_condition': patientCondition,
      'units_requested': unitsRequested,
      'units_collected': unitsCollected,
      'hospital_name': hospitalName,
      'district': district,
      'area': area,
      'required_date': requiredDate.toIso8601String(),
      'required_time': requiredTime,
      'urgency': urgency.name,
      'status': status.name,
      'receipt_confirmation': receiptConfirmation.name,
      'contact_name': contactName,
      'contact_phone': contactPhone,
      'relationship_to_patient': relationshipToPatient,
      'coordination_note': coordinationNote,
      'receipt_note': receiptNote,
      'created_at': createdAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory BloodRequestModel.fromMap(
    Map<String, dynamic> map, {
    String? currentUserId,
  }) {
    final creatorId = map['creator_user_id'] as String?;
    final isOwn = creatorId != null &&
        currentUserId != null &&
        (creatorId == currentUserId ||
            (currentUserId == 'default_user' && creatorId == 'default_user'));

    return BloodRequestModel(
      id: map['id'] as String,
      creatorUserId: creatorId,
      bloodGroup: map['blood_group'] as String? ?? 'O+',
      componentType: map['component_type'] as String? ?? 'Whole Blood',
      patientCondition:
          map['patient_condition'] as String? ?? 'General Transfusion',
      unitsRequested: (map['units_requested'] as num?)?.toInt() ?? 1,
      unitsCollected: (map['units_collected'] as num?)?.toInt() ?? 0,
      hospitalName: map['hospital_name'] as String? ?? '',
      district: map['district'] as String? ?? 'Dhaka',
      area: map['area'] as String? ?? '',
      requiredDate: DateTime.tryParse(map['required_date'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      requiredTime: map['required_time'] as String? ?? '10:00 AM',
      urgency: BloodUrgencyLevel.values.firstWhere(
        (e) => e.name == map['urgency'],
        orElse: () => BloodUrgencyLevel.standard,
      ),
      status: BloodRequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BloodRequestStatus.active,
      ),
      receiptConfirmation: BloodReceiptConfirmation.values.firstWhere(
        (e) => e.name == map['receipt_confirmation'],
        orElse: () => BloodReceiptConfirmation.awaitingConfirmation,
      ),
      contactName: map['contact_name'] as String? ?? '',
      contactPhone: map['contact_phone'] as String? ?? '',
      relationshipToPatient: map['relationship_to_patient'] as String?,
      coordinationNote: map['coordination_note'] as String?,
      receiptNote: map['receipt_note'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      isCreatedByCurrentUser: isOwn,
    );
  }
}

/// Model for a donation offer made by a user for a specific request
class DonationOfferModel {
  final String id;
  final String requestId;
  final String? donorUserId;
  final String donorName;
  final String donorBloodGroup;
  final String donorPhone;
  final String? preferredArrivalTime;
  final String? coordinationMessage;
  final DonationOfferProgress progress;
  final DateTime createdAt;
  final List<TimelineEvent> timeline;
  final bool isFlaggedFraud;
  final String? fraudReportReason;

  const DonationOfferModel({
    required this.id,
    required this.requestId,
    this.donorUserId,
    required this.donorName,
    required this.donorBloodGroup,
    required this.donorPhone,
    this.preferredArrivalTime,
    this.coordinationMessage,
    required this.progress,
    required this.createdAt,
    required this.timeline,
    this.isFlaggedFraud = false,
    this.fraudReportReason,
  });

  /// Phone number is revealed only after Two-Way Handshake (`coordinationConfirmed` or later).
  bool get isContactRevealed =>
      progress != DonationOfferProgress.offerSent &&
      progress != DonationOfferProgress.withdrawn &&
      progress != DonationOfferProgress.unableToProceed;

  DonationOfferModel copyWith({
    String? id,
    String? requestId,
    String? donorUserId,
    String? donorName,
    String? donorBloodGroup,
    String? donorPhone,
    String? preferredArrivalTime,
    String? coordinationMessage,
    DonationOfferProgress? progress,
    DateTime? createdAt,
    List<TimelineEvent>? timeline,
    bool? isFlaggedFraud,
    String? fraudReportReason,
  }) {
    return DonationOfferModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donorUserId: donorUserId ?? this.donorUserId,
      donorName: donorName ?? this.donorName,
      donorBloodGroup: donorBloodGroup ?? this.donorBloodGroup,
      donorPhone: donorPhone ?? this.donorPhone,
      preferredArrivalTime: preferredArrivalTime ?? this.preferredArrivalTime,
      coordinationMessage: coordinationMessage ?? this.coordinationMessage,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      timeline: timeline ?? this.timeline,
      isFlaggedFraud: isFlaggedFraud ?? this.isFlaggedFraud,
      fraudReportReason: fraudReportReason ?? this.fraudReportReason,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'request_id': requestId,
      'donor_user_id': donorUserId,
      'donor_name': donorName,
      'donor_blood_group': donorBloodGroup,
      'donor_phone': donorPhone,
      'preferred_arrival_time': preferredArrivalTime,
      'coordination_message': coordinationMessage,
      'progress': progress.name,
      'timeline': timeline.map((e) => e.toMap()).toList(),
      'is_flagged_fraud': isFlaggedFraud,
      'fraud_report_reason': fraudReportReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory DonationOfferModel.fromMap(Map<String, dynamic> map) {
    final rawTimeline = map['timeline'] as List<dynamic>? ?? const [];
    return DonationOfferModel(
      id: map['id'] as String,
      requestId: map['request_id'] as String,
      donorUserId: map['donor_user_id'] as String?,
      donorName: map['donor_name'] as String? ?? 'Voluntary Donor',
      donorBloodGroup: map['donor_blood_group'] as String? ?? 'O+',
      donorPhone: map['donor_phone'] as String? ?? '',
      preferredArrivalTime: map['preferred_arrival_time'] as String?,
      coordinationMessage: map['coordination_message'] as String?,
      progress: DonationOfferProgress.values.firstWhere(
        (e) => e.name == map['progress'],
        orElse: () => DonationOfferProgress.offerSent,
      ),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      timeline: rawTimeline
          .whereType<Map<String, dynamic>>()
          .map(TimelineEvent.fromMap)
          .toList(),
      isFlaggedFraud: map['is_flagged_fraud'] as bool? ?? false,
      fraudReportReason: map['fraud_report_reason'] as String?,
    );
  }
}

/// Model for a timeline step in the tracking experience
class TimelineEvent {
  final String title;
  final String description;
  final String actorLabel;
  final DateTime timestamp;
  final bool isCompleted;
  final bool isCurrent;

  const TimelineEvent({
    required this.title,
    required this.description,
    required this.actorLabel,
    required this.timestamp,
    this.isCompleted = true,
    this.isCurrent = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'actor_label': actorLabel,
      'timestamp': timestamp.toIso8601String(),
      'is_completed': isCompleted,
      'is_current': isCurrent,
    };
  }

  factory TimelineEvent.fromMap(Map<String, dynamic> map) {
    return TimelineEvent(
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      actorLabel: map['actor_label'] as String? ?? 'Self-reported',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isCompleted: map['is_completed'] as bool? ?? true,
      isCurrent: map['is_current'] as bool? ?? false,
    );
  }
}

/// Model for local & persisted donor profile
class DonorProfileModel {
  final String fullName;
  final String phone;
  final String district;
  final String area;
  final String bloodGroup;
  final String? lastDonationDate;
  final DateTime? lastDonatedAt;
  final bool hasNotDonatedBefore;
  final bool willingToBeContacted;
  final String? preferredArea;
  final DateTime registeredAt;

  const DonorProfileModel({
    required this.fullName,
    required this.phone,
    required this.district,
    required this.area,
    required this.bloodGroup,
    this.lastDonationDate,
    this.lastDonatedAt,
    this.hasNotDonatedBefore = false,
    this.willingToBeContacted = true,
    this.preferredArea,
    required this.registeredAt,
  });

  /// Effective DateTime of last donation (from `lastDonatedAt` or parsed `lastDonationDate`).
  DateTime? get effectiveLastDonationDate {
    if (hasNotDonatedBefore) return null;
    return lastDonatedAt ??
        BloodCompatibilityHelper.tryParseFlexibleDate(lastDonationDate);
  }

  /// Medical recovery cooldown is 90 days (3 months) between whole blood donations.
  int get cooldownDaysRemaining {
    final lastDate = effectiveLastDonationDate;
    if (lastDate == null) return 0;
    final daysSince = DateTime.now().difference(lastDate).inDays;
    if (daysSince < 0) return 0;
    if (daysSince >= 90) return 0;
    return 90 - daysSince;
  }

  bool get isEligibleByCooldown => cooldownDaysRemaining == 0;

  String get cooldownStatusLabel {
    final remaining = cooldownDaysRemaining;
    if (remaining <= 0) {
      return 'Ready to Donate';
    }
    return 'Recovery Cooldown ($remaining days left)';
  }

  DonorProfileModel copyWith({
    String? fullName,
    String? phone,
    String? district,
    String? area,
    String? bloodGroup,
    String? lastDonationDate,
    DateTime? lastDonatedAt,
    bool? hasNotDonatedBefore,
    bool? willingToBeContacted,
    String? preferredArea,
    DateTime? registeredAt,
  }) {
    final effectiveHasNotDonated =
        hasNotDonatedBefore ?? this.hasNotDonatedBefore;
    final effectiveLastDateStr = effectiveHasNotDonated
        ? null
        : (lastDonationDate ?? this.lastDonationDate);
    final effectiveLastDonatedAt = effectiveHasNotDonated
        ? null
        : (lastDonatedAt ??
            (lastDonationDate != null
                ? BloodCompatibilityHelper.tryParseFlexibleDate(
                    lastDonationDate,
                  )
                : this.lastDonatedAt));

    return DonorProfileModel(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      area: area ?? this.area,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      lastDonationDate: effectiveLastDateStr,
      lastDonatedAt: effectiveLastDonatedAt,
      hasNotDonatedBefore: effectiveHasNotDonated,
      willingToBeContacted: willingToBeContacted ?? this.willingToBeContacted,
      preferredArea: preferredArea ?? this.preferredArea,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }

  Map<String, dynamic> toMap({required String userId}) {
    return {
      'user_id': userId,
      'full_name': fullName,
      'phone': phone,
      'district': district,
      'area': area,
      'blood_group': bloodGroup,
      'last_donation_date': lastDonationDate,
      'last_donated_at': effectiveLastDonationDate?.toIso8601String(),
      'has_not_donated_before': hasNotDonatedBefore,
      'willing_to_be_contacted': willingToBeContacted,
      'preferred_area': preferredArea,
      'registered_at': registeredAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory DonorProfileModel.fromMap(Map<String, dynamic> map) {
    return DonorProfileModel(
      fullName: map['full_name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      district: map['district'] as String? ?? 'Dhaka',
      area: map['area'] as String? ?? '',
      bloodGroup: map['blood_group'] as String? ?? 'O+',
      lastDonationDate: map['last_donation_date'] as String?,
      lastDonatedAt:
          DateTime.tryParse(map['last_donated_at'] as String? ?? ''),
      hasNotDonatedBefore: map['has_not_donated_before'] as bool? ?? false,
      willingToBeContacted: map['willing_to_be_contacted'] as bool? ?? true,
      preferredArea: map['preferred_area'] as String?,
      registeredAt: DateTime.tryParse(map['registered_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Model representing a verified past or active blood donation made by the user.
class DonationHistoryRecord {
  final String id;
  final String? requestId;
  final String recipientName;
  final String recipientRelation;
  final String hospitalName;
  final String district;
  final String area;
  final String bloodGroup;
  final int unitsDonated;
  final DateTime donationDate;
  final String purpose;
  final String verifiedByHospital;
  final String certificateNumber;
  final bool isCompleted;
  final String? thankYouNote;

  const DonationHistoryRecord({
    required this.id,
    this.requestId,
    required this.recipientName,
    this.recipientRelation = 'Patient',
    required this.hospitalName,
    required this.district,
    required this.area,
    required this.bloodGroup,
    this.unitsDonated = 1,
    required this.donationDate,
    required this.purpose,
    required this.verifiedByHospital,
    required this.certificateNumber,
    this.isCompleted = true,
    this.thankYouNote,
  });

  Map<String, dynamic> toMap({String? donorUserId, String? requestId}) {
    return {
      'id': id,
      'donor_user_id': donorUserId,
      'request_id': requestId ?? this.requestId,
      'recipient_name': recipientName,
      'recipient_relation': recipientRelation,
      'hospital_name': hospitalName,
      'district': district,
      'area': area,
      'blood_group': bloodGroup,
      'units_donated': unitsDonated,
      'donation_date': donationDate.toIso8601String(),
      'purpose': purpose,
      'verified_by_hospital': verifiedByHospital,
      'certificate_number': certificateNumber,
      'is_completed': isCompleted,
      'thank_you_note': thankYouNote,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  factory DonationHistoryRecord.fromMap(Map<String, dynamic> map) {
    return DonationHistoryRecord(
      id: map['id'] as String,
      requestId: map['request_id'] as String?,
      recipientName: map['recipient_name'] as String? ?? 'Patient',
      recipientRelation: map['recipient_relation'] as String? ?? 'Patient',
      hospitalName: map['hospital_name'] as String? ?? '',
      district: map['district'] as String? ?? 'Dhaka',
      area: map['area'] as String? ?? '',
      bloodGroup: map['blood_group'] as String? ?? 'O+',
      unitsDonated: (map['units_donated'] as num?)?.toInt() ?? 1,
      donationDate: DateTime.tryParse(map['donation_date'] as String? ?? '') ??
          DateTime.now(),
      purpose: map['purpose'] as String? ?? 'Blood Transfusion',
      verifiedByHospital:
          map['verified_by_hospital'] as String? ?? 'Hospital Blood Bank',
      certificateNumber: map['certificate_number'] as String? ?? 'ARU-DON-0000',
      isCompleted: map['is_completed'] as bool? ?? true,
      thankYouNote: map['thank_you_note'] as String?,
    );
  }
}
