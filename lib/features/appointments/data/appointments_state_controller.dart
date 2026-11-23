import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../dashboard/data/user_profile_controller.dart';
import '../../notifications/data/push_notification_controller.dart';
import '../../prescriptions/data/models/prescription_model.dart';
import 'models/appointment_model.dart';

/// Persisted practice & verification profile for a doctor in `public.doctor_profiles`.
class DoctorPracticeProfile {
  final String userId;
  final String fullName;
  final String bmdcNumber;
  final String specialty;
  final String degrees;
  final String designation;
  final String medicalInstitution;
  final String consultationMode;
  final int experienceYears;
  final String chamberHospital;
  final String chamberArea;
  final String chamberRoom;
  final String visitingDays;
  final String visitingStartTime;
  final String visitingEndTime;
  final int newPatientFee;
  final int followUpFee;
  final String verificationStatus; // unverified, pending, verified, rejected
  final List<String> verificationDocs;
  final String? avatarUrl;
  final DateTime? verificationSubmittedAt;
  final String? rejectionReason;
  final double rating;
  final int reviewsCount;
  final bool notifyNewBookings;
  final bool notifySoundVibration;

  const DoctorPracticeProfile({
    required this.userId,
    required this.fullName,
    this.bmdcNumber = '',
    this.specialty = 'General Medicine',
    this.degrees = 'MBBS',
    this.designation = 'Consultant Physician',
    this.medicalInstitution = '',
    this.consultationMode = 'Online Video Consultation',
    this.experienceYears = 0,
    this.chamberHospital = 'Not Configured Yet',
    this.chamberArea = 'Dhaka',
    this.chamberRoom = 'Not Set',
    this.visitingDays = 'Sun - Thu',
    this.visitingStartTime = '05:00 PM',
    this.visitingEndTime = '09:00 PM',
    this.newPatientFee = 500,
    this.followUpFee = 300,
    this.verificationStatus = 'unverified',
    this.verificationDocs = const [],
    this.avatarUrl,
    this.verificationSubmittedAt,
    this.rejectionReason,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.notifyNewBookings = true,
    this.notifySoundVibration = true,
  });

  bool get needsMandatoryVerification =>
      verificationStatus == 'unverified' ||
      verificationStatus == 'rejected' ||
      (verificationStatus == 'pending' && bmdcNumber.trim().isEmpty);

  bool get isUnderReview =>
      verificationStatus == 'pending' && bmdcNumber.trim().isNotEmpty;

  bool get isVerified => verificationStatus == 'verified';

