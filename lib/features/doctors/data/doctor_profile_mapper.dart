import 'package:flutter/material.dart';

import '../../appointments/data/appointments_state_controller.dart';
import 'models/doctor_model.dart';

/// Summary of how a doctor's visiting start/end window maps into fixed-length
/// consultation slots (e.g., 30-minute intervals).
class VisitingWindowSummary {
  final bool isValid;
  final int slotCount;
  final int leftoverMinutes;
  final String? lastSlotEndTime;
  final String? nextAlignedEndTime;
  final String? errorMessage;

  const VisitingWindowSummary({
    required this.isValid,
    required this.slotCount,
    required this.leftoverMinutes,
    this.lastSlotEndTime,
    this.nextAlignedEndTime,
    this.errorMessage,
  });
}

/// Maps persisted Supabase [DoctorPracticeProfile] records into patient-facing
/// [DoctorModel]s and derives real visiting days and bookable time slots from
/// the doctor's configured practice schedule.
class DoctorProfileMapper {
  DoctorProfileMapper._();

  static const List<String> _orderedWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const Map<String, int> _dayToWeekday = {
    'mon': DateTime.monday,
    'monday': DateTime.monday,
    'tue': DateTime.tuesday,
    'tues': DateTime.tuesday,
    'tuesday': DateTime.tuesday,
    'wed': DateTime.wednesday,
    'wednesday': DateTime.wednesday,
    'thu': DateTime.thursday,
    'thur': DateTime.thursday,
    'thurs': DateTime.thursday,
    'thursday': DateTime.thursday,
    'fri': DateTime.friday,
    'friday': DateTime.friday,
    'sat': DateTime.saturday,
    'saturday': DateTime.saturday,
    'sun': DateTime.sunday,
    'sunday': DateTime.sunday,
  };

  /// Converts a verified [DoctorPracticeProfile] into a patient-facing [DoctorModel].
  static DoctorModel fromPracticeProfile(DoctorPracticeProfile p) {
    final cleanedName =
        p.fullName.replaceAll(RegExp(r'^Dr\.\s*', caseSensitive: false), '').trim();
    final parts = cleanedName.split(RegExp(r'\s+'));
    final initials = parts.length >= 2 &&
            parts.first.isNotEmpty &&
            parts.last.isNotEmpty
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (cleanedName.isNotEmpty ? cleanedName[0].toUpperCase() : 'DR');

    final days = parseAvailableDays(p.visitingDays);
    final nextAvailable = computeNextAvailable(
      availableDays: days,
      startTime: p.visitingStartTime,
    );

    final hospital = p.chamberHospital.trim();
    final room = p.chamberRoom.trim();
    final hasRealHospital = hospital.isNotEmpty &&
        hospital.toLowerCase() != 'not configured yet';
    final hasRealRoom = room.isNotEmpty && room.toLowerCase() != 'not set';

    final chamberAddress = hasRealHospital
        ? (hasRealRoom ? '$hospital ($room)' : hospital)
        : p.consultationMode;

    final bioParts = <String>[];
    if (p.designation.trim().isNotEmpty) {
      bioParts.add(p.designation.trim());
    }
    if (p.medicalInstitution.trim().isNotEmpty) {
      bioParts.add('graduated from ${p.medicalInstitution.trim()}');
    }
    if (hasRealHospital) {
      bioParts.add('practicing at $hospital');
    }
    final aboutBio = bioParts.isNotEmpty
        ? '${bioParts.join(', ')}. BMDC-verified ${p.specialty} practitioner on Arunivo.'
        : 'BMDC-verified ${p.specialty} practitioner on Arunivo.';

    final avatarUrl =
        (p.avatarUrl != null && p.avatarUrl!.trim().isNotEmpty)
            ? p.avatarUrl!.trim()
            : null;

    return DoctorModel(
      id: p.userId,
      name: p.fullName.startsWith('Dr.') ? p.fullName : 'Dr. ${p.fullName}',
      bmdcRegNumber: p.bmdcNumber.isNotEmpty
          ? 'BMDC Reg #${p.bmdcNumber}'
          : 'BMDC Verified',
      specialty: p.specialty,
      degrees: p.degrees,
      experienceYears: p.experienceYears,
      chamberArea: p.chamberArea,
      chamberAddress: chamberAddress,
      consultationFee: p.newPatientFee,
      followUpFee: p.followUpFee,
      nextAvailable: nextAvailable,
      availableDays: days,
      visitingHours: '${p.visitingStartTime} – ${p.visitingEndTime}',
      visitingStartTime: p.visitingStartTime,
      visitingEndTime: p.visitingEndTime,
      consultationMode: p.consultationMode,
      isVerified: p.isVerified,
      initials: initials,
      avatarBgColor: const Color(0xFF2563EB),
      aboutBio: aboutBio,
      imageAsset: null,
      avatarUrl: avatarUrl,
    );
  }

