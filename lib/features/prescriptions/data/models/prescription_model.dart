/// Status of a medical prescription.
enum PrescriptionStatus { finalized, amended }

/// A medication entry in a sample prescription.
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
}

/// In-memory representation of a patient's digital prescription.
class PrescriptionModel {
  final String id;
  final String referenceNumber;
  final String appointmentId;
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
    required this.doctorName,
    required this.doctorSpecialty,
    this.doctorDesignation = 'Senior Consultant & Specialist',
    this.doctorHospital = 'Dhaka Medical College Hospital',
    required this.doctorBmdc,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    this.patientSymptoms = 'Reported symptoms reviewed during video consultation',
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
}
