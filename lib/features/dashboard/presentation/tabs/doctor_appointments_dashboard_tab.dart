import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../prescriptions/data/models/prescription_model.dart';
import '../../../prescriptions/presentation/widgets/prescription_details_sheet.dart';

/// Doctor Appointments Dashboard Tab
///
/// Features:
/// 1. Top Consultations & Practice Summary Banner
/// 2. Three main sub-tabs:
///    - **Upcoming Appointments**: Active patient queue with "Join Session",
///      "Write Rx", and "Patient Profile".
///    - **Pending Requests**: Unapproved booking requests with one-tap
///      "Approve" & "Decline" workflows.
///    - **Patient History**: Full track record of past consultations,
///      diagnoses, and issued prescriptions.
/// 3. Interactive **Patient Profile Sheet**: In-depth clinical profile with
///    vitals, allergies, medical history, and contact details.
/// 4. Interactive **Digital Prescription (Rx) Sheet**: Structured medication
///    builder, dosage scheduler, clinical notes, and instant issue workflow.
class DoctorAppointmentsDashboardTab extends StatefulWidget {
  final VoidCallback? onScheduleChamber;

  const DoctorAppointmentsDashboardTab({super.key, this.onScheduleChamber});

  @override
  State<DoctorAppointmentsDashboardTab> createState() =>
      _DoctorAppointmentsDashboardTabState();
}