  DoctorPracticeProfile copyWith({
    String? userId,
    String? fullName,
    String? bmdcNumber,
    String? specialty,
    String? degrees,
    String? designation,
    String? medicalInstitution,
    String? consultationMode,
    int? experienceYears,
    String? chamberHospital,
    String? chamberArea,
    String? chamberRoom,
    String? visitingDays,
    String? visitingStartTime,
    String? visitingEndTime,
    int? newPatientFee,
    int? followUpFee,
    String? verificationStatus,
    List<String>? verificationDocs,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    DateTime? verificationSubmittedAt,
    String? rejectionReason,
    bool clearRejectionReason = false,
    double? rating,
    int? reviewsCount,
    bool? notifyNewBookings,
    bool? notifySoundVibration,
  }) {
    return DoctorPracticeProfile(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      bmdcNumber: bmdcNumber ?? this.bmdcNumber,
      specialty: specialty ?? this.specialty,
      degrees: degrees ?? this.degrees,
      designation: designation ?? this.designation,
      medicalInstitution: medicalInstitution ?? this.medicalInstitution,
      consultationMode: consultationMode ?? this.consultationMode,
      experienceYears: experienceYears ?? this.experienceYears,
      chamberHospital: chamberHospital ?? this.chamberHospital,
      chamberArea: chamberArea ?? this.chamberArea,
      chamberRoom: chamberRoom ?? this.chamberRoom,
      visitingDays: visitingDays ?? this.visitingDays,
      visitingStartTime: visitingStartTime ?? this.visitingStartTime,
      visitingEndTime: visitingEndTime ?? this.visitingEndTime,
      newPatientFee: newPatientFee ?? this.newPatientFee,
      followUpFee: followUpFee ?? this.followUpFee,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationDocs: verificationDocs ?? this.verificationDocs,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      verificationSubmittedAt:
          verificationSubmittedAt ?? this.verificationSubmittedAt,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      notifyNewBookings: notifyNewBookings ?? this.notifyNewBookings,
      notifySoundVibration: notifySoundVibration ?? this.notifySoundVibration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'bmdc_number': bmdcNumber,
      'specialty': specialty,
      'degrees': degrees,
      'designation': designation,
      'medical_institution': medicalInstitution,
      'consultation_mode': consultationMode,
      'experience_years': experienceYears,
      'chamber_hospital': chamberHospital,
      'chamber_area': chamberArea,
      'chamber_room': chamberRoom,
      'visiting_days': visitingDays,
      'visiting_start_time': visitingStartTime,
      'visiting_end_time': visitingEndTime,
      'new_patient_fee': newPatientFee,
      'follow_up_fee': followUpFee,
      'verification_status': verificationStatus,
      'verification_docs': verificationDocs,
      'avatar_url': avatarUrl,
      if (verificationSubmittedAt != null)
        'verification_submitted_at': verificationSubmittedAt!.toIso8601String(),
      'rejection_reason': rejectionReason,
      'rating': rating,
      'reviews_count': reviewsCount,
      'notify_new_bookings': notifyNewBookings,
      'notify_sound_vibration': notifySoundVibration,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory DoctorPracticeProfile.fromMap(Map<String, dynamic> map) {
    final rawDays = map['visiting_days'];
    final parsedDays = rawDays is List
        ? rawDays.map((e) => e.toString()).join(', ')
        : (rawDays as String? ?? 'Sun - Thu');

    final rawDocs = map['verification_docs'];
    final parsedDocs = rawDocs is List
        ? rawDocs.map((e) => e.toString()).toList()
        : const <String>[];

    final rawSubmittedAt = map['verification_submitted_at'] as String?;

    return DoctorPracticeProfile(
      userId: map['user_id'] as String? ?? 'default_doctor',
      fullName: map['full_name'] as String? ?? 'Doctor',
      bmdcNumber: map['bmdc_number'] as String? ?? '',
      specialty: map['specialty'] as String? ?? 'General Medicine',
      degrees: map['degrees'] as String? ?? 'MBBS',
      designation: map['designation'] as String? ?? 'Consultant Physician',
      medicalInstitution: map['medical_institution'] as String? ?? '',
      consultationMode:
          map['consultation_mode'] as String? ?? 'Online Video Consultation',
      experienceYears: (map['experience_years'] as num?)?.toInt() ?? 0,
      chamberHospital:
          map['chamber_hospital'] as String? ?? 'Not Configured Yet',
      chamberArea: map['chamber_area'] as String? ?? 'Dhaka',
      chamberRoom: map['chamber_room'] as String? ?? 'Not Set',
      visitingDays: parsedDays,
      visitingStartTime: map['visiting_start_time'] as String? ?? '05:00 PM',
      visitingEndTime: map['visiting_end_time'] as String? ?? '09:00 PM',
      newPatientFee: (map['new_patient_fee'] as num?)?.toInt() ?? 500,
      followUpFee: (map['follow_up_fee'] as num?)?.toInt() ?? 300,
      verificationStatus:
          map['verification_status'] as String? ?? 'unverified',
      verificationDocs: parsedDocs,
      avatarUrl: map['avatar_url'] as String?,
      verificationSubmittedAt: rawSubmittedAt != null
          ? DateTime.tryParse(rawSubmittedAt)
          : null,
      rejectionReason: map['rejection_reason'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (map['reviews_count'] as num?)?.toInt() ?? 0,
      notifyNewBookings: map['notify_new_bookings'] as bool? ?? true,
      notifySoundVibration: map['notify_sound_vibration'] as bool? ?? true,
    );
  }
}

/// State controller managing patient & doctor appointments, digital prescriptions,
/// and doctor practice settings, synchronized with Supabase (`public.appointments`,
/// `public.prescriptions`, `public.doctor_profiles`).
class AppointmentsStateController extends ChangeNotifier {
  static final AppointmentsStateController _instance =
      AppointmentsStateController._internal();
  factory AppointmentsStateController() => _instance;

  AppointmentsStateController._internal() {
    if (_isTestEnv) {
      _initSampleData();
    }
    AuthController.instance.addListener(_onAuthChanged);
    if (!_isTestEnv) {
      unawaited(loadFromDatabase());
      _subscribeAppointmentsRealtime();
    }
  }

  final List<AppointmentModel> _appointments = [];
  final List<PrescriptionModel> _prescriptions = [];
  final List<DoctorPracticeProfile> _verifiedDoctorProfiles = [];
  RealtimeChannel? _appointmentsRealtimeChannel;
  DoctorPracticeProfile _doctorProfile = const DoctorPracticeProfile(
    userId: 'default_doctor',
    fullName: 'Doctor',
  );
  bool _isLoadingFromDb = false;
  bool _hasLoadedDoctorProfile = false;

  List<AppointmentModel> get appointments => List.unmodifiable(_appointments);
  List<PrescriptionModel> get prescriptions =>
      List.unmodifiable(_prescriptions);
  List<DoctorPracticeProfile> get verifiedDoctorProfiles =>
      List.unmodifiable(_verifiedDoctorProfiles);
  DoctorPracticeProfile get doctorProfile => _doctorProfile;
  bool get isLoadingFromDb => _isLoadingFromDb;
  bool get hasLoadedDoctorProfile => _hasLoadedDoctorProfile;

  /// Appointments awaiting doctor approval (`pending`).
  List<AppointmentModel> get pendingDoctorRequests => _appointments
      .where((a) => a.status == AppointmentStatus.pending)
      .toList();

  /// Confirmed upcoming appointments (`confirmed`).
  List<AppointmentModel> get confirmedDoctorAppointments => _appointments
      .where((a) => a.status == AppointmentStatus.confirmed)
      .toList();

  /// Historical appointments (`completed` or `cancelled`).
  List<AppointmentModel> get historicalDoctorAppointments => _appointments
      .where(
        (a) =>
            a.status == AppointmentStatus.completed ||
            a.status == AppointmentStatus.cancelled,
      )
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
    final user = AuthController.instance.currentUser;
    _hasLoadedDoctorProfile = false;
    if (user != null && user.isDoctor) {
      _doctorProfile = DoctorPracticeProfile(
        userId: user.id,
        fullName: user.fullName.startsWith('Dr.')
            ? user.fullName
            : 'Dr. ${user.fullName}',
        verificationStatus: 'unverified',
      );
    } else if (user == null && !_isTestEnv) {
      _unsubscribeAppointmentsRealtime();
      _appointments.clear();
      _prescriptions.clear();
    }
    if (!_isTestEnv) {
      unawaited(loadFromDatabase());
      if (user != null) {
        _subscribeAppointmentsRealtime();
      }
    }
  }

  void _subscribeAppointmentsRealtime() {
    final client = _supabaseOrNull;
    final userId = _activeUserId;
    if (client == null || userId == 'default_user') return;

    _unsubscribeAppointmentsRealtime();
    final isDoctor = AuthController.instance.currentUser?.isDoctor == true;
    final filterColumn = isDoctor ? 'doctor_user_id' : 'patient_user_id';

    try {
      _appointmentsRealtimeChannel = client
          .channel('public:appointments:${filterColumn}_$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'appointments',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: filterColumn,
              value: userId,
            ),
            callback: (_) {
              unawaited(loadFromDatabase());
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('AppointmentsStateController: realtime subscribe error ($e)');
    }
  }

  void _unsubscribeAppointmentsRealtime() {
    if (_appointmentsRealtimeChannel != null) {
      try {
        _supabaseOrNull?.removeChannel(_appointmentsRealtimeChannel!);
      } catch (_) {}
      _appointmentsRealtimeChannel = null;
    }
  }

  /// Synchronizes appointments, prescriptions, and doctor profile from Supabase.
  Future<void> loadFromDatabase() async {
    final client = _supabaseOrNull;
    if (client == null) return;

    _isLoadingFromDb = true;
    notifyListeners();

    try {
      final userId = _activeUserId;
      final currentUser = AuthController.instance.currentUser;

      // 1. Load Appointments from public.appointments (no dummy fallbacks)
      final aptRows = await client
          .from('appointments')
          .select()
          .order('appointment_date', ascending: false);

      final dbApts = aptRows.map(AppointmentModel.fromMap).where((apt) {
        if (userId == 'default_user' || currentUser == null) return true;
        if (currentUser.isDoctor) {
          final docName = currentUser.fullName.startsWith('Dr.')
              ? currentUser.fullName.toLowerCase()
              : 'dr. ${currentUser.fullName}'.toLowerCase();
          return apt.doctorUserId == userId ||
              apt.doctorName.toLowerCase() == docName;
        }
        return apt.patientUserId == userId ||
            apt.patientName.toLowerCase() ==
                currentUser.fullName.trim().toLowerCase();
      }).toList();

      _appointments
        ..clear()
        ..addAll(dbApts);

      // 2. Load Prescriptions from public.prescriptions (no dummy fallbacks)
      final rxRows = await client
          .from('prescriptions')
          .select()
          .order('prescription_date', ascending: false);

      final dbRxs = rxRows.map(PrescriptionModel.fromMap).where((rx) {
        if (userId == 'default_user' || currentUser == null) return true;
        if (currentUser.isDoctor) {
          return rx.doctorUserId == userId;
        }
        return rx.patientUserId == userId ||
            rx.patientName.toLowerCase() ==
                currentUser.fullName.trim().toLowerCase();
      }).toList();

      _prescriptions
        ..clear()
        ..addAll(dbRxs);

      // 3. Load all Admin-Verified Doctors for DoctorListingScreen
      final verifiedDocRows = await client
          .from('doctor_profiles')
          .select()
          .eq('verification_status', 'verified')
          .order('updated_at', ascending: false);

      _verifiedDoctorProfiles
        ..clear()
        ..addAll(verifiedDocRows.map(DoctorPracticeProfile.fromMap));

      // 4. Load or Auto-Register Current Doctor Profile if authenticated
      if (userId != 'default_user') {
        final docRow = await client
            .from('doctor_profiles')
            .select()
            .eq('user_id', userId)
            .maybeSingle();
        if (docRow != null) {
          _doctorProfile = DoctorPracticeProfile.fromMap(docRow);
          unawaited(
            PushNotificationController().updatePreferences(
              newBookingAlertsEnabled: _doctorProfile.notifyNewBookings,
              soundAndVibrationEnabled: _doctorProfile.notifySoundVibration,
            ),
          );
        } else if (currentUser != null && currentUser.isDoctor) {
          // Seed initial unverified doctor row so mandatory verification modal triggers
          _doctorProfile = DoctorPracticeProfile(
            userId: userId,
            fullName: currentUser.fullName.startsWith('Dr.')
                ? currentUser.fullName
                : 'Dr. ${currentUser.fullName}',
            verificationStatus: 'unverified',
          );
          await _persistDoctorProfile(_doctorProfile);
        }
        _hasLoadedDoctorProfile = true;
      }
    } catch (e) {
      debugPrint('AppointmentsStateController: database sync error ($e)');
    } finally {
      _isLoadingFromDb = false;
      notifyListeners();
    }
  }

  void _initSampleData() {
    final now = DateTime.now();
    final currentUser = AuthController.instance.currentUser;
    final patientName =
        (currentUser != null && currentUser.fullName.trim().isNotEmpty)
            ? currentUser.fullName.trim()
            : 'Patient Guest';

    // 1. Sample Prescriptions (Finalized & Amended — Drafts are never exposed to patients)
    final rxCompleted = PrescriptionModel(
      id: 'RX-ARN-2026-09',
      referenceNumber: 'RX-2026-0941',
      appointmentId: 'ARN-APT-2026-042',
      doctorName: 'Dr. Nusrat Jahan',
      doctorSpecialty: 'Pediatrics & Family Wellness',
      doctorDesignation:
          'Assistant Professor & Specialist, MBBS, FCPS (Pediatrics)',
      doctorHospital: 'Dhaka Medical College Hospital',
      doctorBmdc: 'BMDC Reg #A-58210',
      patientName: patientName,
      patientAge: '29 Yrs',
      patientGender: 'Male',
      patientSymptoms:
          'Seasonal allergic rhinitis with throat irritation and frequent sneezing during weather transition.',
      patientVitals:
          'BP: 118/76 mmHg • Pulse: 72 bpm • Weight: 66 kg • Temp: 98.4°F',
      appointmentDate: now.subtract(const Duration(days: 4)),
      prescriptionDate: now.subtract(const Duration(days: 4)),
      status: PrescriptionStatus.finalized,
      versionNumber: 1,
      clinicalImpression:
          'Seasonal allergic rhinitis with mild pharyngeal irritation. Vital signs within normal baseline.',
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
      followUpNote:
          'Review consultation recommended in 2 weeks if allergic congestion persists.',
      nextFollowUp: '2 Weeks (or SOS if nasal symptoms persist)',
    );

    final rxAmended = PrescriptionModel(
      id: 'RX-ARN-2026-04',
      referenceNumber: 'RX-2026-0412',
      appointmentId: 'ARN-APT-2026-015',
      doctorName: 'Dr. Tanvir Hasan',
      doctorSpecialty: 'Cardiology',
      doctorDesignation:
          'Associate Professor & Cardiologist, MBBS, MD (Cardiology)',
      doctorHospital: 'National Institute of Cardiovascular Diseases (NICVD)',
      doctorBmdc: 'BMDC Reg #A-42190',
      patientName: patientName,
      patientAge: '29 Yrs',
      patientGender: 'Male',
      patientSymptoms:
          'Occasional mild chest tightness on exertion and routine hypertension monitoring.',
      patientVitals:
          'BP: 130/84 mmHg • Pulse: 76 bpm • Weight: 74 kg • Temp: 98.6°F',
      appointmentDate: now.subtract(const Duration(days: 18)),
      prescriptionDate: now.subtract(const Duration(days: 14)),
      status: PrescriptionStatus.amended,
      versionNumber: 2,
      amendmentReason:
          'Dosage adjusted following patient blood pressure monitoring review.',
      clinicalImpression:
          'Stage 1 essential hypertension with mild seasonal stress fluctuation. Cardiac auscultation normal.',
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
      followUpNote:
          'Follow-up video consultation in 4 weeks with home blood pressure logs.',
      nextFollowUp: '4 Weeks with home BP monitoring chart',
    );

    _prescriptions.addAll([rxCompleted, rxAmended]);

    // 2. Sample Appointments (Upcoming, Completed, Cancelled)
    _appointments.addAll([
      AppointmentModel(
        id: 'APT-101',
        referenceNumber: 'ARN-APT-2026-081',
        patientName: 'Nasreen Akter',
        patientDetails: '32 yrs • Female • Banani, Dhaka',
        patientBloodGroup: 'B+',
        patientPhone: '+880 1712-345678',
        patientVitals: 'BP: 130/85 • HR: 76 bpm • SpO2: 98%',
        patientAllergies: 'Penicillin, Dust Mites',
        patientChronicConditions: 'Hypertension (Stage 1)',
        doctorName: 'Dr. Tanvir Hasan',
        specialty: 'Cardiology',
        doctorAvatar: 'assets/images/doctor_tanvir.jpg',
        dateTime: now.add(const Duration(days: 1, hours: 2)),
        timeSlot: '06:30 PM – 07:00 PM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.confirmed,
        symptomsSummary:
            'Mild chest pressure during morning walks and seasonal fatigue. Seeking preventative consultation.',
        consultationFee: 1000.0,
      ),
      AppointmentModel(
        id: 'APT-102',
        referenceNumber: 'ARN-APT-2026-042',
        patientName: 'Fahim Chowdhury',
        patientDetails: '28 yrs • Male • Dhanmondi, Dhaka',
        patientBloodGroup: 'A+',
        patientPhone: '+880 1714-556677',
        patientVitals: 'BP: 118/76 • Temp: 98.4°F',
        patientAllergies: 'Pollen',
        patientChronicConditions: 'None',
        doctorName: 'Dr. Nusrat Jahan',
        specialty: 'Pediatrics & Family Wellness',
        doctorAvatar: 'assets/images/doctor_avatar_2.jpg',
        dateTime: now.subtract(const Duration(days: 4)),
        timeSlot: '11:00 AM – 11:30 AM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.completed,
        symptomsSummary:
            'Seasonal allergic rhinitis and persistent dry cough during weather changes.',
        consultationFee: 800.0,
        prescriptionId: rxCompleted.id,
      ),
      AppointmentModel(
        id: 'APT-103',
        referenceNumber: 'ARN-APT-2026-015',
        patientName: 'Kazi Rahmat',
        patientDetails: '62 yrs • Male • Badda, Dhaka',
        patientBloodGroup: 'AB-',
        patientPhone: '+880 1718-443322',
        patientVitals: 'BP: 140/90 (Last Recorded)',
        patientAllergies: 'None',
        patientChronicConditions: 'Chronic Kidney Disease (Stage 2)',
        doctorName: 'Dr. Tanvir Hasan',
        specialty: 'Cardiology',
        doctorAvatar: 'assets/images/doctor_tanvir.jpg',
        dateTime: now.subtract(const Duration(days: 18)),
        timeSlot: '05:00 PM – 05:30 PM',
        chamberOrHospital: 'Online Video Consultation • Nationwide Bangladesh',
        consultationType: 'Online Video Consultation',
        status: AppointmentStatus.cancelled,
        symptomsSummary:
            'Routine follow-up regarding cardiovascular wellness & dietary guidance.',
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
      return _prescriptions.firstWhere(
        (p) => p.appointmentId == aptId || p.id == aptId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Books a new appointment from the patient booking sheet and persists to `public.appointments`.
  /// Creates a confirmed appointment, persists it to `public.appointments`,
  /// and triggers doctor notification dispatch. Returns the saved [AppointmentModel]
  /// on success, or `null` if live database persistence fails.
  Future<AppointmentModel?> bookAppointment({
    required String doctorId,
    required String doctorName,
    required String specialty,
    required String doctorAvatar,
    required DateTime dateTime,
    required String timeSlot,
    required String chamberOrHospital,
    required String symptomsSummary,
    required double consultationFee,
    String consultationType = 'Online Video Consultation',
  }) async {
    final now = DateTime.now();
    final userProfile = UserProfileController();
    final currentUser = AuthController.instance.currentUser;
    final resolvedPatientName = userProfile.fullName.trim().isNotEmpty
        ? userProfile.fullName.trim()
        : (currentUser?.fullName.trim().isNotEmpty == true
            ? currentUser!.fullName.trim()
            : 'Patient');
    final locationLabel = [
      if (userProfile.area.trim().isNotEmpty) userProfile.area.trim(),
      if (userProfile.district.trim().isNotEmpty) userProfile.district.trim(),
    ].join(', ');
    final patientDetailParts = [
      if (userProfile.age > 0) '${userProfile.age} yrs',
      if (userProfile.gender.trim().isNotEmpty) userProfile.gender.trim(),
      if (locationLabel.isNotEmpty) locationLabel,
    ];
    final newApt = AppointmentModel(
      id: 'APT-${now.millisecondsSinceEpoch}',
      referenceNumber: 'ARN-APT-${now.year}-${100 + (now.millisecond % 899)}',
      patientUserId: _activeUserId,
      patientName: resolvedPatientName,
      patientDetails: patientDetailParts.isNotEmpty
          ? patientDetailParts.join(' • ')
          : 'Arunivo Patient',
      patientBloodGroup: userProfile.bloodGroup.trim().isNotEmpty
          ? userProfile.bloodGroup.trim()
          : 'Not specified',
      patientPhone: userProfile.phone.trim().isNotEmpty
          ? userProfile.phone.trim()
          : (currentUser?.phone ?? ''),
      doctorUserId: doctorId,
      doctorName: doctorName,
      specialty: specialty,
      doctorAvatar: doctorAvatar,
      dateTime: dateTime,
      timeSlot: timeSlot,
      chamberOrHospital: chamberOrHospital,
      consultationType: consultationType,
      status: AppointmentStatus.confirmed,
      symptomsSummary: symptomsSummary.trim().isNotEmpty
          ? symptomsSummary.trim()
          : 'General video consultation & wellness evaluation.',
      consultationFee: consultationFee,
    );

    _appointments.insert(0, newApt);
    notifyListeners();

    final persisted = await _persistAppointment(newApt);
    if (!persisted) {
      _appointments.removeWhere((a) => a.id == newApt.id);
      notifyListeners();
      return null;
    }

    unawaited(_triggerAppointmentNotification(newApt));
    return newApt;
  }

  /// Doctor approves a pending appointment request (`pending` -> `confirmed`).
  void approveAppointment(String id) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updated = _appointments[index].copyWith(
        status: AppointmentStatus.confirmed,
      );
      _appointments[index] = updated;
      notifyListeners();
      unawaited(_persistAppointment(updated));
    }
  }

  /// Doctor declines a pending appointment request (`pending` -> `cancelled`).
  void declineAppointment(String id, {String? reason}) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updated = _appointments[index].copyWith(
        status: AppointmentStatus.cancelled,
        cancellationReason:
            reason ?? 'Appointment request declined by consulting physician.',
      );
      _appointments[index] = updated;
      notifyListeners();
      unawaited(_persistAppointment(updated));
    }
  }

  /// Cancels an appointment and persists the update to `public.appointments`.
  void cancelAppointment(String id, String reason) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updated = _appointments[index].copyWith(
        status: AppointmentStatus.cancelled,
        cancellationReason: reason,
      );
      _appointments[index] = updated;
      notifyListeners();
      unawaited(_persistAppointment(updated));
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
      final updated = _appointments[index].copyWith(
        rating: rating,
        reviewComment: comment,
        reviewTags: tags,
        reviewedAt: DateTime.now(),
      );
      _appointments[index] = updated;
      notifyListeners();
      unawaited(_persistAppointment(updated));
    }
  }

  /// Records a newly issued digital prescription, marks the appointment as completed,
  /// and persists both to `public.prescriptions` and `public.appointments`.
  void addPrescription(PrescriptionModel prescription) {
    final enriched = PrescriptionModel(
      id: prescription.id,
      referenceNumber: prescription.referenceNumber,
      appointmentId: prescription.appointmentId,
      doctorUserId: prescription.doctorUserId ?? _activeUserId,
      patientUserId: prescription.patientUserId,
      doctorName: prescription.doctorName,
      doctorSpecialty: prescription.doctorSpecialty,
      doctorDesignation: prescription.doctorDesignation,
      doctorHospital: prescription.doctorHospital,
      doctorBmdc: prescription.doctorBmdc,
      patientName: prescription.patientName,
      patientAge: prescription.patientAge,
      patientGender: prescription.patientGender,
      patientSymptoms: prescription.patientSymptoms,
      patientVitals: prescription.patientVitals,
      appointmentDate: prescription.appointmentDate,
      prescriptionDate: prescription.prescriptionDate,
      status: prescription.status,
      versionNumber: prescription.versionNumber,
      amendmentReason: prescription.amendmentReason,
      clinicalImpression: prescription.clinicalImpression,
      medications: prescription.medications,
      clinicalAdvice: prescription.clinicalAdvice,
      followUpNote: prescription.followUpNote,
      nextFollowUp: prescription.nextFollowUp,
    );

    _prescriptions.insert(0, enriched);

    final aptIndex = _appointments.indexWhere(
      (a) =>
          a.id == prescription.appointmentId ||
          a.referenceNumber == prescription.appointmentId,
    );
    if (aptIndex != -1) {
      final completedApt = _appointments[aptIndex].copyWith(
        status: AppointmentStatus.completed,
        prescriptionId: enriched.id,
      );
      _appointments[aptIndex] = completedApt;
      unawaited(_persistAppointment(completedApt));
    }

    notifyListeners();
    unawaited(_persistPrescription(enriched));
  }

  /// Persists the complete Doctor BMDC Verification submission to `public.doctor_profiles`
  /// and transitions `verification_status` to `'pending'` for Admin review.
  Future<bool> submitDoctorVerification({
    required String fullName,
    required String bmdcNumber,
    required String degrees,
    required String medicalInstitution,
    required String specialty,
    required String chamberHospital,
    required String consultationMode,
    required List<String> verificationDocs,
    int? experienceYears,
    String? avatarUrl,
  }) async {
    final normalizedName = fullName.trim().toLowerCase().startsWith('dr.')
        ? fullName.trim()
        : 'Dr. ${fullName.trim()}';

    _doctorProfile = _doctorProfile.copyWith(
      userId: _activeUserId != 'default_user'
          ? _activeUserId
          : _doctorProfile.userId,
      fullName: normalizedName,
      bmdcNumber: bmdcNumber.trim(),
      degrees: degrees.trim(),
      medicalInstitution: medicalInstitution.trim(),
      specialty:
          specialty.trim().isNotEmpty ? specialty.trim() : 'General Medicine',
      experienceYears: experienceYears,
      chamberHospital: chamberHospital.trim().isNotEmpty
          ? chamberHospital.trim()
          : 'Online Consultation Chamber',
      consultationMode: consultationMode.trim().isNotEmpty
          ? consultationMode.trim()
          : 'Online Video Consultation',
      verificationDocs: verificationDocs,
      avatarUrl: avatarUrl,
      verificationStatus: 'pending',
      verificationSubmittedAt: DateTime.now(),
      clearRejectionReason: true,
    );
    _hasLoadedDoctorProfile = true;
    notifyListeners();

    final client = _supabaseOrNull;
    if (client == null) return true;
    try {
      await client
          .from('doctor_profiles')
          .upsert(_doctorProfile.toMap(), onConflict: 'user_id');
      return true;
    } catch (e) {
      debugPrint(
        'AppointmentsStateController: failed to submit verification ($e)',
      );
      return false;
    }
  }

  /// Updates the active doctor's practice schedule, chamber location, or fees.
  void updateDoctorPracticeSettings({
    String? fullName,
    String? bmdcNumber,
    String? specialty,
    String? degrees,
    String? designation,
    String? medicalInstitution,
    String? consultationMode,
    int? experienceYears,
    String? chamberHospital,
    String? chamberArea,
    String? chamberRoom,
    String? visitingDays,
    String? visitingStartTime,
    String? visitingEndTime,
    int? newPatientFee,
    int? followUpFee,
    String? verificationStatus,
    List<String>? verificationDocs,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    bool? notifyNewBookings,
    bool? notifySoundVibration,
  }) {
    _doctorProfile = _doctorProfile.copyWith(
      userId: _activeUserId != 'default_user'
          ? _activeUserId
          : _doctorProfile.userId,
      fullName: fullName,
      bmdcNumber: bmdcNumber,
      specialty: specialty,
      degrees: degrees,
      designation: designation,
      medicalInstitution: medicalInstitution,
      consultationMode: consultationMode,
      experienceYears: experienceYears,
      chamberHospital: chamberHospital,
      chamberArea: chamberArea,
      chamberRoom: chamberRoom,
      visitingDays: visitingDays,
      visitingStartTime: visitingStartTime,
      visitingEndTime: visitingEndTime,
      newPatientFee: newPatientFee,
      followUpFee: followUpFee,
      verificationStatus: verificationStatus,
      verificationDocs: verificationDocs,
      avatarUrl: avatarUrl,
      clearAvatarUrl: clearAvatarUrl,
      notifyNewBookings: notifyNewBookings,
      notifySoundVibration: notifySoundVibration,
    );

    if (notifyNewBookings != null || notifySoundVibration != null) {
      unawaited(
        PushNotificationController().updatePreferences(
          newBookingAlertsEnabled: notifyNewBookings,
          soundAndVibrationEnabled: notifySoundVibration,
        ),
      );
    }

    // Keep verified directory list immediately in sync in memory as well
    final verifiedIdx = _verifiedDoctorProfiles.indexWhere(
      (d) => d.userId == _doctorProfile.userId,
    );
    if (_doctorProfile.isVerified) {
      if (verifiedIdx != -1) {
        _verifiedDoctorProfiles[verifiedIdx] = _doctorProfile;
      } else {
        _verifiedDoctorProfiles.insert(0, _doctorProfile);
      }
    } else if (verifiedIdx != -1) {
      _verifiedDoctorProfiles.removeAt(verifiedIdx);
    }

    notifyListeners();
    unawaited(_persistDoctorProfile(_doctorProfile));
  }

  /// Resets sample appointments for testing or state clearing.
  void resetSampleData() {
    _appointments.clear();
    _prescriptions.clear();
    _doctorProfile = const DoctorPracticeProfile(
      userId: 'default_doctor',
      fullName: 'Dr. Priya Dey',
    );
    _initSampleData();
    notifyListeners();
  }

  // =========================================================================
  // SUPABASE PERSISTENCE HELPERS
  // =========================================================================
  Future<void> _triggerAppointmentNotification(
    AppointmentModel appointment,
  ) async {
    if (_isTestEnv) return;
    try {
      final uri = Uri.parse(
        '${SupabaseConfig.url}/functions/v1/appointment-notification',
      );
      await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'apikey': SupabaseConfig.publishableKey,
            },
            body: jsonEncode({
              'appointment_id': appointment.id,
              'doctor_user_id': appointment.doctorUserId,
              'patient_user_id': appointment.patientUserId,
              'patient_name': appointment.patientName,
              'appointment_date': appointment.dateTime.toIso8601String(),
              'time_slot': appointment.timeSlot,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      debugPrint(
        'AppointmentsStateController: appointment notification dispatch error ($e)',
      );
    }
  }

  Future<bool> _persistAppointment(AppointmentModel appointment) async {
    final client = _supabaseOrNull;
    if (client == null) return true;
    try {
      await client.from('appointments').upsert(appointment.toMap());
      return true;
    } catch (e) {
      debugPrint('AppointmentsStateController: failed to persist appointment ($e)');
      return false;
    }
  }

  Future<void> _persistPrescription(PrescriptionModel prescription) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.from('prescriptions').upsert(prescription.toMap());
    } catch (e) {
      debugPrint('AppointmentsStateController: failed to persist prescription ($e)');
    }
  }

  Future<void> _persistDoctorProfile(DoctorPracticeProfile profile) async {
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client
          .from('doctor_profiles')
          .upsert(profile.toMap(), onConflict: 'user_id');
    } catch (e) {
      debugPrint('AppointmentsStateController: failed to persist doctor profile ($e)');
    }
  }
}
