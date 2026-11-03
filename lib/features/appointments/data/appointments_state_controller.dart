import 'package:flutter/material.dart';

import '../../auth/presentation/controllers/auth_controller.dart';
import '../../prescriptions/data/models/prescription_model.dart';
import 'models/appointment_model.dart';

/// In-memory state controller managing patient appointments and prescriptions.
///
/// Designed cleanly for prototype demonstration. All data remains local in-memory
/// and resets on application restart.
class AppointmentsStateController extends ChangeNotifier {
  static final AppointmentsStateController _instance =
      AppointmentsStateController._internal();
  factory AppointmentsStateController() => _instance;

  AppointmentsStateController._internal() {
    _initSampleData();
  }

  final List<AppointmentModel> _appointments = [];
  final List<PrescriptionModel> _prescriptions = [];

  List<AppointmentModel> get appointments => List.unmodifiable(_appointments);
  List<PrescriptionModel> get prescriptions =>
      List.unmodifiable(_prescriptions);

  void _initSampleData() {
    final now = DateTime.now();
    final currentUser = AuthController.instance.currentUser;
    final patientName = (currentUser != null && currentUser.fullName.trim().isNotEmpty)
        ? currentUser.fullName.trim()
        : 'Patient Guest';

    // 1. Sample Prescriptions (Finalized & Amended — Drafts are never exposed to patients)
    final rxCompleted = PrescriptionModel(
      id: 'RX-ARN-2026-09',
      referenceNumber: 'RX-2026-0941',
      appointmentId: 'ARN-APT-2026-042',
      doctorName: 'Dr. Nusrat Jahan',
      doctorSpecialty: 'Pediatrics & Family Wellness',
      doctorDesignation: 'Assistant Professor & Specialist, MBBS, FCPS (Pediatrics)',
      doctorHospital: 'Dhaka Medical College Hospital',
      doctorBmdc: 'BMDC Reg #A-58210',
      patientName: patientName,
      patientAge: '29 Yrs',
      patientGender: 'Male',
      patientSymptoms: 'Seasonal allergic rhinitis with throat irritation and frequent sneezing during weather transition.',
      patientVitals: 'BP: 118/76 mmHg • Pulse: 72 bpm • Weight: 66 kg • Temp: 98.4°F',
      appointmentDate: now.subtract(const Duration(days: 4)),
      prescriptionDate: now.subtract(const Duration(days: 4)),
      status: PrescriptionStatus.finalized,
      versionNumber: 1,
      clinicalImpression: 'Seasonal allergic rhinitis with mild pharyngeal irritation. Vital signs within normal baseline.',
      medications: const [
        PrescriptionMedicationItem(
          medicineName: 'Fexofenadine Hydrochloride',
          dosageForm: 'Tablet 120mg',
          instructions: '1 + 0 + 1 (After meals)',
          duration: '7 days',
          note: 'Non-drowsy antihistamine for allergic rhinitis',
        ),
        PrescriptionMedicationItem(
          medicineName: 'Montelukast Sodium',
          dosageForm: 'Tablet 10mg',
          instructions: '0 + 0 + 1 (At bedtime)',
          duration: '14 days',
          note: 'Reduces nighttime airway inflammation',
        ),
        PrescriptionMedicationItem(
          medicineName: 'Saline Nasal Rinse',
          dosageForm: 'Nasal Spray 0.9%',
          instructions: '2 puffs each nostril twice daily',
          duration: '5 days',
          note: 'Use as needed for nasal clearance',
        ),
      ],
      clinicalAdvice: const [
        'Drink adequate clean, warm water throughout the day.',
        'Avoid abrupt exposure to cold air conditioning and dusty outdoor air.',
        'Wear a protective mask outdoors during smoggy or dry dusty days.',
      ],
      followUpNote: 'Review consultation recommended in 2 weeks if allergic congestion persists.',
      nextFollowUp: '2 Weeks (or SOS if nasal symptoms persist)',
    );

    final rxAmended = PrescriptionModel(
      id: 'RX-ARN-2026-04',
      referenceNumber: 'RX-2026-0412',
      appointmentId: 'ARN-APT-2026-015',
      doctorName: 'Dr. Tanvir Hasan',
      doctorSpecialty: 'Cardiology',
      doctorDesignation: 'Associate Professor & Cardiologist, MBBS, MD (Cardiology)',
      doctorHospital: 'National Institute of Cardiovascular Diseases (NICVD)',
      doctorBmdc: 'BMDC Reg #A-42190',
      patientName: patientName,
      patientAge: '29 Yrs',
      patientGender: 'Male',
      patientSymptoms: 'Occasional mild chest tightness on exertion and routine hypertension monitoring.',
      patientVitals: 'BP: 130/84 mmHg • Pulse: 76 bpm • Weight: 74 kg • Temp: 98.6°F',
      appointmentDate: now.subtract(const Duration(days: 18)),
      prescriptionDate: now.subtract(const Duration(days: 14)),
      status: PrescriptionStatus.amended,
      versionNumber: 2,
      amendmentReason:
          'Dosage adjusted following patient blood pressure monitoring review.',
      clinicalImpression: 'Stage 1 essential hypertension with mild seasonal stress fluctuation. Cardiac auscultation normal.',
      medications: const [
        PrescriptionMedicationItem(
          medicineName: 'Telmisartan',
          dosageForm: 'Tablet 40mg',
          instructions: '1 + 0 + 0 (Morning after breakfast)',
          duration: '30 days',
          note: 'Blood pressure control and cardiovascular protection',
        ),
      ],
      clinicalAdvice: const [
        'Maintain a low-sodium diet (strictly under 5g table salt per day).',
        'Incorporate 30 minutes of moderate aerobic walking 5 days a week.',
        'Record home blood pressure readings in the morning and evening.',
      ],
      followUpNote: 'Follow-up video consultation in 4 weeks with home blood pressure logs.',
      nextFollowUp: '4 Weeks with home BP monitoring chart',
    );

    _prescriptions.addAll([rxCompleted, rxAmended]);

    // 2. Sample Appointments (Upcoming, Completed, Cancelled)
    _appointments.addAll([
      AppointmentModel(
        id: 'APT-101',
        referenceNumber: 'ARN-APT-2026-081',
        doctorName: 'Dr. Tanvir Hasan',
        specialty: 'Cardiology',
        doctorAvatar: 'assets/images/doctor_tanvir.jpg',
        dateTime: now.add(const Duration(days: 1, hours: 2)),
        timeSlot: '06:30 PM – 07:00 PM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.confirmed,
        symptomsSummary: 'Mild chest pressure during morning walks and seasonal fatigue. Seeking preventative consultation.',
        consultationFee: 1000.0,
      ),
      AppointmentModel(
        id: 'APT-102',
        referenceNumber: 'ARN-APT-2026-042',
        doctorName: 'Dr. Nusrat Jahan',
        specialty: 'Pediatrics & Family Wellness',
        doctorAvatar: 'assets/images/doctor_avatar_2.jpg',
        dateTime: now.subtract(const Duration(days: 4)),
        timeSlot: '11:00 AM – 11:30 AM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.completed,
        symptomsSummary: 'Seasonal allergic rhinitis and persistent dry cough during weather changes.',
        consultationFee: 800.0,
        prescriptionId: rxCompleted.id,
      ),
      AppointmentModel(
        id: 'APT-103',
        referenceNumber: 'ARN-APT-2026-015',
        doctorName: 'Dr. Tanvir Hasan',
        specialty: 'Cardiology',
        doctorAvatar: 'assets/images/doctor_tanvir.jpg',
        dateTime: now.subtract(const Duration(days: 18)),
        timeSlot: '05:00 PM – 05:30 PM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.cancelled,
        symptomsSummary: 'Routine follow-up regarding cardiovascular wellness & dietary guidance.',
        consultationFee: 1000.0,
        cancellationReason:
            'Rescheduled by patient due to urgent personal travel.',
      ),
    ]);
  }

