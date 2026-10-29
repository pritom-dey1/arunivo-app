/// Status of an appointment.
enum AppointmentStatus { confirmed, completed, cancelled, pending }

/// In-memory representation of a patient appointment.
class AppointmentModel {
  final String id;
  final String referenceNumber;
  final String doctorName;
  final String specialty;
  final String doctorAvatar;
  final DateTime dateTime;
  final String timeSlot;
  final String chamberOrHospital;
  final String consultationType; // e.g. 'Online Video Consultation'
  final AppointmentStatus status;
  final String symptomsSummary;
  final double consultationFee;
  final String? prescriptionId;
  final String? cancellationReason;
  final double? rating;
  final String? reviewComment;
  final List<String>? reviewTags;
  final DateTime? reviewedAt;

  const AppointmentModel({
    required this.id,
    required this.referenceNumber,
    required this.doctorName,
    required this.specialty,
    required this.doctorAvatar,
    required this.dateTime,
    required this.timeSlot,
    required this.chamberOrHospital,
    this.consultationType = 'Online Video Consultation',
    required this.status,
    required this.symptomsSummary,
    required this.consultationFee,
    this.prescriptionId,
    this.cancellationReason,
    this.rating,
    this.reviewComment,
    this.reviewTags,
    this.reviewedAt,
  });

  bool get hasPrescription =>
      prescriptionId != null && prescriptionId!.isNotEmpty;
  bool get isUpcoming =>
      status == AppointmentStatus.confirmed ||
      status == AppointmentStatus.pending;
  bool get isCompleted => status == AppointmentStatus.completed;
  bool get isCancelled => status == AppointmentStatus.cancelled;
  bool get isReviewed => rating != null && rating! > 0;

  AppointmentModel copyWith({
    String? id,
    String? referenceNumber,
    String? doctorName,
    String? specialty,
    String? doctorAvatar,
    DateTime? dateTime,
    String? timeSlot,
    String? chamberOrHospital,
    String? consultationType,
    AppointmentStatus? status,
    String? symptomsSummary,
    double? consultationFee,
    String? prescriptionId,
    String? cancellationReason,
    double? rating,
    String? reviewComment,
    List<String>? reviewTags,
    DateTime? reviewedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      doctorAvatar: doctorAvatar ?? this.doctorAvatar,
      dateTime: dateTime ?? this.dateTime,
      timeSlot: timeSlot ?? this.timeSlot,
      chamberOrHospital: chamberOrHospital ?? this.chamberOrHospital,
      consultationType: consultationType ?? this.consultationType,
      status: status ?? this.status,
      symptomsSummary: symptomsSummary ?? this.symptomsSummary,
      consultationFee: consultationFee ?? this.consultationFee,
      prescriptionId: prescriptionId ?? this.prescriptionId,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rating: rating ?? this.rating,
      reviewComment: reviewComment ?? this.reviewComment,
      reviewTags: reviewTags ?? this.reviewTags,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
