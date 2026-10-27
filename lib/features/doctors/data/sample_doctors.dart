import 'package:flutter/material.dart';

import 'models/doctor_model.dart';

/// Sample doctor profiles strictly curated for prototype UI/UX demonstration.
///
/// DISCLAIMER: All doctor names, credentials, and contact details below are
/// simulated placeholders for UI review across Bangladesh.
final List<DoctorModel> kSampleDoctors = [
  const DoctorModel(
    id: 'doc-001',
    name: 'Dr. Tanvir Hasan',
    bmdcRegNumber: 'BMDC #A-42190 (Demo)',
    specialty: 'Cardiology',
    degrees: 'MBBS, FCPS (Medicine), MD (Cardiology)',
    experienceYears: 14,
    chamberArea: 'Panchlaish',
    chamberAddress: 'Epic Health Centre, Road 2, Panchlaish, Bangladesh',
    consultationFee: 1000,
    followUpFee: 600,
    nextAvailable: 'Today, 6:30 PM',
    availableDays: ['Sat', 'Mon', 'Wed', 'Thu'],
    visitingHours: '5:00 PM – 9:00 PM',
    isVerified: true,
    initials: 'TH',
    avatarBgColor: Color(0xFF2668E0),
    aboutBio: 'Consultant Cardiologist with over 14 years of clinical experience in adult cardiac care, hypertension management, and non-invasive diagnostic evaluations.',
    imageAsset: 'assets/images/doctor_tanvir.jpg',
  ),
  const DoctorModel(
    id: 'doc-002',
    name: 'Dr. Nusrat Jahan',
    bmdcRegNumber: 'BMDC #A-58210 (Demo)',
    specialty: 'Pediatrics',
    degrees: 'MBBS, DCH, FCPS (Pediatrics)',
    experienceYears: 10,
    chamberArea: 'GEC Circle',
    chamberAddress: 'Chevron Clinical Lab & Diagnostic, GEC Circle, Bangladesh',
    consultationFee: 800,
    followUpFee: 500,
    nextAvailable: 'Tomorrow, 5:00 PM',
    availableDays: ['Sat', 'Sun', 'Tue', 'Wed', 'Thu'],
    visitingHours: '4:30 PM – 8:30 PM',
    isVerified: true,
    initials: 'NJ',
    avatarBgColor: Color(0xFF1AAB9C),
    aboutBio: 'Specialist Pediatrician focusing on neonatology, childhood vaccination schedules, and common pediatric acute illnesses in outpatient clinical care.',
    imageAsset: 'assets/images/doctor_nusrat.jpg',
  ),
  const DoctorModel(
    id: 'doc-003',
    name: 'Dr. Rafiqul Islam',
    bmdcRegNumber: 'BMDC #A-31940 (Demo)',
    specialty: 'General Medicine',
    degrees: 'MBBS, BCS (Health), FCPS (Medicine)',
    experienceYears: 16,
    chamberArea: 'Agrabad',
    chamberAddress: 'CSCR Hospital & Diagnostic Complex, O.R. Nizam Rd / Agrabad, Bangladesh',
    consultationFee: 900,
    followUpFee: 500,
    nextAvailable: 'Today, 7:00 PM',
    availableDays: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed'],
    visitingHours: '6:00 PM – 10:00 PM',
    isVerified: true,
    initials: 'RI',
    avatarBgColor: Color(0xFF111E2F),
    aboutBio: 'Senior Medicine Consultant experienced in infectious diseases, metabolic disorders, diabetes management, and chronic outpatient care.',
    imageAsset: 'assets/images/doctor_rafiqul.jpg',
  ),
  const DoctorModel(
    id: 'doc-004',
    name: 'Dr. Meherun Nisa',
    bmdcRegNumber: 'BMDC #A-64300 (Demo)',
    specialty: 'Gynecology & Obstetrics',
    degrees: 'MBBS, MS (Gynecology & Obstetrics)',
    experienceYears: 11,
    chamberArea: 'Panchlaish',
    chamberAddress:
        'Parkview Hospital, 94/103 Katalgonj Rd, Panchlaish, Bangladesh',
    consultationFee: 1000,
    followUpFee: 600,
    nextAvailable: 'Tomorrow, 6:00 PM',
    availableDays: ['Sat', 'Mon', 'Wed', 'Thu'],
    visitingHours: '5:30 PM – 9:00 PM',
    isVerified: true,
    initials: 'MN',
    avatarBgColor: Color(0xFF0F3277),
    aboutBio: 'Associate Consultant in Obstetrics & Gynecology with expertise in maternal healthcare, prenatal counseling, and high-risk pregnancy evaluations.',
    imageAsset: 'assets/images/doctor_meherun.jpg',
  ),
  const DoctorModel(
    id: 'doc-005',
    name: 'Dr. Kamrul Ahsan',
    bmdcRegNumber: 'BMDC #A-48712 (Demo)',
    specialty: 'Dermatology',
    degrees: 'MBBS, DDV, FCPS (Dermatology & Venereology)',
    experienceYears: 9,
    chamberArea: 'Nasirabad',
    chamberAddress:
        'National Hospital, 14/15 Mehedibag Rd, Nasirabad, Bangladesh',
    consultationFee: 700,
    followUpFee: 400,
    nextAvailable: 'Wednesday, 5:30 PM',
    availableDays: ['Sun', 'Tue', 'Wed'],
    visitingHours: '5:00 PM – 8:30 PM',
    isVerified: true,
    initials: 'KA',
    avatarBgColor: Color(0xFF138579),
    aboutBio: 'Consultant Dermatologist specializing in clinical dermatology, skin allergy evaluations, acne therapies, and general laser skincare management.',
    imageAsset: 'assets/images/doctor_kamrul.jpg',
  ),
  const DoctorModel(
    id: 'doc-006',
    name: 'Dr. Ziaul Haque',
    bmdcRegNumber: 'BMDC #A-39820 (Demo)',
    specialty: 'Orthopedics',
    degrees: 'MBBS, MS (Orthopedic Surgery)',
    experienceYears: 15,
    chamberArea: 'Halishahar',
    chamberAddress:
        'Imperial Hospital Consultation Centre, Zakir Hossain Rd / Halishahar',
    consultationFee: 1200,
    followUpFee: 700,
    nextAvailable: 'Tomorrow, 7:00 PM',
    availableDays: ['Sat', 'Sun', 'Tue', 'Thu'],
    visitingHours: '6:30 PM – 9:30 PM',
    isVerified: true,
    initials: 'ZH',
    avatarBgColor: Color(0xFF1B4FB3),
    aboutBio: 'Senior Orthopedic Specialist experienced in joint pain management, sports injuries, trauma recovery, and non-surgical orthopedic care.',
    imageAsset: 'assets/images/doctor_ziaul.jpg',
  ),
];