  AppointmentModel? getAppointmentById(String id) {
    try {
      return _appointments.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  PrescriptionModel? getPrescriptionById(String id) {
    try {
      return _prescriptions.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  PrescriptionModel? getPrescriptionByAppointmentId(String aptId) {
    try {
      return _prescriptions.firstWhere((p) => p.appointmentId == aptId);
    } catch (_) {
      return null;
    }
  }

  /// Cancels an appointment locally for UI demonstration purposes.
  void cancelAppointment(String id, String reason) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(
        status: AppointmentStatus.cancelled,
        cancellationReason: reason,
      );
      notifyListeners();
    }
  }

  /// Records a patient review and rating for a completed appointment.
  void addAppointmentReview({
    required String appointmentId,
    required double rating,
    String? comment,
    List<String>? tags,
  }) {
    final index = _appointments.indexWhere((a) => a.id == appointmentId);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(
        rating: rating,
        reviewComment: comment,
        reviewTags: tags,
        reviewedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  /// Records a newly issued digital prescription.
  void addPrescription(PrescriptionModel prescription) {
    _prescriptions.insert(0, prescription);
    notifyListeners();
  }

  /// Resets sample appointments for testing or state clearing.
  void resetSampleData() {
    _appointments.clear();
    _prescriptions.clear();
    _initSampleData();
    notifyListeners();
  }
}