  /// Expands strings like `"Mon - Fri"`, `"Sun - Thu"`, `"Everyday"`, or
  /// `"Sat, Mon, Wed"` into normalized weekday labels (`['Mon', 'Tue', ...]`).
  static List<String> parseAvailableDays(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu'];

    final lower = trimmed.toLowerCase();
    if (lower.contains('everyday') ||
        lower.contains('every day') ||
        lower.contains('daily') ||
        lower == 'all days') {
      return List<String>.from(_orderedWeekdays);
    }

    final result = <String>[];
    final segments = trimmed.split(RegExp(r'[,&]+'));

    for (final seg in segments) {
      final cleaned = seg.trim();
      if (cleaned.isEmpty) continue;

      final rangeParts = cleaned.split(RegExp(r'\s*(?:-|–|—|\bto\b)\s*', caseSensitive: false));
      if (rangeParts.length == 2) {
        final startDay = _dayToWeekday[rangeParts[0].trim().toLowerCase()];
        final endDay = _dayToWeekday[rangeParts[1].trim().toLowerCase()];
        if (startDay != null && endDay != null) {
          var current = startDay;
          for (var guard = 0; guard < 7; guard++) {
            final label = _orderedWeekdays[current - 1];
            if (!result.contains(label)) result.add(label);
            if (current == endDay) break;
            current = current == 7 ? 1 : current + 1;
          }
          continue;
        }
      }

      final single = _dayToWeekday[cleaned.toLowerCase()];
      if (single != null) {
        final label = _orderedWeekdays[single - 1];
        if (!result.contains(label)) result.add(label);
      } else {
        if (!result.contains(cleaned)) result.add(cleaned);
      }
    }

    return result.isNotEmpty ? result : [trimmed];
  }

  /// Checks whether [date] falls on one of the doctor's [availableDays].
  static bool isDateAvailable(DateTime date, List<String> availableDays) {
    if (availableDays.isEmpty) return true;
    final parsed = availableDays
        .expand(parseAvailableDays)
        .map((d) => _dayToWeekday[d.toLowerCase()])
        .whereType<int>()
        .toSet();
    if (parsed.isEmpty) return true;
    return parsed.contains(date.weekday);
  }

