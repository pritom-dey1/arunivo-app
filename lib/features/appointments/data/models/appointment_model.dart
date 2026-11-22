/// Status of an appointment.
enum AppointmentStatus { confirmed, completed, cancelled, pending }

/// Representation of a patient-doctor appointment synchronized with `public.appointments`.
class AppointmentModel {
  final String id;
  final String referenceNumber;
  final String? patientUserId;
  final String patientName;
  final String patientDetails;
  final String patientBloodGroup;
  final String patientPhone;
  final String patientVitals;
  final String patientAllergies;
  final String patientChronicConditions;
  final String? doctorUserId;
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
    this.patientUserId,
    this.patientName = 'Reze Chowdhury',
    this.patientDetails = '24 yrs • Female • Banani, Dhaka',
    this.patientBloodGroup = 'O+',
    this.patientPhone = '+880 1812-345678',
    this.patientVitals = 'BP: 120/80 mmHg • HR: 74 bpm',
    this.patientAllergies = 'None known',
    this.patientChronicConditions = 'None reported',
    this.doctorUserId,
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
  bool get isOnline =>
      consultationType.toLowerCase().contains('online') ||
      consultationType.toLowerCase().contains('video');

  AppointmentModel copyWith({
    String? id,
    String? referenceNumber,
    String? patientUserId,
    String? patientName,
    String? patientDetails,
    String? patientBloodGroup,
    String? patientPhone,
    String? patientVitals,
    String? patientAllergies,
    String? patientChronicConditions,
    String? doctorUserId,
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
      patientUserId: patientUserId ?? this.patientUserId,
      patientName: patientName ?? this.patientName,
      patientDetails: patientDetails ?? this.patientDetails,
      patientBloodGroup: patientBloodGroup ?? this.patientBloodGroup,
      patientPhone: patientPhone ?? this.patientPhone,
      patientVitals: patientVitals ?? this.patientVitals,
      patientAllergies: patientAllergies ?? this.patientAllergies,
      patientChronicConditions:
          patientChronicConditions ?? this.patientChronicConditions,
      doctorUserId: doctorUserId ?? this.doctorUserId,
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reference_number': referenceNumber,
      'patient_user_id': patientUserId,
      'patient_name': patientName,
      'patient_details': patientDetails,
      'patient_blood_group': patientBloodGroup,
      'patient_phone': patientPhone,
      'patient_vitals': patientVitals,
      'patient_allergies': patientAllergies,
      'patient_chronic_conditions': patientChronicConditions,
      'doctor_user_id': doctorUserId,
      'doctor_name': doctorName,
      'specialty': specialty,
      'doctor_avatar': doctorAvatar,
      'appointment_date': dateTime.toIso8601String(),
      'time_slot': timeSlot,
      'chamber_or_hospital': chamberOrHospital,
      'consultation_type': consultationType,
      'status': status.name,
      'symptoms_summary': symptomsSummary,
      'consultation_fee': consultationFee,
      'prescription_id': prescriptionId,
      'cancellation_reason': cancellationReason,
      'review_rating': rating,
      'review_comment': reviewComment,
      'review_tags': reviewTags,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    final rawTags = map['review_tags'];
    List<String>? parsedTags;
    if (rawTags is List) {
      parsedTags = rawTags.map((e) => e.toString()).toList();
    }

    return AppointmentModel(
      id: map['id'] as String? ?? '',
      referenceNumber: map['reference_number'] as String? ?? 'ARN-APT-2026',
      patientUserId: map['patient_user_id'] as String?,
      patientName: map['patient_name'] as String? ?? 'Patient',
      patientDetails:
          map['patient_details'] as String? ?? '29 yrs • Male • Dhaka',
      patientBloodGroup: map['patient_blood_group'] as String? ?? 'O+',
      patientPhone: map['patient_phone'] as String? ?? '+880 1700-000000',
      patientVitals:
          map['patient_vitals'] as String? ?? 'BP: 120/80 mmHg • HR: 74 bpm',
      patientAllergies: map['patient_allergies'] as String? ?? 'None known',
      patientChronicConditions:
          map['patient_chronic_conditions'] as String? ?? 'None reported',
      doctorUserId: map['doctor_user_id'] as String?,
      doctorName: map['doctor_name'] as String? ?? 'Dr. Tanvir Hasan',
      specialty: map['specialty'] as String? ?? 'General Medicine',
      doctorAvatar:
          map['doctor_avatar'] as String? ?? 'assets/images/doctor_tanvir.jpg',
      dateTime: DateTime.tryParse(map['appointment_date'] as String? ?? '') ??
          DateTime.now(),
      timeSlot: map['time_slot'] as String? ?? '06:30 PM',
      chamberOrHospital: map['chamber_or_hospital'] as String? ??
          'Online Video Consultation • Nationwide Bangladesh',
      consultationType:
          map['consultation_type'] as String? ?? 'Online Video Consultation',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      symptomsSummary: map['symptoms_summary'] as String? ?? '',
      consultationFee: (map['consultation_fee'] as num?)?.toDouble() ?? 1000.0,
      prescriptionId: map['prescription_id'] as String?,
      cancellationReason: map['cancellation_reason'] as String?,
      rating: (map['review_rating'] as num?)?.toDouble(),
      reviewComment: map['review_comment'] as String?,
      reviewTags: parsedTags,
      reviewedAt: DateTime.tryParse(map['reviewed_at'] as String? ?? ''),
    );
  }
}