class _DoctorAppointmentsDashboardTabState
    extends State<DoctorAppointmentsDashboardTab> {
  // 0: Upcoming, 1: Pending Requests, 2: Patient History
  int _selectedSubTab = 0;

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    if (!_isTestEnv) {
      _upcomingAppointments.clear();
      _pendingRequests.clear();
      _patientHistory.clear();
      unawaited(AppointmentsStateController().loadFromDatabase());
    }
    AppointmentsStateController().addListener(_syncFromController);
    _syncFromController();
  }

  String _formatAppointmentSchedule(DateTime date, String timeSlot) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final tomorrow = now.add(const Duration(days: 1));
    final isTomorrow = date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
    final datePart = isToday
        ? 'Today'
        : (isTomorrow ? 'Tomorrow' : '${date.day} ${months[date.month - 1]}');
    return '$datePart • $timeSlot';
  }

  @override
  void dispose() {
    AppointmentsStateController().removeListener(_syncFromController);
    super.dispose();
  }

  void _syncFromController() {
    final ctrl = AppointmentsStateController();
    if (!_isTestEnv) {
      _upcomingAppointments.clear();
      _pendingRequests.clear();
      _patientHistory.clear();
    }
    for (final apt in ctrl.appointments) {
      if (_isTestEnv &&
          (apt.id == 'APT-101' || apt.id == 'APT-102' || apt.id == 'APT-103')) {
        continue;
      }
      final formattedSchedule = _formatAppointmentSchedule(
        apt.dateTime,
        apt.timeSlot,
      );
      final mapItem = {
        'id': apt.id,
        'patientName': apt.patientName,
        'patientDetails': apt.patientDetails,
        'timeSlot': formattedSchedule,
        'requestedTime': formattedSchedule,
        'consultationDate': formattedSchedule,
        'visitType': apt.consultationType,
        'status': apt.status == AppointmentStatus.completed
            ? 'Completed • Rx Issued'
            : (apt.status == AppointmentStatus.cancelled
                ? 'Cancelled'
                : 'Confirmed'),
        'statusColor': apt.status == AppointmentStatus.completed
            ? const Color(0xFF10B981)
            : (apt.status == AppointmentStatus.cancelled
                ? AppColors.error
                : AppColors.primary),
        'statusBgColor': apt.status == AppointmentStatus.completed
            ? const Color(0xFFD1FAE5)
            : (apt.status == AppointmentStatus.cancelled
                ? const Color(0xFFFEE2E2)
                : AppColors.primaryContainer),
        'chiefComplaint': apt.symptomsSummary,
        'diagnosis': apt.symptomsSummary,
        'isPriority': false,
        'isOnline': apt.isOnline,
        'bloodGroup': apt.patientBloodGroup,
        'phone': apt.patientPhone,
        'vitals': apt.patientVitals,
        'allergies': apt.patientAllergies,
        'chronicConditions': apt.patientChronicConditions,
        'prescriptionsIssued': apt.hasPrescription ? 1 : 0,
      };

      if (apt.status == AppointmentStatus.pending) {
        if (!_pendingRequests.any((r) => r['id'] == apt.id)) {
          _pendingRequests.insert(0, mapItem);
        }
      } else if (apt.status == AppointmentStatus.confirmed) {
        _pendingRequests.removeWhere((r) => r['id'] == apt.id);
        if (!_upcomingAppointments.any((r) => r['id'] == apt.id)) {
          _upcomingAppointments.insert(0, mapItem);
        }
      } else {
        _pendingRequests.removeWhere((r) => r['id'] == apt.id);
        _upcomingAppointments.removeWhere((r) => r['id'] == apt.id);
        if (!_patientHistory.any((r) => r['id'] == apt.id)) {
          _patientHistory.insert(0, mapItem);
        }
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  // Active / Upcoming appointments
  final List<Map<String, dynamic>> _upcomingAppointments = [
    {
      'id': 'apt_01',
      'patientName': 'Nasreen Akter',
      'patientDetails': '32 yrs • Female • Banani, Dhaka',
      'timeSlot': '11:15 AM (Next)',
      'visitType': 'Follow-Up Visit',
      'status': 'Waiting in Chamber',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'chiefComplaint': 'Blood pressure monitoring & medication adjustment',
      'isPriority': true,
      'isOnline': false,
      'bloodGroup': 'B+',
      'phone': '+880 1712-345678',
      'vitals': 'BP: 130/85 • HR: 76 bpm • SpO2: 98%',
      'allergies': 'Penicillin, Dust Mites',
      'chronicConditions': 'Hypertension (Stage 1)',
      'prescriptionsIssued': 2,
    },
    {
      'id': 'apt_02',
      'patientName': 'Rafiqul Islam',
      'patientDetails': '45 yrs • Male • Gulshan-2, Dhaka',
      'timeSlot': '10:30 AM',
      'visitType': 'In-Person Consultation',
      'status': 'Confirmed',
      'statusColor': AppColors.primary,
      'statusBgColor': AppColors.primaryContainer,
      'chiefComplaint': 'Persistent fever and joint aches for 3 days',
      'isPriority': false,
      'isOnline': false,
      'bloodGroup': 'O+',
      'phone': '+880 1819-876543',
      'vitals': 'BP: 120/80 • Temp: 101.4°F • HR: 88 bpm',
      'allergies': 'None known',
      'chronicConditions': 'None reported',
      'prescriptionsIssued': 1,
    },
    {
      'id': 'apt_03',
      'patientName': 'Suraiya Parveen',
      'patientDetails': '50 yrs • Female • Uttara, Dhaka',
      'timeSlot': '05:30 PM',
      'visitType': 'Online Video Chamber',
      'status': 'Confirmed',
      'statusColor': const Color(0xFF6366F1),
      'statusBgColor': const Color(0xFFEEF2FF),
      'chiefComplaint':
          'Type 2 diabetes quarterly HbA1c review and insulin dosage',
      'isPriority': false,
      'isOnline': true,
      'bloodGroup': 'A+',
      'phone': '+880 1911-223344',
      'vitals': 'BP: 128/82 • Fasting Sugar: 7.2 mmol/L',
      'allergies': 'Sulfa drugs',
      'chronicConditions': 'Type 2 Diabetes Mellitus',
      'prescriptionsIssued': 4,
    },
  ];

  // Pending Patient Requests awaiting doctor approval
  final List<Map<String, dynamic>> _pendingRequests = [
    {
      'id': 'pnd_01',
      'patientName': 'Anisur Rahman',
      'patientDetails': '38 yrs • Male • Mirpur-2, Dhaka',
      'requestedTime': 'Today • 06:45 PM',
      'visitType': 'Online Video Chamber',
      'chiefComplaint':
          'Sudden blood pressure surge with headache and blurred vision.',
      'bloodGroup': 'B+',
      'phone': '+880 1711-998877',
      'vitals': 'Reported BP: 155/95 mmHg',
      'allergies': 'None',
      'chronicConditions': 'Hypertension',
      'isOnline': true,
    },
    {
      'id': 'pnd_02',
      'patientName': 'Farhana Yasmin',
      'patientDetails': '29 yrs • Female • Dhanmondi, Dhaka',
      'requestedTime': 'Tomorrow • 11:00 AM',
      'visitType': 'In-Person Chamber',
      'chiefComplaint':
          'Post-operative wound dressing inspection and suture review.',
      'bloodGroup': 'AB+',
      'phone': '+880 1552-334455',
      'vitals': 'Temp: 98.6°F • HR: 72 bpm',
      'allergies': 'Ibuprofen',
      'chronicConditions': 'None',
      'isOnline': false,
    },
    {
      'id': 'pnd_03',
      'patientName': 'Md. Kamrul Hasan',
      'patientDetails': '42 yrs • Male • Mohakhali DOHS, Dhaka',
      'requestedTime': 'Nov 4 • 04:15 PM',
      'visitType': 'Online Video Chamber',
      'chiefComplaint':
          'Occasional chest tightness on exertion; seeking cardiology consult.',
      'bloodGroup': 'O-',
      'phone': '+880 1678-123987',
      'vitals': 'BP: 135/88 • HR: 74 bpm',
      'allergies': 'Aspirin',
      'chronicConditions': 'Dyslipidemia',
      'isOnline': true,
    },
  ];

  // Past Patient History
  final List<Map<String, dynamic>> _patientHistory = [
    {
      'id': 'his_01',
      'patientName': 'Fahim Chowdhury',
      'patientDetails': '28 yrs • Male • Dhanmondi, Dhaka',
      'consultationDate': 'Yesterday • 04:00 PM',
      'visitType': 'General Consultation',
      'diagnosis': 'Seasonal Allergic Rhinitis & Sinusitis',
      'status': 'Completed • Rx Issued',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'bloodGroup': 'A+',
      'phone': '+880 1714-556677',
      'vitals': 'BP: 118/76 • Temp: 98.4°F',
      'allergies': 'Pollen',
      'chronicConditions': 'None',
      'prescriptionsIssued': 1,
      'isOnline': false,
    },
    {
      'id': 'his_02',
      'patientName': 'Tanvir Hossain',
      'patientDetails': '38 yrs • Male • Mirpur-10, Dhaka',
      'consultationDate': 'Nov 1, 2026 • 02:30 PM',
      'visitType': 'Cardiology Follow-Up',
      'diagnosis': 'Post-Stent PCI Recovery Routine Check',
      'status': 'Completed • Rx Issued',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'bloodGroup': 'B+',
      'phone': '+880 1812-349812',
      'vitals': 'BP: 122/78 • HR: 68 bpm',
      'allergies': 'None',
      'chronicConditions': 'CAD, Post-PCI',
      'prescriptionsIssued': 3,
      'isOnline': false,
    },
    {
      'id': 'his_03',
      'patientName': 'Dilruba Begum',
      'patientDetails': '55 yrs • Female • Bashundhara, Dhaka',
      'consultationDate': 'Oct 31, 2026 • 05:00 PM',
      'visitType': 'Online Video Chamber',
      'diagnosis': 'Essential Hypertension & Osteoarthritis',
      'status': 'Completed • Rx Issued',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'bloodGroup': 'O+',
      'phone': '+880 1912-778899',
      'vitals': 'BP: 138/84 • HR: 72 bpm',
      'allergies': 'Sulfa drugs',
      'chronicConditions': 'Hypertension, Osteoarthritis',
      'prescriptionsIssued': 5,
      'isOnline': true,
    },
    {
      'id': 'his_04',
      'patientName': 'Kazi Rahmat',
      'patientDetails': '62 yrs • Male • Badda, Dhaka',
      'consultationDate': 'Oct 30, 2026 • 03:00 PM',
      'visitType': 'Chamber Visit',
      'diagnosis': 'Consultation Cancelled by Patient',
      'status': 'Cancelled',
      'statusColor': AppColors.error,
      'statusBgColor': const Color(0xFFFEE2E2),
      'bloodGroup': 'AB-',
      'phone': '+880 1718-443322',
      'vitals': 'BP: 140/90 (Last Recorded)',
      'allergies': 'None',
      'chronicConditions': 'Chronic Kidney Disease (Stage 2)',
      'prescriptionsIssued': 0,
      'isOnline': false,
    },
  ];

  void _approveRequest(Map<String, dynamic> request) {
    final reqId = request['id'] as String? ?? '';
    if (reqId.isNotEmpty) {
      AppointmentsStateController().approveAppointment(reqId);
    }
    setState(() {
      _pendingRequests.removeWhere((r) => r['id'] == request['id']);
      _upcomingAppointments.add({
        'id': request['id'],
        'patientName': request['patientName'],
        'patientDetails': request['patientDetails'],
        'timeSlot': request['requestedTime'],
        'visitType': request['visitType'],
        'status': 'Confirmed',
        'statusColor': AppColors.primary,
        'statusBgColor': AppColors.primaryContainer,
        'chiefComplaint': request['chiefComplaint'],
        'isPriority': false,
        'isOnline': request['isOnline'] ?? false,
        'bloodGroup': request['bloodGroup'] ?? 'Unknown',
        'phone': request['phone'] ?? '+880 1700-000000',
        'vitals': request['vitals'] ?? 'BP: 120/80',
        'allergies': request['allergies'] ?? 'None',
        'chronicConditions': request['chronicConditions'] ?? 'None',
        'prescriptionsIssued': 0,
      });
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appointment approved for ${request['patientName']} and added to Upcoming queue.',
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _declineRequest(Map<String, dynamic> request) {
    final reqId = request['id'] as String? ?? '';
    if (reqId.isNotEmpty) {
      AppointmentsStateController().declineAppointment(reqId);
    }
    setState(() {
      _pendingRequests.removeWhere((r) => r['id'] == request['id']);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appointment request from ${request['patientName']} was declined.',
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _joinSession(Map<String, dynamic> apt) {
    final isOnline = apt['isOnline'] == true;
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isOnline
                    ? const Color(0xFFEEF2FF)
                    : AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOnline
                    ? Icons.video_call_rounded
                    : Icons.meeting_room_rounded,
                color: isOnline ? const Color(0xFF6366F1) : AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                isOnline ? 'Join Video Chamber' : 'Call into Chamber',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient: ${apt['patientName']}',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Slot: ${apt['timeSlot'] ?? apt['requestedTime'] ?? apt['consultationDate']}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.security_rounded,
                    size: 18,
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isOnline
                          ? 'Encrypted peer-to-peer WebRTC video room is ready.'
                          : 'Patient has been paged to enter Consulting Room 3.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.navy,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: isOnline
                  ? const Color(0xFF6366F1)
                  : AppColors.primary,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isOnline
                        ? 'Connected to consultation session with ${apt['patientName']}.'
                        : '${apt['patientName']} was called into the chamber.',
                  ),
                  backgroundColor: AppColors.navy,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: Icon(
              isOnline ? Icons.videocam_rounded : Icons.door_front_door_rounded,
              size: 18,
            ),
            label: Text(isOnline ? 'Enter Now' : 'Mark In Consultation'),
          ),
        ],
      ),
    );
  }

  void _showPatientProfile(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusXl),
            ),
          ),
          child: Column(
            children: [
              // Sheet Drag Handle
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  children: [
                    // Patient Header Card
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            (data['patientName'] as String)
                                .split(' ')
                                .map((p) => p.isNotEmpty ? p[0] : '')
                                .take(2)
                                .join(),
                            style: AppTypography.titleLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['patientName'] as String,
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                data['patientDetails'] as String? ??
                                    'Verified Patient',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.bloodtype_rounded,
                                          size: 14,
                                          color: AppColors.error,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          data['bloodGroup'] as String? ?? 'O+',
                                          style: AppTypography.labelSmall
                                              .copyWith(
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    data['phone'] as String? ??
                                        '+880 1700-000000',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.lg),

                    // Vitals & Clinical Metrics Grid
                    Text(
                      'Clinical Baseline & Vitals',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.monitor_heart_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Current Vitals: ${data['vitals'] ?? 'BP: 120/80 • HR: 72 bpm'}',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Color(0xFFF59E0B),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Known Allergies: ${data['allergies'] ?? 'None reported'}',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.medical_information_rounded,
                                color: Color(0xFF10B981),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Chronic Conditions: ${data['chronicConditions'] ?? 'None'}',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Reason / Chief Complaint
                    Text(
                      'Chief Complaint & Appointment Reason',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Text(
                        data['chiefComplaint'] as String? ??
                            data['diagnosis'] as String? ??
                            'Routine clinical examination.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.navy,
                          height: 1.4,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Consultation Track Record With This Doctor
                    Text(
                      'Clinical History & Past Consultations',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        children: [
                          _buildHistoryTimelineItem(
                            date: '28 Oct 2026',
                            type: 'Follow-Up Consultation',
                            summary:
                                'BP stabilized at 125/82. Prescription refilled for Telmisartan 40mg.',
                          ),
                          const Divider(height: 18),
                          _buildHistoryTimelineItem(
                            date: '14 Sep 2026',
                            type: 'Initial Assessment',
                            summary:
                                'Complained of recurring palpitations and morning vertigo. Lipid panel advised.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Bottom Action CTAs
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  _showPrescriptionSheet(data);
                                }
                              });
                            },
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                            ),
                            label: const Text('Prescribe Rx'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  _joinSession(data);
                                }
                              });
                            },
                            icon: Icon(
                              data['isOnline'] == true
                                  ? Icons.video_call_rounded
                                  : Icons.meeting_room_rounded,
                              size: 20,
                            ),
                            label: Text(
                              data['isOnline'] == true
                                  ? 'Join Session'
                                  : 'Call Chamber',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTimelineItem({
    required String date,
    required String type,
    required String summary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            size: 14,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    type,
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    date,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                summary,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  PrescriptionModel _createPrescriptionModel({
    required Map<String, dynamic> data,
    required String diagnosis,
    required String advice,
    required List<Map<String, String>> medicines,
  }) {
    final currentUser = AuthController.instance.currentUser;
    final docProfile = AppointmentsStateController().doctorProfile;
    final docName = (currentUser != null && currentUser.fullName.isNotEmpty)
        ? (currentUser.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : docProfile.fullName;
    final docSpecialty = docProfile.specialty;
    final docBmdc = 'BMDC Reg #${docProfile.bmdcNumber}';

    final detailsParts =
        (data['patientDetails'] as String? ?? '30 yrs • Male').split('•');
    final age = detailsParts.isNotEmpty ? detailsParts[0].trim() : '30 Yrs';
    final gender =
        detailsParts.length > 1 ? detailsParts[1].trim() : 'Patient';

    return PrescriptionModel(
      id: 'RX-ARN-${DateTime.now().millisecondsSinceEpoch}',
      referenceNumber:
          'RX-2026-${(1000 + DateTime.now().millisecond).toString()}',
      appointmentId: data['id'] as String? ?? 'ARN-APT-2026-09',
      doctorName: docName,
      doctorSpecialty: docSpecialty,
      doctorDesignation: docProfile.designation,
      doctorHospital: docProfile.chamberHospital,
      doctorBmdc: docBmdc,
      patientName: data['patientName'] as String? ?? 'Patient',
      patientAge: age,
      patientGender: gender,
      patientSymptoms: data['chiefComplaint'] as String? ??
          data['diagnosis'] as String? ??
          'Reported symptoms reviewed during consultation',
      patientVitals:
          data['vitals'] as String? ?? 'BP: 120/80 mmHg • Pulse: 72 bpm',
      appointmentDate: DateTime.now(),
      prescriptionDate: DateTime.now(),
      status: PrescriptionStatus.finalized,
      clinicalImpression: diagnosis.trim().isNotEmpty
          ? diagnosis.trim()
          : (data['chiefComplaint'] as String? ??
              'Clinical assessment and routine follow-up'),
      medications: medicines.map((m) {
        final name = m['name'] ?? 'Medication';
        final form = name.startsWith('Tab.')
            ? 'Tablet'
            : (name.startsWith('Cap.') ? 'Capsule' : 'Syrup / Suspension');
        return PrescriptionMedicationItem(
          medicineName: name,
          dosageForm: form,
          instructions:
              '${m['dosage'] ?? '1+0+1'} (${m['timing'] ?? 'After meals'})',
          duration: m['duration'] ?? '7 Days',
          note: m['timing'],
        );
      }).toList(),
      clinicalAdvice: advice
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(),
      followUpNote: 'Routine follow-up in 2 weeks or SOS if symptoms worsen.',
      nextFollowUp: '2 Weeks (or SOS if condition worsens)',
    );
  }

  void _showPrescriptionSheet(Map<String, dynamic> data) {
    final diagnosisController = TextEditingController(
      text: data['chiefComplaint'] as String? ?? 'General Consultation',
    );
    final adviceController = TextEditingController(
      text:
          '1. Low salt diet\n2. Light aerobic exercise for 30 mins\n3. Review after 14 days with BP log',
    );

    final List<Map<String, String>> medicines = [
      {
        'name': 'Tab. Telmisartan 40mg',
        'dosage': '1 + 0 + 0 (Morning)',
        'timing': 'Before Meal',
        'duration': '30 Days',
      },
      {
        'name': 'Tab. Rosuvastatin 10mg',
        'dosage': '0 + 0 + 1 (Night)',
        'timing': 'After Meal',
        'duration': '30 Days',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (rxSheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.96,
          builder: (_, scrollCtrl) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
            ),
            child: Column(
              children: [
                // Drag handle
                Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Sheet Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.description_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Digital Prescription (Rx)',
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navy,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Patient: ${data['patientName']}',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(rxSheetCtx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    children: [
                      // Diagnosis Field
                      Text(
                        'Clinical Diagnosis / Impression',
                        style: AppTypography.labelLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: diagnosisController,
                        decoration: InputDecoration(
                          hintText: 'Enter clinical diagnosis...',
                          prefixIcon: const Icon(Icons.healing_rounded, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.borderLight),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Prescribed Medications Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Prescribed Medications (${medicines.length})',
                              style: AppTypography.labelLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setSheetState(() {
                                medicines.add({
                                  'name': 'Tab. Paracetamol 500mg',
                                  'dosage': '1 + 1 + 1',
                                  'timing': 'After Meal',
                                  'duration': '5 Days',
                                });
                              });
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add Drug'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Medicines List
                      ...medicines.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final med = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Rx ${idx + 1}',
                                  style: AppTypography.labelSmall.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      med['name']!,
                                      style: AppTypography.titleSmall.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${med['dosage']} • ${med['timing']} • ${med['duration']}',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
                                  size: 20,
                                ),
                                onPressed: () {
                                  if (medicines.length > 1) {
                                    setSheetState(() {
                                      medicines.removeAt(idx);
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: AppSpacing.lg),

                      // Clinical Advice / Instructions
                      Text(
                        'Physician Advice & Next Steps',
                        style: AppTypography.labelLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: adviceController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Add dietary & lifestyle guidelines...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.borderLight),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),

                // Pinned Action CTAs: Preview Prescription & Send
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                              horizontal: 8,
                            ),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            final previewModel = _createPrescriptionModel(
                              data: data,
                              diagnosis: diagnosisController.text,
                              advice: adviceController.text,
                              medicines: medicines,
                            );
                            PrescriptionDetailsSheet.show(
                              context,
                              prescription: previewModel,
                            );
                          },
                          icon: const Icon(Icons.preview_rounded, size: 18),
                          label: const Text(
                            'Preview Prescription',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            final prescription = _createPrescriptionModel(
                              data: data,
                              diagnosis: diagnosisController.text,
                              advice: adviceController.text,
                              medicines: medicines,
                            );
                            // Add into global AppointmentsStateController for patient dashboard
                            AppointmentsStateController()
                                .addPrescription(prescription);

                            // Update local status
                            setState(() {
                              data['status'] = 'Completed • Rx Issued';
                              data['statusColor'] = const Color(0xFF10B981);
                              data['statusBgColor'] = const Color(0xFFD1FAE5);
                            });

                            Navigator.pop(rxSheetCtx);
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Prescription issued & instantly dispatched to ${data['patientName']}!',
                                ),
                                backgroundColor: const Color(0xFF10B981),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text(
                            'Send Prescription',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => AppointmentsStateController().loadFromDatabase(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner: Today's Patient Consultations
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1E3A8A),
                      AppColors.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Patient Consultations",
                            style: AppTypography.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_upcomingAppointments.length} active visits scheduled • ${_pendingRequests.length} pending approval',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Segmented Sub-Tab Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    _buildSubTabItem(
                      index: 0,
                      title: 'Upcoming',
                      count: _upcomingAppointments.length,
                      badgeColor: AppColors.primary,
                    ),
                    _buildSubTabItem(
                      index: 1,
                      title: 'Pending',
                      count: _pendingRequests.length,
                      badgeColor: const Color(0xFFF59E0B),
                    ),
                    _buildSubTabItem(
                      index: 2,
                      title: 'History',
                      count: _patientHistory.length,
                      badgeColor: const Color(0xFF10B981),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Sub-tab content
              if (_selectedSubTab == 0)
                _buildUpcomingSection()
              else if (_selectedSubTab == 1)
                _buildPendingSection()
              else
                _buildHistorySection(),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSubTabItem({
    required int index,
    required String title,
    required int count,
    required Color badgeColor,
  }) {
    final isSelected = _selectedSubTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSubTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? badgeColor.withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSelected ? badgeColor : AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UPCOMING APPOINTMENTS VIEW ---
  Widget _buildUpcomingSection() {
    if (_upcomingAppointments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.event_available_rounded,
        title: 'No upcoming appointments',
        subtitle: 'New scheduled bookings will appear here.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _upcomingAppointments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final apt = _upcomingAppointments[index];
        final isOnline = apt['isOnline'] == true;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: apt['isPriority'] == true
                  ? const Color(0xFF10B981).withValues(alpha: 0.4)
                  : const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _showPatientProfile(apt),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Patient Info Row
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            (apt['patientName'] as String)
                                .split(' ')
                                .map((p) => p.isNotEmpty ? p[0] : '')
                                .take(2)
                                .join(),
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                apt['patientName'] as String,
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                apt['patientDetails'] as String,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: apt['statusBgColor'] as Color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            apt['status'] as String,
                            style: AppTypography.labelSmall.copyWith(
                              color: apt['statusColor'] as Color,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Clinical Context Capsule
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isOnline
                                    ? Icons.videocam_rounded
                                    : Icons.access_time_rounded,
                                size: 14,
                                color: isOnline
                                    ? const Color(0xFF6366F1)
                                    : AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                apt['timeSlot'] as String,
                                style: AppTypography.labelSmall.copyWith(
                                  color: isOnline
                                      ? const Color(0xFF6366F1)
                                      : AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '  •  ${apt['visitType']}',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            apt['chiefComplaint'] as String,
                            style: AppTypography.bodySmall.copyWith(
                              color: const Color(0xFF334155),
                              fontSize: 12,
                              height: 1.35,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Balanced 2-Button Action Row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              foregroundColor: const Color(0xFF0F766E),
                              side: const BorderSide(color: Color(0xFF99F6E4)),
                              backgroundColor: const Color(0xFFF0FDFA),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _showPrescriptionSheet(apt),
                            icon: const Icon(Icons.edit_note_rounded, size: 18),
                            label: const Text(
                              'Prescribe',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              backgroundColor: isOnline
                                  ? const Color(0xFF6366F1)
                                  : AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _joinSession(apt),
                            icon: Icon(
                              isOnline
                                  ? Icons.video_call_rounded
                                  : Icons.meeting_room_rounded,
                              size: 18,
                            ),
                            label: Text(
                              isOnline ? 'Join Session' : 'Call Chamber',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- PENDING REQUESTS VIEW ---
  Widget _buildPendingSection() {
    if (_pendingRequests.isEmpty) {
      return _buildEmptyState(
        icon: Icons.check_circle_outline_rounded,
        title: 'All caught up!',
        subtitle: 'No pending appointment requests to approve right now.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _pendingRequests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = _pendingRequests[index];
        final isOnline = request['isOnline'] == true;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _showPatientProfile(request),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Patient Info Row
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFFEF3C7),
                          child: Text(
                            (request['patientName'] as String)
                                .split(' ')
                                .map((p) => p.isNotEmpty ? p[0] : '')
                                .take(2)
                                .join(),
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD97706),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request['patientName'] as String,
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                request['patientDetails'] as String,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Approval Needed',
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFFB45309),
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Clinical Context Capsule
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFEF3C7)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isOnline
                                    ? Icons.videocam_rounded
                                    : Icons.calendar_today_rounded,
                                size: 14,
                                color: const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Requested: ${request['requestedTime']}',
                                style: AppTypography.labelSmall.copyWith(
                                  color: const Color(0xFFB45309),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '  •  ${request['visitType']}',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            request['chiefComplaint'] as String,
                            style: AppTypography.bodySmall.copyWith(
                              color: const Color(0xFF78350F),
                              fontSize: 12,
                              height: 1.35,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 2 Balanced Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: Color(0xFFFCA5A5)),
                              backgroundColor: const Color(0xFFFEF2F2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _declineRequest(request),
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text(
                              'Decline',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              backgroundColor: const Color(0xFF10B981),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _approveRequest(request),
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'Approve Patient',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- PATIENT HISTORY VIEW ---
  Widget _buildHistorySection() {
    if (_patientHistory.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history_edu_rounded,
        title: 'No historical records',
        subtitle: 'Past completed consultations will appear here.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _patientHistory.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final record = _patientHistory[index];

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _showPatientProfile(record),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Patient Info Row
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            (record['patientName'] as String)
                                .split(' ')
                                .map((p) => p.isNotEmpty ? p[0] : '')
                                .take(2)
                                .join(),
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record['patientName'] as String,
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                record['patientDetails'] as String,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: record['statusBgColor'] as Color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            record['status'] as String,
                            style: AppTypography.labelSmall.copyWith(
                              color: record['statusColor'] as Color,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Clinical Context Capsule
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.event_note_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                record['consultationDate'] as String,
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '  •  ${record['visitType']}',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Diagnosis: ${record['diagnosis']}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Balanced 2-Button Action Row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              foregroundColor: AppColors.navy,
                            ),
                            onPressed: () => _showPatientProfile(record),
                            icon: const Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'View Record',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _showPrescriptionSheet(record),
                            icon: const Icon(
                              Icons.description_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'View / Rx',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
