import 'package:flutter/material.dart';

/// Presentation model representing doctor summary and profile information.
class DoctorModel {
  final String id;
  final String name;
  final String bmdcRegNumber;
  final String specialty;
  final String degrees;
  final int experienceYears;
  final String chamberArea;
  final String chamberAddress;
  final int consultationFee;
  final int followUpFee;
  final String nextAvailable;
  final List<String> availableDays;
  final String visitingHours;
  final String? visitingStartTime;
  final String? visitingEndTime;
  final String consultationMode;
  final bool isVerified;
  final String initials;
  final Color avatarBgColor;
  final String aboutBio;
  final String? imageAsset;
  final String? avatarUrl;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.bmdcRegNumber,
    required this.specialty,
    required this.degrees,
    required this.experienceYears,
    required this.chamberArea,
    required this.chamberAddress,
    required this.consultationFee,
    required this.followUpFee,
    required this.nextAvailable,
    required this.availableDays,
    required this.visitingHours,
    this.visitingStartTime,
    this.visitingEndTime,
    this.consultationMode = 'Online Video Consultation',
    required this.isVerified,
    required this.initials,
    required this.avatarBgColor,
    required this.aboutBio,
    this.imageAsset,
    this.avatarUrl,
  });
}