  /// Generates the next [count] dates matching the doctor's visiting days.
  static List<DateTime> upcomingAvailableDates(
    List<String> availableDays, {
    int count = 14,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = <DateTime>[];

    for (var offset = 0; offset < 60 && dates.length < count; offset++) {
      final candidate = today.add(Duration(days: offset));
      if (isDateAvailable(candidate, availableDays)) {
        dates.add(candidate);
      }
    }

    if (dates.isEmpty) {
      return List.generate(count, (i) => today.add(Duration(days: i)));
    }
    return dates;
  }

  /// Computes a patient-friendly next available slot label from [availableDays]
  /// and [startTime].
  static String computeNextAvailable({
    required List<String> availableDays,
    required String startTime,
  }) {
    final cleanStart = startTime.trim().isNotEmpty ? startTime.trim() : '05:00 PM';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDates = upcomingAvailableDates(availableDays, count: 1);
    final nextDate = nextDates.first;
    final diff = nextDate.difference(today).inDays;

    if (diff == 0) return 'Today, $cleanStart';
    if (diff == 1) return 'Tomorrow, $cleanStart';
    return '${_orderedWeekdays[nextDate.weekday - 1]}, $cleanStart';
  }

  /// Parses a doctor's configured visiting hours (e.g. `04:00 PM` to `09:00 PM`)
  /// into bookable consultation time slots.
  static List<String> generateTimeSlots({
    required String visitingHours,
    String? startTime,
    String? endTime,
  }) {
    String? rawStart = startTime?.trim();
    String? rawEnd = endTime?.trim();

    if ((rawStart == null || rawStart.isEmpty) ||
        (rawEnd == null || rawEnd.isEmpty)) {
      final parts = visitingHours.split(RegExp(r'\s*(?:–|—|-|\bto\b)\s*'));
      if (parts.length >= 2) {
        rawStart = parts[0].trim();
        rawEnd = parts[1].trim();
      }
    }

    final startMinutes = rawStart != null ? _parseTimeToMinutes(rawStart) : null;
    final endMinutes = rawEnd != null ? _parseTimeToMinutes(rawEnd) : null;

    if (startMinutes == null || endMinutes == null || endMinutes <= startMinutes) {
      return const [
        '05:00 PM',
        '05:30 PM',
        '06:00 PM',
        '06:30 PM',
        '07:00 PM',
        '07:30 PM',
        '08:00 PM',
      ];
    }

    const stepMinutes = 30;
    final slots = <String>[];

    // Only emit complete 30-minute slots that finish on or before endMinutes
    // so bookings never overrun the doctor's configured closing time.
    for (var m = startMinutes; m + stepMinutes <= endMinutes; m += stepMinutes) {
      slots.add(_formatMinutesTo12Hour(m));
    }

    if (slots.isEmpty) {
      slots.add(_formatMinutesTo12Hour(startMinutes));
    }
    return slots;
  }

  /// Analyzes a doctor's configured [startTime] and [endTime] against
  /// [slotDurationMinutes] (default 30 min) to report exact bookable slot count,
  /// any unbookable leftover buffer minutes, and clean alignment suggestions.
  static VisitingWindowSummary analyzeVisitingWindow({
    required String startTime,
    required String endTime,
    int slotDurationMinutes = 30,
  }) {
    final startMinutes = _parseTimeToMinutes(startTime);
    final endMinutes = _parseTimeToMinutes(endTime);

    if (startMinutes == null || endMinutes == null) {
      return const VisitingWindowSummary(
        isValid: false,
        slotCount: 0,
        leftoverMinutes: 0,
        errorMessage: 'Enter valid times (e.g. 01:00 PM to 08:30 PM).',
      );
    }

    final duration = endMinutes - startMinutes;
    if (duration < slotDurationMinutes) {
      return VisitingWindowSummary(
        isValid: false,
        slotCount: 0,
        leftoverMinutes: 0,
        errorMessage:
            'End time must be at least $slotDurationMinutes min after start time.',
      );
    }

    final slotCount = duration ~/ slotDurationMinutes;
    final leftover = duration % slotDurationMinutes;
    final lastSlotEndMinutes = startMinutes + (slotCount * slotDurationMinutes);
    final nextAlignedMinutes = lastSlotEndMinutes + slotDurationMinutes;

    return VisitingWindowSummary(
      isValid: true,
      slotCount: slotCount,
      leftoverMinutes: leftover,
      lastSlotEndTime: _formatMinutesTo12Hour(lastSlotEndMinutes),
      nextAlignedEndTime: nextAlignedMinutes < 24 * 60
          ? _formatMinutesTo12Hour(nextAlignedMinutes)
          : null,
    );
  }

  /// Calculates the end time of a 30-minute consultation window from [slotStartTime],
  /// e.g. `'01:00 PM'` -> `'01:30 PM'`.
  static String slotEndTime(String slotStartTime, {int durationMinutes = 30}) {
    if (slotStartTime.contains('–') || slotStartTime.contains('-')) {
      final parts = slotStartTime.split(RegExp(r'\s*(?:–|—|-)\s*'));
      if (parts.length >= 2) return parts[1].trim();
    }
    final startMinutes = _parseTimeToMinutes(slotStartTime);
    if (startMinutes == null) return slotStartTime;
    return _formatMinutesTo12Hour(startMinutes + durationMinutes);
  }

  /// Formats a slot starting at [slotStartTime] into a readable range,
  /// e.g. `'01:00 PM – 01:30 PM'`.
  static String slotRangeLabel(String slotStartTime, {int durationMinutes = 30}) {
    if (slotStartTime.contains('–') || slotStartTime.contains('-')) {
      return slotStartTime;
    }
    final end = slotEndTime(slotStartTime, durationMinutes: durationMinutes);
    return '$slotStartTime – $end';
  }

  /// Classifies a slot start time into `'Morning'`, `'Afternoon'`, or `'Evening'`.
  static String slotPeriodLabel(String slotStartTime) {
    final start = slotStartTime.split(RegExp(r'\s*(?:–|—|-)\s*')).first.trim();
    final minutes = _parseTimeToMinutes(start);
    if (minutes == null) return 'Evening';
    if (minutes < 12 * 60) return 'Morning';
    if (minutes < 17 * 60) return 'Afternoon';
    return 'Evening';
  }

  static int? _parseTimeToMinutes(String raw) {
    final match = RegExp(
      r'^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
    final period = (match.group(3) ?? '').toUpperCase();
    if (hour == null || hour < 1 || hour > 12 || minute < 0 || minute > 59) {
      return null;
    }

    if (period == 'AM') {
      if (hour == 12) hour = 0;
    } else {
      if (hour != 12) hour += 12;
    }
    return hour * 60 + minute;
  }

  static String _formatMinutesTo12Hour(int totalMinutes) {
    final normalized = totalMinutes % (24 * 60);
    final hour24 = normalized ~/ 60;
    final minute = normalized % 60;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm $period';
  }

  /// Returns a compact label for the consultation mode stat card.
  static String shortConsultationMode(String mode) {
    final lower = mode.toLowerCase();
    if (lower.contains('both') || lower.contains('hybrid')) {
      return 'Online & Chamber';
    }
    if (lower.contains('chamber') || lower.contains('in-person')) {
      return 'In-Person';
    }
    return 'Online Video';
  }
}

