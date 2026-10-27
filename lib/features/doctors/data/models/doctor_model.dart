import 'package:flutter/material.dart';

/// Presentation model representing doctor summary and profile information.
///
/// NOTE: This model is used strictly for local UI prototyping and demonstration.
/// It contains synthetic demo profiles and does NOT represent real patients or doctors.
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
  final bool isVerified;
  final String initials;
  final Color avatarBgColor;
  final String aboutBio;
  final String? imageAsset;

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
    required this.isVerified,
    required this.initials,
    required this.avatarBgColor,
    required this.aboutBio,
    this.imageAsset,
  });
}
