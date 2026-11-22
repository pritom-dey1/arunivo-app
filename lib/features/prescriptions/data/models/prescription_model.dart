/// Status of a medical prescription.
enum PrescriptionStatus { finalized, amended }

/// A medication entry in a digital prescription.
class PrescriptionMedicationItem {
  final String medicineName;
  final String dosageForm; // e.g. Capsule, Tablet, Syrup
  final String instructions; // e.g. 1 + 0 + 1 (After meal)
  final String duration; // e.g. 7 days
  final String? note;

  const PrescriptionMedicationItem({
    required this.medicineName,
    required this.dosageForm,
    required this.instructions,
    required this.duration,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'medicine_name': medicineName,
      'dosage_form': dosageForm,
      'instructions': instructions,
      'duration': duration,
      'note': note,
    };
  }

  factory PrescriptionMedicationItem.fromMap(Map<String, dynamic> map) {
    return PrescriptionMedicationItem(
      medicineName: map['medicine_name'] as String? ?? 'Medication',
      dosageForm: map['dosage_form'] as String? ?? 'Tablet',
      instructions: map['instructions'] as String? ?? '1 + 0 + 1 (After meals)',
      duration: map['duration'] as String? ?? '7 days',
      note: map['note'] as String?,
    );
  }
}

/// Representation of a patient's digital prescription synchronized with `public.prescriptions`.
class PrescriptionModel {
  final String id;
  final String referenceNumber;
  final String appointmentId;
  final String? doctorUserId;
  final String? patientUserId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorDesignation;
  final String doctorHospital;
  final String doctorBmdc;
  final String patientName;
  final String patientAge;
  final String patientGender;
  final String patientSymptoms;
  final String? patientVitals;
  final DateTime appointmentDate;
  final DateTime prescriptionDate;
  final PrescriptionStatus status;
  final int versionNumber;
  final String? amendmentReason;
  final String clinicalImpression;
  final List<PrescriptionMedicationItem> medications;
  final List<String> clinicalAdvice;
  final String followUpNote;
  final String? nextFollowUp;

  const PrescriptionModel({
    required this.id,
    required this.referenceNumber,
    required this.appointmentId,
    this.doctorUserId,
    this.patientUserId,
    required this.doctorName,
    required this.doctorSpecialty,
    this.doctorDesignation = 'Senior Consultant & Specialist',
    this.doctorHospital = 'Dhaka Medical College Hospital',
    required this.doctorBmdc,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    this.patientSymptoms =
        'Reported symptoms reviewed during video consultation',
    this.patientVitals = 'BP: 120/80 mmHg • Pulse: 72 bpm',
    required this.appointmentDate,
    required this.prescriptionDate,
    required this.status,
    this.versionNumber = 1,
    this.amendmentReason,
    required this.clinicalImpression,
    required this.medications,
    required this.clinicalAdvice,
    required this.followUpNote,
    this.nextFollowUp = '2 Weeks (or SOS if condition worsens)',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reference_number': referenceNumber,
      'appointment_id': appointmentId,
      'doctor_user_id': doctorUserId,
      'patient_user_id': patientUserId,
      'doctor_name': doctorName,
      'doctor_specialty': doctorSpecialty,
      'doctor_designation': doctorDesignation,
      'doctor_hospital': doctorHospital,
      'doctor_bmdc': doctorBmdc,
      'patient_name': patientName,
      'patient_age': patientAge,
      'patient_gender': patientGender,
      'patient_symptoms': patientSymptoms,
      'patient_vitals': patientVitals,
      'appointment_date': appointmentDate.toIso8601String(),
      'prescription_date': prescriptionDate.toIso8601String(),
      'status': status.name,
      'version_number': versionNumber,
      'amendment_reason': amendmentReason,
      'clinical_impression': clinicalImpression,
      'medications': medications.map((m) => m.toMap()).toList(),
      'clinical_advice': clinicalAdvice,
      'follow_up_note': followUpNote,
      'next_follow_up': nextFollowUp,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) {
    final rawMeds = map['medications'] as List<dynamic>? ?? const [];
    final rawAdvice = map['clinical_advice'] as List<dynamic>? ?? const [];

    return PrescriptionModel(
      id: map['id'] as String? ?? '',
      referenceNumber: map['reference_number'] as String? ?? 'RX-2026-0000',
      appointmentId: map['appointment_id'] as String? ?? '',
      doctorUserId: map['doctor_user_id'] as String?,
      patientUserId: map['patient_user_id'] as String?,
      doctorName: map['doctor_name'] as String? ?? 'Dr. Tanvir Hasan',
      doctorSpecialty: map['doctor_specialty'] as String? ?? 'General Medicine',
      doctorDesignation: map['doctor_designation'] as String? ??
          'Senior Consultant & Specialist',
      doctorHospital:
          map['doctor_hospital'] as String? ?? 'Dhaka Medical College Hospital',
      doctorBmdc: map['doctor_bmdc'] as String? ?? 'BMDC Reg #A-58210',
      patientName: map['patient_name'] as String? ?? 'Patient',
      patientAge: map['patient_age'] as String? ?? '29 Yrs',
      patientGender: map['patient_gender'] as String? ?? 'Male',
      patientSymptoms: map['patient_symptoms'] as String? ?? '',
      patientVitals: map['patient_vitals'] as String?,
      appointmentDate:
          DateTime.tryParse(map['appointment_date'] as String? ?? '') ??
              DateTime.now(),
      prescriptionDate:
          DateTime.tryParse(map['prescription_date'] as String? ?? '') ??
              DateTime.now(),
      status: PrescriptionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PrescriptionStatus.finalized,
      ),
      versionNumber: (map['version_number'] as num?)?.toInt() ?? 1,
      amendmentReason: map['amendment_reason'] as String?,
      clinicalImpression: map['clinical_impression'] as String? ?? '',
      medications: rawMeds
          .whereType<Map<String, dynamic>>()
          .map(PrescriptionMedicationItem.fromMap)
          .toList(),
      clinicalAdvice: rawAdvice.map((e) => e.toString()).toList(),
      followUpNote: map['follow_up_note'] as String? ?? '',
      nextFollowUp: map['next_follow_up'] as String?,
    );
  }
}
