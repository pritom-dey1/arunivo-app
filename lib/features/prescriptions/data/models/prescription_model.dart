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
  final String doctorBmdc;
  final String patientName;
  final String patientAge;
  final String patientGender;
  final DateTime appointmentDate;
  final DateTime prescriptionDate;
  final PrescriptionStatus status;
  final int versionNumber;
  final String? amendmentReason;
  final String clinicalImpression;
  final List<PrescriptionMedicationItem> medications;
  final List<String> clinicalAdvice;
  final String followUpNote;

  const PrescriptionModel({
    required this.id,
    required this.referenceNumber,
    required this.appointmentId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorBmdc,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.appointmentDate,
    required this.prescriptionDate,
    required this.status,
    this.versionNumber = 1,
    this.amendmentReason,
    required this.clinicalImpression,
    required this.medications,
    required this.clinicalAdvice,
    required this.followUpNote,
  });
}