/// Curated specialty shortcuts for the home screen.
class SpecialtyItem {
  final String name;
  final IconData icon;
  final Color tintColor;
  final Color iconColor;

  const SpecialtyItem({
    required this.name,
    required this.icon,
    required this.tintColor,
    required this.iconColor,
  });
}

final List<SpecialtyItem> kSpecialtyShortcuts = [
  const SpecialtyItem(
    name: 'General Medicine',
    icon: Icons.medical_services_outlined,
    tintColor: Color(0xFFEEF4FF),
    iconColor: Color(0xFF2668E0),
  ),
  const SpecialtyItem(
    name: 'Cardiology',
    icon: Icons.favorite_outline_rounded,
    tintColor: Color(0xFFFEF2F2),
    iconColor: Color(0xFFDC2626),
  ),
  const SpecialtyItem(
    name: 'Pediatrics',
    icon: Icons.child_care_rounded,
    tintColor: Color(0xFFE6F7F5),
    iconColor: Color(0xFF1AAB9C),
  ),
  const SpecialtyItem(
    name: 'Gynecology',
    icon: Icons.pregnant_woman_rounded,
    tintColor: Color(0xFFFDF2F8),
    iconColor: Color(0xFFDB2777),
  ),
  const SpecialtyItem(
    name: 'Dermatology',
    icon: Icons.healing_outlined,
    tintColor: Color(0xFFFFFBEB),
    iconColor: Color(0xFFD97706),
  ),
  const SpecialtyItem(
    name: 'Orthopedics',
    icon: Icons.accessibility_new_rounded,
    tintColor: Color(0xFFF1F5F9),
    iconColor: Color(0xFF111E2F),
  ),
];
