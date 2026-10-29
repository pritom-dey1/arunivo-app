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

/// Model for a blood request
class BloodRequestModel {
  final String id;
  final String bloodGroup;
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
    required this.bloodGroup,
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

  BloodRequestModel copyWith({
    String? id,
    String? bloodGroup,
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
      bloodGroup: bloodGroup ?? this.bloodGroup,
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
}

/// Model for a donation offer made by a user for a specific request
class DonationOfferModel {
  final String id;
  final String requestId;
  final String donorName;
  final String donorBloodGroup;
  final String donorPhone;
  final String? preferredArrivalTime;
  final String? coordinationMessage;
  final DonationOfferProgress progress;
  final DateTime createdAt;
  final List<TimelineEvent> timeline;

  const DonationOfferModel({
    required this.id,
    required this.requestId,
    required this.donorName,
    required this.donorBloodGroup,
    required this.donorPhone,
    this.preferredArrivalTime,
    this.coordinationMessage,
    required this.progress,
    required this.createdAt,
    required this.timeline,
  });

  DonationOfferModel copyWith({
    String? id,
    String? requestId,
    String? donorName,
    String? donorBloodGroup,
    String? donorPhone,
    String? preferredArrivalTime,
    String? coordinationMessage,
    DonationOfferProgress? progress,
    DateTime? createdAt,
    List<TimelineEvent>? timeline,
  }) {
    return DonationOfferModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donorName: donorName ?? this.donorName,
      donorBloodGroup: donorBloodGroup ?? this.donorBloodGroup,
      donorPhone: donorPhone ?? this.donorPhone,
      preferredArrivalTime: preferredArrivalTime ?? this.preferredArrivalTime,
      coordinationMessage: coordinationMessage ?? this.coordinationMessage,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      timeline: timeline ?? this.timeline,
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
}

/// Model for local donor profile
class DonorProfileModel {
  final String fullName;
  final String phone;
  final String district;
  final String area;
  final String bloodGroup;
  final String? lastDonationDate;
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
    this.hasNotDonatedBefore = false,
    this.willingToBeContacted = true,
    this.preferredArea,
    required this.registeredAt,
  });

  DonorProfileModel copyWith({
    String? fullName,
    String? phone,
    String? district,
    String? area,
    String? bloodGroup,
    String? lastDonationDate,
    bool? hasNotDonatedBefore,
    bool? willingToBeContacted,
    String? preferredArea,
    DateTime? registeredAt,
  }) {
    return DonorProfileModel(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      area: area ?? this.area,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      hasNotDonatedBefore: hasNotDonatedBefore ?? this.hasNotDonatedBefore,
      willingToBeContacted: willingToBeContacted ?? this.willingToBeContacted,
      preferredArea: preferredArea ?? this.preferredArea,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}

/// Model representing a verified past or active blood donation made by the user.
class DonationHistoryRecord {
  final String id;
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
}
